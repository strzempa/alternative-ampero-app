#!/usr/bin/env python3
"""Print the signal chain of a Line 6 Helix preset (.hlx) so a recipe can be derived from it.

Usage:
    python3 tools/hlx_inspect.py path/to/preset.hlx [--json]

.hlx files are JSON. Blocks live under data.tone.dsp0 / dsp1 as block0..blockN,
each with "@model", "@position", "@enabled" and its parameters. Amp+cab blocks
may carry a linked "cab" entry. This tool only reads and prints; it never copies
the file anywhere (third-party presets are not committed, see docs/SOURCES.md).
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path


def blocks_of(dsp: dict) -> list[tuple[str, dict]]:
    found = [(k, v) for k, v in dsp.items() if re.fullmatch(r"block\d+", k) and isinstance(v, dict)]
    return sorted(found, key=lambda kv: (kv[1].get("@path", 0), kv[1].get("@position", 0)))


def describe(block: dict) -> dict:
    params = {k: v for k, v in block.items() if not k.startswith("@") and isinstance(v, (int, float, bool, str))}
    return {
        "model": block.get("@model"),
        "enabled": block.get("@enabled", True),
        "path": block.get("@path", 0),
        "position": block.get("@position"),
        "params": params,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("preset", type=Path)
    ap.add_argument("--json", action="store_true", help="print machine-readable JSON")
    args = ap.parse_args()

    data = json.loads(args.preset.read_text(encoding="utf-8"))
    root = data.get("data", data)
    name = root.get("meta", {}).get("name", args.preset.stem)
    tone = root.get("tone", {})
    chain = []
    for dsp_key in ("dsp0", "dsp1"):
        dsp = tone.get(dsp_key)
        if not isinstance(dsp, dict):
            continue
        for key, block in blocks_of(dsp):
            entry = describe(block)
            entry["dsp"] = dsp_key
            entry["block"] = key
            chain.append(entry)
        for key, cab in sorted((k, v) for k, v in dsp.items() if re.fullmatch(r"cab\d+", k) and isinstance(v, dict)):
            entry = describe(cab)
            entry["dsp"] = dsp_key
            entry["block"] = key
            chain.append(entry)

    if args.json:
        print(json.dumps({"name": name, "chain": chain}, indent=1, ensure_ascii=False))
        return 0
    print(f"Preset: {name}")
    for e in chain:
        state = "on " if e["enabled"] else "off"
        values = ", ".join(f"{k}={v:.2f}" if isinstance(v, float) else f"{k}={v}" for k, v in list(e["params"].items())[:10])
        print(f"  [{e['dsp']} path {e['path']} pos {e['position']}] {state} {e['model']}  {values}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
