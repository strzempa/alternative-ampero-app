// Every text the app shows: English (the default) and Polish here, ten more in l10n_more.dart.
// Widgets read the global [tr]; the language is a setting, and changing it rebuilds the whole
// window (AmperoApp keys its tree by language).

import 'l10n_more.dart';

export 'l10n_more.dart' show moreLanguageNames;

L tr = const LEn();

/// Every language the app offers, in the order the settings show them: code -> own name.
const Map<String, String> appLanguages = {'en': 'English', 'pl': 'Polski', ...moreLanguageNames};

void setLanguage(String code) => tr = switch (code) {
      'pl' => const LPl(),
      'en' => const LEn(),
      _ => moreLanguages[code] ?? const LEn(),
    };

abstract class L {
  const L();
  String get code;

  // connect screen
  String get appSubtitle;
  String libraryFooter(int recipes);
  String get pedal;
  String get pedalUsb;
  String get pedalNotYet;
  String get connect;
  String get notAvailableYet;
  String get demo;
  String get openingDemo;
  String get diagnostics;
  String get catalogTitle;
  String get readingCatalog;
  String catalogInfo(int algorithms, String origin);
  String get noCatalog;
  String get catalogHelp;
  String get load;
  String get catalogNotFound;
  String get catalogNoXml;
  String get catalogNoPath;
  String get catalogCache;

  // top bar
  String get demoStatus;
  String mcpOnTooltip(String url);
  String get mcpOffTooltip;
  String mcpOn(int port);
  String get mcpOff;
  String get howToConnectClaude;
  String get library;
  String get disconnect;
  String get more;
  String get menuExport;
  String get menuImport;
  String get menuHelix;
  String get menuSaveRecipe;
  String get menuSettings;
  String get tap;
  String get tapTooltip;
  String get bpmTooltip;

  // presets, strip
  String get presets;
  String get preset;
  String get unsaved;
  String get discardChanges;
  String get undo;
  String get redo;
  String get save;
  String saveTooltip(String slot);
  String get pedalReady;
  String get connecting;
  String confirmSlotTitle(String slot);
  String confirmSlotBody(String name, String slot);

  // block panel
  String get pickBlock;
  String basedOn(String gear);
  String get noParams;
  String get on;
  String get off;
  String get blockOnTooltip;
  String get blockOffTooltip;

  // library
  String get libraryTitle;
  String get searchHint;
  String get all;
  String get guitar;
  String get bass;
  String get hasCaptures;
  String get loadIntoOpen;
  String get yours;
  String get realRig;
  String get confidence;
  String get namVariant;
  String get namFilesNote;
  String get sources;
  String get close;
  String get loadWithNam;

  // dialogs
  String get discardTitle;
  String discardBody(String name);
  String get stay;
  String get discard;
  String saveCodeTitle(String name);
  String get saveCodeBody;
  String get dontSave;
  String get mcpTitle;
  String get mcpBody;
  String get mcpConfigLabel;
  String get copyConfig;
  String get copied;
  String pickAlgorithmTitle(String module);
  String get pickSearchHint;
  String get cancel;

  // messages
  String recipeMismatch(String problem);
  String loadedNamUnmeasured(String name, int clones);
  String loadedNamNotes(String notes);
  String loaded(String name);
  String exported(String path);
  String importedPreset(String name);
  String importFailed(String error);
  String recipeSaved(String path);
  String helixApplied(String name, int blocks);
  String mcpStartFailed(int port, String error);

  // import dialogs
  String get importPresetTitle;
  String get importHelixTitle;
  String filesIn(String folder);
  String get noFiles;
  String get pathHint;
  String get importAction;
  String get helixReport;
  String get helixUnmapped;
  String get helixNote;

  // save as recipe
  String get fieldName;
  String get fieldArtist;
  String get fieldBand;
  String get fieldEra;
  String get fieldIdea;
  String get fieldSourceTitle;
  String get fieldSourceUrl;
  String get instrument;
  String get recipeNeeds;
  String recipeWhere(String path);

  // settings
  String get language;
  String get theme;
  String themeInspired(String name);
  String get mcpPort;
  String get mcpAutoStart;
  String get helperPath;
  String helperFound(String path);
  String get helperMissing;
  String get resetDemo;
  String get resetDemoBody;
  String get yourFiles;

