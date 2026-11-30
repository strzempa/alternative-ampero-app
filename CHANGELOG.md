# Changelog / Historia zmian

## Unreleased (1.2.0)

**English**

- **Themes** (Settings > Theme): six looks for the editor. *Valve Glow* (the default), and five new:
  *Quad Night* in the spirit of Neural DSP Quad Cortex (pitch black, big rounded tiles, white
  highlights), *Signal Red* in the spirit of Line 6 Helix (charcoal, square corners, a colour per
  effect category), *Monolith* in the spirit of Darkglass (black and white, hairlines, no glow),
  *Deep Blue* in the spirit of Fractal Audio Axe-Fx, and *Studio Light* for daylight. They borrow a
  mood (colours, corners, glow), not logos or layouts, and imply no affiliation.
- The screenshot mode also captures the editor in every theme.

**Polski**

- **Motywy** (Ustawienia > Wygląd): sześć wyglądów edytora. *Valve Glow* (domyślny) i pięć nowych:
  *Quad Night* w duchu Neural DSP Quad Cortex (czerń, duże zaokrąglone kafle, białe wyróżnienia),
  *Signal Red* w duchu Line 6 Helix (grafit, ostre rogi, kolor dla każdej kategorii efektów),
  *Monolith* w duchu Darkglass (czerń i biel, cienkie linie, bez poświaty), *Deep Blue* w duchu
  Fractal Audio Axe-Fx oraz *Studio Light* na dzień. Zapożyczają nastrój (kolory, rogi, poświatę),
  nie logotypy ani układy, i nie oznaczają żadnej współpracy z producentami.
- Tryb zrzutów ekranu robi też zrzut edytora w każdym motywie.

## 1.1.0 — 2026-11-29

**English**

- **Windows build, experimental and untested with a pedal.** A Windows MIDI helper in Go on WinMM
  (`helper/ampero-midi-win`, same protocol and safety rules as the macOS one) and a GitHub Actions
  workflow that builds the app and attaches `AlternativeAmpero-windows-x64-EXPERIMENTAL.zip` to the
  release. The author has no Windows machine: please try it and send a
  [Windows test report](https://github.com/strzempa/alternative-ampero-app/issues/new?template=windows-test.yml).
- **Ready-to-use macOS app** in every release (`AlternativeAmpero-macOS.zip`, universal, MIDI helper
  inside, ad-hoc signed), built by GitHub Actions.
- Windows paths for settings (%APPDATA%) and for finding Ampero Editor's catalog.
- **English is the default UI language**; 30 more languages besides Polish (Settings > Language):
  Chinese, Spanish, German, French, Portuguese, Italian, Russian, Japanese, Korean, Turkish, Arabic,
  Hebrew, Persian, Urdu, Hindi, Bengali, Indonesian, Vietnamese, Thai, Ukrainian, Dutch, Swedish, Czech,
  Greek, Romanian, Hungarian, Danish, Norwegian, Finnish, Malay.
- **Right-to-left layout** for Arabic, Hebrew, Persian and Urdu. The translations are machine-assisted:
  corrections from native speakers are very welcome.
- Presets from other players are welcome: README notes and a preset issue template.

**Polski**

- **Wersja na Windows, eksperymentalna i nieprzetestowana z pedałem.** Pomocnik MIDI dla Windows
  w Go na WinMM (`helper/ampero-midi-win`, ten sam protokół i te same zabezpieczenia co na macOS)
  oraz GitHub Actions, które budują aplikację i dołączają do wydania
  `AlternativeAmpero-windows-x64-EXPERIMENTAL.zip`. Autor nie ma komputera z Windows: spróbuj i wyślij
  [raport z testu](https://github.com/strzempa/alternative-ampero-app/issues/new?template=windows-test.yml).
- **Gotowa aplikacja na macOS** w każdym wydaniu (`AlternativeAmpero-macOS.zip`, Apple Silicon i Intel,
  pomocnik MIDI w środku, podpis ad-hoc), budowana przez GitHub Actions.
- Ścieżki Windows dla ustawień (%APPDATA%) i szukania katalogu z Ampero Editor.
- **Angielski jest domyślnym językiem interfejsu**; poza polskim 30 kolejnych (Ustawienia > Język):
  chiński, hiszpański, niemiecki, francuski, portugalski, włoski, rosyjski, japoński, koreański, turecki,
  arabski, hebrajski, perski, urdu, hindi, bengalski, indonezyjski, wietnamski, tajski, ukraiński,
  niderlandzki, szwedzki, czeski, grecki, rumuński, węgierski, duński, norweski, fiński, malajski.
- **Układ od prawej do lewej** dla arabskiego, hebrajskiego, perskiego i urdu. Tłumaczenia powstały
  z pomocą maszyny: poprawki od native speakerów bardzo mile widziane.
- Presety od innych grających mile widziane: informacja w README i szablon zgłoszenia.

## 1.0.0 — 2026-11-29

**English**

First public release. Hobby project, tested on one Ampero Mini (firmware 2.2) with macOS.

- Ampero Mini USB MIDI / SysEx protocol decoded from captures and confirmed on the pedal: reading
  stored and open presets (all 9 modules, on/off, every parameter), live edits, preset change,
  rename, save, patch volume and tempo, module order.
- macOS desktop app (Flutter): connect to the pedal, preset list P01-1 … P33-3, signal chain, knobs,
  undo/redo, save with confirmation; demo mode without hardware; Polish and English UI.
- Built-in MCP server: an AI assistant reads and edits the open preset live; saving needs a code shown
  in the app.
- Library of 43 recipes (21 guitar, 22 bass) with sources; NAM/IR variants for some.
- Command-line tools: read presets, live edits, write the whole library to the pedal.
- Safety: only captured messages are sent (checked in Dart and in the Swift helper); firmware-update
  traffic is blocked; the factory bank is never written.

**Polski**

Pierwsze publiczne wydanie. Projekt hobbystyczny, testowany na jednym Ampero Mini (firmware 2.2) z macOS.

- Protokół USB MIDI / SysEx Ampero Mini rozszyfrowany z nagrań i sprawdzony na pedale: odczyt
  zapisanych i otwartego presetu (9 modułów, wł./wył., wszystkie parametry), zmiany na żywo, zmiana
  presetu, nazwa, zapis, głośność i tempo presetu, kolejność modułów.
- Aplikacja na macOS (Flutter): połączenie z pedałem, lista presetów P01-1 … P33-3, łańcuch, pokrętła,
  cofnij/ponów, zapis z potwierdzeniem; tryb demo bez sprzętu; interfejs po polsku i angielsku.
- Wbudowany serwer MCP: asystent AI czyta i zmienia otwarty preset na żywo; zapis wymaga kodu z aplikacji.
- Biblioteka 43 przepisów (21 gitarowych, 22 basowe) ze źródłami; część z wariantem NAM/IR.
- Narzędzia w terminalu: odczyt presetów, zmiany na żywo, wgranie całej biblioteki na pedał.
- Bezpieczeństwo: wysyłane są tylko podpatrzone komunikaty (sprawdzane w Darcie i w pomocniku Swift);
  komendy aktualizacji firmware'u są zablokowane; bank fabryczny nigdy nie jest nadpisywany.
