# Decisions

Format: **state · date · where**. "Hypothesis" marks what still needs a real pedal to confirm.

| # | Decision | State | Date | Where |
|---|---|---|---|---|
| D1 | Name **Alternative Ampero App**, repo `alternative-ampero-app`, MIT license | decided (owner) | 2026-11-28 | `README.md`, `LICENSE` |
| D2 | Target device: **Ampero Mini (MP-50)** first; other Ampero models later if the protocol matches | decided | 2026-11-28 | `docs/PROTOCOL.md` |
| D3 | **MCP first**: a headless Dart MCP server (`core/bin/ampero_mcp.dart`) before any UI; the Flutter app reuses `core/` | decided | 2026-11-28 | `core/` |
| D4 | Code and docs in English; `README.pl.md` for Polish speakers | decided | 2026-11-28 | — |
| D5 | **No Hotone files in the repo.** The catalog is generated from the user's own Ampero Editor install (`/Library/Application Support/Hotone/Ampero Editor/File/`) | decided | 2026-11-28 | `tools/extract_catalog.py`, `.gitignore` |
| D6 | **No third-party preset files in the repo** (`.prst`, `.hlx`, …). Library = our own recipes with cited facts | decided | 2026-11-28 | `docs/SOURCES.md` |
| D7 | Every `player` recipe carries `confidence`, `status` (`draft`/`tested`) and `sources`. Draft = not yet heard on a pedal | decided | 2026-11-28 | `library/schema.json` |
| D8 | **Deny list in the core**: firmware update (`0x502` and the update/IR transfer paths) is refused by `SafetyGuard`, whatever the caller asks | decided | 2026-11-28 | `core/lib/src/protocol/commands.dart` |
| D9 | Writes to a preset slot need explicit confirmation (`save_preset` returns a pending request; the user confirms) — same rule as Anagram App | decided | 2026-11-28 | `core/lib/src/mcp/tools.dart` |
| D10 | MCP over Streamable HTTP on `127.0.0.1:8737/mcp`, JSON responses, no SSE for now; clients use `mcp-remote` | decided | 2026-11-28 | `core/lib/src/mcp/server.dart` |
| P1 | Frame: `F0 21 25 7F 'MP-' tag cmd id32be data F7`; `0x11` read, `0x12` write | hypothesis (static analysis) | 2026-11-28 | `core/lib/src/protocol/frame.dart` |
| P2 | Ampero Mini model tag (`2`, `P` or `d`) | **settled: `2`** (the pedal replies with '2' to any tag; PROTOCOL.md §8) | 2026-11-29 | `AmperoFrameCodec.modelTag` |
| P3 | How an effect parameter ID is built and how values > 127 are encoded | **settled**: `10 MM 00 02` + code + param + 14-bit value; on/off by CC 48+ (PROTOCOL.md §10) | 2026-11-29 | `docs/PROTOCOL.md` §10 |
| D11 | Recipes may carry an optional **`captures`** variant: NAM captures for Sound Clone slots and IRs for user IR slots, linked (TONE3000, T3K license), never stored | decided (owner) | 2026-11-28 | `library/schema.json`, `tools/validate_library.py`, `Recipe.captures` |
| D12 | Owner's Anagram presets (PR #42: Muse, QOTSA, SOAD, Limp Bizkit, Tool) ported as bass recipes; Darkglass 0-10 values ×10; FET comp → Squeezer, SansAmp-style → Bass Crusher, Big Muff → Big Pie, SVT → Ampage Classic, Suppressor → Smart Gate, parametric EQ → Para EQ; Darkglass drives → Bass Crusher or an Alpha Omega / B3K capture | decided (owner) | 2026-11-28 | `library/recipes/` |
| D13 | Extra low end from Ampero Editor's NAM → `.clo` conversion is corrected per capture: measured once (`tools/clone_calibrate.py`), stored in `library/compensation.json`, folded into the EQ module by `apply_recipe` `variant: "captures"`. Unmeasured clones are loaded as they are and reported, never guessed | decided (owner asked for a fix) | 2026-11-28 | `docs/NAM_BASS.md`, `core/lib/src/library/compensation.dart` |
| D14 | MIDI goes through a Swift helper process (`helper/ampero-midi`, CoreMIDI) speaking JSON lines over stdin/stdout, not Dart FFI: simplest to test on its own, reusable by the Flutter app, and a second safety check (OutgoingGuard) independent of the Dart one | decided (owner) | 2026-11-28 | `docs/MIDI_HELPER.md`, `core/lib/src/device/midi_helper.dart` |
