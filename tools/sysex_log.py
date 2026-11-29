#!/usr/bin/env python3
"""Turn a MIDI capture into Ampero frames, step by step, with hints for the open questions.

Input (any of these; the format is detected per file):
  - text copied from MIDI Monitor (Edit > Select All, Edit > Copy, paste into a .txt file);
    single-line or multi-line hex dumps both work: a message is every 2-digit hex token from F0
    to F7, offsets like "0010" are skipped, timestamps (12:34:56.789) and "To"/"From"/"Spy"
    direction words are taken from the line they appear on
  - our helper's --log file (ms <TAB> in|out <TAB> hex)
  - a raw .syx file (no times, no directions)

Steps: docs/CAPTURE_SESSION.md asks for 5+ seconds of silence between actions, so a gap of
--gap seconds (default 3) starts a new step. With --steps steps.txt (one line per action, in
order) each step gets its label.

  python3 tools/sysex_log.py capture.txt --steps steps.txt [--json out.json]

Reports: model tag(s) seen (P2), every ID with counts per direction, each step's frames, and
for steps where the same ID is written several times, which data bytes change and which value
encodings fit (P3).
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

HEADER = [0x21, 0x25, 0x7F, 0x4D, 0x50, 0x2D]  # after F0: 21 25 7F 'M' 'P' '-'
COMMANDS = {0x11: "read", 0x12: "write"}
KNOWN_IDS = {0x500: "handshake?", 0x501: "device info?", 0x502: "FIRMWARE UPDATE", 0x2060D: "signal chain?",
             0x20020: "BPM?"}

TIME = re.compile(r"\b(\d{1,2}):(\d{2}):(\d{2})[.,](\d{1,6})\b")
HEX_TOKEN = re.compile(r"(?<![0-9A-Za-z])([0-9A-Fa-f]{2})(?![0-9A-Za-z])")


@dataclass
class Message:
    bytes: list[int]
    t: float | None = None          # seconds
    direction: str = "?"            # out = computer -> pedal, in = pedal -> computer
    frame: dict | None = None
    step: int = 0


def direction_of(line: str, current: str) -> str:
    low = line.lower()
    if re.search(r"\bfrom\b", low):
        return "in"
    if re.search(r"\b(to|spy|spying)\b", low):
        return "out"
    return current


def parse_text(text: str) -> list[Message]:
    out: list[Message] = []
    if all(re.fullmatch(r"\d+\t(in|out)\t[0-9A-F ]+", l) for l in text.strip().splitlines() if l.strip()):
        for line in text.strip().splitlines():
            ms, d, hx = line.split("\t")
            out.append(Message([int(h, 16) for h in hx.split()], int(ms) / 1000, d))
        return out
    cur: list[int] | None = None
    t: float | None = None
    d = "?"
    for line in text.splitlines():
        m = TIME.search(line)
        if m:
            h, mi, s, frac = m.groups()
            t = int(h) * 3600 + int(mi) * 60 + int(s) + int(frac) / 10 ** len(frac)
        d = direction_of(line, d)
        scan = TIME.sub(" ", line)
        for tok in HEX_TOKEN.findall(scan):
            b = int(tok, 16)
            if b == 0xF0:
                cur = [b]
                start_t, start_d = t, d
            elif cur is not None:
                cur.append(b)
                if b == 0xF7:
                    out.append(Message(cur, start_t, start_d))
                    cur = None
                elif len(cur) > 1 << 20:
                    cur = None
    return out


def parse_syx(data: bytes) -> list[Message]:
    out, cur = [], None
    for b in data:
        if b == 0xF0:
            cur = [b]
        elif cur is not None:
            cur.append(b)
            if b == 0xF7:
                out.append(Message(cur))
                cur = None
    return out


def decode(msg: list[int]) -> dict | None:
    if len(msg) < 14 or msg[0] != 0xF0 or msg[-1] != 0xF7 or msg[1:7] != HEADER:
        return None
    cmd = msg[8]
    ident = (msg[9] << 24) | (msg[10] << 16) | (msg[11] << 8) | msg[12]
    return {"tag": chr(msg[7]), "cmd": COMMANDS.get(cmd, f"0x{cmd:02X}"), "id": ident, "data": msg[13:-1]}


def hx(bs: list[int]) -> str:
    return " ".join(f"{b:02X}" for b in bs)


# ------------------------------------------------------------------ P3: value encodings

def candidates(values: list[list[int]]) -> list[str]:
    """Which ways of reading the changing bytes give a monotonic / sensible series."""
    if len(values) < 2:
        return []
    n = len(values[0])
    if any(len(v) != n for v in values):
        return ["data length changes between writes"]
    varying = [i for i in range(n) if len({v[i] for v in values}) > 1]
    if not varying:
        return ["data identical in every write"]
    hints = [f"bytes changing: offsets {', '.join(map(str, varying))} (from the first data byte)"]
    lo, hi = varying[0], varying[-1]
    window = [v[lo:hi + 1] for v in values]
    readings = {
        "single 7-bit byte": [w[0] for w in window] if len(window[0]) == 1 else None,
        "two 7-bit bytes, big-endian (hi<<7|lo)": [(w[0] << 7) | w[1] for w in window] if len(window[0]) == 2 else None,
        "two 7-bit bytes, little-endian": [(w[1] << 7) | w[0] for w in window] if len(window[0]) == 2 else None,
        "nibbles, big-endian": _nibbles(window, big=True),
        "nibbles, little-endian": _nibbles(window, big=False),
    }
    for name, series in readings.items():
        if series is None:
            continue
        mono = all(a <= b for a, b in zip(series, series[1:])) or all(a >= b for a, b in zip(series, series[1:]))
        hints.append(f"{name}: {series}{'  <- monotonic' if mono else ''}")
    return hints


def _nibbles(window: list[list[int]], big: bool) -> list[int] | None:
    if any(b > 0x0F for w in window for b in w):
        return None
    out = []
    for w in window:
        seq = w if big else list(reversed(w))
        v = 0
        for b in seq:
            v = (v << 4) | b
        out.append(v)
    return out


# ------------------------------------------------------------------ report

@dataclass
class Report:
    messages: list[Message]
    labels: list[str] = field(default_factory=list)

    def steps(self) -> list[list[Message]]:
        groups: dict[int, list[Message]] = {}
        for m in self.messages:
            groups.setdefault(m.step, []).append(m)
        return [groups[k] for k in sorted(groups)]


def split_steps(msgs: list[Message], gap: float) -> None:
    step, last = 0, None
    for m in msgs:
        if m.t is not None and last is not None and m.t - last >= gap:
            step += 1
        m.step = step
        if m.t is not None:
            last = m.t


def summarize(msgs: list[Message], labels: list[str]) -> tuple[str, dict]:
    lines: list[str] = []
    ampero = [m for m in msgs if m.frame]
    other = len(msgs) - len(ampero)
    tags = sorted({m.frame["tag"] for m in ampero})
    lines.append(f"{len(msgs)} SysEx messages, {len(ampero)} Ampero frames, {other} other")
    lines.append(f"model tag(s) (P2): {', '.join(f'MP-{t}' for t in tags) or 'none'}")
    if any(m.frame["id"] == 0x502 for m in ampero):
        lines.append("!! 0x502 seen: firmware-update traffic. Was an update started? Do not replay any of it.")

    ids: dict[tuple[int, str], dict[str, int]] = {}
    for m in ampero:
        key = (m.frame["id"], m.frame["cmd"])
        ids.setdefault(key, {"out": 0, "in": 0, "?": 0})[m.direction] += 1
    lines.append("\nID        cmd    out   in    ?  note")
    for (ident, cmd), c in sorted(ids.items()):
        lines.append(f"0x{ident:06X}  {cmd:<5} {c['out']:>4} {c['in']:>4} {c['?']:>4}  {KNOWN_IDS.get(ident, '')}")

    steps_json = []
    for i, step in enumerate(Report(msgs).steps()):
        label = labels[i] if i < len(labels) else ""
        t0 = step[0].t
        lines.append(f"\n=== step {i}{': ' + label if label else ''}  ({len(step)} messages"
                     + (f", t={t0:.3f}s" if t0 is not None else "") + ")")
        for m in step[:60]:
            f = m.frame
            arrow = {"out": "->", "in": "<-"}.get(m.direction, "  ")
            if f:
                lines.append(f"  {arrow} MP-{f['tag']} {f['cmd']:<5} 0x{f['id']:06X}  [{len(f['data'])}] {hx(f['data'][:24])}"
                             + (" ..." if len(f["data"]) > 24 else ""))
            else:
                lines.append(f"  {arrow} (not Ampero) {hx(m.bytes[:20])}")
        if len(step) > 60:
            lines.append(f"  ... {len(step) - 60} more")
        writes: dict[int, list[list[int]]] = {}
        for m in step:
            if m.frame and m.frame["cmd"] == "write" and m.direction != "in":
                writes.setdefault(m.frame["id"], []).append(m.frame["data"])
        for ident, vals in writes.items():
            if len(vals) >= 2:
                lines.append(f"  P3 hints for 0x{ident:06X} ({len(vals)} writes):")
                lines += [f"    {h}" for h in candidates(vals)]
        steps_json.append({
            "step": i, "label": label,
            "frames": [{"dir": m.direction, "t": m.t, "hex": hx(m.bytes),
                        **({"tag": m.frame["tag"], "cmd": m.frame["cmd"], "id": f"0x{m.frame['id']:X}",
                            "data": hx(m.frame["data"])} if m.frame else {})} for m in step],
        })
    return "\n".join(lines), {"tags": tags, "steps": steps_json}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("capture", type=Path)
    ap.add_argument("--steps", type=Path, help="one line per action, in order (docs/CAPTURE_SESSION.md)")
    ap.add_argument("--gap", type=float, default=3.0, help="seconds of silence that start a new step")
    ap.add_argument("--json", type=Path, help="also write the decoded steps as JSON")
    a = ap.parse_args()

    raw = a.capture.read_bytes()
    msgs = parse_syx(raw) if a.capture.suffix.lower() == ".syx" else parse_text(raw.decode("utf-8", "replace"))
    if not msgs:
        print("no SysEx found. From MIDI Monitor: Edit > Select All, Edit > Copy, paste into a .txt file;"
              " or save the SysEx as .syx")
        return 1
    for m in msgs:
        m.frame = decode(m.bytes)
    split_steps(msgs, a.gap)
    labels = [l.strip() for l in a.steps.read_text().splitlines() if l.strip()] if a.steps else []
    text, data = summarize(msgs, labels)
    print(text)
    if a.json:
        a.json.write_text(json.dumps(data, indent=2))
        print(f"\nwrote {a.json}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
