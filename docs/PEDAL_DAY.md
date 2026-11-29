# Pedal day checklist

## Before (no pedal needed)

- [ ] `helper/ampero-midi`: `swift build -c release && swift test` (done 2026-11-28)
- [ ] `core`: `dart pub get && dart test` (done 2026-11-28)
- [ ] MIDI Monitor (Snoize) installed
- [ ] Captures from `~/ampero-dump/captures/DOWNLOAD.md` downloaded (11 files)
- [ ] `pip install neural-amp-modeler numpy scipy` for the bass measurement (docs/NAM_BASS.md)
- [ ] Audio interface + two cables, or check whether the Mini can reamp over USB

## 1. Backup, before anything else (official editor)

- [ ] Export all presets, Sound Clones and user IRs to a dated folder
- [ ] Note the firmware version (editor: device info) → it goes into compensation.json and PROTOCOL.md
- [ ] Note what is in Sound Clone 1-10 and User IR 1-10. The library uses SC 1-4 and 6-10,
      User IR 1-2; anything of yours there gets overwritten when you load the library's captures
- [ ] Pick a **scratch preset** (e.g. the last slot) that may be overwritten all day
- [ ] Quit the editor

## 2. First contact, read-only (our tools)

- [ ] `printf '{"op":"list"}\n' | helper/ampero-midi/.build/release/ampero-midi` shows the pedal
- [ ] `cd core && dart run bin/ampero_probe.dart` → keep `probe-*.json` / `.log`

## 3. Capture session (official editor + MIDI Monitor)

- [ ] docs/CAPTURE_SESSION.md, steps 0-14 (15 optional) → `capture.txt`, `steps.txt`
- [ ] `python3 tools/sysex_log.py capture.txt --steps steps.txt --json capture.json`
- [ ] Send the probe and capture files → we fix P2/P3 in PROTOCOL.md and write `MidiAmperoDevice`

## 4. Our app on the pedal (after P2/P3)

- [ ] Read the current preset through the MCP server
- [ ] One parameter write to the scratch preset (`--allow-writes`), check on the pedal
- [ ] `apply_recipe` of one recipe, unsaved; then a save through the code shown by the SaveGate

## 5. Captures and the bass correction

- [ ] Load the captures into their slots (library/README.md, DOWNLOAD.md)
- [ ] For each Sound Clone: `tools/clone_calibrate.py` probe → record → measure `--write`
- [ ] `python3 tools/validate_library.py`

## 6. Listening

- [ ] Play recipes, adjust by ear, set `status: tested` with the instrument used in `notes`

## If something goes wrong

- Pedal stops responding: unplug USB, power-cycle the pedal, reopen the official editor.
- Preset damaged: restore from the backup in step 1.
- Never run a firmware update from our tools; they cannot send one (0x502 is blocked twice).