  // diagnostics
  String get diagBody;
  String get diagStart;
  String get diagRunning;
  String diagSaved(String path);
}

class LPl extends L {
  const LPl();
  @override
  String get code => 'pl';

  @override
  String get appSubtitle => 'Edytor Ampero Mini z serwerem MCP';
  @override
  String libraryFooter(int recipes) => '$recipes przepisów w bibliotece · nie jest to produkt firmy Hotone';
  @override
  String get pedal => 'Pedał';
  @override
  String get pedalUsb => 'Ampero Mini przez USB';
  @override
  String get pedalNotYet => 'Połączenie z prawdziwym pedałem włączymy po dniu z pedałem, kiedy protokół będzie '
      'potwierdzony (docs/PEDAL_DAY.md). Diagnostyka już teraz sprawdzi, czy pedał odpowiada. Edycja działa w trybie demo.';
  @override
  String get connect => 'Połącz';
  @override
  String get notAvailableYet => 'Jeszcze niedostępne';
  @override
  String get demo => 'Tryb demo';
  @override
  String get openingDemo => 'Otwieram demo…';
  @override
  String get diagnostics => 'Diagnostyka połączenia';
  @override
  String get catalogTitle => 'Katalog efektów';
  @override
  String get readingCatalog => 'Czytam katalog…';
  @override
  String catalogInfo(int algorithms, String origin) => '$algorithms algorytmów · $origin';
  @override
  String get noCatalog => 'Brak katalogu.';
  @override
  String get catalogHelp => 'Katalog powstaje z plików zainstalowanego Ampero Editor i nie jest rozpowszechniany z '
      'aplikacją. Wskaż folder z algorithm_50.xml albo plik catalog JSON z tools/extract_catalog.py.';
  @override
  String get load => 'Wczytaj';
  @override
  String get catalogNotFound =>
      'Nie znalazłem katalogu efektów. Zainstaluj Ampero Editor 1.6.0+ albo wskaż folder z algorithm_50.xml.';
  @override
  String get catalogNoXml => 'W tym folderze nie ma algorithm_50.xml';
  @override
  String get catalogNoPath => 'Nie ma takiego pliku ani folderu';
  @override
  String get catalogCache => 'zapisana kopia';

  @override
  String get demoStatus => 'Demo · wirtualny pedał';
  @override
  String mcpOnTooltip(String url) => 'Serwer MCP działa: $url';
  @override
  String get mcpOffTooltip => 'Włącz, żeby Claude mógł sterować edytorem';
  @override
  String mcpOn(int port) => 'MCP :$port';
  @override
  String get mcpOff => 'MCP wyłączony';
  @override
  String get howToConnectClaude => 'Jak podłączyć Claude';
  @override
  String get library => 'Biblioteka';
  @override
  String get disconnect => 'Rozłącz';
  @override
  String get more => 'Więcej';
  @override
  String get menuExport => 'Eksportuj preset do pliku';
  @override
  String get menuImport => 'Importuj preset z pliku';
  @override
  String get menuHelix => 'Importuj z Helixa (.hlx)';
  @override
  String get menuSaveRecipe => 'Zapisz jako przepis';
  @override
  String get menuSettings => 'Ustawienia';
  @override
  String get tap => 'TAP';
  @override
  String get tapTooltip => 'Stukaj w rytm (co najmniej 2 razy)';
  @override
  String get bpmTooltip => 'Tempo globalne: przewiń kółkiem, żeby zmienić';

  @override
  String get presets => 'Presety';
  @override
  String get preset => 'Preset';
  @override
  String get unsaved => 'Niezapisane';
  @override
  String get discardChanges => 'Porzuć zmiany';
  @override
  String get undo => 'Cofnij';
  @override
  String get redo => 'Ponów';
  @override
  String get save => 'Zapisz';
  @override
  String saveTooltip(String slot) => '⌘S · zapisuje do $slot';
  @override
  String get pedalReady => 'Podłącz pedał przez USB i zamknij Ampero Editor. Zmiany idą na pedał na żywo; '
      'zapis do presetów użytkownika (P01-1 … P33-3) dopiero po kliknięciu Zapisz.';
  @override
  String get connecting => 'Łączę i czytam presety…';
  @override
  String confirmSlotTitle(String slot) => 'Zapisać do $slot?';
  @override
  String confirmSlotBody(String name, String slot) =>
      '„$name” był otwarty na pedale przy łączeniu, a aplikacja rozpoznała go po nazwie jako $slot. '
      'Zapisać zmiany w tym slocie?';


