package main

import "testing"

func frame(cmd byte, id uint32, data ...byte) []byte {
	m := append([]byte{}, header...)
	m = append(m, 0x32, cmd, byte(id>>24), byte(id>>16), byte(id>>8), byte(id))
	m = append(m, data...)
	return append(m, 0xF7)
}

func TestGuard(t *testing.T) {
	if r := rejectSysex(frame(cmdRead, 0x500), false); r != "" {
		t.Fatal(r)
	}
	if rejectSysex(frame(cmdWrite, 0x20607, 1, 18), false) == "" {
		t.Fatal("write without --allow-writes")
	}
	if r := rejectSysex(frame(cmdWrite, 0x20607, 1, 18), true); r != "" {
		t.Fatal(r)
	}
	if rejectSysex(frame(cmdWrite, 0x502), true) == "" || rejectSysex(frame(cmdRead, 0x502), true) == "" {
		t.Fatal("0x502 must never pass")
	}
	if rejectSysex([]byte{0xF0, 0x41, 0x10, 0xF7}, true) == "" {
		t.Fatal("foreign SysEx")
	}
	if rejectSysex(frame(cmdWrite, 0x20607, 0x80), true) == "" {
		t.Fatal("8-bit data")
	}
	if rejectShort([]byte{0xB0, 48, 127}, true) != "" || rejectShort([]byte{0xC0, 18}, true) != "" {
		t.Fatal("allowed CC/PC refused")
	}
	for _, m := range [][]byte{{0xB0, 61, 99}, {0xB1, 48, 127}, {0x90, 60, 100}} {
		if rejectShort(m, true) == "" {
			t.Fatalf("%v must be refused", m)
		}
	}
	if rejectShort([]byte{0xC0, 1}, false) == "" {
		t.Fatal("PC without --allow-writes")
	}
}

func TestHexAndAssembler(t *testing.T) {
	b, ok := parseHex("F0 21 25 F7")
	if !ok || formatHex(b) != "F0 21 25 F7" {
		t.Fatal("hex round trip")
	}
	var a sysexAssembler
	if got := a.feed([]byte{0xF0, 1, 2}); len(got) != 0 {
		t.Fatal("incomplete")
	}
	got := a.feed([]byte{3, 0xF7, 0xF0, 9, 0xF7})
	if len(got) != 2 || formatHex(got[0]) != "F0 01 02 03 F7" || formatHex(got[1]) != "F0 09 F7" {
		t.Fatalf("got %v", got)
	}
}
