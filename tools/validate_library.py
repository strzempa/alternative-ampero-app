#!/usr/bin/env python3
"""Check every recipe in library/recipes against the schema rules and the catalog.

Usage:
    python3 tools/validate_library.py [--catalog build/catalog/mp50.json] [--library library/recipes]

Without a catalog only the structure is checked. With it, every algorithm,
module, parameter name, option label and value range is checked too.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

MODULES = {"FX1", "FX2", "AMP", "NR", "CAB", "EQ", "FX3", "DLY", "RVB"}
REQUIRED = ["id", "name", "kind", "instrument", "idea", "confidence", "status", "chain", "sources"]


def check_recipe(path: Path, recipe: dict, catalog: dict[tuple[str, str], dict] | None) -> list[str]:
    errors: list[str] = []
    for key in REQUIRED:
        if key not in recipe:
            errors.append(f"missing '{key}'")
    if recipe.get("id") != path.stem:
        errors.append(f"id '{recipe.get('id')}' must match the file name '{path.stem}'")
    if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", str(recipe.get("id", ""))):
        errors.append("id must be kebab-case")
    if recipe.get("kind") not in {"player", "style", "utility"}:
        errors.append("kind must be player/style/utility")
    if recipe.get("instrument") not in {"guitar", "bass"}:
        errors.append("instrument must be guitar/bass")
    if "preset_name" in recipe and not (isinstance(recipe["preset_name"], str) and 0 < len(recipe["preset_name"]) <= 16):
        errors.append("preset_name must be 1-16 characters (the pedal's limit)")
    if "preset_name" in recipe and recipe.get("instrument") in {"guitar", "bass"}:
        prefix = "B " if recipe["instrument"] == "bass" else "G "
        if not str(recipe["preset_name"]).startswith(prefix):
            errors.append(f"preset_name must start with '{prefix}' (B = bass, G = guitar)")
    if recipe.get("status") not in {"draft", "tested"}:
        errors.append("status must be draft/tested")
    for i, src in enumerate(recipe.get("sources", [])):
        for key in ("title", "url", "used_for"):
            if not src.get(key):
                errors.append(f"sources[{i}] missing '{key}'")
        if not str(src.get("url", "")).startswith("https://"):
            errors.append(f"sources[{i}] url must be https")
    used_modules: set[str] = set()
    steps = [("chain", i, s) for i, s in enumerate(recipe.get("chain", []))]
    for i, cap in enumerate(recipe.get("captures", [])):
        for key in ("module", "algorithm", "title", "url"):
            if not cap.get(key):
                errors.append(f"captures[{i}] missing '{key}'")
        if not str(cap.get("url", "")).startswith("https://"):
            errors.append(f"captures[{i}] url must be https")
        name = str(cap.get("algorithm", ""))
        if not re.fullmatch(r"(Sound Clone|User IR) ([1-9]|10)", name):
            errors.append(f"captures[{i}]: algorithm must be 'Sound Clone N' or 'User IR N'")
        if name.startswith("User IR") and cap.get("module") != "CAB":
            errors.append(f"captures[{i}]: user IRs go in CAB")
        steps.append(("captures", i, cap))
    for part, i, step in steps:
        module, name = step.get("module"), step.get("algorithm")
        where = f"{part}[{i}] {module}/{name}"
        if module not in MODULES:
            errors.append(f"{where}: unknown module")
            continue
        if part == "chain":
            if module in used_modules:
                errors.append(f"{where}: module used twice")
            used_modules.add(module)
        if catalog is None:
            continue
        lookup = "" if str(name).startswith("User IR") else name
        alg = catalog.get((module, lookup))
        if alg is None:
            errors.append(f"{where}: algorithm not in catalog for this module")
            continue
        params = {p["name"]: p for p in alg["params"]}
        for key, value in (step.get("settings") or {}).items():
            p = params.get(key)
            if p is None:
                errors.append(f"{where}: no parameter '{key}' (has: {', '.join(params)})")
                continue
            if p["kind"] == "menu":
                if value not in p.get("options", []):
                    errors.append(f"{where}: '{key}'={value!r} not in {p.get('options')}")
            elif p["kind"] == "switch":
                if value not in (0, 1, True, False):
                    errors.append(f"{where}: '{key}' is a switch (0/1)")
            else:
                lo, hi = p.get("display_min", 0), p.get("display_max", 100)
                if not isinstance(value, (int, float)) or not (lo <= value <= hi):
                    errors.append(f"{where}: '{key}'={value!r} outside {lo}..{hi}")
    return errors


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--catalog", type=Path, default=Path("build/catalog/mp50.json"))
    ap.add_argument("--library", type=Path, default=Path("library/recipes"))
    args = ap.parse_args()

    catalog = None
    if args.catalog.is_file():
        data = json.loads(args.catalog.read_text(encoding="utf-8"))
        catalog = {}
        for alg in data["algorithms"]:
            catalog.setdefault((alg["module"], alg["name"]), alg)
    else:
        print(f"(no catalog at {args.catalog}: structure only; run tools/extract_catalog.py)")

    failed = 0
    files = sorted(args.library.glob("*.json"))
    for path in files:
        try:
            recipe = json.loads(path.read_text(encoding="utf-8"))
        except json.JSONDecodeError as e:
            print(f"FAIL {path.name}: invalid JSON: {e}")
            failed += 1
            continue
        errors = check_recipe(path, recipe, catalog)
        if errors:
            failed += 1
            print(f"FAIL {path.name}")
            for e in errors:
                print(f"     - {e}")
        else:
            print(f"ok   {path.name}")
    print(f"{len(files) - failed}/{len(files)} recipes valid")
    failed += check_compensation(args.library.parent / "compensation.json", files)
    return 1 if failed else 0


BANDS = ("31Hz", "63Hz", "125Hz", "250Hz", "500Hz", "1kHz", "2kHz", "4kHz", "8kHz", "16kHz")


def check_compensation(path: Path, recipe_files: list[Path]) -> int:
    """library/compensation.json: measured NAM-conversion corrections, keyed by capture url."""
    if not path.is_file():
        return 0
    data = json.loads(path.read_text(encoding="utf-8"))
    clone_urls = set()
    for f in recipe_files:
        for cap in json.loads(f.read_text(encoding="utf-8")).get("captures", []):
            if str(cap.get("algorithm", "")).startswith("Sound Clone"):
                clone_urls.add(cap.get("url"))
    errors = []
    for url, entry in (data.get("captures") or {}).items():
        if url not in clone_urls:
            errors.append(f"{url}: not a Sound Clone capture of any recipe")
        bands = entry.get("bands_db") or {}
        if set(bands) != set(BANDS):
            errors.append(f"{url}: bands_db needs exactly {', '.join(BANDS)}")
        for b, v in bands.items():
            if not isinstance(v, int) or not -12 <= v <= 12:
                errors.append(f"{url}: {b}={v!r} must be a whole number of dB in -12..12")
        if not entry.get("measured"):
            errors.append(f"{url}: missing 'measured' date")
    for e in errors:
        print(f"FAIL compensation.json: {e}")
    n = len(data.get("captures") or {})
    print(f"compensation.json: {n} measured clone(s) of {len(clone_urls)}" + (" - FAILED" if errors else ""))
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