  @override
  String get pickBlock => 'Wybierz blok w łańcuchu.';
  @override
  String basedOn(String gear) => 'na podstawie: $gear';
  @override
  String get noParams => 'Ten algorytm nie ma parametrów.';
  @override
  String get on => 'WŁ';
  @override
  String get off => 'WYŁ';
  @override
  String get blockOnTooltip => 'Wyłącz (albo kliknij blok dwukrotnie)';
  @override
  String get blockOffTooltip => 'Włącz';

  @override
  String get libraryTitle => 'Biblioteka brzmień';
  @override
  String get searchHint => 'Zespół, muzyk, utwór…';
  @override
  String get all => 'Wszystko';
  @override
  String get guitar => 'Gitara';
  @override
  String get bass => 'Bas';
  @override
  String get hasCaptures => 'Ma wariant z przechwyceniami NAM / IR';
  @override
  String get loadIntoOpen => 'Wczytaj do otwartego presetu';
  @override
  String get yours => 'TWÓJ';
  @override
  String get realRig => 'Prawdziwy sprzęt';
  @override
  String get confidence => 'Pewność';
  @override
  String get namVariant => 'Wariant NAM / IR';
  @override
  String get namFilesNote =>
      'Pliki pobierasz sam z TONE3000 i wgrywasz do tych slotów (licencja nie pozwala ich rozpowszechniać).';
  @override
  String get sources => 'Źródła';
  @override
  String get close => 'Zamknij';
  @override
  String get loadWithNam => 'Wczytaj z NAM';

  @override
  String get discardTitle => 'Porzucić zmiany?';
  @override
  String discardBody(String name) =>
      '„$name” ma niezapisane zmiany. Przejście do innego presetu je usunie, tak jak na pedale.';
  @override
  String get stay => 'Zostań';
  @override
  String get discard => 'Porzuć';
  @override
  String saveCodeTitle(String name) => 'Claude chce zapisać „$name”';
  @override
  String get saveCodeBody => 'Jeśli się zgadzasz, podaj mu ten kod:';
  @override
  String get dontSave => 'Nie zapisuj';
  @override
  String get mcpTitle => 'Claude jako asystent brzmienia';
  @override
  String get mcpBody => 'Włącz MCP, a Claude zobaczy otwarty preset, bibliotekę przepisów i katalog efektów, i będzie '
      'mógł zmieniać brzmienie na żywo. Każdą zmianę widać tutaj. Zapis wymaga kodu, który pokaże okno.';
  @override
  String get mcpConfigLabel => 'Claude Desktop → Ustawienia → Developer → claude_desktop_config.json';
  @override
  String get copyConfig => 'Kopiuj konfigurację';
  @override
  String get copied => 'Skopiowano';
  @override
  String pickAlgorithmTitle(String module) => '$module: wybierz algorytm';
  @override
  String get pickSearchHint => 'Nazwa albo sprzęt, np. „Marshall”';
  @override
  String get cancel => 'Anuluj';

  @override
  String recipeMismatch(String problem) => 'Przepis nie pasuje do katalogu: $problem';
  @override
  String loadedNamUnmeasured(String name, int clones) =>
      'Wczytano „$name” z NAM. Niezmierzone klony mogą mieć za dużo basu ($clones); przytnij dół w EQ.';
  @override
  String loadedNamNotes(String notes) => 'Wczytano z NAM: $notes';
  @override
  String loaded(String name) => 'Wczytano „$name”. Zmiany nie są zapisane.';
  @override
  String exported(String path) => 'Zapisano $path';
  @override
  String importedPreset(String name) => 'Wczytano „$name” z pliku. Zmiany nie są zapisane.';
  @override
  String importFailed(String error) => 'Nie udało się wczytać pliku: $error';
  @override
  String recipeSaved(String path) =>
      'Przepis zapisany: $path. Żeby trafił do projektu, skopiuj go do library/recipes.';
  @override
  String helixApplied(String name, int blocks) =>
      'Zaimportowano „$name” z Helixa ($blocks bloków). To przybliżenie, dostrój na ucho.';
  @override
  String mcpStartFailed(int port, String error) => 'Nie udało się uruchomić serwera MCP na porcie $port: $error';

