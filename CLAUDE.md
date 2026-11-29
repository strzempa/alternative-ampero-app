# Alternative Ampero App: notes for Claude Code

Open-source editor for the **Hotone Ampero Mini** (model MP-50, firmware 2.2) with an MCP server, a
sourced tone-recipe library and NAM/IR capture support. Owner: strzempa (use only this handle, never a
full name, in files, commits and copyright lines). The owner writes in Polish; answer in Polish.

## Layout

```
core/      Dart package ampero_core: SysEx codec, safety guard, catalog, recipes, MCP tools + server,
           mock pedal, MidiHelperTransport (talks to helper/), probe, Helix import
app/       Flutter macOS app (demo mode works; real pedal not wired yet)
helper/    ampero-midi: Swift/CoreMIDI bridge, JSON lines over stdin/stdout
library/   recipes/*.json (sourced starting points), compensation.json (NAM bass correction)
tools/     Python: validate_library, extract_catalog, sysex_log (captures), preset_dump, clone_calibrate
docs/      PROTOCOL.md (the protocol, read §8-§10 first), DECISIONS.md, PEDAL_DAY.md, CAPTURE_SESSION.md
```

Local data outside the repo (never commit): `~/ampero-dump/` holds the editor analysis, the TONE3000
download list and **MIDI captures in `~/ampero-dump/captures-midi/`**.

## Commands

```sh
cd core && dart pub get && dart test                      # 46+ tests
cd app && sh tool/sync_library.sh && flutter test        # after any change in library/
cd app && flutter run -d macos                           # the app (demo mode)
cd helper/ampero-midi && swift build -c release && swift test
python3 tools/validate_library.py                        # must stay green
python3 tools/sysex_log.py CAPTURE.txt --steps STEPS.txt --json OUT.json   # decode a MIDI Monitor capture
python3 tools/preset_dump.py OUT.json --name NAME         # decode presets from a start-up capture
cd core && dart run bin/ampero_probe.dart                 # read-only first contact with the pedal
```

The effects catalog is built from the installed Ampero Editor
(`/Library/Application Support/Hotone/Ampero Editor/File`) into `build/catalog/mp50.json`
(`python3 tools/extract_catalog.py`). It is Hotone's data: never commit it.

## Rules

- **Never send a firmware-update command (ID 0x502) or anything that could start one.** It is blocked
  twice (Dart `SafetyGuard`, Swift `OutgoingGuard`); keep it that way.
- **Writes to the pedal only with the owner's go-ahead, and only to a scratch preset he names.** The
  owner released P01-1 (2026-11-29): every user slot may be written when asked. Saving to the pedal needs the
  owner's confirmation every time (the app's SaveGate code for the assistant).
- Never commit Hotone files (XML, images, firmware .bin, manuals) or TONE3000 captures (.nam, IRs):
  link, don't copy (docs/SOURCES.md).
- Do not push to GitHub until the owner asks. Commit locally in small, described steps.
- Recipes: every value inside the catalog ranges, at least one source, `preset_name` 16 characters max
  starting with `B ` (bass) or `G ` (guitar); run the validator.
- Do not guess protocol details into code as facts: mark them as hypotheses in PROTOCOL.md until a
  capture confirms them.

## Protocol, what is known (details: docs/PROTOCOL.md §8-§12) — all confirmed on the pedal

Frame: `F0 21 25 7F 4D 50 2D 32 cc i3 i2 i1 i0 data F7`, `cc` = 0x11 read / 0x12 write or reply,
model tag `0x32` ('2'; the Mini answers any tag with '2'). No checksum. The MIDI port is "Ampero Mini".

| action | message |
|---|---|
| set algorithm | SysEx 12, ID `10 MM 00 01`, data `[code hi][code lo]` |
| set parameter | SysEx 12, ID `10 MM 00 02`, data `[code hi][code lo][param][value hi][value lo]` |
| module on/off | Control Change ch 1, CC 48-56 = FX1..RVB (127 on / 0 off), confirmed |
| change preset | Bank Select (CC 0: 0 factory, 1 user) + Program Change `(bank-1)*3 + slot-1`, ch 1 |
| rename | SysEx 12, ID `10 00 00 00`, data `[bank][program]` + 16 ASCII bytes |
| save | SysEx 12, ID `00 02 06 07`, data `[bank][program]`, then the rename frame |
| patch volume / tempo / pre-post | CC 7 (0-100) / CC 73 high + CC 74 low (BPM) / CC 8 (1 pre, 0 post) |
| module order | read `0x2060D` → 9 bytes, default `00..08`; write SysEx 12 ID `00 02 06 0D` + 9 indices |
| read open preset | read `0x20A00 [00 00]` → header `0x21200` (ack `0x21300`), 5 × `0x21400` (ack `0x21500` each), end `0x21600` |
| read stored preset | read `0x20800 [bank][program]` → `0x20C00`/`0x20D00`, 5 × `0x20E00`/`0x20F00`, end `0x21000` |

- `MM` = module 1..9 (FX1 FX2 AMP NR CAB EQ FX3 DLY RVB, default order). Modules can be reordered
  (since firmware 1.2), the order is part of the preset.
- **algorithm code = catalog `base_index + child_index`**, two 7-bit bytes, high first.
- **values: raw scale, 14-bit, two 7-bit bytes, high first** (DLY Time max = `1F 0C` = 3980).
- `param` = 0-based index in the catalog's parameter order.
- Edits are fire-and-forget (no reply).
- Preset dumps: payload bytes as nibbles (high first); 460 bytes: volume at 3, name at 4..19, nine
  33-byte module blocks from **95**: `[on/off][code 14-bit][15 params 14-bit]` (14-bit = two 7-bit
  bytes, high first), tempo at 395, module order at 410..426 (even bytes).
- Code: `core/lib/src/protocol/messages.dart`, `core/lib/src/device/live_device.dart`
  (`MidiAmperoDevice`); CLI `core/bin/ampero_read.dart`, `core/bin/ampero_edit.dart`; the app's
  Connect button. Saving needs the slot selected (or confirmed) in the session; the factory bank is
  never written.

Still open: meaning of 0x20900, 0x20500 (11 slots), 0x20700 (20 slots); CC 61 = 99 sent at
start-up; tempo above 255; changes made on the pedal itself are not picked up by the app yet.

## Capturing with computer use

The owner runs MIDI Monitor (Snoize) with Sources: "Ampero Mini" and "Spy on output to destinations →
Ampero Mini", "Remember up to" 100000. With computer use (apps: Ampero Editor, MIDI Monitor):

1. MIDI Monitor: click Clear.
2. Ampero Editor: do one action per step, **wait 5 seconds between steps** (the parser splits on
   silence). Work in the scratch preset; never press Save unless that is the step being captured and
   the owner agreed.
3. MIDI Monitor: click the event list, Cmd+A, Cmd+C; then `pbpaste > ~/ampero-dump/captures-midi/NAME.txt`.
4. Write the steps file, run `tools/sysex_log.py`, record findings in docs/PROTOCOL.md.

The editor UI: preset list left (Factory / User Patches), toolbar (Rename, Save, Import, Export,
Patch Tempo), the chain FX1..RVB with an on/off circle next to each module name, "Manage Signal
Chain", "Patch Volume", Pre/Post, Effects List with search, knobs on the right. AMP models may not
have "Gain" (Tweed Lux: Volume, Tone, Output).
