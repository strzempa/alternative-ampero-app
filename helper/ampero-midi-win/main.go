// ampero-midi (Windows): WinMM bridge for the Alternative Ampero app and tools. EXPERIMENTAL:
// written to the same JSON-lines protocol as the macOS helper (helper/ampero-midi), but not yet
// run against a pedal on Windows. One JSON object per line.
//
// stdin (one request at a time; every request gets exactly one reply, in order):
//
//	{"op":"list"}                       -> {"op":"list","ok":true,"sources":[...],"destinations":[...]}
//	{"op":"open","name":"Ampero"}       -> {"op":"open","ok":true,"source":"...","destination":"..."}
//	{"op":"send","hex":"F0 21 ... F7"}  -> {"op":"send","ok":true}   (or a 2-3 byte PC/CC)
//	{"op":"close"}                      -> {"op":"close","ok":true}
//
// stdout, at any time:
//
//	{"event":"sysex","hex":"F0 ... F7","t":<ms since start>}
//
// Errors: {"op":...,"ok":false,"error":"..."}. EOF on stdin ends the process.
//
// Flags: --allow-writes   let 0x12 (write) frames and PC/CC through; off by default
//
//	--log FILE       append every message sent and received, with timestamps
package main

import (
	"bufio"
	"encoding/json"
	"fmt"
	"os"
	"strings"
	"sync"
	"time"
)

// midiBackend is the platform MIDI layer (WinMM on Windows).
type midiBackend interface {
	inputs() ([]string, error)
	outputs() ([]string, error)
	// open connects the first input and output whose names contain name (lower case).
	open(name string, onSysex func([]byte)) (src, dst string, err error)
	sendSysex(m []byte) error
	sendShort(m []byte) error
	close()
}

var (
	started = time.Now()
	outMu   sync.Mutex
	logFile *os.File
)

func ms() int64 { return time.Since(started).Milliseconds() }

func emit(v map[string]any) {
	b, _ := json.Marshal(v)
	outMu.Lock()
	os.Stdout.Write(append(b, '\n'))
	outMu.Unlock()
}

func logLine(dir string, b []byte) {
	if logFile == nil {
		return
	}
	outMu.Lock()
	fmt.Fprintf(logFile, "%d\t%s\t%s\n", ms(), dir, formatHex(b))
	outMu.Unlock()
}

func main() {
	allowWrites := false
	for i, a := range os.Args[1:] {
		switch a {
		case "--allow-writes":
			allowWrites = true
		case "--log":
			if i+2 < len(os.Args) {
				f, err := os.OpenFile(os.Args[i+2], os.O_CREATE|os.O_APPEND|os.O_WRONLY, 0o644)
				if err == nil {
					logFile = f
				}
			}
		}
	}

	midi := newBackend()
	var assembler sysexAssembler
	var asmMu sync.Mutex
	onSysex := func(data []byte) {
		asmMu.Lock()
		msgs := assembler.feed(data)
		asmMu.Unlock()
		for _, m := range msgs {
			logLine("in", m)
			emit(map[string]any{"event": "sysex", "hex": formatHex(m), "t": ms()})
		}
	}
	isOpen := false

	if fi, err := os.Stdin.Stat(); err == nil && fi.Mode()&os.ModeCharDevice != 0 {
		w := ""
		if allowWrites {
			w = " (writes allowed)"
		}
		fmt.Fprintf(os.Stderr, "ampero-midi ready%s. Type one JSON request per line, e.g. {\"op\":\"list\"}\n", w)
	}

	sc := bufio.NewScanner(os.Stdin)
	sc.Buffer(make([]byte, 1<<20), 1<<20)
	for sc.Scan() {
		line := strings.TrimSpace(sc.Text())
		if line == "" {
			continue
		}
		var req map[string]any
		if err := json.Unmarshal([]byte(line), &req); err != nil {
			emit(map[string]any{"ok": false, "error": "not a JSON object"})
			continue
		}
		op, _ := req["op"].(string)
		fail := func(msg string) { emit(map[string]any{"op": op, "ok": false, "error": msg}) }
		switch op {
		case "list":
			in, err1 := midi.inputs()
			out, err2 := midi.outputs()
			if err1 != nil || err2 != nil {
				fail(fmt.Sprint("listing MIDI devices failed: ", err1, err2))
				continue
			}
			emit(map[string]any{"op": op, "ok": true, "sources": nonNil(in), "destinations": nonNil(out)})
		case "open":
			name, _ := req["name"].(string)
			if name == "" {
				name = "Ampero"
			}
			if isOpen {
				midi.close()
			}
			src, dst, err := midi.open(strings.ToLower(name), onSysex)
			if err != nil {
				isOpen = false
				fail(err.Error())
				continue
			}
			isOpen = true
			emit(map[string]any{"op": op, "ok": true, "source": src, "destination": dst, "allow_writes": allowWrites})
		case "send":
			text, _ := req["hex"].(string)
			b, ok := parseHex(text)
			if !ok {
				fail(`"hex" must be a hex string like "F0 21 ... F7"`)
				continue
			}
			if !isOpen {
				fail(`no device open; send {"op":"open"} first`)
				continue
			}
			var err error
			if b[0] == 0xF0 {
				if r := rejectSysex(b, allowWrites); r != "" {
					fail(r)
					continue
				}
				err = midi.sendSysex(b)
			} else {
				if r := rejectShort(b, allowWrites); r != "" {
					fail(r)
					continue
				}
				err = midi.sendShort(b)
			}
			if err != nil {
				fail(err.Error())
				continue
			}
			logLine("out", b)
			emit(map[string]any{"op": op, "ok": true})
		case "close":
			if isOpen {
				midi.close()
				isOpen = false
			}
			emit(map[string]any{"op": op, "ok": true})
		default:
			fail("unknown op; use list, open, send or close")
		}
	}
	if isOpen {
		midi.close()
	}
}

func nonNil(s []string) []string {
	if s == nil {
		return []string{}
	}
	return s
}