  @override
  String get importPresetTitle => 'Importuj preset';
  @override
  String get importHelixTitle => 'Importuj z Helixa';
  @override
  String filesIn(String folder) => 'Pliki w $folder';
  @override
  String get noFiles => 'Brak plików. Wrzuć je do tego folderu albo wpisz ścieżkę poniżej.';
  @override
  String get pathHint => 'Ścieżka do pliku';
  @override
  String get importAction => 'Importuj';
  @override
  String get helixReport => 'Co trafiło gdzie';
  @override
  String get helixUnmapped => 'Pominięte';
  @override
  String get helixNote =>
      'Mapowanie jest przybliżone: Helix i Ampero mają inne modele i inny łańcuch. Traktuj to jako punkt wyjścia.';

  @override
  String get fieldName => 'Nazwa przepisu';
  @override
  String get fieldArtist => 'Muzyk (opcjonalnie)';
  @override
  String get fieldBand => 'Zespół (opcjonalnie)';
  @override
  String get fieldEra => 'Era / płyta (opcjonalnie)';
  @override
  String get fieldIdea => 'Idea brzmienia (1–2 zdania)';
  @override
  String get fieldSourceTitle => 'Źródło: tytuł';
  @override
  String get fieldSourceUrl => 'Źródło: link';
  @override
  String get instrument => 'Instrument';
  @override
  String get recipeNeeds => 'Nazwa, idea i źródło (tytuł i link) są wymagane.';
  @override
  String recipeWhere(String path) => 'Zapisze się w $path i od razu pojawi w bibliotece.';

  @override
  String get language => 'Język';
  @override
  String get theme => 'Wygląd';
  @override
  String themeInspired(String name) => 'w duchu $name';
  @override
  String get mcpPort => 'Port MCP';
  @override
  String get mcpAutoStart => 'Włączaj MCP od razu po połączeniu';
  @override
  String get helperPath => 'Pomocnik MIDI (ampero-midi)';
  @override
  String helperFound(String path) => 'Znaleziony: $path';
  @override
  String get helperMissing =>
      'Nie znaleziony: na macOS zbuduj helper/ampero-midi (swift build -c release), na Windows trzymaj ampero-midi.exe obok aplikacji; albo wpisz ścieżkę.';
  @override
  String get resetDemo => 'Przywróć demo z biblioteki';
  @override
  String get resetDemoBody => 'Usuwa zapisane presety demo i wypełnia sloty od nowa przepisami.';
  @override
  String get yourFiles => 'Twoje pliki';

  @override
  String get diagBody => 'Tylko odczyt: lista portów MIDI, powitanie z pedałem (sprawdza tag modelu) i odczyt '
      'łańcucha. Zamknij Ampero Editor przed startem. Nic nie jest zapisywane w pedale.';
  @override
  String get diagStart => 'Start';
  @override
  String get diagRunning => 'Sprawdzam…';
  @override
  String diagSaved(String path) => 'Raport zapisany: $path';
}

class LEn extends L {
  const LEn();
  @override
  String get code => 'en';

  @override
  String get appSubtitle => 'Ampero Mini editor with an MCP server';
  @override
  String libraryFooter(int recipes) => '$recipes recipes in the library · not a Hotone product';
  @override
  String get pedal => 'Pedal';
  @override
  String get pedalUsb => 'Ampero Mini over USB';
  @override
  String get pedalNotYet => 'Connecting to the real pedal comes after the pedal day, once the protocol is confirmed '
      '(docs/PEDAL_DAY.md). Diagnostics can already check whether the pedal answers. Editing works in demo mode.';
  @override
  String get connect => 'Connect';
  @override
  String get notAvailableYet => 'Not available yet';
  @override
  String get demo => 'Demo mode';
  @override
  String get openingDemo => 'Opening the demo…';
  @override
  String get diagnostics => 'Connection diagnostics';
  @override
  String get catalogTitle => 'Effects catalog';
  @override
  String get readingCatalog => 'Reading the catalog…';
  @override
  String catalogInfo(int algorithms, String origin) => '$algorithms algorithms · $origin';
  @override
  String get noCatalog => 'No catalog.';
  @override
  String get catalogHelp => 'The catalog is built from your Ampero Editor install and is not shipped with the app. '
      'Point to the folder with algorithm_50.xml or to a catalog JSON from tools/extract_catalog.py.';
  @override
  String get load => 'Load';
  @override
  String get catalogNotFound =>
      'No effects catalog found. Install Ampero Editor 1.6.0+ or point to the folder with algorithm_50.xml.';
  @override
  String get catalogNoXml => 'There is no algorithm_50.xml in this folder';
  @override
  String get catalogNoPath => 'No such file or folder';
  @override
  String get catalogCache => 'saved copy';

