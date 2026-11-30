# Roadmap

## Done (1.0–1.1)
- [x] Protocol decoded from captures and confirmed on an Ampero Mini (fw 2.2): presets, live edits,
      on/off, preset change, rename, save, patch volume / tempo, module order (docs/PROTOCOL.md)
- [x] `MidiAmperoDevice`, CLI tools, desktop app on the real pedal, MCP on the real pedal
- [x] Library of 43 recipes with sources
- [x] Ready-to-use macOS app in releases; Windows build (experimental, untested)
- [x] UI in English (default), Polish and 10 more languages

## Next: drum machine, looper, tuner, metronome
Not supported yet; the guards block everything that is not confirmed. Plan, in small steps on the pedal:

1. **Drum machine.** The official editor has Drum controls (Play/Stop, style, volume, drum tempo).
   Capture them with MIDI Monitor like the rest (docs/CAPTURE_SESSION.md) and decode.
2. **Looper and tuner.** The official editor has no controls for them, so there is nothing to capture.
   Lead: the Ampero II Stage "MIDI Control Information List" uses CC 37 drum Play/Stop, 38 rhythm,
   39 drum volume, 60 tuner, 62 looper menu, 63 rec/overdub, 64 looper play/stop, and CC 48+ for
   slot on/off, which matches what we confirmed on the Mini (CC 48–56). Test each CC on the Mini
   one at a time before trusting it.
   Source: https://www.allaccess.co.jp/hotone/ampero2stage/doc/Ampero%20II%20Stage_MIDI%20Control%20Information%20List.pdf
3. **Metronome.** Probably one of the drum machine rhythms; check after step 1.
4. Add the confirmed messages to `SafetyGuard` (Dart) and both helpers' guards, then a Drum /
   Looper / Tuner panel in the app and MCP tools (e.g. start the drums at the preset tempo).

## Later
- Pick up changes made on the pedal itself while the app is open
- Move modules (chain order) in the app UI; the protocol is known
- Factory bank (read only)
- Signed + notarized macOS app (needs an Apple Developer account)
- Linux MIDI helper
- `.prst` reader (import a user's own Ampero preset files), `.hlx` mapping improvements
- Measure every Sound Clone in the library (docs/NAM_BASS.md); mark recipes `tested` after listening
