//go:build windows

package main

import (
	"fmt"
	"strings"
	"sync"
	"sync/atomic"
	"syscall"
	"time"
	"unsafe"
)

var (
	winmm    = syscall.NewLazyDLL("winmm.dll")
	kernel32 = syscall.NewLazyDLL("kernel32.dll")

	pMidiInGetNumDevs       = winmm.NewProc("midiInGetNumDevs")
	pMidiInGetDevCapsW      = winmm.NewProc("midiInGetDevCapsW")
	pMidiOutGetNumDevs      = winmm.NewProc("midiOutGetNumDevs")
	pMidiOutGetDevCapsW     = winmm.NewProc("midiOutGetDevCapsW")
	pMidiInOpen             = winmm.NewProc("midiInOpen")
	pMidiInPrepareHeader    = winmm.NewProc("midiInPrepareHeader")
	pMidiInUnprepareHeader  = winmm.NewProc("midiInUnprepareHeader")
	pMidiInAddBuffer        = winmm.NewProc("midiInAddBuffer")
	pMidiInStart            = winmm.NewProc("midiInStart")
	pMidiInStop             = winmm.NewProc("midiInStop")
	pMidiInReset            = winmm.NewProc("midiInReset")
	pMidiInClose            = winmm.NewProc("midiInClose")
	pMidiOutOpen            = winmm.NewProc("midiOutOpen")
	pMidiOutShortMsg        = winmm.NewProc("midiOutShortMsg")
	pMidiOutPrepareHeader   = winmm.NewProc("midiOutPrepareHeader")
	pMidiOutUnprepareHeader = winmm.NewProc("midiOutUnprepareHeader")
	pMidiOutLongMsg         = winmm.NewProc("midiOutLongMsg")
	pMidiOutReset           = winmm.NewProc("midiOutReset")
	pMidiOutClose           = winmm.NewProc("midiOutClose")
	pCreateEventW           = kernel32.NewProc("CreateEventW")
	pWaitForSingleObject    = kernel32.NewProc("WaitForSingleObject")
	pCloseHandle            = kernel32.NewProc("CloseHandle")
)

const (
	callbackNull  = 0x00000000
	callbackEvent = 0x00050000
	mhdrDone      = 0x00000001
	inBuffers     = 8
	inBufferSize  = 4096
)

// MIDIHDR; Go lays out the fields with the same padding as the C struct.
type midiHdr struct {
	lpData          uintptr
	dwBufferLength  uint32
	dwBytesRecorded uint32
	dwUser          uintptr
	dwFlags         uint32
	lpNext          uintptr
	reserved        uintptr
	dwOffset        uint32
	dwReserved      [8]uintptr
}

type midiInCaps struct {
	wMid, wPid     uint16
	vDriverVersion uint32
	szPname        [32]uint16
	dwSupport      uint32
}

type midiOutCaps struct {
	wMid, wPid                                 uint16
	vDriverVersion                             uint32
	szPname                                    [32]uint16
	wTechnology, wVoices, wNotes, wChannelMask uint16
	dwSupport                                  uint32
}

func mmErr(what string, r uintptr) error {
	if r == 0 {
		return nil
	}
	return fmt.Errorf("%s failed (MMRESULT %d)", what, r)
}

type winBackend struct {
	mu      sync.Mutex
	hIn     uintptr
	hOut    uintptr
	event   uintptr
	headers []*midiHdr
	buffers [][]byte
	running atomic.Bool
	done    chan struct{}
}

func newBackend() midiBackend { return &winBackend{} }

func (w *winBackend) inputs() ([]string, error) {
	n, _, _ := pMidiInGetNumDevs.Call()
	var names []string
	for i := uintptr(0); i < n; i++ {
		var caps midiInCaps
		r, _, _ := pMidiInGetDevCapsW.Call(i, uintptr(unsafe.Pointer(&caps)), unsafe.Sizeof(caps))
		if r != 0 {
			names = append(names, fmt.Sprintf("(input %d)", i))
			continue
		}
		names = append(names, syscall.UTF16ToString(caps.szPname[:]))
	}
	return names, nil
}

func (w *winBackend) outputs() ([]string, error) {
	n, _, _ := pMidiOutGetNumDevs.Call()
	var names []string
	for i := uintptr(0); i < n; i++ {
		var caps midiOutCaps
		r, _, _ := pMidiOutGetDevCapsW.Call(i, uintptr(unsafe.Pointer(&caps)), unsafe.Sizeof(caps))
		if r != 0 {
			names = append(names, fmt.Sprintf("(output %d)", i))
			continue
		}
		names = append(names, syscall.UTF16ToString(caps.szPname[:]))
	}
	return names, nil
}

func find(names []string, want string) int {
	for i, n := range names {
		if strings.Contains(strings.ToLower(n), want) {
			return i
		}
	}
	return -1
}