  @override
  String get demoStatus => 'Demo · virtual pedal';
  @override
  String mcpOnTooltip(String url) => 'MCP server running: $url';
  @override
  String get mcpOffTooltip => 'Turn on so Claude can drive the editor';
  @override
  String mcpOn(int port) => 'MCP :$port';
  @override
  String get mcpOff => 'MCP off';
  @override
  String get howToConnectClaude => 'How to connect Claude';
  @override
  String get library => 'Library';
  @override
  String get disconnect => 'Disconnect';
  @override
  String get more => 'More';
  @override
  String get menuExport => 'Export preset to a file';
  @override
  String get menuImport => 'Import preset from a file';
  @override
  String get menuHelix => 'Import from Helix (.hlx)';
  @override
  String get menuSaveRecipe => 'Save as recipe';
  @override
  String get menuSettings => 'Settings';
  @override
  String get tap => 'TAP';
  @override
  String get tapTooltip => 'Tap along (at least twice)';
  @override
  String get bpmTooltip => 'Global tempo: scroll to change';

  @override
  String get presets => 'Presets';
  @override
  String get preset => 'Preset';
  @override
  String get unsaved => 'Unsaved';
  @override
  String get discardChanges => 'Discard changes';
  @override
  String get undo => 'Undo';
  @override
  String get redo => 'Redo';
  @override
  String get save => 'Save';
  @override
  String saveTooltip(String slot) => '⌘S · saves to $slot';
  @override
  String get pedalReady => 'Connect the pedal over USB and close Ampero Editor. Changes go to the pedal live; '
      'a user preset (P01-1 … P33-3) is written only when you press Save.';
  @override
  String get connecting => 'Connecting and reading presets…';
  @override
  String confirmSlotTitle(String slot) => 'Save to $slot?';
  @override
  String confirmSlotBody(String name, String slot) =>
      '"$name" was open on the pedal when the app connected; the app matched it by name to $slot. '
      'Save the changes there?';


  @override
  String get pickBlock => 'Pick a block in the chain.';
  @override
  String basedOn(String gear) => 'modelled on: $gear';
  @override
  String get noParams => 'This algorithm has no parameters.';
  @override
  String get on => 'ON';
  @override
  String get off => 'OFF';
  @override
  String get blockOnTooltip => 'Turn off (or double-click the block)';
  @override
  String get blockOffTooltip => 'Turn on';

  @override
  String get libraryTitle => 'Tone library';
  @override
  String get searchHint => 'Band, player, song…';
  @override
  String get all => 'All';
  @override
  String get guitar => 'Guitar';
  @override
  String get bass => 'Bass';
  @override
  String get hasCaptures => 'Has a NAM / IR capture variant';
  @override
  String get loadIntoOpen => 'Load into the open preset';
  @override
  String get yours => 'YOURS';
  @override
  String get realRig => 'Real rig';
  @override
  String get confidence => 'Confidence';
  @override
  String get namVariant => 'NAM / IR variant';
  @override
  String get namFilesNote =>
      'Download the files yourself from TONE3000 and load them into these slots (the licence forbids redistributing them).';
  @override
  String get sources => 'Sources';
  @override
  String get close => 'Close';
  @override
  String get loadWithNam => 'Load with NAM';

