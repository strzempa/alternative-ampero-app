# Preset sources and licensing policy

This project ships a public library of preset **recipes**. A recipe is our own description of a tone
as a chain of Ampero Mini blocks. It is built from **facts** (which amp, which pedals, how the knobs
were set) taken from public sources, and every recipe lists those sources.

## Policy (decided 2026-11-28)

| Kind of material | In the repository? | How we use it |
|---|---|---|
| Facts about an artist's rig (amp, cab, pedals, described settings) | **Yes**, paraphrased, with a link | Basis of every `kind: "player"` recipe |
| Our own recipes (`library/recipes/*.json`) | **Yes** (MIT) | The library itself |
| Hotone editor data (`algorithm_50.xml`, `description50*.xml`, images) | **No** | Read at build time from the user's own install by `tools/extract_catalog.py` |
| Test fixture `core/test/fixtures/mini_catalog.json` | Yes, minimal | Names, IDs and ranges of the algorithms the recipes use, no descriptions: the interoperability facts the tests need |
| Third-party `.hlx` / `.hls` / `.hsp` (Line 6) files | **No** | The user imports them locally; `tools/hlx_inspect.py` reads the chain so a recipe can be derived |
| Third-party `.prst` (Ampero) files | **No** | The user imports them locally (planned: `.prst` reader) |
| Paid packs (Line 6 Marketplace, Choptones, Cortex Cloud shares) | **Never** | Their licenses forbid redistribution |
| Quad Cortex presets / Neural Captures | **No** | No file export exists; captures are proprietary. Only forum text describing chains can be used as facts |
| NAM captures (`.nam`) and IRs from TONE3000 | **No** (T3K license: use and publish recordings, no redistribution) | Recipes link them in `captures`; the user downloads them, Ampero Editor 1.6+ converts NAM to the Sound Clone format (5 slots in FX1/FX2, 5 in AMP) and loads IRs into the 10 user IR slots |

Rule of thumb: **link, don't copy**. If a source is a file someone made, we point to it; if it is a
fact about a rig, we write it in our own words and cite it.

## Sources, ranked by usefulness

### 1. Rig facts (for `player` recipes)

| Source | What it gives | Notes |
|---|---|---|
| [Premier Guitar – Rig Rundown](https://www.premierguitar.com/videos/rig-rundown) | Backstage walkthroughs of real touring rigs, guitar and bass | Best primary source; tour-specific, so record the tour/era |
| [Premier Guitar – Top bass Rig Rundowns](https://www.premierguitar.com/top-5-bass-rig-rundowns) | Flea, Roger Waters, Billy Sheehan, Tom Petersson, Juan Alderete | Starting set for bass recipes |
| [Equipboard](https://equipboard.com/) | Crowd-sourced gear per artist, sometimes per album/track | Good for era-specific gear; entries vary in quality, prefer ones with photos/interviews |
| Interviews (Guitar World, MusicRadar, Bass Player, Guitar Player) | The artist's own words on settings | Highest weight when the artist describes knobs |
| [Uberproaudio – Who plays what](https://uberproaudio.com/who-plays-what) | Quick gear summaries | Secondary; confirm elsewhere |

### 2. Chains from other modellers (for deriving recipes)

| Source | Format | Notes |
|---|---|---|
| [Line 6 CustomTone](https://line6.com/customtone/) | `.hlx` (JSON) | Tens of thousands of user presets, incl. free artist tones from Line 6 videos. Download locally, inspect with `tools/hlx_inspect.py`, write our own recipe |
| [GhostNote17/HelixNativePresets](https://github.com/GhostNote17/HelixNativePresets) | PDF + parser | Maps 342 Helix model IDs to real hardware and decodes factory preset names (65 artists). Its `.hls` files are Line 6 IP: use the **mapping knowledge**, not the files |
| [helixgen-core](https://github.com/sheax0r/helixgen-core) | Python, MIT | `.hlx` / `.hsp` reader/writer; useful reference for the format |
| [HelAIx](https://github.com/MrCitron/helaix) | MIT | AI preset engineer for Helix; prior art for "description → preset" |

### 3. Ampero-native presets

| Source | Notes |
|---|---|
| Hotone Community (in the official apps) | User patches for the Ampero family; check the terms before reusing anything |
| [Choptones](https://www.choptones.com/collections/hotone) | Paid `.prst` packs for Ampero Mini, several artist-themed (e.g. Iommi, Brian May, Ace Frehley, Steve Lukather, Jerry Cantrell amp). **Never redistribute**; useful to know which tones people want |

### 4. Not usable

- **Quad Cortex / Cortex Cloud**: presets can't be exported to a file and are shared only inside
  Neural DSP's app; they depend on proprietary Neural Captures.
- **Line 6 Marketplace**: EULA forbids redistribution.

## The Ampero side of the mapping

`tools/extract_catalog.py` reads `description50_en.xml` from your install and records, for each
Ampero Mini algorithm, the real gear Hotone says it is based on (about 200 of 313 have it). That
table is how a recipe goes from "Marshall JMP 50, normal channel" to `AMP / Marshell 50`. It is
generated locally and never committed.

## Ported from Anagram App

The Muse, Queens of the Stone Age, System of a Down, Limp Bizkit and Tool recipes are ports of the
project owner's own Darkglass Anagram presets (Anagram App PR #42), rescaled to the Ampero Mini and
checked against public rig sources.