func (w *winBackend) open(want string, onSysex func([]byte)) (string, string, error) {
	ins, _ := w.inputs()
	outs, _ := w.outputs()
	i, o := find(ins, want), find(outs, want)
	if i < 0 || o < 0 {
		return "", "", fmt.Errorf("no MIDI input and output named like %q; is the pedal connected over USB and Ampero Editor closed? (try op list)", want)
	}
	w.mu.Lock()
	defer w.mu.Unlock()

	ev, _, _ := pCreateEventW.Call(0, 0, 0, 0) // auto-reset
	if ev == 0 {
		return "", "", fmt.Errorf("CreateEvent failed")
	}
	w.event = ev
	if r, _, _ := pMidiOutOpen.Call(uintptr(unsafe.Pointer(&w.hOut)), uintptr(o), 0, 0, callbackNull); r != 0 {
		w.closeLocked()
		return "", "", mmErr("midiOutOpen (is another program using the pedal?)", r)
	}
	if r, _, _ := pMidiInOpen.Call(uintptr(unsafe.Pointer(&w.hIn)), uintptr(i), ev, 0, callbackEvent); r != 0 {
		w.closeLocked()
		return "", "", mmErr("midiInOpen (is another program using the pedal?)", r)
	}
	w.headers, w.buffers = nil, nil
	for k := 0; k < inBuffers; k++ {
		buf := make([]byte, inBufferSize)
		h := &midiHdr{lpData: uintptr(unsafe.Pointer(&buf[0])), dwBufferLength: inBufferSize}
		w.buffers = append(w.buffers, buf)
		w.headers = append(w.headers, h)
		if r, _, _ := pMidiInPrepareHeader.Call(w.hIn, uintptr(unsafe.Pointer(h)), unsafe.Sizeof(*h)); r != 0 {
			w.closeLocked()
			return "", "", mmErr("midiInPrepareHeader", r)
		}
		if r, _, _ := pMidiInAddBuffer.Call(w.hIn, uintptr(unsafe.Pointer(h)), unsafe.Sizeof(*h)); r != 0 {
			w.closeLocked()
			return "", "", mmErr("midiInAddBuffer", r)
		}
	}
	w.running.Store(true)
	w.done = make(chan struct{})
	go w.readLoop(onSysex)
	if r, _, _ := pMidiInStart.Call(w.hIn); r != 0 {
		w.closeLocked()
		return "", "", mmErr("midiInStart", r)
	}
	return ins[i], outs[o], nil
}

// readLoop hands every filled input buffer to onSysex and gives it back to the driver.
func (w *winBackend) readLoop(onSysex func([]byte)) {
	defer close(w.done)
	for w.running.Load() {
		pWaitForSingleObject.Call(w.event, 100)
		for k, h := range w.headers {
			if atomic.LoadUint32(&h.dwFlags)&mhdrDone == 0 {
				continue
			}
			n := atomic.LoadUint32(&h.dwBytesRecorded)
			if n > 0 {
				data := make([]byte, n)
				copy(data, w.buffers[k][:n])
				onSysex(data)
			}
			if !w.running.Load() {
				return
			}
			atomic.StoreUint32(&h.dwBytesRecorded, 0)
			atomic.StoreUint32(&h.dwFlags, atomic.LoadUint32(&h.dwFlags)&^mhdrDone)
			pMidiInAddBuffer.Call(w.hIn, uintptr(unsafe.Pointer(h)), unsafe.Sizeof(*h))
		}
	}
}

func (w *winBackend) sendSysex(m []byte) error {
	w.mu.Lock()
	defer w.mu.Unlock()
	if w.hOut == 0 {
		return fmt.Errorf("no device open")
	}
	buf := make([]byte, len(m))
	copy(buf, m)
	h := &midiHdr{lpData: uintptr(unsafe.Pointer(&buf[0])), dwBufferLength: uint32(len(buf)), dwBytesRecorded: uint32(len(buf))}
	size := unsafe.Sizeof(*h)
	if r, _, _ := pMidiOutPrepareHeader.Call(w.hOut, uintptr(unsafe.Pointer(h)), size); r != 0 {
		return mmErr("midiOutPrepareHeader", r)
	}
	if r, _, _ := pMidiOutLongMsg.Call(w.hOut, uintptr(unsafe.Pointer(h)), size); r != 0 {
		pMidiOutUnprepareHeader.Call(w.hOut, uintptr(unsafe.Pointer(h)), size)
		return mmErr("midiOutLongMsg", r)
	}
	deadline := time.Now().Add(5 * time.Second)
	for atomic.LoadUint32(&h.dwFlags)&mhdrDone == 0 {
		if time.Now().After(deadline) {
			pMidiOutReset.Call(w.hOut)
			break
		}
		time.Sleep(time.Millisecond)
	}
	pMidiOutUnprepareHeader.Call(w.hOut, uintptr(unsafe.Pointer(h)), size)
	_ = buf // keep the buffer alive until the driver is done with it
	return nil
}

func (w *winBackend) sendShort(m []byte) error {
	w.mu.Lock()
	defer w.mu.Unlock()
	if w.hOut == 0 {
		return fmt.Errorf("no device open")
	}
	msg := uintptr(m[0])
	if len(m) > 1 {
		msg |= uintptr(m[1]) << 8
	}
	if len(m) > 2 {
		msg |= uintptr(m[2]) << 16
	}
	r, _, _ := pMidiOutShortMsg.Call(w.hOut, msg)
	return mmErr("midiOutShortMsg", r)
}

func (w *winBackend) close() {
	w.mu.Lock()
	defer w.mu.Unlock()
	w.closeLocked()
}

func (w *winBackend) closeLocked() {
	if w.running.Load() {
		w.running.Store(false)
		<-w.done
	}
	if w.hIn != 0 {
		pMidiInStop.Call(w.hIn)
		pMidiInReset.Call(w.hIn)
		for _, h := range w.headers {
			pMidiInUnprepareHeader.Call(w.hIn, uintptr(unsafe.Pointer(h)), unsafe.Sizeof(*h))
		}
		pMidiInClose.Call(w.hIn)
		w.hIn = 0
	}
	w.headers, w.buffers = nil, nil
	if w.hOut != 0 {
		pMidiOutReset.Call(w.hOut)
		pMidiOutClose.Call(w.hOut)
		w.hOut = 0
	}
	if w.event != 0 {
		pCloseHandle.Call(w.event)
		w.event = 0
	}
}