  @override
  String get discardTitle => 'Discard changes?';
  @override
  String discardBody(String name) =>
      '“$name” has unsaved changes. Opening another preset drops them, as on the pedal.';
  @override
  String get stay => 'Stay';
  @override
  String get discard => 'Discard';
  @override
  String saveCodeTitle(String name) => 'Claude wants to save “$name”';
  @override
  String get saveCodeBody => 'If you agree, read this code to it:';
  @override
  String get dontSave => 'Don\'t save';
  @override
  String get mcpTitle => 'Claude as your tone assistant';
  @override
  String get mcpBody => 'Turn on MCP and Claude sees the open preset, the recipe library and the effects catalog, and '
      'can change the tone live. Every change shows here. Saving needs a code this window shows.';
  @override
  String get mcpConfigLabel => 'Claude Desktop → Settings → Developer → claude_desktop_config.json';
  @override
  String get copyConfig => 'Copy configuration';
  @override
  String get copied => 'Copied';
  @override
  String pickAlgorithmTitle(String module) => '$module: choose an algorithm';
  @override
  String get pickSearchHint => 'Name or gear, e.g. “Marshall”';
  @override
  String get cancel => 'Cancel';

  @override
  String recipeMismatch(String problem) => 'The recipe does not match the catalog: $problem';
  @override
  String loadedNamUnmeasured(String name, int clones) =>
      'Loaded “$name” with NAM. Unmeasured clones may have too much bass ($clones); cut the lows in EQ.';
  @override
  String loadedNamNotes(String notes) => 'Loaded with NAM: $notes';
  @override
  String loaded(String name) => 'Loaded “$name”. Changes are not saved.';
  @override
  String exported(String path) => 'Saved $path';
  @override
  String importedPreset(String name) => 'Loaded “$name” from a file. Changes are not saved.';
  @override
  String importFailed(String error) => 'Could not read the file: $error';
  @override
  String recipeSaved(String path) => 'Recipe saved: $path. To add it to the project, copy it to library/recipes.';
  @override
  String helixApplied(String name, int blocks) =>
      'Imported “$name” from Helix ($blocks blocks). It is an approximation; tune by ear.';
  @override
  String mcpStartFailed(int port, String error) => 'Could not start the MCP server on port $port: $error';

  @override
  String get importPresetTitle => 'Import preset';
  @override
  String get importHelixTitle => 'Import from Helix';
  @override
  String filesIn(String folder) => 'Files in $folder';
  @override
  String get noFiles => 'No files. Put them in this folder or type a path below.';
  @override
  String get pathHint => 'Path to a file';
  @override
  String get importAction => 'Import';
  @override
  String get helixReport => 'What went where';
  @override
  String get helixUnmapped => 'Left out';
  @override
  String get helixNote =>
      'The mapping is approximate: Helix and Ampero have different models and chains. Treat it as a starting point.';

  @override
  String get fieldName => 'Recipe name';
  @override
  String get fieldArtist => 'Player (optional)';
  @override
  String get fieldBand => 'Band (optional)';
  @override
  String get fieldEra => 'Era / album (optional)';
  @override
  String get fieldIdea => 'The idea of the tone (1–2 sentences)';
  @override
  String get fieldSourceTitle => 'Source: title';
  @override
  String get fieldSourceUrl => 'Source: link';
  @override
  String get instrument => 'Instrument';
  @override
  String get recipeNeeds => 'Name, idea and a source (title and link) are required.';
  @override
  String recipeWhere(String path) => 'It is saved in $path and shows in the library right away.';

  @override
  String get language => 'Language';
  @override
  String get theme => 'Theme';
  @override
  String themeInspired(String name) => 'in the spirit of $name';
  @override
  String get mcpPort => 'MCP port';
  @override
  String get mcpAutoStart => 'Start MCP as soon as connected';
  @override
  String get helperPath => 'MIDI helper (ampero-midi)';
  @override
  String helperFound(String path) => 'Found: $path';
  @override
  String get helperMissing => 'Not found: on macOS build helper/ampero-midi (swift build -c release), on Windows keep ampero-midi.exe next to the app; or type the path.';
  @override
  String get resetDemo => 'Reset demo from the library';
  @override
  String get resetDemoBody => 'Deletes the saved demo presets and fills the slots with recipes again.';
  @override
  String get yourFiles => 'Your files';

  @override
  String get diagBody => 'Read-only: lists MIDI ports, greets the pedal (finds the model tag) and reads the chain. '
      'Close Ampero Editor first. Nothing is written to the pedal.';
  @override
  String get diagStart => 'Start';
  @override
  String get diagRunning => 'Checking…';
  @override
  String diagSaved(String path) => 'Report saved: $path';
}
