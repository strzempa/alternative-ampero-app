# Roadmap

## 0.1 — Protocol confirmed (needs the pedal)
- [x] Session scenario, capture parser and checklist: docs/CAPTURE_SESSION.md, `tools/sysex_log.py`, docs/PEDAL_DAY.md
- [ ] Capture the official editor ↔ Ampero Mini with MIDI Monitor ("Spy on output to destinations")
- [ ] Fix the model tag (P2), handshake `0x500`, the pedal's replies
- [ ] Parameter ID formula and value encoding (P3)
- [x] CoreMIDI helper `helper/ampero-midi` + Dart `MidiHelperTransport` + read-only `ampero_probe` (docs/MIDI_HELPER.md; builds and tests pass on macOS, not yet run on a pedal)
- [ ] `MidiAmperoDevice` on top of the transport, once P3 is known

## 0.2 — Live editing over MCP
- [ ] `set_parameter`, `set_block_enabled`, `select_algorithm` on the real pedal
- [ ] `select_preset` (Program Change or SysEx)
- [ ] Read the current preset (preset header/data/tail packets)

## 0.3 — Library
- [ ] 20 recipes (10 guitar, 10 bass), each with ≥2 sources
- [ ] `apply_recipe` on the real pedal; mark recipes `tested` after listening
- [ ] Measure every Sound Clone in the library with `tools/clone_calibrate.py` (docs/NAM_BASS.md)
- [ ] `.hlx` → recipe helper using a Helix→real gear→Ampero mapping
- [ ] `.prst` reader (import a user's own Ampero preset files)

## 0.4 — Desktop app (Flutter)
- [x] Preset list, signal chain, knobs, library browser (demo mode)
- [x] MCP toggle with the save code shown in the window
- [ ] Real pedal through MidiAmperoDevice
- [ ] macOS + Windows builds, signed

## Later
- Sound Clone / NAM workflow guide
- Our own NAM → `.clo` converter, only if the format becomes known (would remove the need for D13)
- Other Ampero models (Ampero, Ampero One, Ampero II) if their protocol matches
