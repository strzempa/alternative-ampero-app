"""Synthetic captures in each input format through tools/sysex_log.py."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import sysex_log as sl  # noqa: E402


def frame(cmd, ident, data=(), tag="P"):
    return [0xF0, *sl.HEADER, ord(tag), cmd, (ident >> 24) & 0x7F, (ident >> 16) & 0x7F, (ident >> 8) & 0x7F,
            ident & 0x7F, *data, 0xF7]


def mm_line(t, d, msg):  # MIDI Monitor-like single line
    return f"{t}\t{'To' if d == 'out' else 'From'} Ampero Mini\tSysEx\tHotone\t{len(msg)} bytes\t{sl.hx(msg)}"


def test_midi_monitor_text_steps_and_p3():
    lines = [mm_line("12:00:00.100", "out", frame(0x11, 0x500)),
             mm_line("12:00:00.150", "in", frame(0x12, 0x500, [1, 2])),
             # 6 s later: a knob 0..300 as two 7-bit bytes after a fixed prefix
             *[mm_line(f"12:00:06.{i:03d}", "out", frame(0x12, 0x10101, [0x05, v >> 7, v & 0x7F]))
               for i, v in enumerate([0, 50, 127, 128, 200, 300])]]
    msgs = sl.parse_text("\n".join(lines))
    assert len(msgs) == 8 and msgs[1].direction == "in" and msgs[0].direction == "out"
    for m in msgs:
        m.frame = sl.decode(m.bytes)
    sl.split_steps(msgs, 3.0)
    text, data = sl.summarize(msgs, ["connect", "gain sweep"])
    print(text)
    assert data["tags"] == ["P"]
    assert len(data["steps"]) == 2 and data["steps"][1]["label"] == "gain sweep"
    assert "two 7-bit bytes, big-endian (hi<<7|lo): [0, 50, 127, 128, 200, 300]  <- monotonic" in text


def test_multiline_dump_with_offsets():
    msg = frame(0x12, 0x2060D, list(range(40)))
    body = sl.hx(msg).split()
    dump = ["12:01:00.000 From Ampero Mini  SysEx"] + [f"{i:04X}  " + " ".join(body[i:i + 16]) for i in range(0, len(body), 16)]
    msgs = sl.parse_text("\n".join(dump))
    assert len(msgs) == 1 and msgs[0].bytes == msg and msgs[0].direction == "in"


def test_helper_log_and_syx():
    log = "\n".join([f"10\tout\t{sl.hx(frame(0x11, 0x500))}", f"25\tin\t{sl.hx(frame(0x12, 0x500, [3]))}"])
    msgs = sl.parse_text(log)
    assert [m.direction for m in msgs] == ["out", "in"] and msgs[1].t == 0.025
    syx = bytes(frame(0x11, 0x500) + frame(0x11, 0x2060D))
    assert len(sl.parse_syx(syx)) == 2


if __name__ == "__main__":
    test_midi_monitor_text_steps_and_p3()
    test_multiline_dump_with_offsets()
    test_helper_log_and_syx()
    print("ok")
