# Alternative Ampero App

**English** · [Polski](README.pl.md)

A free, open-source alternative editor for the **Hotone Ampero Mini** (MP-50), built around an
**MCP server**, so an AI assistant (Claude, Copilot, …) can read and edit your tone live on the pedal,
together with a **library of 43 ready-made presets** inspired by famous guitarists and bassists.

![Alternative Ampero: the editor with a preset open](docs/screenshots/en-editor.png)

> **A hobby project.** I build it in my free time, for fun and for my own playing. There is no
> company behind it, no support promise and no schedule. **Collaboration is very welcome**: issues,
> ideas, recipes, testing on other pedals, pull requests. See [Contributing](#contributing).

> **Unofficial, not affiliated with Hotone Audio.** Ampero is a trademark of its manufacturer.
> Artist names only describe the sound a recipe aims for; no endorsement is implied.

> **Tested on one pedal only:** a single Ampero Mini on firmware 2.2, with macOS. Other firmware
> versions, the Ampero One / II and other systems are untested. Back up your presets with the official
> editor before you start.

> **Windows: experimental.** Since 1.1 there is a Windows build (download it from
> [Releases](https://github.com/strzempa/alternative-ampero-app/releases)), but I have no Windows
> machine and **nobody has tried it with a pedal yet**. I'm counting on the community: if you try it,
> please [report how it went](https://github.com/strzempa/alternative-ampero-app/issues/new?template=windows-test.yml),
> even if it fails. Thank you!


## Screenshots

The tone library, the connect screen and the editor in a few of its 32 languages (Arabic and Hebrew run right to left). The app makes these itself: `flutter run -d macos --dart-define=SCREENSHOTS=$PWD/../docs/screenshots` in `app/`.

<table>
  <tr>
    <td><img src="docs/screenshots/en-library.png" width="420" alt="Tone library"></td>
    <td><img src="docs/screenshots/en-connect.png" width="420" alt="Connect screen"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/pl-editor.png" width="420" alt="Polish"></td>
    <td><img src="docs/screenshots/de-editor.png" width="420" alt="German"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/ja-editor.png" width="420" alt="Japanese"></td>
    <td><img src="docs/screenshots/zh-editor.png" width="420" alt="Chinese"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/ar-editor.png" width="420" alt="Arabic (right to left)"></td>
    <td><img src="docs/screenshots/he-editor.png" width="420" alt="Hebrew (right to left)"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/hi-editor.png" width="420" alt="Hindi"></td>
    <td><img src="docs/screenshots/uk-editor.png" width="420" alt="Ukrainian"></td>
  </tr>
</table>

### Themes

Settings > Theme switches the whole look of the editor:

<table>
  <tr>
    <td><img src="docs/screenshots/en-editor.png" width="420" alt="Valve Glow (default)"><br><sub>Valve Glow (default)</sub></td>
    <td><img src="docs/screenshots/theme-quad.png" width="420" alt="Quad Night, in the spirit of Neural DSP Quad Cortex"><br><sub>Quad Night, in the spirit of Neural DSP Quad Cortex</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/theme-helix.png" width="420" alt="Signal Red, in the spirit of Line 6 Helix"><br><sub>Signal Red, in the spirit of Line 6 Helix</sub></td>
    <td><img src="docs/screenshots/theme-darkglass.png" width="420" alt="Monolith, in the spirit of Darkglass"><br><sub>Monolith, in the spirit of Darkglass</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/theme-axe.png" width="420" alt="Deep Blue, in the spirit of Fractal Audio Axe-Fx"><br><sub>Deep Blue, in the spirit of Fractal Audio Axe-Fx</sub></td>
    <td><img src="docs/screenshots/theme-light.png" width="420" alt="Studio Light"><br><sub>Studio Light</sub></td>
  </tr>
</table>

The themes borrow a mood from well-known modelers (colours, corner shapes, glow), not their logos or layouts. Quad Cortex, Helix, Darkglass and Axe-Fx are trademarks of their owners; this project is not affiliated with them.

## What works (v1.0)

| Part | State |
|---|---|
| USB MIDI / SysEx protocol | Decoded from captures and confirmed on the pedal: read presets, live edits (algorithm, parameter, on/off), preset change, rename, save, patch volume/tempo, module order ([docs/PROTOCOL.md](docs/PROTOCOL.md)) |
| Desktop app (`app/`) | Flutter, macOS. Connects to the pedal over USB, preset list P01-1 … P33-3, signal chain, knobs, undo/redo, recipe library, built-in MCP server. Demo mode (virtual pedal) without hardware. UI in English, Polish, Chinese, Spanish, German, French, Portuguese, Italian, Russian, Japanese, Korean and Turkish |
| MCP server | Claude reads and edits the open preset live; saving needs a code you read from the app |
| Preset library | 43 recipes (21 guitar, 22 bass) with sources and an honest confidence note, in [library/recipes/](library/recipes/); load them from the app's Library or all at once with `ampero_load_library.dart` |
| Command-line tools | `core/bin/ampero_read.dart` (read only), `ampero_edit.dart` (live edits), `ampero_load_library.dart` (write the library to the pedal) |
| Effects catalog | Built locally from your own Ampero Editor install; Hotone files are never shipped |

Not done yet: drum machine, looper and tuner control (planned, [docs/ROADMAP.md](docs/ROADMAP.md)), picking up changes made on the pedal itself while the app is open, moving modules in
the app, the factory bank, Linux. Windows is experimental and untested (see above).

## Safety

- Only messages seen in captures of the official editor are sent, checked twice: in Dart
  (`SafetyGuard`) and in the Swift MIDI helper (`OutgoingGuard`).
- Firmware-update traffic is blocked outright.
- Nothing is saved without your action: Save in the app, or a confirmation code for the assistant.
- The factory bank is never written.

## Download

Get the app for your system from **[Releases](https://github.com/strzempa/alternative-ampero-app/releases/latest)**
(not the "Source code" files):

- **macOS**: `AlternativeAmpero-macOS.zip`. Unzip, drag *Alternative Ampero.app* to Applications.
  The first time, macOS asks you to confirm opening it, as for free apps from outside the App Store:
  a one-time step, described in the README.txt in the zip. The app asks for no special permissions.
- **Windows**: `AlternativeAmpero-windows-x64-EXPERIMENTAL.zip`, untested, see below.

You also need the official **Ampero Editor installed** (the effects list is read from it); close it
while you use this app.

## Windows (experimental)

Download `AlternativeAmpero-windows-x64-EXPERIMENTAL.zip` from
[Releases](https://github.com/strzempa/alternative-ampero-app/releases), unzip, close Ampero Editor,
run `alternative_ampero_app.exe` (keep `ampero-midi.exe` next to it). Details and a quick check:
[helper/ampero-midi-win/WINDOWS.txt](helper/ampero-midi-win/WINDOWS.txt). The build is made by
GitHub Actions ([.github/workflows/release.yml](.github/workflows/release.yml)); the MIDI helper is
written in Go on WinMM ([helper/ampero-midi-win](helper/ampero-midi-win)).

## Build from source (macOS)

Requirements: macOS, the official **Ampero Editor** installed (the effects catalog is read from it),
Flutter 3.22+, Xcode command line tools (Swift).

```bash
git clone https://github.com/strzempa/alternative-ampero-app.git
cd alternative-ampero-app

# 1. MIDI helper (Swift/CoreMIDI)
cd helper/ampero-midi && swift build -c release && cd ../..

# 2. App
cd app
sh tool/setup_macos.sh        # once
flutter run -d macos
```

Close Ampero Editor, connect the pedal over USB and press **Connect**. Without a pedal, use
**Demo mode**.

### Claude Desktop (MCP)

Turn MCP on in the app's top bar, then add to `claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "ampero": { "command": "npx", "args": ["-y", "mcp-remote", "http://127.0.0.1:8737/mcp"] }
  }
}
```

### Write the whole library to the pedal

**This overwrites user presets from P01-2 on.** Back up first.

```bash
cd core && dart run bin/ampero_load_library.dart     # --first P10-1 to start elsewhere
```

## Repository layout

```
core/        Dart: SysEx protocol, real and mock pedal, catalog, recipes, MCP server, CLI tools
app/         Flutter desktop app (macOS)
helper/      MIDI bridges the Dart side talks to over stdin/stdout: ampero-midi (Swift, macOS),
             ampero-midi-win (Go, Windows, experimental)
library/     Preset recipes (JSON) + schema
tools/       Python helpers: catalog extraction, library validation, capture decoding
docs/        Protocol, sources & licensing policy, decisions, roadmap, screenshots
```

## Presets from you

**I'm happy to take presets from other players.** Made a tone you like on your Ampero Mini? Share it:

- the easiest way: open an issue with the
  [preset template](https://github.com/strzempa/alternative-ampero-app/issues/new?template=preset.yml)
  and type the blocks and values (a screenshot of Ampero Editor is fine too), I'll turn it into a recipe;
- or add a JSON file to [library/recipes/](library/recipes/) in a pull request
  ([how to write one](library/README.md)).

Your own sounds are welcome; please don't send preset files made by someone else (paid packs, other
people's patches). You'll be credited in the recipe.

## Contributing

Very welcome, in English or Polish:

- **Test on your pedal** (other firmware, Ampero One / II) and open an issue with what you saw.
- **Recipes**: read [library/README.md](library/README.md) and [docs/SOURCES.md](docs/SOURCES.md).
  Describe the real rig with sources, map it to Ampero blocks, never copy someone else's preset file.
- **Tune a draft recipe** on a real pedal and send the values.
- **Test the Windows build** with your pedal and fill in the [Windows test report](https://github.com/strzempa/alternative-ampero-app/issues/new?template=windows-test.yml).
- **Translations**: the app speaks 32 languages (Arabic, Hebrew, Persian and Urdu right to left), mostly machine-assisted; fix or improve a language in [app/lib/l10n_more.dart](app/lib/l10n_more.dart).
- **Code**: Linux MIDI helper, module reordering in the app, pedal-side changes.

## Credits

- Layout inspired by [Anagram App](https://github.com/jordaobass/anagram_app) by jordao_bass (MIT).
- Built by strzempa with a lot of help from Claude (Anthropic).

## Support

Alternative Ampero App is free and has no ads. If it helps you dial in great tones on your Ampero Mini, you can buy me a coffee:

[![Buy me a coffee on Ko-fi](https://img.shields.io/badge/Ko--fi-Buy%20me%20a%20coffee-FF5E5B?logo=ko-fi&logoColor=white)](https://ko-fi.com/strzempa)

[![Sponsor on GitHub](https://img.shields.io/badge/GitHub%20Sponsors-%E2%9D%A4-db61a2?logo=githubsponsors&logoColor=white)](https://github.com/sponsors/strzempa)

## License

[MIT](LICENSE)
