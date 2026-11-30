# Alternative Ampero App

[English](README.md) · **Polski**

Darmowy, otwartoźródłowy alternatywny edytor do **Hotone Ampero Mini** (MP-50), zbudowany wokół
**serwera MCP**: asystent AI (Claude, Copilot, …) może czytać i zmieniać brzmienie na żywo na pedale.
Do tego **biblioteka 43 gotowych presetów** inspirowanych znanymi gitarzystami i basistami.

![Alternative Ampero: edytor z otwartym presetem](docs/screenshots/en-editor.png)

> **Projekt hobbystyczny.** Robię go w wolnym czasie, dla frajdy i do własnego grania. Nie stoi za nim
> żadna firma, nie obiecuję wsparcia ani terminów. **Chętnie nawiążę współpracę**: zgłoszenia, pomysły,
> przepisy, testy na innych pedałach, pull requesty. Zobacz [Współpraca](#współpraca).

> **Projekt nieoficjalny, niezwiązany z Hotone Audio.** Ampero to znak towarowy producenta.
> Nazwiska muzyków opisują tylko brzmienie, do którego zmierza przepis; nie oznaczają rekomendacji.

> **Testowane tylko na jednym pedale:** jednym Ampero Mini z firmware 2.2, na macOS. Inne wersje
> firmware, Ampero One / II i inne systemy nie były testowane. Zanim zaczniesz, zrób kopię presetów
> oficjalnym edytorem.

> **Windows: wersja eksperymentalna.** Od 1.1 jest wersja na Windows (do pobrania w
> [Releases](https://github.com/strzempa/alternative-ampero-app/releases)), ale nie mam komputera
> z Windows i **nikt jej jeszcze nie sprawdził z pedałem**. Liczę na społeczność: jeśli spróbujesz,
> [daj znać, jak poszło](https://github.com/strzempa/alternative-ampero-app/issues/new?template=windows-test.yml),
> nawet jeśli nie zadziała. Dziękuję!


## Zrzuty ekranu

Biblioteka brzmień, ekran połączenia i edytor w kilku z 32 języków (arabski i hebrajski od prawej do lewej). Aplikacja robi je sama: `flutter run -d macos --dart-define=SCREENSHOTS=$PWD/../docs/screenshots` w `app/`.

<table>
  <tr>
    <td><img src="docs/screenshots/en-library.png" width="420" alt="Biblioteka brzmień"></td>
    <td><img src="docs/screenshots/en-connect.png" width="420" alt="Ekran połączenia"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/pl-editor.png" width="420" alt="Polski"></td>
    <td><img src="docs/screenshots/de-editor.png" width="420" alt="Niemiecki"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/ja-editor.png" width="420" alt="Japoński"></td>
    <td><img src="docs/screenshots/zh-editor.png" width="420" alt="Chiński"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/ar-editor.png" width="420" alt="Arabski (od prawej do lewej)"></td>
    <td><img src="docs/screenshots/he-editor.png" width="420" alt="Hebrajski (od prawej do lewej)"></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/hi-editor.png" width="420" alt="Hindi"></td>
    <td><img src="docs/screenshots/uk-editor.png" width="420" alt="Ukraiński"></td>
  </tr>
</table>

### Motywy

Ustawienia > Wygląd zmienia cały wygląd edytora:

<table>
  <tr>
    <td><img src="docs/screenshots/en-editor.png" width="420" alt="Valve Glow (domyślny)"><br><sub>Valve Glow (domyślny)</sub></td>
    <td><img src="docs/screenshots/theme-quad.png" width="420" alt="Quad Night, w duchu Neural DSP Quad Cortex"><br><sub>Quad Night, w duchu Neural DSP Quad Cortex</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/theme-helix.png" width="420" alt="Signal Red, w duchu Line 6 Helix"><br><sub>Signal Red, w duchu Line 6 Helix</sub></td>
    <td><img src="docs/screenshots/theme-darkglass.png" width="420" alt="Monolith, w duchu Darkglass"><br><sub>Monolith, w duchu Darkglass</sub></td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/theme-axe.png" width="420" alt="Deep Blue, w duchu Fractal Audio Axe-Fx"><br><sub>Deep Blue, w duchu Fractal Audio Axe-Fx</sub></td>
    <td><img src="docs/screenshots/theme-light.png" width="420" alt="Studio Light"><br><sub>Studio Light</sub></td>
  </tr>
</table>

Motywy zapożyczają nastrój od znanych modelerów (kolory, kształt rogów, poświatę), nie ich logotypy ani układy. Quad Cortex, Helix, Darkglass i Axe-Fx to znaki towarowe ich właścicieli; projekt nie jest z nimi powiązany.

## Co działa (v1.0)

| Część | Stan |
|---|---|
| Protokół USB MIDI / SysEx | Rozszyfrowany z nagrań i sprawdzony na pedale: odczyt presetów, zmiany na żywo (algorytm, parametr, wł./wył.), zmiana presetu, nazwa, zapis, głośność i tempo presetu, kolejność modułów ([docs/PROTOCOL.md](docs/PROTOCOL.md)) |
| Aplikacja (`app/`) | Flutter, macOS. Łączy się z pedałem przez USB, lista presetów P01-1 … P33-3, łańcuch, pokrętła, cofnij/ponów, biblioteka przepisów, wbudowany serwer MCP. Tryb demo (wirtualny pedał) bez sprzętu. Interfejs po angielsku, polsku, chińsku, hiszpańsku, niemiecku, francusku, portugalsku, włosku, rosyjsku, japońsku, koreańsku i turecku |
| Serwer MCP | Claude czyta i zmienia otwarty preset na żywo; zapis wymaga kodu, który odczytujesz z aplikacji |
| Biblioteka | 43 przepisy (21 gitarowych, 22 basowe) ze źródłami i szczerą oceną pewności, w [library/recipes/](library/recipes/); wczytasz je z Biblioteki w aplikacji albo wszystkie naraz przez `ampero_load_library.dart` |
| Narzędzia w terminalu | `core/bin/ampero_read.dart` (tylko odczyt), `ampero_edit.dart` (zmiany na żywo), `ampero_load_library.dart` (wgranie biblioteki na pedał) |
| Katalog efektów | Budowany lokalnie z Twojej instalacji Ampero Editor; pliki Hotone nie są dołączane |

Jeszcze nie ma: sterowania automatem perkusyjnym, looperem i tunerem (w planach, [docs/ROADMAP.md](docs/ROADMAP.md)), odbierania zmian zrobionych na samym pedale przy otwartej aplikacji, przestawiania
modułów w aplikacji, banku fabrycznego, Linuksa. Windows jest eksperymentalny i nieprzetestowany (wyżej).

## Bezpieczeństwo

- Wysyłane są tylko komunikaty podpatrzone w oficjalnym edytorze, sprawdzane dwa razy: w Darcie
  (`SafetyGuard`) i w pomocniku MIDI w Swifcie (`OutgoingGuard`).
- Komendy aktualizacji firmware'u są całkowicie zablokowane.
- Nic się nie zapisuje bez Twojego działania: przycisk Zapisz w aplikacji albo kod potwierdzenia dla asystenta.
- Bank fabryczny nigdy nie jest nadpisywany.

## Pobierz

Pobierz aplikację dla swojego systemu z **[Releases](https://github.com/strzempa/alternative-ampero-app/releases/latest)**
(nie pliki „Source code”):

- **macOS**: `AlternativeAmpero-macOS.zip`. Rozpakuj i przeciągnij *Alternative Ampero.app* do Aplikacji.
  Za pierwszym razem macOS poprosi o potwierdzenie otwarcia, jak przy darmowych aplikacjach spoza
  App Store: jednorazowy krok, opisany w README.txt w zipie. Aplikacja nie prosi o żadne specjalne
  uprawnienia.
- **Windows**: `AlternativeAmpero-windows-x64-EXPERIMENTAL.zip`, nieprzetestowany, patrz niżej.

Potrzebny jest też zainstalowany oficjalny **Ampero Editor** (z niego czytana jest lista efektów);
zamknij go na czas pracy z tą aplikacją.

## Windows (eksperymentalnie)

Pobierz `AlternativeAmpero-windows-x64-EXPERIMENTAL.zip` z
[Releases](https://github.com/strzempa/alternative-ampero-app/releases), rozpakuj, zamknij Ampero
Editor i uruchom `alternative_ampero_app.exe` (`ampero-midi.exe` musi leżeć obok). Szczegóły i szybki
test: [helper/ampero-midi-win/WINDOWS.txt](helper/ampero-midi-win/WINDOWS.txt). Wersję buduje GitHub
Actions ([.github/workflows/release.yml](.github/workflows/release.yml)); pomocnik MIDI jest napisany
w Go na WinMM ([helper/ampero-midi-win](helper/ampero-midi-win)).

## Budowanie ze źródeł (macOS)

Wymagania: macOS, zainstalowany oficjalny **Ampero Editor** (z niego czytany jest katalog efektów),
Flutter 3.22+, narzędzia wiersza poleceń Xcode (Swift).

```bash
git clone https://github.com/strzempa/alternative-ampero-app.git
cd alternative-ampero-app

# 1. Pomocnik MIDI (Swift/CoreMIDI)
cd helper/ampero-midi && swift build -c release && cd ../..

# 2. Aplikacja
cd app
sh tool/setup_macos.sh        # raz
flutter run -d macos
```

Zamknij Ampero Editor, podłącz pedał przez USB i kliknij **Połącz**. Bez pedału użyj **Trybu demo**.

### Claude Desktop (MCP)

Włącz MCP w górnym pasku aplikacji i dodaj do `claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "ampero": { "command": "npx", "args": ["-y", "mcp-remote", "http://127.0.0.1:8737/mcp"] }
  }
}
```

### Wgranie całej biblioteki na pedał

**To nadpisuje presety użytkownika od P01-2.** Najpierw zrób kopię.

```bash
cd core && dart run bin/ampero_load_library.dart     # --first P10-1, żeby zacząć gdzie indziej
```

## Układ repozytorium

```
core/        Dart: protokół SysEx, prawdziwy i wirtualny pedał, katalog, przepisy, serwer MCP, narzędzia
app/         Aplikacja Flutter (macOS)
helper/      mosty MIDI, z którymi Dart rozmawia przez stdin/stdout: ampero-midi (Swift, macOS),
             ampero-midi-win (Go, Windows, eksperymentalny)
library/     Przepisy presetów (JSON) + schemat
tools/       Skrypty Pythona: katalog, walidacja biblioteki, dekodowanie nagrań
docs/        Protokół, zasady źródeł i licencji, decyzje, plan, zrzuty ekranu
```

## Twoje presety

**Chętnie przyjmę presety od innych grających.** Masz na Ampero Mini brzmienie, które Ci się podoba? Podziel się:

- najprościej: załóż zgłoszenie z
  [szablonem presetu](https://github.com/strzempa/alternative-ampero-app/issues/new?template=preset.yml)
  i wpisz bloki i wartości (zrzut ekranu z Ampero Editor też wystarczy), a ja zrobię z tego przepis;
- albo dodaj plik JSON do [library/recipes/](library/recipes/) w pull requeście
  ([jak go napisać](library/README.md)).

Mile widziane Twoje własne brzmienia; nie wysyłaj presetów zrobionych przez kogoś innego (płatne paczki,
cudze patche). Zostaniesz wymieniony w przepisie.

## Współpraca

Bardzo mile widziana, po polsku albo po angielsku:

- **Przetestuj na swoim pedale** (inny firmware, Ampero One / II) i opisz w zgłoszeniu, co wyszło.
- **Przepisy**: przeczytaj [library/README.md](library/README.md) i [docs/SOURCES.md](docs/SOURCES.md).
  Opisz prawdziwy sprzęt ze źródłami, przełóż go na bloki Ampero, nie kopiuj cudzych plików presetów.
- **Dostrój przepis** na prawdziwym pedale i podeślij wartości.
- **Przetestuj wersję na Windows** z pedałem i wypełnij [raport z testu](https://github.com/strzempa/alternative-ampero-app/issues/new?template=windows-test.yml).
- **Tłumaczenia**: aplikacja mówi w 32 językach (arabski, hebrajski, perski i urdu od prawej do lewej), głównie z pomocą maszyny; popraw albo ulepsz język w [app/lib/l10n_more.dart](app/lib/l10n_more.dart).
- **Kod**: pomocnik MIDI dla Linuksa, przestawianie modułów w aplikacji, zmiany z pedału.

## Podziękowania

- Układ wzorowany na [Anagram App](https://github.com/jordaobass/anagram_app) autorstwa jordao_bass (MIT).
- Zbudowane przez strzempa z dużą pomocą Claude'a (Anthropic).

## Licencja

[MIT](LICENSE)
