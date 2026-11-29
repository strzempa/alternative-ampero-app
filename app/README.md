# Alternative Ampero App (desktop)

Flutter app for macOS: preset list, signal chain, parameters with ring knobs, the recipe library
(with the NAM variant and the bass correction) and the built-in MCP server, so Claude edits the
same pedal you see. Layout modelled on [Anagram App](https://github.com/jordaobass/anagram_app);
its own look ("valve glow": dark rack, amber light, pill buttons).

**Connect** talks to an Ampero Mini over USB (build `helper/ampero-midi` first, close Ampero Editor).
**Demo mode** is a virtual pedal with 50 slots, the first ones filled from the library.

## Run (macOS)

```sh
brew install --cask flutter        # once
cd app
sh tool/setup_macos.sh             # once: macOS runner, no sandbox, copies the library
flutter run -d macos
```

After changing `library/`, run `sh tool/sync_library.sh` again.

The effects catalog is built on first start from your Ampero Editor install
(`/Library/Application Support/Hotone/Ampero Editor/File`) and cached in
`~/Library/Application Support/Alternative Ampero App/`. Hotone's files are not shipped.

## Test

```sh
flutter test
```

## Shortcuts

⌘S save · ⌘L library · drag a knob up/down (Shift: fine), scroll, double-click: default ·
double-click a block: on/off.
