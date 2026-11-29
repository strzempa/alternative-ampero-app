// Same rules as helper/ampero-midi/Sources/AmperoMidiCore/OutgoingGuard.swift: only Ampero editor
// frames, never firmware-update traffic, no writes without --allow-writes, channel messages only
// on channel 1 and only the controllers the official editor uses (docs/PROTOCOL.md §10-§11).
package main

import (
	"fmt"
	"strings"
)

var header = []byte{0xF0, 0x21, 0x25, 0x7F, 0x4D, 0x50, 0x2D}

const (
	cmdRead  = 0x11
	cmdWrite = 0x12
)

var deniedIDs = map[uint32]bool{0x502: true}

var allowedControllers = map[byte]bool{0: true, 7: true, 8: true, 48: true, 49: true, 50: true, 51: true,
	52: true, 53: true, 54: true, 55: true, 56: true, 73: true, 74: true}

func frameID(m []byte) uint32 {
	if len(m) < 13 {
		return 0
	}
	return uint32(m[9])<<24 | uint32(m[10])<<16 | uint32(m[11])<<8 | uint32(m[12])
}

// rejectSysex returns "" when the frame may go to the pedal, otherwise the reason it may not.
func rejectSysex(m []byte, allowWrites bool) string {
	if len(m) < 14 {
		return fmt.Sprintf("too short for an Ampero frame (%d bytes)", len(m))
	}
	for i, b := range header {
		if m[i] != b {
			return "not an Ampero editor frame"
		}
	}
	if m[len(m)-1] != 0xF7 {
		return "SysEx must end with F7"
	}
	for _, b := range m[1 : len(m)-1] {
		if b > 0x7F {
			return fmt.Sprintf("byte %02X inside SysEx is not 7-bit", b)
		}
	}
	cmd := m[8]
	if cmd != cmdRead && cmd != cmdWrite {
		return fmt.Sprintf("unknown command %02X", cmd)
	}
	id := frameID(m)
	if deniedIDs[id] {
		return fmt.Sprintf("0x%x belongs to the firmware-update procedure: never sent", id)
	}
	if cmd == cmdWrite && !allowWrites {
		return "writes are disabled (start ampero-midi with --allow-writes)"
	}
	return ""
}

// rejectShort checks Program Change / Control Change on channel 1.
func rejectShort(m []byte, allowWrites bool) string {
	if !allowWrites {
		return "writes are disabled (start ampero-midi with --allow-writes)"
	}
	if len(m) == 3 && m[0] == 0xB0 && allowedControllers[m[1]] && m[2] < 0x80 {
		return ""
	}
	if len(m) == 2 && m[0] == 0xC0 && m[1] < 0x80 {
		return ""
	}
	return "only Program Change and CC 0, 7, 8, 48-56, 73, 74 on channel 1 are sent"
}

func parseHex(s string) ([]byte, bool) {
	s = strings.NewReplacer(" ", "", "\t", "", ",", "").Replace(s)
	if len(s)%2 != 0 || len(s) == 0 {
		return nil, false
	}
	out := make([]byte, len(s)/2)
	for i := range out {
		var b byte
		if _, err := fmt.Sscanf(s[2*i:2*i+2], "%02X", &b); err != nil {
			return nil, false
		}
		out[i] = b
	}
	return out, true
}

func formatHex(b []byte) string {
	parts := make([]string, len(b))
	for i, x := range b {
		parts[i] = fmt.Sprintf("%02X", x)
	}
	return strings.Join(parts, " ")
}

// sysexAssembler joins SysEx that arrives split across input buffers.
type sysexAssembler struct{ buf []byte }

func (a *sysexAssembler) feed(data []byte) [][]byte {
	var out [][]byte
	for _, b := range data {
		if b == 0xF0 {
			a.buf = []byte{0xF0}
			continue
		}
		if a.buf == nil {
			continue
		}
		a.buf = append(a.buf, b)
		if b == 0xF7 {
			out = append(out, a.buf)
			a.buf = nil
		}
	}
	return out
}
