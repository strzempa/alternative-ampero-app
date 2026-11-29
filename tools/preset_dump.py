#!/usr/bin/env python3
"""Decode presets from a MIDI Monitor capture of Ampero Editor starting up (docs/PROTOCOL.md §9).

The pedal sends every preset as five 0x20E00 frames (0x21400 for the open one): 4 raw header bytes
(bank, preset, 0, chunk), then the payload as nibbles, high nibble first. Joined, a preset is 460
bytes: name at 4..19, nine 33-byte module blocks from 95 (on/off, the algorithm code base_index +
child_index, 15 parameters; numbers are 14-bit: two 7-bit bytes, high first), patch tempo at 395 and
the module order at 410..426 (even bytes).

  python3 tools/sysex_log.py capture.txt --json capture.json
  python3 tools/preset_dump.py capture.json [--catalog build/catalog/mp50.json] [--name "MY PRESET"]
"""
import argparse
import json
from pathlib import Path

MODULES = ["FX1", "FX2", "AMP", "NR", "CAB", "EQ", "FX3", "DLY", "RVB"]


def frames(capture):
    d = json.loads(Path(capture).read_text())
    for s in d["steps"]:
        for f in s["frames"]:
            if "id" in f:
                f["bytes"] = [int(x, 16) for x in f["data"].split()] if f["data"] else []
                yield f


def nibbles(b):
    return bytes(((b[i] << 4) | b[i + 1]) & 0xFF for i in range(0, len(b) - 1, 2))


def presets(capture, ids=("0x20E00", "0x21400")):
    chunks = {}
    for f in frames(capture):
        if f["id"] in ids and f["dir"] == "in" and len(f["bytes"]) > 4:
            bank, num, _, part = f["bytes"][:4]
            chunks.setdefault((f["id"], bank, num), {})[part] = nibbles(f["bytes"][4:])
    for (fid, bank, num), parts in sorted(chunks.items()):
        if sorted(parts) == [0, 1, 2, 3, 4]:
            yield fid, bank, num, b"".join(parts[i] for i in range(5))


def describe(blob, catalog):
    name = blob[4:20].split(b"\0")[0].decode("latin-1")
    out = {"name": name, "patch_volume?": blob[3], "tempo?": blob[395], "order?": list(blob[410:428:2])}
    mods = {}
    for k, m in enumerate(MODULES):
        b = blob[95 + 33 * k: 95 + 33 * (k + 1)]
        word = lambda i: (b[i] << 7) | b[i + 1]
        code = word(1)
        raw = [word(3 + 2 * i) for i in range(15)]
        entry = {"on": bool(b[0]), "code": code, "raw": raw}
        if catalog:
            cands = [a["name"] for a in catalog["algorithms"]
                     if a["module"] == m and (a.get("base_index") or 0) + (a.get("child_index") or 0) == code]
            entry["candidates"] = cands
        mods[m] = entry
    out["modules"] = mods
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("capture", help="JSON written by tools/sysex_log.py --json")
    ap.add_argument("--catalog", default="build/catalog/mp50.json")
    ap.add_argument("--name", help="only presets whose name contains this")
    a = ap.parse_args()
    cat = json.loads(Path(a.catalog).read_text()) if Path(a.catalog).is_file() else None
    for fid, bank, num, blob in presets(a.capture):
        d = describe(blob, cat)
        if a.name and a.name.lower() not in d["name"].lower():
            continue
        print(f"{fid} bank {bank} preset {num}: {d['name']!r}  volume? {d['patch_volume?']}  tempo? {d['tempo?']}  order? {d['order?']}")
        for m, e in d["modules"].items():
            print(f"   {m:3} {'on ' if e['on'] else 'off'} code={e['code']:4} {e.get('candidates', '')} raw={e['raw'][:8]}")


if __name__ == "__main__":
    main()
