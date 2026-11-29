#!/usr/bin/env python3
"""Build the Ampero Mini effects catalog from your own Ampero Editor install.

Reads algorithm_50.xml (and description50_en.xml when present) from the Hotone
editor's data folder and writes build/catalog/mp50.json. The Hotone files are
never copied into the repository (docs/SOURCES.md).

Usage:
    python3 tools/extract_catalog.py [--source DIR] [--out FILE]

The XML has duplicate attributes and loose spacing, so it is parsed with
regular expressions instead of an XML parser.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

DEFAULT_SOURCES = [
    Path("/Library/Application Support/Hotone/Ampero Editor/File"),
    Path.home() / "Library/Application Support/Hotone/Ampero Editor/File",
    Path("C:/Program Files/Hotone/Ampero Editor/File"),
]
CONTROL_TAGS = ("Knob", "Switch", "Combox", "Slider", "TextEditor")
KIND = {"Knob": "knob", "Switch": "switch", "Combox": "menu", "Slider": "slider", "TextEditor": "text"}
BASED_ON = re.compile(
    r"(?:based on|inspired by|modeled after|emulat\w+)\s+(?:the\s+)?(?:sound characteristics of\s+(?:the\s+)?)?"
    r"(?:legendary\s+|famous\s+|classic\s+)?([^.;,]+)",
    re.IGNORECASE,
)


def attrs(tag_body: str) -> dict[str, str]:
    out: dict[str, str] = {}
    for key, value in re.findall(r'(\w[\w+-]*)\s*=\s*"([^"]*)"', tag_body):
        out.setdefault(key, value.strip())  # first one wins on duplicates
    return out


def number(value: str | None):
    if value is None or value == "":
        return None
    try:
        f = float(value)
    except ValueError:
        return value
    return int(f) if f.is_integer() else f


def parse_algorithms(text: str) -> list[dict]:
    text = re.sub(r"<!--.*?-->", "", text, flags=re.S)
    algorithms: list[dict] = []
    module = None
    current = None
    control = None
    for m in re.finditer(r"<(/?)(\w+)([^>]*?)(/?)>", text, flags=re.S):
        closing, tag, body, self_closing = m.groups()
        a = attrs(body)
        if tag == "Catalog" and not closing:
            module = a.get("Name")
        elif tag == "Algorithm":
            if closing:
                current = None
            else:
                current = {
                    "module": module,
                    "name": a.get("Name", "").strip(),
                    "type": number(a.get("type")),
                    "base_index": number(a.get("BaseIndex")),
                    "child_index": number(a.get("ChildIndex")),
                    "index": number(a.get("Index")),
                    "params": [],
                }
                algorithms.append(current)
        elif tag in CONTROL_TAGS and current is not None:
            if closing:
                control = None
                continue
            p = {"id": number(a.get("ID")), "name": a.get("Name", "").strip(), "kind": KIND[tag]}
            for src, dst in (("DefaultValue", "default"), ("DisplayMin", "display_min"), ("DisplayMax", "display_max"),
                             ("Min", "min"), ("Max", "max"), ("Step", "step"), ("valueType", "value_type")):
                if src in a:
                    p[dst] = number(a[src])
            current["params"].append(p)
            control = None if self_closing else p
        elif tag == "Menu" and control is not None and not closing:
            control.setdefault("options", []).append(a.get("Name", "").strip())
    return algorithms


def parse_descriptions(text: str) -> dict[str, dict]:
    out: dict[str, dict] = {}
    for m in re.finditer(r"<Algorithm\b([^>]*?)/?>", text, flags=re.S):
        a = attrs(m.group(1))
        name = a.get("Name", "").strip()
        desc = re.sub(r"\s+", " ", a.get("description", "")).strip()
        if not name:
            continue
        based = BASED_ON.search(desc)
        out[name] = {
            "description": desc,
            "based_on": re.sub(r"[®™*]", "", based.group(1)).strip() if based else None,
        }
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--source", type=Path, help="Folder containing algorithm_50.xml")
    ap.add_argument("--out", type=Path, default=Path("build/catalog/mp50.json"))
    args = ap.parse_args()

    candidates = [args.source] if args.source else DEFAULT_SOURCES
    source = next((c for c in candidates if c and (c / "algorithm_50.xml").is_file()), None)
    if source is None:
        print("algorithm_50.xml not found. Install Ampero Editor 1.6.0+ or pass --source.", file=sys.stderr)
        return 1

    algorithms = parse_algorithms((source / "algorithm_50.xml").read_text(encoding="utf-8", errors="replace"))
    desc_file = next((source / n for n in ("description50_en.xml", "description50.xml") if (source / n).is_file()), None)
    descriptions = parse_descriptions(desc_file.read_text(encoding="utf-8", errors="replace")) if desc_file else {}
    for alg in algorithms:
        d = descriptions.get(alg["name"])
        if d:
            alg["based_on"] = d["based_on"]
            alg["description"] = d["description"]

    args.out.parent.mkdir(parents=True, exist_ok=True)
    catalog = {"device": "Ampero Mini", "model": "MP50", "source": str(source), "algorithms": algorithms}
    args.out.write_text(json.dumps(catalog, indent=1, ensure_ascii=False), encoding="utf-8")
    modules: dict[str, int] = {}
    for alg in algorithms:
        modules[alg["module"]] = modules.get(alg["module"], 0) + 1
    print(f"{len(algorithms)} algorithms -> {args.out}")
    print("  " + ", ".join(f"{k} {v}" for k, v in modules.items()))
    print(f"  with real-gear reference: {sum(1 for a in algorithms if a.get('based_on'))}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
