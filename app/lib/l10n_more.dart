// More languages: each is English (LEn) with its texts replaced from a map; a missing text
// falls back to English. Placeholders: {name}. Generated from the English texts; to fix a
// translation, edit its map below (or send a pull request).

import 'l10n.dart';

class LMap extends LEn {
  const LMap(this.code, this.texts);

  @override
  final String code;
  final Map<String, String> texts;

  String _t(String key, String english, [Map<String, Object> args = const {}]) {
    final t = texts[key];
    if (t == null) return english;
    var out = t;
    args.forEach((k, v) => out = out.replaceAll('{$k}', '$v'));
    return out;
  }

  @override
  String get appSubtitle => _t('appSubtitle', super.appSubtitle);
  @override
  String libraryFooter(int recipes) => _t('libraryFooter', super.libraryFooter(recipes), {'recipes': recipes});
  @override
  String get pedal => _t('pedal', super.pedal);
  @override
  String get pedalUsb => _t('pedalUsb', super.pedalUsb);
  @override
  String get connect => _t('connect', super.connect);
  @override
  String get demo => _t('demo', super.demo);
  @override
  String get openingDemo => _t('openingDemo', super.openingDemo);
  @override
  String get diagnostics => _t('diagnostics', super.diagnostics);
  @override
  String get catalogTitle => _t('catalogTitle', super.catalogTitle);
  @override
  String get readingCatalog => _t('readingCatalog', super.readingCatalog);
  @override
  String catalogInfo(int algorithms, String origin) => _t('catalogInfo', super.catalogInfo(algorithms, origin), {'algorithms': algorithms, 'origin': origin});
  @override
  String get noCatalog => _t('noCatalog', super.noCatalog);
  @override
  String get catalogHelp => _t('catalogHelp', super.catalogHelp);
  @override
  String get load => _t('load', super.load);
  @override
  String get catalogNotFound => _t('catalogNotFound', super.catalogNotFound);
  @override
  String get catalogNoXml => _t('catalogNoXml', super.catalogNoXml);
  @override
  String get catalogNoPath => _t('catalogNoPath', super.catalogNoPath);
  @override
  String get catalogCache => _t('catalogCache', super.catalogCache);
  @override
  String get demoStatus => _t('demoStatus', super.demoStatus);
  @override
  String mcpOnTooltip(String url) => _t('mcpOnTooltip', super.mcpOnTooltip(url), {'url': url});
  @override
  String get mcpOffTooltip => _t('mcpOffTooltip', super.mcpOffTooltip);
  @override
  String mcpOn(int port) => _t('mcpOn', super.mcpOn(port), {'port': port});
  @override
  String get mcpOff => _t('mcpOff', super.mcpOff);
  @override
  String get howToConnectClaude => _t('howToConnectClaude', super.howToConnectClaude);
  @override
  String get library => _t('library', super.library);
  @override
  String get disconnect => _t('disconnect', super.disconnect);
  @override
  String get more => _t('more', super.more);
  @override
  String get menuExport => _t('menuExport', super.menuExport);
  @override
  String get menuImport => _t('menuImport', super.menuImport);
  @override
  String get menuHelix => _t('menuHelix', super.menuHelix);
  @override
  String get menuSaveRecipe => _t('menuSaveRecipe', super.menuSaveRecipe);
  @override
  String get menuSettings => _t('menuSettings', super.menuSettings);
  @override
  String get tap => _t('tap', super.tap);
  @override
  String get tapTooltip => _t('tapTooltip', super.tapTooltip);
  @override
  String get bpmTooltip => _t('bpmTooltip', super.bpmTooltip);
  @override
  String get presets => _t('presets', super.presets);
  @override
  String get preset => _t('preset', super.preset);
  @override
  String get unsaved => _t('unsaved', super.unsaved);
  @override
  String get discardChanges => _t('discardChanges', super.discardChanges);
  @override
  String get undo => _t('undo', super.undo);
  @override
  String get redo => _t('redo', super.redo);
  @override
  String get save => _t('save', super.save);
  @override
  String saveTooltip(String slot) => _t('saveTooltip', super.saveTooltip(slot), {'slot': slot});
  @override
  String get pedalReady => _t('pedalReady', super.pedalReady);
  @override
  String get connecting => _t('connecting', super.connecting);
  @override
  String confirmSlotTitle(String slot) => _t('confirmSlotTitle', super.confirmSlotTitle(slot), {'slot': slot});
  @override
  String confirmSlotBody(String name, String slot) => _t('confirmSlotBody', super.confirmSlotBody(name, slot), {'name': name, 'slot': slot});
  @override
  String get pickBlock => _t('pickBlock', super.pickBlock);
  @override
  String basedOn(String gear) => _t('basedOn', super.basedOn(gear), {'gear': gear});
  @override
  String get noParams => _t('noParams', super.noParams);
  @override
  String get on => _t('on', super.on);
  @override
  String get off => _t('off', super.off);
  @override
  String get blockOnTooltip => _t('blockOnTooltip', super.blockOnTooltip);
  @override
  String get blockOffTooltip => _t('blockOffTooltip', super.blockOffTooltip);
  @override
  String get libraryTitle => _t('libraryTitle', super.libraryTitle);
  @override
  String get searchHint => _t('searchHint', super.searchHint);
  @override
  String get all => _t('all', super.all);
  @override
  String get guitar => _t('guitar', super.guitar);
  @override
  String get bass => _t('bass', super.bass);
  @override
  String get hasCaptures => _t('hasCaptures', super.hasCaptures);
  @override
  String get loadIntoOpen => _t('loadIntoOpen', super.loadIntoOpen);
  @override
  String get yours => _t('yours', super.yours);
  @override
  String get realRig => _t('realRig', super.realRig);
  @override
  String get confidence => _t('confidence', super.confidence);
  @override
  String get namVariant => _t('namVariant', super.namVariant);
  @override
  String get namFilesNote => _t('namFilesNote', super.namFilesNote);
  @override
  String get sources => _t('sources', super.sources);
  @override
  String get close => _t('close', super.close);
  @override
  String get loadWithNam => _t('loadWithNam', super.loadWithNam);
  @override
  String get discardTitle => _t('discardTitle', super.discardTitle);
  @override
  String discardBody(String name) => _t('discardBody', super.discardBody(name), {'name': name});
  @override
  String get stay => _t('stay', super.stay);
  @override
  String get discard => _t('discard', super.discard);
  @override
  String saveCodeTitle(String name) => _t('saveCodeTitle', super.saveCodeTitle(name), {'name': name});
  @override
  String get saveCodeBody => _t('saveCodeBody', super.saveCodeBody);
  @override
  String get dontSave => _t('dontSave', super.dontSave);
  @override
  String get mcpTitle => _t('mcpTitle', super.mcpTitle);
  @override
  String get mcpBody => _t('mcpBody', super.mcpBody);
  @override
  String get mcpConfigLabel => _t('mcpConfigLabel', super.mcpConfigLabel);
  @override
  String get copyConfig => _t('copyConfig', super.copyConfig);
  @override
  String get copied => _t('copied', super.copied);
  @override
  String pickAlgorithmTitle(String module) => _t('pickAlgorithmTitle', super.pickAlgorithmTitle(module), {'module': module});
  @override
  String get pickSearchHint => _t('pickSearchHint', super.pickSearchHint);
  @override
  String get cancel => _t('cancel', super.cancel);
  @override
  String recipeMismatch(String problem) => _t('recipeMismatch', super.recipeMismatch(problem), {'problem': problem});
  @override
  String loadedNamUnmeasured(String name, int clones) => _t('loadedNamUnmeasured', super.loadedNamUnmeasured(name, clones), {'name': name, 'clones': clones});
  @override
  String loadedNamNotes(String notes) => _t('loadedNamNotes', super.loadedNamNotes(notes), {'notes': notes});
  @override
  String loaded(String name) => _t('loaded', super.loaded(name), {'name': name});
  @override
  String exported(String path) => _t('exported', super.exported(path), {'path': path});
  @override
  String importedPreset(String name) => _t('importedPreset', super.importedPreset(name), {'name': name});
  @override
  String importFailed(String error) => _t('importFailed', super.importFailed(error), {'error': error});
  @override
  String recipeSaved(String path) => _t('recipeSaved', super.recipeSaved(path), {'path': path});
  @override
  String helixApplied(String name, int blocks) => _t('helixApplied', super.helixApplied(name, blocks), {'name': name, 'blocks': blocks});
  @override
  String mcpStartFailed(int port, String error) => _t('mcpStartFailed', super.mcpStartFailed(port, error), {'port': port, 'error': error});
  @override
  String get importPresetTitle => _t('importPresetTitle', super.importPresetTitle);
  @override
  String get importHelixTitle => _t('importHelixTitle', super.importHelixTitle);
  @override
  String filesIn(String folder) => _t('filesIn', super.filesIn(folder), {'folder': folder});
  @override
  String get noFiles => _t('noFiles', super.noFiles);
  @override
  String get pathHint => _t('pathHint', super.pathHint);
  @override
  String get importAction => _t('importAction', super.importAction);
  @override
  String get helixReport => _t('helixReport', super.helixReport);
  @override
  String get helixUnmapped => _t('helixUnmapped', super.helixUnmapped);
  @override
  String get helixNote => _t('helixNote', super.helixNote);
  @override
  String get fieldName => _t('fieldName', super.fieldName);
  @override
  String get fieldArtist => _t('fieldArtist', super.fieldArtist);
  @override
  String get fieldBand => _t('fieldBand', super.fieldBand);
  @override
  String get fieldEra => _t('fieldEra', super.fieldEra);
  @override
  String get fieldIdea => _t('fieldIdea', super.fieldIdea);
  @override
  String get fieldSourceTitle => _t('fieldSourceTitle', super.fieldSourceTitle);
  @override
  String get fieldSourceUrl => _t('fieldSourceUrl', super.fieldSourceUrl);
  @override
  String get instrument => _t('instrument', super.instrument);
  @override
  String get recipeNeeds => _t('recipeNeeds', super.recipeNeeds);
  @override
  String recipeWhere(String path) => _t('recipeWhere', super.recipeWhere(path), {'path': path});
  @override
  String get language => _t('language', super.language);
  @override
  String get mcpPort => _t('mcpPort', super.mcpPort);
  @override
  String get mcpAutoStart => _t('mcpAutoStart', super.mcpAutoStart);
  @override
  String get helperPath => _t('helperPath', super.helperPath);
  @override
  String helperFound(String path) => _t('helperFound', super.helperFound(path), {'path': path});
  @override
  String get helperMissing => _t('helperMissing', super.helperMissing);
  @override
  String get resetDemo => _t('resetDemo', super.resetDemo);
  @override
  String get resetDemoBody => _t('resetDemoBody', super.resetDemoBody);
  @override
  String get yourFiles => _t('yourFiles', super.yourFiles);
  @override
  String get diagBody => _t('diagBody', super.diagBody);
  @override
  String get diagStart => _t('diagStart', super.diagStart);
  @override
  String get diagRunning => _t('diagRunning', super.diagRunning);
  @override
  String diagSaved(String path) => _t('diagSaved', super.diagSaved(path), {'path': path});
}

/// Language codes the app offers (besides Polish and English) with their own names.
const Map<String, String> moreLanguageNames = {
  'de': 'Deutsch',
  'es': 'Español',
  'fr': 'Français',
  'pt': 'Português',
  'it': 'Italiano',
  'ru': 'Русский',
  'zh': '简体中文',
  'ja': '日本語',
  'ko': '한국어',
  'tr': 'Türkçe',
};

const Map<String, LMap> moreLanguages = {
  'de': LMap('de', _de),
  'es': LMap('es', _es),
  'fr': LMap('fr', _fr),
  'pt': LMap('pt', _pt),
  'it': LMap('it', _it),
  'ru': LMap('ru', _ru),
  'zh': LMap('zh', _zh),
  'ja': LMap('ja', _ja),
  'ko': LMap('ko', _ko),
  'tr': LMap('tr', _tr),
};

// Deutsch
const Map<String, String> _de = {
  'appSubtitle': 'Ampero-Mini-Editor mit MCP-Server',
  'libraryFooter': '{recipes} Rezepte in der Bibliothek · kein Hotone-Produkt',
  'pedal': 'Pedal',
  'pedalUsb': 'Ampero Mini über USB',
  'connect': 'Verbinden',
  'demo': 'Demo-Modus',
  'openingDemo': 'Demo wird geöffnet…',
  'diagnostics': 'Verbindungsdiagnose',
  'catalogTitle': 'Effektkatalog',
  'readingCatalog': 'Katalog wird gelesen…',
  'catalogInfo': '{algorithms} Algorithmen · {origin}',
  'noCatalog': 'Kein Katalog.',
  'catalogHelp': 'Der Katalog wird aus deiner Ampero-Editor-Installation erstellt und nicht mit der App ausgeliefert. Wähle den Ordner mit algorithm_50.xml oder eine Katalog-JSON aus tools/extract_catalog.py.',
  'load': 'Laden',
  'catalogNotFound': 'Kein Effektkatalog gefunden. Installiere Ampero Editor 1.6.0+ oder wähle den Ordner mit algorithm_50.xml.',
  'catalogNoXml': 'In diesem Ordner gibt es keine algorithm_50.xml',
  'catalogNoPath': 'Datei oder Ordner existiert nicht',
  'catalogCache': 'gespeicherte Kopie',
  'demoStatus': 'Demo · virtuelles Pedal',
  'mcpOnTooltip': 'MCP-Server läuft: {url}',
  'mcpOffTooltip': 'Einschalten, damit Claude den Editor steuern kann',
  'mcpOn': 'MCP :{port}',
  'mcpOff': 'MCP aus',
  'howToConnectClaude': 'Claude verbinden',
  'library': 'Bibliothek',
  'disconnect': 'Trennen',
  'more': 'Mehr',
  'menuExport': 'Preset in Datei exportieren',
  'menuImport': 'Preset aus Datei importieren',
  'menuHelix': 'Aus Helix importieren (.hlx)',
  'menuSaveRecipe': 'Als Rezept speichern',
  'menuSettings': 'Einstellungen',
  'tap': 'TAP',
  'tapTooltip': 'Im Takt tippen (mindestens zweimal)',
  'bpmTooltip': 'Globales Tempo: zum Ändern scrollen',
  'presets': 'Presets',
  'preset': 'Preset',
  'unsaved': 'Nicht gespeichert',
  'discardChanges': 'Änderungen verwerfen',
  'undo': 'Rückgängig',
  'redo': 'Wiederholen',
  'save': 'Speichern',
  'saveTooltip': '⌘S · speichert in {slot}',
  'pedalReady': 'Schließe das Pedal per USB an und beende Ampero Editor. Änderungen gehen live ans Pedal; ein User-Preset (P01-1 … P33-3) wird erst beim Klick auf Speichern geschrieben.',
  'connecting': 'Verbinde und lese Presets…',
  'confirmSlotTitle': 'In {slot} speichern?',
  'confirmSlotBody': '„{name}“ war beim Verbinden auf dem Pedal geöffnet; die App hat es anhand des Namens {slot} zugeordnet. Änderungen dort speichern?',
  'pickBlock': 'Wähle einen Block in der Kette.',
  'basedOn': 'nachempfunden: {gear}',
  'noParams': 'Dieser Algorithmus hat keine Parameter.',
  'on': 'AN',
  'off': 'AUS',
  'blockOnTooltip': 'Ausschalten (oder Block doppelklicken)',
  'blockOffTooltip': 'Einschalten',
  'libraryTitle': 'Sound-Bibliothek',
  'searchHint': 'Band, Musiker, Song…',
  'all': 'Alle',
  'guitar': 'Gitarre',
  'bass': 'Bass',
  'hasCaptures': 'Hat eine NAM-/IR-Variante',
  'loadIntoOpen': 'In das offene Preset laden',
  'yours': 'EIGENES',
  'realRig': 'Echtes Setup',
  'confidence': 'Sicherheit',
  'namVariant': 'NAM-/IR-Variante',
  'namFilesNote': 'Lade die Dateien selbst von TONE3000 herunter und lade sie in diese Slots (die Lizenz verbietet die Weitergabe).',
  'sources': 'Quellen',
  'close': 'Schließen',
  'loadWithNam': 'Mit NAM laden',
  'discardTitle': 'Änderungen verwerfen?',
  'discardBody': '„{name}“ hat ungespeicherte Änderungen. Beim Öffnen eines anderen Presets gehen sie verloren, wie am Pedal.',
  'stay': 'Bleiben',
  'discard': 'Verwerfen',
  'saveCodeTitle': 'Claude möchte „{name}“ speichern',
  'saveCodeBody': 'Wenn du einverstanden bist, nenne ihm diesen Code:',
  'dontSave': 'Nicht speichern',
  'mcpTitle': 'Claude als Sound-Assistent',
  'mcpBody': 'Schalte MCP ein und Claude sieht das offene Preset, die Rezeptbibliothek und den Effektkatalog und kann den Sound live ändern. Jede Änderung erscheint hier. Zum Speichern braucht es einen Code, den dieses Fenster zeigt.',
  'mcpConfigLabel': 'Claude Desktop → Einstellungen → Entwickler → claude_desktop_config.json',
  'copyConfig': 'Konfiguration kopieren',
  'copied': 'Kopiert',
  'pickAlgorithmTitle': '{module}: Algorithmus wählen',
  'pickSearchHint': 'Name oder Gerät, z. B. „Marshall“',
  'cancel': 'Abbrechen',
  'recipeMismatch': 'Das Rezept passt nicht zum Katalog: {problem}',
  'loadedNamUnmeasured': '„{name}“ mit NAM geladen. Nicht vermessene Clones können zu viel Bass haben ({clones}); senke die Tiefen im EQ.',
  'loadedNamNotes': 'Mit NAM geladen: {notes}',
  'loaded': '„{name}“ geladen. Änderungen sind nicht gespeichert.',
  'exported': 'Gespeichert: {path}',
  'importedPreset': '„{name}“ aus Datei geladen. Änderungen sind nicht gespeichert.',
  'importFailed': 'Datei konnte nicht gelesen werden: {error}',
  'recipeSaved': 'Rezept gespeichert: {path}. Um es ins Projekt aufzunehmen, kopiere es nach library/recipes.',
  'helixApplied': '„{name}“ aus Helix importiert ({blocks} Blöcke). Das ist eine Annäherung; nach Gehör anpassen.',
  'mcpStartFailed': 'MCP-Server konnte auf Port {port} nicht starten: {error}',
  'importPresetTitle': 'Preset importieren',
  'importHelixTitle': 'Aus Helix importieren',
  'filesIn': 'Dateien in {folder}',
  'noFiles': 'Keine Dateien. Lege sie in diesen Ordner oder gib unten einen Pfad ein.',
  'pathHint': 'Pfad zu einer Datei',
  'importAction': 'Importieren',
  'helixReport': 'Was wohin ging',
  'helixUnmapped': 'Ausgelassen',
  'helixNote': 'Die Zuordnung ist ungefähr: Helix und Ampero haben andere Modelle und Ketten. Betrachte es als Ausgangspunkt.',
  'fieldName': 'Name des Rezepts',
  'fieldArtist': 'Musiker (optional)',
  'fieldBand': 'Band (optional)',
  'fieldEra': 'Ära / Album (optional)',
  'fieldIdea': 'Die Idee des Sounds (1–2 Sätze)',
  'fieldSourceTitle': 'Quelle: Titel',
  'fieldSourceUrl': 'Quelle: Link',
  'instrument': 'Instrument',
  'recipeNeeds': 'Name, Idee und eine Quelle (Titel und Link) sind erforderlich.',
  'recipeWhere': 'Es wird in {path} gespeichert und erscheint sofort in der Bibliothek.',
  'language': 'Sprache',
  'mcpPort': 'MCP-Port',
  'mcpAutoStart': 'MCP direkt nach dem Verbinden starten',
  'helperPath': 'MIDI-Helfer (ampero-midi)',
  'helperFound': 'Gefunden: {path}',
  'helperMissing': 'Nicht gefunden: auf macOS helper/ampero-midi bauen (swift build -c release), auf Windows ampero-midi.exe neben der App lassen; oder den Pfad eingeben.',
  'resetDemo': 'Demo aus der Bibliothek zurücksetzen',
  'resetDemoBody': 'Löscht die gespeicherten Demo-Presets und füllt die Slots erneut mit Rezepten.',
  'yourFiles': 'Deine Dateien',
  'diagBody': 'Nur lesen: listet MIDI-Ports, begrüßt das Pedal (findet die Modellkennung) und liest die Kette. Beende vorher Ampero Editor. Es wird nichts aufs Pedal geschrieben.',
  'diagStart': 'Start',
  'diagRunning': 'Prüfe…',
  'diagSaved': 'Bericht gespeichert: {path}',
};

// Español
const Map<String, String> _es = {
  'appSubtitle': 'Editor para Ampero Mini con servidor MCP',
  'libraryFooter': '{recipes} recetas en la biblioteca · no es un producto de Hotone',
  'pedal': 'Pedal',
  'pedalUsb': 'Ampero Mini por USB',
  'connect': 'Conectar',
  'demo': 'Modo demo',
  'openingDemo': 'Abriendo la demo…',
  'diagnostics': 'Diagnóstico de conexión',
  'catalogTitle': 'Catálogo de efectos',
  'readingCatalog': 'Leyendo el catálogo…',
  'catalogInfo': '{algorithms} algoritmos · {origin}',
  'noCatalog': 'Sin catálogo.',
  'catalogHelp': 'El catálogo se crea a partir de tu instalación de Ampero Editor y no se distribuye con la app. Indica la carpeta con algorithm_50.xml o un JSON de catálogo de tools/extract_catalog.py.',
  'load': 'Cargar',
  'catalogNotFound': 'No se encontró el catálogo de efectos. Instala Ampero Editor 1.6.0+ o indica la carpeta con algorithm_50.xml.',
  'catalogNoXml': 'No hay algorithm_50.xml en esta carpeta',
  'catalogNoPath': 'No existe ese archivo o carpeta',
  'catalogCache': 'copia guardada',
  'demoStatus': 'Demo · pedal virtual',
  'mcpOnTooltip': 'Servidor MCP activo: {url}',
  'mcpOffTooltip': 'Actívalo para que Claude pueda manejar el editor',
  'mcpOn': 'MCP :{port}',
  'mcpOff': 'MCP apagado',
  'howToConnectClaude': 'Cómo conectar Claude',
  'library': 'Biblioteca',
  'disconnect': 'Desconectar',
  'more': 'Más',
  'menuExport': 'Exportar preset a un archivo',
  'menuImport': 'Importar preset de un archivo',
  'menuHelix': 'Importar de Helix (.hlx)',
  'menuSaveRecipe': 'Guardar como receta',
  'menuSettings': 'Ajustes',
  'tap': 'TAP',
  'tapTooltip': 'Marca el tempo (al menos dos veces)',
  'bpmTooltip': 'Tempo global: desplaza para cambiar',
  'presets': 'Presets',
  'preset': 'Preset',
  'unsaved': 'Sin guardar',
  'discardChanges': 'Descartar cambios',
  'undo': 'Deshacer',
  'redo': 'Rehacer',
  'save': 'Guardar',
  'saveTooltip': '⌘S · guarda en {slot}',
  'pedalReady': 'Conecta el pedal por USB y cierra Ampero Editor. Los cambios van al pedal en directo; un preset de usuario (P01-1 … P33-3) solo se escribe al pulsar Guardar.',
  'connecting': 'Conectando y leyendo presets…',
  'confirmSlotTitle': '¿Guardar en {slot}?',
  'confirmSlotBody': '«{name}» estaba abierto en el pedal al conectar; la app lo identificó por su nombre como {slot}. ¿Guardar los cambios allí?',
  'pickBlock': 'Elige un bloque de la cadena.',
  'basedOn': 'basado en: {gear}',
  'noParams': 'Este algoritmo no tiene parámetros.',
  'on': 'ON',
  'off': 'OFF',
  'blockOnTooltip': 'Apagar (o doble clic en el bloque)',
  'blockOffTooltip': 'Encender',
  'libraryTitle': 'Biblioteca de sonidos',
  'searchHint': 'Banda, músico, canción…',
  'all': 'Todo',
  'guitar': 'Guitarra',
  'bass': 'Bajo',
  'hasCaptures': 'Tiene variante con capturas NAM / IR',
  'loadIntoOpen': 'Cargar en el preset abierto',
  'yours': 'TUYA',
  'realRig': 'Equipo real',
  'confidence': 'Fiabilidad',
  'namVariant': 'Variante NAM / IR',
  'namFilesNote': 'Descarga tú mismo los archivos de TONE3000 y cárgalos en estas ranuras (la licencia prohíbe redistribuirlos).',
  'sources': 'Fuentes',
  'close': 'Cerrar',
  'loadWithNam': 'Cargar con NAM',
  'discardTitle': '¿Descartar cambios?',
  'discardBody': '«{name}» tiene cambios sin guardar. Al abrir otro preset se pierden, igual que en el pedal.',
  'stay': 'Quedarme',
  'discard': 'Descartar',
  'saveCodeTitle': 'Claude quiere guardar «{name}»',
  'saveCodeBody': 'Si estás de acuerdo, dile este código:',
  'dontSave': 'No guardar',
  'mcpTitle': 'Claude como asistente de sonido',
  'mcpBody': 'Activa MCP y Claude verá el preset abierto, la biblioteca de recetas y el catálogo de efectos, y podrá cambiar el sonido en directo. Cada cambio aparece aquí. Para guardar hace falta un código que muestra esta ventana.',
  'mcpConfigLabel': 'Claude Desktop → Ajustes → Desarrollador → claude_desktop_config.json',
  'copyConfig': 'Copiar configuración',
  'copied': 'Copiado',
  'pickAlgorithmTitle': '{module}: elige un algoritmo',
  'pickSearchHint': 'Nombre o equipo, p. ej. «Marshall»',
  'cancel': 'Cancelar',
  'recipeMismatch': 'La receta no coincide con el catálogo: {problem}',
  'loadedNamUnmeasured': '«{name}» cargado con NAM. Los clones sin medir pueden tener demasiados graves ({clones}); recorta los graves en el EQ.',
  'loadedNamNotes': 'Cargado con NAM: {notes}',
  'loaded': '«{name}» cargado. Los cambios no están guardados.',
  'exported': 'Guardado {path}',
  'importedPreset': '«{name}» cargado desde un archivo. Los cambios no están guardados.',
  'importFailed': 'No se pudo leer el archivo: {error}',
  'recipeSaved': 'Receta guardada: {path}. Para añadirla al proyecto, cópiala a library/recipes.',
  'helixApplied': '«{name}» importado de Helix ({blocks} bloques). Es una aproximación; ajusta de oído.',
  'mcpStartFailed': 'No se pudo iniciar el servidor MCP en el puerto {port}: {error}',
  'importPresetTitle': 'Importar preset',
  'importHelixTitle': 'Importar de Helix',
  'filesIn': 'Archivos en {folder}',
  'noFiles': 'No hay archivos. Ponlos en esta carpeta o escribe una ruta abajo.',
  'pathHint': 'Ruta a un archivo',
  'importAction': 'Importar',
  'helixReport': 'Qué fue a dónde',
  'helixUnmapped': 'Omitido',
  'helixNote': 'La correspondencia es aproximada: Helix y Ampero tienen modelos y cadenas distintos. Tómalo como punto de partida.',
  'fieldName': 'Nombre de la receta',
  'fieldArtist': 'Músico (opcional)',
  'fieldBand': 'Banda (opcional)',
  'fieldEra': 'Época / álbum (opcional)',
  'fieldIdea': 'La idea del sonido (1–2 frases)',
  'fieldSourceTitle': 'Fuente: título',
  'fieldSourceUrl': 'Fuente: enlace',
  'instrument': 'Instrumento',
  'recipeNeeds': 'Hacen falta el nombre, la idea y una fuente (título y enlace).',
  'recipeWhere': 'Se guarda en {path} y aparece en la biblioteca al momento.',
  'language': 'Idioma',
  'mcpPort': 'Puerto MCP',
  'mcpAutoStart': 'Iniciar MCP al conectar',
  'helperPath': 'Ayudante MIDI (ampero-midi)',
  'helperFound': 'Encontrado: {path}',
  'helperMissing': 'No encontrado: en macOS compila helper/ampero-midi (swift build -c release), en Windows deja ampero-midi.exe junto a la app; o escribe la ruta.',
  'resetDemo': 'Restablecer la demo desde la biblioteca',
  'resetDemoBody': 'Borra los presets de demo guardados y vuelve a llenar las ranuras con recetas.',
  'yourFiles': 'Tus archivos',
  'diagBody': 'Solo lectura: lista los puertos MIDI, saluda al pedal (encuentra la etiqueta del modelo) y lee la cadena. Cierra antes Ampero Editor. No se escribe nada en el pedal.',
  'diagStart': 'Iniciar',
  'diagRunning': 'Comprobando…',
  'diagSaved': 'Informe guardado: {path}',
};

// Français
const Map<String, String> _fr = {
  'appSubtitle': 'Éditeur pour Ampero Mini avec serveur MCP',
  'libraryFooter': '{recipes} recettes dans la bibliothèque · pas un produit Hotone',
  'pedal': 'Pédale',
  'pedalUsb': 'Ampero Mini en USB',
  'connect': 'Connecter',
  'demo': 'Mode démo',
  'openingDemo': 'Ouverture de la démo…',
  'diagnostics': 'Diagnostic de connexion',
  'catalogTitle': 'Catalogue d\'effets',
  'readingCatalog': 'Lecture du catalogue…',
  'catalogInfo': '{algorithms} algorithmes · {origin}',
  'noCatalog': 'Pas de catalogue.',
  'catalogHelp': 'Le catalogue est créé à partir de votre installation d\'Ampero Editor et n\'est pas fourni avec l\'app. Indiquez le dossier contenant algorithm_50.xml ou un JSON de catalogue issu de tools/extract_catalog.py.',
  'load': 'Charger',
  'catalogNotFound': 'Catalogue d\'effets introuvable. Installez Ampero Editor 1.6.0+ ou indiquez le dossier contenant algorithm_50.xml.',
  'catalogNoXml': 'Ce dossier ne contient pas algorithm_50.xml',
  'catalogNoPath': 'Fichier ou dossier introuvable',
  'catalogCache': 'copie enregistrée',
  'demoStatus': 'Démo · pédale virtuelle',
  'mcpOnTooltip': 'Serveur MCP actif : {url}',
  'mcpOffTooltip': 'Activez-le pour que Claude puisse piloter l\'éditeur',
  'mcpOn': 'MCP :{port}',
  'mcpOff': 'MCP désactivé',
  'howToConnectClaude': 'Connecter Claude',
  'library': 'Bibliothèque',
  'disconnect': 'Déconnecter',
  'more': 'Plus',
  'menuExport': 'Exporter le preset dans un fichier',
  'menuImport': 'Importer un preset depuis un fichier',
  'menuHelix': 'Importer depuis Helix (.hlx)',
  'menuSaveRecipe': 'Enregistrer comme recette',
  'menuSettings': 'Réglages',
  'tap': 'TAP',
  'tapTooltip': 'Tapez en rythme (au moins deux fois)',
  'bpmTooltip': 'Tempo global : faites défiler pour changer',
  'presets': 'Presets',
  'preset': 'Preset',
  'unsaved': 'Non enregistré',
  'discardChanges': 'Annuler les modifications',
  'undo': 'Annuler',
  'redo': 'Rétablir',
  'save': 'Enregistrer',
  'saveTooltip': '⌘S · enregistre dans {slot}',
  'pedalReady': 'Branchez la pédale en USB et fermez Ampero Editor. Les changements vont en direct sur la pédale ; un preset utilisateur (P01-1 … P33-3) n\'est écrit qu\'en cliquant sur Enregistrer.',
  'connecting': 'Connexion et lecture des presets…',
  'confirmSlotTitle': 'Enregistrer dans {slot} ?',
  'confirmSlotBody': '« {name} » était ouvert sur la pédale à la connexion ; l\'app l\'a identifié par son nom comme {slot}. Y enregistrer les modifications ?',
  'pickBlock': 'Choisissez un bloc dans la chaîne.',
  'basedOn': 'inspiré de : {gear}',
  'noParams': 'Cet algorithme n\'a pas de paramètres.',
  'on': 'ON',
  'off': 'OFF',
  'blockOnTooltip': 'Désactiver (ou double-clic sur le bloc)',
  'blockOffTooltip': 'Activer',
  'libraryTitle': 'Bibliothèque de sons',
  'searchHint': 'Groupe, musicien, morceau…',
  'all': 'Tout',
  'guitar': 'Guitare',
  'bass': 'Basse',
  'hasCaptures': 'A une variante avec captures NAM / IR',
  'loadIntoOpen': 'Charger dans le preset ouvert',
  'yours': 'À VOUS',
  'realRig': 'Matériel réel',
  'confidence': 'Fiabilité',
  'namVariant': 'Variante NAM / IR',
  'namFilesNote': 'Téléchargez vous-même les fichiers sur TONE3000 et chargez-les dans ces emplacements (la licence interdit de les redistribuer).',
  'sources': 'Sources',
  'close': 'Fermer',
  'loadWithNam': 'Charger avec NAM',
  'discardTitle': 'Abandonner les modifications ?',
  'discardBody': '« {name} » a des modifications non enregistrées. Ouvrir un autre preset les efface, comme sur la pédale.',
  'stay': 'Rester',
  'discard': 'Abandonner',
  'saveCodeTitle': 'Claude veut enregistrer « {name} »',
  'saveCodeBody': 'Si vous êtes d\'accord, donnez-lui ce code :',
  'dontSave': 'Ne pas enregistrer',
  'mcpTitle': 'Claude comme assistant de son',
  'mcpBody': 'Activez MCP et Claude voit le preset ouvert, la bibliothèque de recettes et le catalogue d\'effets, et peut changer le son en direct. Chaque changement s\'affiche ici. Pour enregistrer, il faut un code affiché dans cette fenêtre.',
  'mcpConfigLabel': 'Claude Desktop → Réglages → Développeur → claude_desktop_config.json',
  'copyConfig': 'Copier la configuration',
  'copied': 'Copié',
  'pickAlgorithmTitle': '{module} : choisir un algorithme',
  'pickSearchHint': 'Nom ou matériel, p. ex. « Marshall »',
  'cancel': 'Annuler',
  'recipeMismatch': 'La recette ne correspond pas au catalogue : {problem}',
  'loadedNamUnmeasured': '« {name} » chargé avec NAM. Les clones non mesurés peuvent avoir trop de graves ({clones}) ; réduisez les graves dans l\'EQ.',
  'loadedNamNotes': 'Chargé avec NAM : {notes}',
  'loaded': '« {name} » chargé. Les modifications ne sont pas enregistrées.',
  'exported': 'Enregistré : {path}',
  'importedPreset': '« {name} » chargé depuis un fichier. Les modifications ne sont pas enregistrées.',
  'importFailed': 'Impossible de lire le fichier : {error}',
  'recipeSaved': 'Recette enregistrée : {path}. Pour l\'ajouter au projet, copiez-la dans library/recipes.',
  'helixApplied': '« {name} » importé depuis Helix ({blocks} blocs). C\'est une approximation ; ajustez à l\'oreille.',
  'mcpStartFailed': 'Impossible de démarrer le serveur MCP sur le port {port} : {error}',
  'importPresetTitle': 'Importer un preset',
  'importHelixTitle': 'Importer depuis Helix',
  'filesIn': 'Fichiers dans {folder}',
  'noFiles': 'Aucun fichier. Placez-les dans ce dossier ou saisissez un chemin ci-dessous.',
  'pathHint': 'Chemin d\'un fichier',
  'importAction': 'Importer',
  'helixReport': 'Ce qui est allé où',
  'helixUnmapped': 'Non repris',
  'helixNote': 'La correspondance est approximative : Helix et Ampero ont des modèles et des chaînes différents. Prenez-la comme point de départ.',
  'fieldName': 'Nom de la recette',
  'fieldArtist': 'Musicien (facultatif)',
  'fieldBand': 'Groupe (facultatif)',
  'fieldEra': 'Époque / album (facultatif)',
  'fieldIdea': 'L\'idée du son (1–2 phrases)',
  'fieldSourceTitle': 'Source : titre',
  'fieldSourceUrl': 'Source : lien',
  'instrument': 'Instrument',
  'recipeNeeds': 'Le nom, l\'idée et une source (titre et lien) sont obligatoires.',
  'recipeWhere': 'Elle est enregistrée dans {path} et apparaît aussitôt dans la bibliothèque.',
  'language': 'Langue',
  'mcpPort': 'Port MCP',
  'mcpAutoStart': 'Démarrer MCP dès la connexion',
  'helperPath': 'Assistant MIDI (ampero-midi)',
  'helperFound': 'Trouvé : {path}',
  'helperMissing': 'Introuvable : sur macOS compilez helper/ampero-midi (swift build -c release), sur Windows gardez ampero-midi.exe à côté de l\'app ; ou saisissez le chemin.',
  'resetDemo': 'Réinitialiser la démo depuis la bibliothèque',
  'resetDemoBody': 'Supprime les presets de démo enregistrés et remplit à nouveau les emplacements avec des recettes.',
  'yourFiles': 'Vos fichiers',
  'diagBody': 'Lecture seule : liste les ports MIDI, salue la pédale (trouve l\'identifiant du modèle) et lit la chaîne. Fermez d\'abord Ampero Editor. Rien n\'est écrit sur la pédale.',
  'diagStart': 'Démarrer',
  'diagRunning': 'Vérification…',
  'diagSaved': 'Rapport enregistré : {path}',
};

// Português
const Map<String, String> _pt = {
  'appSubtitle': 'Editor para Ampero Mini com servidor MCP',
  'libraryFooter': '{recipes} receitas na biblioteca · não é um produto Hotone',
  'pedal': 'Pedal',
  'pedalUsb': 'Ampero Mini via USB',
  'connect': 'Conectar',
  'demo': 'Modo demo',
  'openingDemo': 'Abrindo a demo…',
  'diagnostics': 'Diagnóstico de conexão',
  'catalogTitle': 'Catálogo de efeitos',
  'readingCatalog': 'Lendo o catálogo…',
  'catalogInfo': '{algorithms} algoritmos · {origin}',
  'noCatalog': 'Sem catálogo.',
  'catalogHelp': 'O catálogo é criado a partir da sua instalação do Ampero Editor e não acompanha o app. Indique a pasta com algorithm_50.xml ou um JSON de catálogo de tools/extract_catalog.py.',
  'load': 'Carregar',
  'catalogNotFound': 'Catálogo de efeitos não encontrado. Instale o Ampero Editor 1.6.0+ ou indique a pasta com algorithm_50.xml.',
  'catalogNoXml': 'Não há algorithm_50.xml nesta pasta',
  'catalogNoPath': 'Arquivo ou pasta inexistente',
  'catalogCache': 'cópia salva',
  'demoStatus': 'Demo · pedal virtual',
  'mcpOnTooltip': 'Servidor MCP ativo: {url}',
  'mcpOffTooltip': 'Ative para que o Claude possa controlar o editor',
  'mcpOn': 'MCP :{port}',
  'mcpOff': 'MCP desligado',
  'howToConnectClaude': 'Como conectar o Claude',
  'library': 'Biblioteca',
  'disconnect': 'Desconectar',
  'more': 'Mais',
  'menuExport': 'Exportar preset para arquivo',
  'menuImport': 'Importar preset de arquivo',
  'menuHelix': 'Importar do Helix (.hlx)',
  'menuSaveRecipe': 'Salvar como receita',
  'menuSettings': 'Configurações',
  'tap': 'TAP',
  'tapTooltip': 'Toque no ritmo (pelo menos duas vezes)',
  'bpmTooltip': 'Tempo global: role para mudar',
  'presets': 'Presets',
  'preset': 'Preset',
  'unsaved': 'Não salvo',
  'discardChanges': 'Descartar alterações',
  'undo': 'Desfazer',
  'redo': 'Refazer',
  'save': 'Salvar',
  'saveTooltip': '⌘S · salva em {slot}',
  'pedalReady': 'Conecte o pedal via USB e feche o Ampero Editor. As mudanças vão ao pedal ao vivo; um preset de usuário (P01-1 … P33-3) só é gravado ao clicar em Salvar.',
  'connecting': 'Conectando e lendo presets…',
  'confirmSlotTitle': 'Salvar em {slot}?',
  'confirmSlotBody': '"{name}" estava aberto no pedal na conexão; o app o identificou pelo nome como {slot}. Salvar as alterações lá?',
  'pickBlock': 'Escolha um bloco na cadeia.',
  'basedOn': 'baseado em: {gear}',
  'noParams': 'Este algoritmo não tem parâmetros.',
  'on': 'ON',
  'off': 'OFF',
  'blockOnTooltip': 'Desligar (ou clique duplo no bloco)',
  'blockOffTooltip': 'Ligar',
  'libraryTitle': 'Biblioteca de timbres',
  'searchHint': 'Banda, músico, música…',
  'all': 'Todos',
  'guitar': 'Guitarra',
  'bass': 'Baixo',
  'hasCaptures': 'Tem variante com capturas NAM / IR',
  'loadIntoOpen': 'Carregar no preset aberto',
  'yours': 'SUA',
  'realRig': 'Equipamento real',
  'confidence': 'Confiabilidade',
  'namVariant': 'Variante NAM / IR',
  'namFilesNote': 'Baixe você mesmo os arquivos do TONE3000 e carregue-os nestes slots (a licença proíbe redistribuí-los).',
  'sources': 'Fontes',
  'close': 'Fechar',
  'loadWithNam': 'Carregar com NAM',
  'discardTitle': 'Descartar alterações?',
  'discardBody': '"{name}" tem alterações não salvas. Abrir outro preset as descarta, como no pedal.',
  'stay': 'Ficar',
  'discard': 'Descartar',
  'saveCodeTitle': 'O Claude quer salvar "{name}"',
  'saveCodeBody': 'Se você concordar, diga a ele este código:',
  'dontSave': 'Não salvar',
  'mcpTitle': 'Claude como assistente de timbre',
  'mcpBody': 'Ative o MCP e o Claude vê o preset aberto, a biblioteca de receitas e o catálogo de efeitos, e pode mudar o timbre ao vivo. Toda mudança aparece aqui. Para salvar é preciso um código mostrado nesta janela.',
  'mcpConfigLabel': 'Claude Desktop → Configurações → Desenvolvedor → claude_desktop_config.json',
  'copyConfig': 'Copiar configuração',
  'copied': 'Copiado',
  'pickAlgorithmTitle': '{module}: escolha um algoritmo',
  'pickSearchHint': 'Nome ou equipamento, ex. "Marshall"',
  'cancel': 'Cancelar',
  'recipeMismatch': 'A receita não corresponde ao catálogo: {problem}',
  'loadedNamUnmeasured': '"{name}" carregado com NAM. Clones não medidos podem ter graves demais ({clones}); corte os graves no EQ.',
  'loadedNamNotes': 'Carregado com NAM: {notes}',
  'loaded': '"{name}" carregado. As alterações não estão salvas.',
  'exported': 'Salvo {path}',
  'importedPreset': '"{name}" carregado de um arquivo. As alterações não estão salvas.',
  'importFailed': 'Não foi possível ler o arquivo: {error}',
  'recipeSaved': 'Receita salva: {path}. Para adicioná-la ao projeto, copie-a para library/recipes.',
  'helixApplied': '"{name}" importado do Helix ({blocks} blocos). É uma aproximação; ajuste de ouvido.',
  'mcpStartFailed': 'Não foi possível iniciar o servidor MCP na porta {port}: {error}',
  'importPresetTitle': 'Importar preset',
  'importHelixTitle': 'Importar do Helix',
  'filesIn': 'Arquivos em {folder}',
  'noFiles': 'Nenhum arquivo. Coloque-os nesta pasta ou digite um caminho abaixo.',
  'pathHint': 'Caminho de um arquivo',
  'importAction': 'Importar',
  'helixReport': 'O que foi para onde',
  'helixUnmapped': 'Deixado de fora',
  'helixNote': 'O mapeamento é aproximado: Helix e Ampero têm modelos e cadeias diferentes. Use como ponto de partida.',
  'fieldName': 'Nome da receita',
  'fieldArtist': 'Músico (opcional)',
  'fieldBand': 'Banda (opcional)',
  'fieldEra': 'Época / álbum (opcional)',
  'fieldIdea': 'A ideia do timbre (1–2 frases)',
  'fieldSourceTitle': 'Fonte: título',
  'fieldSourceUrl': 'Fonte: link',
  'instrument': 'Instrumento',
  'recipeNeeds': 'Nome, ideia e uma fonte (título e link) são obrigatórios.',
  'recipeWhere': 'Ela é salva em {path} e aparece na biblioteca na hora.',
  'language': 'Idioma',
  'mcpPort': 'Porta MCP',
  'mcpAutoStart': 'Iniciar o MCP ao conectar',
  'helperPath': 'Auxiliar MIDI (ampero-midi)',
  'helperFound': 'Encontrado: {path}',
  'helperMissing': 'Não encontrado: no macOS compile helper/ampero-midi (swift build -c release), no Windows mantenha ampero-midi.exe ao lado do app; ou digite o caminho.',
  'resetDemo': 'Restaurar a demo a partir da biblioteca',
  'resetDemoBody': 'Apaga os presets de demo salvos e preenche os slots com receitas de novo.',
  'yourFiles': 'Seus arquivos',
  'diagBody': 'Somente leitura: lista as portas MIDI, cumprimenta o pedal (encontra a etiqueta do modelo) e lê a cadeia. Feche antes o Ampero Editor. Nada é gravado no pedal.',
  'diagStart': 'Iniciar',
  'diagRunning': 'Verificando…',
  'diagSaved': 'Relatório salvo: {path}',
};

// Italiano
const Map<String, String> _it = {
  'appSubtitle': 'Editor per Ampero Mini con server MCP',
  'libraryFooter': '{recipes} ricette nella libreria · non è un prodotto Hotone',
  'pedal': 'Pedale',
  'pedalUsb': 'Ampero Mini via USB',
  'connect': 'Connetti',
  'demo': 'Modalità demo',
  'openingDemo': 'Apertura della demo…',
  'diagnostics': 'Diagnostica della connessione',
  'catalogTitle': 'Catalogo effetti',
  'readingCatalog': 'Lettura del catalogo…',
  'catalogInfo': '{algorithms} algoritmi · {origin}',
  'noCatalog': 'Nessun catalogo.',
  'catalogHelp': 'Il catalogo viene creato dalla tua installazione di Ampero Editor e non è incluso nell\'app. Indica la cartella con algorithm_50.xml o un JSON di catalogo creato con tools/extract_catalog.py.',
  'load': 'Carica',
  'catalogNotFound': 'Catalogo effetti non trovato. Installa Ampero Editor 1.6.0+ o indica la cartella con algorithm_50.xml.',
  'catalogNoXml': 'In questa cartella non c\'è algorithm_50.xml',
  'catalogNoPath': 'File o cartella inesistente',
  'catalogCache': 'copia salvata',
  'demoStatus': 'Demo · pedale virtuale',
  'mcpOnTooltip': 'Server MCP attivo: {url}',
  'mcpOffTooltip': 'Attivalo perché Claude possa controllare l\'editor',
  'mcpOn': 'MCP :{port}',
  'mcpOff': 'MCP spento',
  'howToConnectClaude': 'Come collegare Claude',
  'library': 'Libreria',
  'disconnect': 'Disconnetti',
  'more': 'Altro',
  'menuExport': 'Esporta preset su file',
  'menuImport': 'Importa preset da file',
  'menuHelix': 'Importa da Helix (.hlx)',
  'menuSaveRecipe': 'Salva come ricetta',
  'menuSettings': 'Impostazioni',
  'tap': 'TAP',
  'tapTooltip': 'Batti il tempo (almeno due volte)',
  'bpmTooltip': 'Tempo globale: scorri per cambiarlo',
  'presets': 'Preset',
  'preset': 'Preset',
  'unsaved': 'Non salvato',
  'discardChanges': 'Annulla modifiche',
  'undo': 'Annulla',
  'redo': 'Ripeti',
  'save': 'Salva',
  'saveTooltip': '⌘S · salva in {slot}',
  'pedalReady': 'Collega il pedale via USB e chiudi Ampero Editor. Le modifiche vanno al pedale in tempo reale; un preset utente (P01-1 … P33-3) viene scritto solo quando premi Salva.',
  'connecting': 'Connessione e lettura dei preset…',
  'confirmSlotTitle': 'Salvare in {slot}?',
  'confirmSlotBody': '«{name}» era aperto sul pedale alla connessione; l\'app lo ha riconosciuto dal nome come {slot}. Salvare lì le modifiche?',
  'pickBlock': 'Scegli un blocco nella catena.',
  'basedOn': 'ispirato a: {gear}',
  'noParams': 'Questo algoritmo non ha parametri.',
  'on': 'ON',
  'off': 'OFF',
  'blockOnTooltip': 'Spegni (o doppio clic sul blocco)',
  'blockOffTooltip': 'Accendi',
  'libraryTitle': 'Libreria di suoni',
  'searchHint': 'Band, musicista, brano…',
  'all': 'Tutti',
  'guitar': 'Chitarra',
  'bass': 'Basso',
  'hasCaptures': 'Ha una variante con catture NAM / IR',
  'loadIntoOpen': 'Carica nel preset aperto',
  'yours': 'TUA',
  'realRig': 'Rig reale',
  'confidence': 'Affidabilità',
  'namVariant': 'Variante NAM / IR',
  'namFilesNote': 'Scarica tu i file da TONE3000 e caricali in questi slot (la licenza ne vieta la ridistribuzione).',
  'sources': 'Fonti',
  'close': 'Chiudi',
  'loadWithNam': 'Carica con NAM',
  'discardTitle': 'Scartare le modifiche?',
  'discardBody': '«{name}» ha modifiche non salvate. Aprire un altro preset le elimina, come sul pedale.',
  'stay': 'Resta',
  'discard': 'Scarta',
  'saveCodeTitle': 'Claude vuole salvare «{name}»',
  'saveCodeBody': 'Se sei d\'accordo, digli questo codice:',
  'dontSave': 'Non salvare',
  'mcpTitle': 'Claude come assistente per il suono',
  'mcpBody': 'Attiva MCP e Claude vede il preset aperto, la libreria di ricette e il catalogo effetti, e può cambiare il suono in tempo reale. Ogni modifica appare qui. Per salvare serve un codice mostrato da questa finestra.',
  'mcpConfigLabel': 'Claude Desktop → Impostazioni → Sviluppatore → claude_desktop_config.json',
  'copyConfig': 'Copia configurazione',
  'copied': 'Copiato',
  'pickAlgorithmTitle': '{module}: scegli un algoritmo',
  'pickSearchHint': 'Nome o apparecchio, es. «Marshall»',
  'cancel': 'Annulla',
  'recipeMismatch': 'La ricetta non corrisponde al catalogo: {problem}',
  'loadedNamUnmeasured': '«{name}» caricato con NAM. I cloni non misurati possono avere troppi bassi ({clones}); taglia i bassi nell\'EQ.',
  'loadedNamNotes': 'Caricato con NAM: {notes}',
  'loaded': '«{name}» caricato. Le modifiche non sono salvate.',
  'exported': 'Salvato {path}',
  'importedPreset': '«{name}» caricato da file. Le modifiche non sono salvate.',
  'importFailed': 'Impossibile leggere il file: {error}',
  'recipeSaved': 'Ricetta salvata: {path}. Per aggiungerla al progetto, copiala in library/recipes.',
  'helixApplied': '«{name}» importato da Helix ({blocks} blocchi). È un\'approssimazione; regola a orecchio.',
  'mcpStartFailed': 'Impossibile avviare il server MCP sulla porta {port}: {error}',
  'importPresetTitle': 'Importa preset',
  'importHelixTitle': 'Importa da Helix',
  'filesIn': 'File in {folder}',
  'noFiles': 'Nessun file. Mettili in questa cartella o scrivi un percorso qui sotto.',
  'pathHint': 'Percorso di un file',
  'importAction': 'Importa',
  'helixReport': 'Cosa è andato dove',
  'helixUnmapped': 'Escluso',
  'helixNote': 'La corrispondenza è approssimativa: Helix e Ampero hanno modelli e catene diversi. Usala come punto di partenza.',
  'fieldName': 'Nome della ricetta',
  'fieldArtist': 'Musicista (facoltativo)',
  'fieldBand': 'Band (facoltativo)',
  'fieldEra': 'Epoca / album (facoltativo)',
  'fieldIdea': 'L\'idea del suono (1–2 frasi)',
  'fieldSourceTitle': 'Fonte: titolo',
  'fieldSourceUrl': 'Fonte: link',
  'instrument': 'Strumento',
  'recipeNeeds': 'Servono nome, idea e una fonte (titolo e link).',
  'recipeWhere': 'Viene salvata in {path} e compare subito nella libreria.',
  'language': 'Lingua',
  'mcpPort': 'Porta MCP',
  'mcpAutoStart': 'Avvia MCP appena connesso',
  'helperPath': 'Helper MIDI (ampero-midi)',
  'helperFound': 'Trovato: {path}',
  'helperMissing': 'Non trovato: su macOS compila helper/ampero-midi (swift build -c release), su Windows tieni ampero-midi.exe accanto all\'app; oppure scrivi il percorso.',
  'resetDemo': 'Ripristina la demo dalla libreria',
  'resetDemoBody': 'Elimina i preset demo salvati e riempie di nuovo gli slot con le ricette.',
  'yourFiles': 'I tuoi file',
  'diagBody': 'Sola lettura: elenca le porte MIDI, saluta il pedale (trova la sigla del modello) e legge la catena. Chiudi prima Ampero Editor. Non viene scritto nulla sul pedale.',
  'diagStart': 'Avvia',
  'diagRunning': 'Controllo…',
  'diagSaved': 'Report salvato: {path}',
};

// Русский
const Map<String, String> _ru = {
  'appSubtitle': 'Редактор для Ampero Mini с сервером MCP',
  'libraryFooter': '{recipes} рецептов в библиотеке · не продукт Hotone',
  'pedal': 'Педаль',
  'pedalUsb': 'Ampero Mini по USB',
  'connect': 'Подключить',
  'demo': 'Демо-режим',
  'openingDemo': 'Открываю демо…',
  'diagnostics': 'Диагностика подключения',
  'catalogTitle': 'Каталог эффектов',
  'readingCatalog': 'Читаю каталог…',
  'catalogInfo': 'Алгоритмов: {algorithms} · {origin}',
  'noCatalog': 'Нет каталога.',
  'catalogHelp': 'Каталог создаётся из вашей установки Ampero Editor и не поставляется с приложением. Укажите папку с algorithm_50.xml или JSON каталога из tools/extract_catalog.py.',
  'load': 'Загрузить',
  'catalogNotFound': 'Каталог эффектов не найден. Установите Ampero Editor 1.6.0+ или укажите папку с algorithm_50.xml.',
  'catalogNoXml': 'В этой папке нет algorithm_50.xml',
  'catalogNoPath': 'Такого файла или папки нет',
  'catalogCache': 'сохранённая копия',
  'demoStatus': 'Демо · виртуальная педаль',
  'mcpOnTooltip': 'Сервер MCP работает: {url}',
  'mcpOffTooltip': 'Включите, чтобы Claude мог управлять редактором',
  'mcpOn': 'MCP :{port}',
  'mcpOff': 'MCP выкл.',
  'howToConnectClaude': 'Как подключить Claude',
  'library': 'Библиотека',
  'disconnect': 'Отключить',
  'more': 'Ещё',
  'menuExport': 'Экспорт пресета в файл',
  'menuImport': 'Импорт пресета из файла',
  'menuHelix': 'Импорт из Helix (.hlx)',
  'menuSaveRecipe': 'Сохранить как рецепт',
  'menuSettings': 'Настройки',
  'tap': 'TAP',
  'tapTooltip': 'Отстучите темп (минимум дважды)',
  'bpmTooltip': 'Общий темп: прокрутите, чтобы изменить',
  'presets': 'Пресеты',
  'preset': 'Пресет',
  'unsaved': 'Не сохранено',
  'discardChanges': 'Отменить изменения',
  'undo': 'Отменить',
  'redo': 'Повторить',
  'save': 'Сохранить',
  'saveTooltip': '⌘S · сохраняет в {slot}',
  'pedalReady': 'Подключите педаль по USB и закройте Ampero Editor. Изменения сразу идут на педаль; пользовательский пресет (P01-1 … P33-3) записывается только по кнопке «Сохранить».',
  'connecting': 'Подключаюсь и читаю пресеты…',
  'confirmSlotTitle': 'Сохранить в {slot}?',
  'confirmSlotBody': '«{name}» был открыт на педали при подключении; приложение по имени определило его как {slot}. Сохранить изменения туда?',
  'pickBlock': 'Выберите блок в цепочке.',
  'basedOn': 'по мотивам: {gear}',
  'noParams': 'У этого алгоритма нет параметров.',
  'on': 'ВКЛ',
  'off': 'ВЫКЛ',
  'blockOnTooltip': 'Выключить (или дважды щёлкнуть по блоку)',
  'blockOffTooltip': 'Включить',
  'libraryTitle': 'Библиотека звуков',
  'searchHint': 'Группа, музыкант, песня…',
  'all': 'Все',
  'guitar': 'Гитара',
  'bass': 'Бас',
  'hasCaptures': 'Есть вариант с захватами NAM / IR',
  'loadIntoOpen': 'Загрузить в открытый пресет',
  'yours': 'ВАШ',
  'realRig': 'Реальный сетап',
  'confidence': 'Достоверность',
  'namVariant': 'Вариант NAM / IR',
  'namFilesNote': 'Скачайте файлы с TONE3000 сами и загрузите их в эти слоты (лицензия запрещает их распространять).',
  'sources': 'Источники',
  'close': 'Закрыть',
  'loadWithNam': 'Загрузить с NAM',
  'discardTitle': 'Отменить изменения?',
  'discardBody': 'В «{name}» есть несохранённые изменения. При открытии другого пресета они пропадут, как на педали.',
  'stay': 'Остаться',
  'discard': 'Отменить',
  'saveCodeTitle': 'Claude хочет сохранить «{name}»',
  'saveCodeBody': 'Если вы согласны, назовите ему этот код:',
  'dontSave': 'Не сохранять',
  'mcpTitle': 'Claude как помощник по звуку',
  'mcpBody': 'Включите MCP, и Claude увидит открытый пресет, библиотеку рецептов и каталог эффектов и сможет менять звук на лету. Каждое изменение видно здесь. Для сохранения нужен код, который показывает это окно.',
  'mcpConfigLabel': 'Claude Desktop → Настройки → Разработчик → claude_desktop_config.json',
  'copyConfig': 'Копировать настройки',
  'copied': 'Скопировано',
  'pickAlgorithmTitle': '{module}: выберите алгоритм',
  'pickSearchHint': 'Название или прибор, например «Marshall»',
  'cancel': 'Отмена',
  'recipeMismatch': 'Рецепт не соответствует каталогу: {problem}',
  'loadedNamUnmeasured': '«{name}» загружен с NAM. В неизмеренных клонах может быть слишком много баса ({clones}); убавьте низы в EQ.',
  'loadedNamNotes': 'Загружено с NAM: {notes}',
  'loaded': '«{name}» загружен. Изменения не сохранены.',
  'exported': 'Сохранено: {path}',
  'importedPreset': '«{name}» загружен из файла. Изменения не сохранены.',
  'importFailed': 'Не удалось прочитать файл: {error}',
  'recipeSaved': 'Рецепт сохранён: {path}. Чтобы добавить его в проект, скопируйте в library/recipes.',
  'helixApplied': '«{name}» импортирован из Helix (блоков: {blocks}). Это приближение; подстройте на слух.',
  'mcpStartFailed': 'Не удалось запустить сервер MCP на порту {port}: {error}',
  'importPresetTitle': 'Импорт пресета',
  'importHelixTitle': 'Импорт из Helix',
  'filesIn': 'Файлы в {folder}',
  'noFiles': 'Файлов нет. Положите их в эту папку или введите путь ниже.',
  'pathHint': 'Путь к файлу',
  'importAction': 'Импортировать',
  'helixReport': 'Что куда попало',
  'helixUnmapped': 'Пропущено',
  'helixNote': 'Соответствие приблизительное: у Helix и Ampero разные модели и цепочки. Считайте это отправной точкой.',
  'fieldName': 'Название рецепта',
  'fieldArtist': 'Музыкант (необязательно)',
  'fieldBand': 'Группа (необязательно)',
  'fieldEra': 'Эпоха / альбом (необязательно)',
  'fieldIdea': 'Идея звука (1–2 предложения)',
  'fieldSourceTitle': 'Источник: название',
  'fieldSourceUrl': 'Источник: ссылка',
  'instrument': 'Инструмент',
  'recipeNeeds': 'Нужны название, идея и источник (название и ссылка).',
  'recipeWhere': 'Он сохраняется в {path} и сразу появляется в библиотеке.',
  'language': 'Язык',
  'mcpPort': 'Порт MCP',
  'mcpAutoStart': 'Запускать MCP сразу после подключения',
  'helperPath': 'MIDI-помощник (ampero-midi)',
  'helperFound': 'Найден: {path}',
  'helperMissing': 'Не найден: на macOS соберите helper/ampero-midi (swift build -c release), на Windows держите ampero-midi.exe рядом с приложением; или введите путь.',
  'resetDemo': 'Сбросить демо из библиотеки',
  'resetDemoBody': 'Удаляет сохранённые демо-пресеты и снова заполняет слоты рецептами.',
  'yourFiles': 'Ваши файлы',
  'diagBody': 'Только чтение: показывает MIDI-порты, приветствует педаль (определяет метку модели) и читает цепочку. Сначала закройте Ampero Editor. На педаль ничего не записывается.',
  'diagStart': 'Начать',
  'diagRunning': 'Проверяю…',
  'diagSaved': 'Отчёт сохранён: {path}',
};

// 简体中文
const Map<String, String> _zh = {
  'appSubtitle': '带 MCP 服务器的 Ampero Mini 编辑器',
  'libraryFooter': '音色库中有 {recipes} 个配方 · 非 Hotone 官方产品',
  'pedal': '效果器',
  'pedalUsb': '通过 USB 连接 Ampero Mini',
  'connect': '连接',
  'demo': '演示模式',
  'openingDemo': '正在打开演示…',
  'diagnostics': '连接诊断',
  'catalogTitle': '效果目录',
  'readingCatalog': '正在读取目录…',
  'catalogInfo': '{algorithms} 个算法 · {origin}',
  'noCatalog': '没有目录。',
  'catalogHelp': '目录根据你安装的 Ampero Editor 生成，不随本应用分发。请指定包含 algorithm_50.xml 的文件夹，或由 tools/extract_catalog.py 生成的目录 JSON。',
  'load': '加载',
  'catalogNotFound': '未找到效果目录。请安装 Ampero Editor 1.6.0 及以上版本，或指定包含 algorithm_50.xml 的文件夹。',
  'catalogNoXml': '此文件夹中没有 algorithm_50.xml',
  'catalogNoPath': '文件或文件夹不存在',
  'catalogCache': '已保存的副本',
  'demoStatus': '演示 · 虚拟效果器',
  'mcpOnTooltip': 'MCP 服务器运行中：{url}',
  'mcpOffTooltip': '开启后 Claude 即可操作编辑器',
  'mcpOn': 'MCP :{port}',
  'mcpOff': 'MCP 已关闭',
  'howToConnectClaude': '如何连接 Claude',
  'library': '音色库',
  'disconnect': '断开连接',
  'more': '更多',
  'menuExport': '导出预设到文件',
  'menuImport': '从文件导入预设',
  'menuHelix': '从 Helix 导入 (.hlx)',
  'menuSaveRecipe': '保存为配方',
  'menuSettings': '设置',
  'tap': 'TAP',
  'tapTooltip': '跟着节拍点击（至少两次）',
  'bpmTooltip': '全局速度：滚动以更改',
  'presets': '预设',
  'preset': '预设',
  'unsaved': '未保存',
  'discardChanges': '放弃更改',
  'undo': '撤销',
  'redo': '重做',
  'save': '保存',
  'saveTooltip': '⌘S · 保存到 {slot}',
  'pedalReady': '通过 USB 连接效果器并关闭 Ampero Editor。更改会实时发送到效果器；只有点击“保存”时才会写入用户预设（P01-1 … P33-3）。',
  'connecting': '正在连接并读取预设…',
  'confirmSlotTitle': '保存到 {slot}？',
  'confirmSlotBody': '连接时效果器上打开的是“{name}”；应用根据名称将其识别为 {slot}。要将更改保存到那里吗？',
  'pickBlock': '请在信号链中选择一个模块。',
  'basedOn': '原型：{gear}',
  'noParams': '此算法没有参数。',
  'on': '开',
  'off': '关',
  'blockOnTooltip': '关闭（或双击模块）',
  'blockOffTooltip': '开启',
  'libraryTitle': '音色库',
  'searchHint': '乐队、乐手、歌曲…',
  'all': '全部',
  'guitar': '吉他',
  'bass': '贝斯',
  'hasCaptures': '含 NAM / IR 捕获版本',
  'loadIntoOpen': '加载到当前预设',
  'yours': '我的',
  'realRig': '原版设备',
  'confidence': '可信度',
  'namVariant': 'NAM / IR 版本',
  'namFilesNote': '请自行从 TONE3000 下载文件并加载到这些槽位（许可协议禁止再分发）。',
  'sources': '来源',
  'close': '关闭',
  'loadWithNam': '使用 NAM 加载',
  'discardTitle': '放弃更改？',
  'discardBody': '“{name}”有未保存的更改。打开其他预设会丢弃这些更改，与效果器上相同。',
  'stay': '留下',
  'discard': '放弃',
  'saveCodeTitle': 'Claude 想要保存“{name}”',
  'saveCodeBody': '如果同意，请把这个代码告诉它：',
  'dontSave': '不保存',
  'mcpTitle': '让 Claude 做你的音色助手',
  'mcpBody': '开启 MCP 后，Claude 可以看到当前预设、配方库和效果目录，并能实时调整音色。每次更改都会显示在这里。保存需要本窗口显示的代码。',
  'mcpConfigLabel': 'Claude Desktop → 设置 → 开发者 → claude_desktop_config.json',
  'copyConfig': '复制配置',
  'copied': '已复制',
  'pickAlgorithmTitle': '{module}：选择算法',
  'pickSearchHint': '名称或设备，例如“Marshall”',
  'cancel': '取消',
  'recipeMismatch': '配方与目录不匹配：{problem}',
  'loadedNamUnmeasured': '已使用 NAM 加载“{name}”。未测量的克隆可能低频过多（{clones}）；请在 EQ 中衰减低频。',
  'loadedNamNotes': '已使用 NAM 加载：{notes}',
  'loaded': '已加载“{name}”。更改尚未保存。',
  'exported': '已保存 {path}',
  'importedPreset': '已从文件加载“{name}”。更改尚未保存。',
  'importFailed': '无法读取文件：{error}',
  'recipeSaved': '配方已保存：{path}。如需加入项目，请复制到 library/recipes。',
  'helixApplied': '已从 Helix 导入“{name}”（{blocks} 个模块）。这只是近似，请凭耳朵微调。',
  'mcpStartFailed': '无法在端口 {port} 上启动 MCP 服务器：{error}',
  'importPresetTitle': '导入预设',
  'importHelixTitle': '从 Helix 导入',
  'filesIn': '{folder} 中的文件',
  'noFiles': '没有文件。请把文件放到此文件夹，或在下方输入路径。',
  'pathHint': '文件路径',
  'importAction': '导入',
  'helixReport': '对应关系',
  'helixUnmapped': '未导入',
  'helixNote': '对应关系只是近似：Helix 与 Ampero 的模型和信号链不同。请把它当作起点。',
  'fieldName': '配方名称',
  'fieldArtist': '乐手（可选）',
  'fieldBand': '乐队（可选）',
  'fieldEra': '年代 / 专辑（可选）',
  'fieldIdea': '音色思路（1–2 句）',
  'fieldSourceTitle': '来源：标题',
  'fieldSourceUrl': '来源：链接',
  'instrument': '乐器',
  'recipeNeeds': '名称、思路和来源（标题与链接）为必填项。',
  'recipeWhere': '它保存在 {path}，并会立即出现在音色库中。',
  'language': '语言',
  'mcpPort': 'MCP 端口',
  'mcpAutoStart': '连接后立即启动 MCP',
  'helperPath': 'MIDI 助手 (ampero-midi)',
  'helperFound': '已找到：{path}',
  'helperMissing': '未找到：在 macOS 上编译 helper/ampero-midi（swift build -c release），在 Windows 上将 ampero-midi.exe 放在应用旁边；或输入路径。',
  'resetDemo': '从音色库重置演示',
  'resetDemoBody': '删除已保存的演示预设，并重新用配方填充槽位。',
  'yourFiles': '你的文件',
  'diagBody': '只读：列出 MIDI 端口，与效果器握手（查找型号标识）并读取信号链。请先关闭 Ampero Editor。不会向效果器写入任何内容。',
  'diagStart': '开始',
  'diagRunning': '检查中…',
  'diagSaved': '报告已保存：{path}',
};

// 日本語
const Map<String, String> _ja = {
  'appSubtitle': 'MCP サーバー搭載の Ampero Mini エディター',
  'libraryFooter': 'ライブラリのレシピ {recipes} 件 · Hotone 製品ではありません',
  'pedal': 'ペダル',
  'pedalUsb': 'USB 接続の Ampero Mini',
  'connect': '接続',
  'demo': 'デモモード',
  'openingDemo': 'デモを開いています…',
  'diagnostics': '接続診断',
  'catalogTitle': 'エフェクトカタログ',
  'readingCatalog': 'カタログを読み込み中…',
  'catalogInfo': 'アルゴリズム {algorithms} 件 · {origin}',
  'noCatalog': 'カタログがありません。',
  'catalogHelp': 'カタログはインストール済みの Ampero Editor から作成され、アプリには同梱されません。algorithm_50.xml のあるフォルダー、または tools/extract_catalog.py で作ったカタログ JSON を指定してください。',
  'load': '読み込む',
  'catalogNotFound': 'エフェクトカタログが見つかりません。Ampero Editor 1.6.0 以降をインストールするか、algorithm_50.xml のあるフォルダーを指定してください。',
  'catalogNoXml': 'このフォルダーに algorithm_50.xml がありません',
  'catalogNoPath': 'ファイルまたはフォルダーが存在しません',
  'catalogCache': '保存したコピー',
  'demoStatus': 'デモ · 仮想ペダル',
  'mcpOnTooltip': 'MCP サーバー稼働中: {url}',
  'mcpOffTooltip': 'オンにすると Claude がエディターを操作できます',
  'mcpOn': 'MCP :{port}',
  'mcpOff': 'MCP オフ',
  'howToConnectClaude': 'Claude の接続方法',
  'library': 'ライブラリ',
  'disconnect': '切断',
  'more': 'その他',
  'menuExport': 'プリセットをファイルに書き出す',
  'menuImport': 'ファイルからプリセットを読み込む',
  'menuHelix': 'Helix から読み込む (.hlx)',
  'menuSaveRecipe': 'レシピとして保存',
  'menuSettings': '設定',
  'tap': 'TAP',
  'tapTooltip': 'リズムに合わせてタップ（2 回以上）',
  'bpmTooltip': 'グローバルテンポ: スクロールで変更',
  'presets': 'プリセット',
  'preset': 'プリセット',
  'unsaved': '未保存',
  'discardChanges': '変更を破棄',
  'undo': '元に戻す',
  'redo': 'やり直す',
  'save': '保存',
  'saveTooltip': '⌘S · {slot} に保存',
  'pedalReady': 'ペダルを USB で接続し、Ampero Editor を閉じてください。変更はリアルタイムでペダルに送られます。ユーザープリセット（P01-1 … P33-3）への書き込みは「保存」を押したときだけです。',
  'connecting': '接続してプリセットを読み込み中…',
  'confirmSlotTitle': '{slot} に保存しますか？',
  'confirmSlotBody': '接続時にペダルで開いていた「{name}」を、アプリは名前から {slot} と判断しました。そこに変更を保存しますか？',
  'pickBlock': 'チェーンのブロックを選んでください。',
  'basedOn': 'モデル元: {gear}',
  'noParams': 'このアルゴリズムにはパラメーターがありません。',
  'on': 'ON',
  'off': 'OFF',
  'blockOnTooltip': 'オフにする（またはブロックをダブルクリック）',
  'blockOffTooltip': 'オンにする',
  'libraryTitle': 'トーンライブラリ',
  'searchHint': 'バンド、プレイヤー、曲…',
  'all': 'すべて',
  'guitar': 'ギター',
  'bass': 'ベース',
  'hasCaptures': 'NAM / IR キャプチャー版あり',
  'loadIntoOpen': '開いているプリセットに読み込む',
  'yours': '自作',
  'realRig': '実際の機材',
  'confidence': '確度',
  'namVariant': 'NAM / IR 版',
  'namFilesNote': 'ファイルは各自 TONE3000 からダウンロードし、これらのスロットに読み込んでください（ライセンスで再配布が禁止されています）。',
  'sources': '出典',
  'close': '閉じる',
  'loadWithNam': 'NAM で読み込む',
  'discardTitle': '変更を破棄しますか？',
  'discardBody': '「{name}」に未保存の変更があります。別のプリセットを開くと、ペダルと同じく変更は失われます。',
  'stay': 'とどまる',
  'discard': '破棄',
  'saveCodeTitle': 'Claude が「{name}」を保存しようとしています',
  'saveCodeBody': '同意する場合は、このコードを伝えてください:',
  'dontSave': '保存しない',
  'mcpTitle': 'Claude をトーンアシスタントに',
  'mcpBody': 'MCP をオンにすると、Claude は開いているプリセット、レシピライブラリ、エフェクトカタログを参照し、リアルタイムで音を変えられます。変更はすべてここに表示されます。保存にはこのウィンドウに表示されるコードが必要です。',
  'mcpConfigLabel': 'Claude Desktop → 設定 → 開発者 → claude_desktop_config.json',
  'copyConfig': '設定をコピー',
  'copied': 'コピーしました',
  'pickAlgorithmTitle': '{module}: アルゴリズムを選択',
  'pickSearchHint': '名前または機材（例:「Marshall」）',
  'cancel': 'キャンセル',
  'recipeMismatch': 'レシピがカタログと一致しません: {problem}',
  'loadedNamUnmeasured': '「{name}」を NAM で読み込みました。未測定のクローンは低音が多すぎる場合があります（{clones}）。EQ で低域を下げてください。',
  'loadedNamNotes': 'NAM で読み込みました: {notes}',
  'loaded': '「{name}」を読み込みました。変更は保存されていません。',
  'exported': '保存しました: {path}',
  'importedPreset': 'ファイルから「{name}」を読み込みました。変更は保存されていません。',
  'importFailed': 'ファイルを読み込めませんでした: {error}',
  'recipeSaved': 'レシピを保存しました: {path}。プロジェクトに加えるには library/recipes にコピーしてください。',
  'helixApplied': 'Helix から「{name}」を読み込みました（{blocks} ブロック）。近似なので耳で調整してください。',
  'mcpStartFailed': 'ポート {port} で MCP サーバーを起動できませんでした: {error}',
  'importPresetTitle': 'プリセットを読み込む',
  'importHelixTitle': 'Helix から読み込む',
  'filesIn': '{folder} 内のファイル',
  'noFiles': 'ファイルがありません。このフォルダーに置くか、下にパスを入力してください。',
  'pathHint': 'ファイルのパス',
  'importAction': '読み込む',
  'helixReport': '対応結果',
  'helixUnmapped': '対象外',
  'helixNote': '対応は近似です。Helix と Ampero ではモデルもチェーンも異なります。出発点としてお使いください。',
  'fieldName': 'レシピ名',
  'fieldArtist': 'プレイヤー（任意）',
  'fieldBand': 'バンド（任意）',
  'fieldEra': '年代 / アルバム（任意）',
  'fieldIdea': '音作りの狙い（1〜2 文）',
  'fieldSourceTitle': '出典: タイトル',
  'fieldSourceUrl': '出典: リンク',
  'instrument': '楽器',
  'recipeNeeds': '名前、狙い、出典（タイトルとリンク）は必須です。',
  'recipeWhere': '{path} に保存され、すぐにライブラリに表示されます。',
  'language': '言語',
  'mcpPort': 'MCP ポート',
  'mcpAutoStart': '接続したらすぐ MCP を起動',
  'helperPath': 'MIDI ヘルパー (ampero-midi)',
  'helperFound': '見つかりました: {path}',
  'helperMissing': '見つかりません: macOS では helper/ampero-midi をビルド（swift build -c release）、Windows では ampero-midi.exe をアプリの隣に置くか、パスを入力してください。',
  'resetDemo': 'ライブラリからデモをリセット',
  'resetDemoBody': '保存したデモプリセットを削除し、スロットをレシピで埋め直します。',
  'yourFiles': 'あなたのファイル',
  'diagBody': '読み取りのみ: MIDI ポートを一覧し、ペダルに挨拶して（モデル識別子を確認し）チェーンを読み込みます。先に Ampero Editor を閉じてください。ペダルには何も書き込みません。',
  'diagStart': '開始',
  'diagRunning': '確認中…',
  'diagSaved': 'レポートを保存しました: {path}',
};

// 한국어
const Map<String, String> _ko = {
  'appSubtitle': 'MCP 서버를 갖춘 Ampero Mini 에디터',
  'libraryFooter': '라이브러리의 레시피 {recipes}개 · Hotone 제품이 아닙니다',
  'pedal': '페달',
  'pedalUsb': 'USB로 연결한 Ampero Mini',
  'connect': '연결',
  'demo': '데모 모드',
  'openingDemo': '데모를 여는 중…',
  'diagnostics': '연결 진단',
  'catalogTitle': '이펙트 카탈로그',
  'readingCatalog': '카탈로그를 읽는 중…',
  'catalogInfo': '알고리즘 {algorithms}개 · {origin}',
  'noCatalog': '카탈로그가 없습니다.',
  'catalogHelp': '카탈로그는 설치된 Ampero Editor에서 만들어지며 앱에 포함되지 않습니다. algorithm_50.xml이 있는 폴더나 tools/extract_catalog.py로 만든 카탈로그 JSON을 지정하세요.',
  'load': '불러오기',
  'catalogNotFound': '이펙트 카탈로그를 찾을 수 없습니다. Ampero Editor 1.6.0 이상을 설치하거나 algorithm_50.xml이 있는 폴더를 지정하세요.',
  'catalogNoXml': '이 폴더에 algorithm_50.xml이 없습니다',
  'catalogNoPath': '파일이나 폴더가 없습니다',
  'catalogCache': '저장된 사본',
  'demoStatus': '데모 · 가상 페달',
  'mcpOnTooltip': 'MCP 서버 실행 중: {url}',
  'mcpOffTooltip': '켜면 Claude가 에디터를 조작할 수 있습니다',
  'mcpOn': 'MCP :{port}',
  'mcpOff': 'MCP 꺼짐',
  'howToConnectClaude': 'Claude 연결 방법',
  'library': '라이브러리',
  'disconnect': '연결 끊기',
  'more': '더 보기',
  'menuExport': '프리셋을 파일로 내보내기',
  'menuImport': '파일에서 프리셋 가져오기',
  'menuHelix': 'Helix에서 가져오기 (.hlx)',
  'menuSaveRecipe': '레시피로 저장',
  'menuSettings': '설정',
  'tap': 'TAP',
  'tapTooltip': '박자에 맞춰 탭하세요 (두 번 이상)',
  'bpmTooltip': '전체 템포: 스크롤해서 변경',
  'presets': '프리셋',
  'preset': '프리셋',
  'unsaved': '저장 안 됨',
  'discardChanges': '변경 취소',
  'undo': '실행 취소',
  'redo': '다시 실행',
  'save': '저장',
  'saveTooltip': '⌘S · {slot}에 저장',
  'pedalReady': '페달을 USB로 연결하고 Ampero Editor를 닫으세요. 변경 사항은 실시간으로 페달에 전송되며, 사용자 프리셋(P01-1 … P33-3)은 저장을 누를 때만 기록됩니다.',
  'connecting': '연결하고 프리셋을 읽는 중…',
  'confirmSlotTitle': '{slot}에 저장할까요?',
  'confirmSlotBody': '연결할 때 페달에서 열려 있던 “{name}”을(를) 앱이 이름으로 {slot}(으)로 판단했습니다. 그곳에 변경 사항을 저장할까요?',
  'pickBlock': '체인에서 블록을 선택하세요.',
  'basedOn': '모델: {gear}',
  'noParams': '이 알고리즘에는 파라미터가 없습니다.',
  'on': 'ON',
  'off': 'OFF',
  'blockOnTooltip': '끄기 (또는 블록을 더블클릭)',
  'blockOffTooltip': '켜기',
  'libraryTitle': '톤 라이브러리',
  'searchHint': '밴드, 연주자, 곡…',
  'all': '전체',
  'guitar': '기타',
  'bass': '베이스',
  'hasCaptures': 'NAM / IR 캡처 버전 있음',
  'loadIntoOpen': '열린 프리셋에 불러오기',
  'yours': '내 레시피',
  'realRig': '실제 장비',
  'confidence': '신뢰도',
  'namVariant': 'NAM / IR 버전',
  'namFilesNote': '파일은 직접 TONE3000에서 받아 이 슬롯에 불러오세요 (라이선스상 재배포가 금지되어 있습니다).',
  'sources': '출처',
  'close': '닫기',
  'loadWithNam': 'NAM으로 불러오기',
  'discardTitle': '변경 사항을 버릴까요?',
  'discardBody': '“{name}”에 저장하지 않은 변경 사항이 있습니다. 다른 프리셋을 열면 페달에서처럼 사라집니다.',
  'stay': '머무르기',
  'discard': '버리기',
  'saveCodeTitle': 'Claude가 “{name}”을(를) 저장하려고 합니다',
  'saveCodeBody': '동의한다면 이 코드를 알려 주세요:',
  'dontSave': '저장 안 함',
  'mcpTitle': '톤 어시스턴트 Claude',
  'mcpBody': 'MCP를 켜면 Claude가 열린 프리셋, 레시피 라이브러리, 이펙트 카탈로그를 보고 실시간으로 톤을 바꿀 수 있습니다. 모든 변경은 여기에 표시됩니다. 저장하려면 이 창에 표시되는 코드가 필요합니다.',
  'mcpConfigLabel': 'Claude Desktop → 설정 → 개발자 → claude_desktop_config.json',
  'copyConfig': '설정 복사',
  'copied': '복사됨',
  'pickAlgorithmTitle': '{module}: 알고리즘 선택',
  'pickSearchHint': '이름이나 장비, 예: “Marshall”',
  'cancel': '취소',
  'recipeMismatch': '레시피가 카탈로그와 맞지 않습니다: {problem}',
  'loadedNamUnmeasured': '“{name}”을(를) NAM으로 불러왔습니다. 측정되지 않은 클론은 저음이 과할 수 있습니다({clones}). EQ에서 저음을 줄이세요.',
  'loadedNamNotes': 'NAM으로 불러옴: {notes}',
  'loaded': '“{name}”을(를) 불러왔습니다. 변경 사항은 저장되지 않았습니다.',
  'exported': '저장됨: {path}',
  'importedPreset': '파일에서 “{name}”을(를) 불러왔습니다. 변경 사항은 저장되지 않았습니다.',
  'importFailed': '파일을 읽을 수 없습니다: {error}',
  'recipeSaved': '레시피 저장됨: {path}. 프로젝트에 추가하려면 library/recipes로 복사하세요.',
  'helixApplied': 'Helix에서 “{name}”을(를) 가져왔습니다 (블록 {blocks}개). 근사치이니 귀로 조정하세요.',
  'mcpStartFailed': '포트 {port}에서 MCP 서버를 시작할 수 없습니다: {error}',
  'importPresetTitle': '프리셋 가져오기',
  'importHelixTitle': 'Helix에서 가져오기',
  'filesIn': '{folder}의 파일',
  'noFiles': '파일이 없습니다. 이 폴더에 넣거나 아래에 경로를 입력하세요.',
  'pathHint': '파일 경로',
  'importAction': '가져오기',
  'helixReport': '어디로 갔는지',
  'helixUnmapped': '제외됨',
  'helixNote': '대응은 근사치입니다. Helix와 Ampero는 모델과 체인이 다릅니다. 출발점으로 삼으세요.',
  'fieldName': '레시피 이름',
  'fieldArtist': '연주자 (선택)',
  'fieldBand': '밴드 (선택)',
  'fieldEra': '시기 / 앨범 (선택)',
  'fieldIdea': '톤의 아이디어 (1–2문장)',
  'fieldSourceTitle': '출처: 제목',
  'fieldSourceUrl': '출처: 링크',
  'instrument': '악기',
  'recipeNeeds': '이름, 아이디어, 출처(제목과 링크)가 필요합니다.',
  'recipeWhere': '{path}에 저장되며 바로 라이브러리에 표시됩니다.',
  'language': '언어',
  'mcpPort': 'MCP 포트',
  'mcpAutoStart': '연결되면 바로 MCP 시작',
  'helperPath': 'MIDI 도우미 (ampero-midi)',
  'helperFound': '찾음: {path}',
  'helperMissing': '찾을 수 없음: macOS에서는 helper/ampero-midi를 빌드하고(swift build -c release), Windows에서는 ampero-midi.exe를 앱 옆에 두세요. 또는 경로를 입력하세요.',
  'resetDemo': '라이브러리로 데모 초기화',
  'resetDemoBody': '저장된 데모 프리셋을 지우고 슬롯을 레시피로 다시 채웁니다.',
  'yourFiles': '내 파일',
  'diagBody': '읽기 전용: MIDI 포트를 나열하고 페달과 인사한 뒤(모델 태그 확인) 체인을 읽습니다. 먼저 Ampero Editor를 닫으세요. 페달에는 아무것도 쓰지 않습니다.',
  'diagStart': '시작',
  'diagRunning': '확인 중…',
  'diagSaved': '보고서 저장됨: {path}',
};

// Türkçe
const Map<String, String> _tr = {
  'appSubtitle': 'MCP sunuculu Ampero Mini düzenleyicisi',
  'libraryFooter': 'Kütüphanede {recipes} tarif · Hotone ürünü değildir',
  'pedal': 'Pedal',
  'pedalUsb': 'USB ile Ampero Mini',
  'connect': 'Bağlan',
  'demo': 'Demo modu',
  'openingDemo': 'Demo açılıyor…',
  'diagnostics': 'Bağlantı tanılaması',
  'catalogTitle': 'Efekt kataloğu',
  'readingCatalog': 'Katalog okunuyor…',
  'catalogInfo': '{algorithms} algoritma · {origin}',
  'noCatalog': 'Katalog yok.',
  'catalogHelp': 'Katalog, kurulu Ampero Editor\'ünüzden oluşturulur ve uygulamayla dağıtılmaz. algorithm_50.xml içeren klasörü veya tools/extract_catalog.py ile oluşturulan bir katalog JSON\'unu gösterin.',
  'load': 'Yükle',
  'catalogNotFound': 'Efekt kataloğu bulunamadı. Ampero Editor 1.6.0+ kurun veya algorithm_50.xml içeren klasörü gösterin.',
  'catalogNoXml': 'Bu klasörde algorithm_50.xml yok',
  'catalogNoPath': 'Böyle bir dosya veya klasör yok',
  'catalogCache': 'kayıtlı kopya',
  'demoStatus': 'Demo · sanal pedal',
  'mcpOnTooltip': 'MCP sunucusu çalışıyor: {url}',
  'mcpOffTooltip': 'Claude\'un düzenleyiciyi kullanabilmesi için açın',
  'mcpOn': 'MCP :{port}',
  'mcpOff': 'MCP kapalı',
  'howToConnectClaude': 'Claude nasıl bağlanır',
  'library': 'Kütüphane',
  'disconnect': 'Bağlantıyı kes',
  'more': 'Daha fazla',
  'menuExport': 'Preseti dosyaya aktar',
  'menuImport': 'Dosyadan preset içe aktar',
  'menuHelix': 'Helix\'ten içe aktar (.hlx)',
  'menuSaveRecipe': 'Tarif olarak kaydet',
  'menuSettings': 'Ayarlar',
  'tap': 'TAP',
  'tapTooltip': 'Ritme göre dokunun (en az iki kez)',
  'bpmTooltip': 'Genel tempo: değiştirmek için kaydırın',
  'presets': 'Presetler',
  'preset': 'Preset',
  'unsaved': 'Kaydedilmedi',
  'discardChanges': 'Değişiklikleri at',
  'undo': 'Geri al',
  'redo': 'Yinele',
  'save': 'Kaydet',
  'saveTooltip': '⌘S · {slot} konumuna kaydeder',
  'pedalReady': 'Pedalı USB ile bağlayın ve Ampero Editor\'ü kapatın. Değişiklikler pedala anında gider; bir kullanıcı preseti (P01-1 … P33-3) yalnızca Kaydet\'e bastığınızda yazılır.',
  'connecting': 'Bağlanılıyor ve presetler okunuyor…',
  'confirmSlotTitle': '{slot} konumuna kaydedilsin mi?',
  'confirmSlotBody': 'Bağlanırken pedalda “{name}” açıktı; uygulama onu adından {slot} olarak tanıdı. Değişiklikler oraya kaydedilsin mi?',
  'pickBlock': 'Zincirde bir blok seçin.',
  'basedOn': 'örnek alınan: {gear}',
  'noParams': 'Bu algoritmanın parametresi yok.',
  'on': 'AÇIK',
  'off': 'KAPALI',
  'blockOnTooltip': 'Kapat (veya bloğa çift tıkla)',
  'blockOffTooltip': 'Aç',
  'libraryTitle': 'Ton kütüphanesi',
  'searchHint': 'Grup, müzisyen, şarkı…',
  'all': 'Tümü',
  'guitar': 'Gitar',
  'bass': 'Bas',
  'hasCaptures': 'NAM / IR yakalama sürümü var',
  'loadIntoOpen': 'Açık presete yükle',
  'yours': 'SİZİN',
  'realRig': 'Gerçek ekipman',
  'confidence': 'Güvenilirlik',
  'namVariant': 'NAM / IR sürümü',
  'namFilesNote': 'Dosyaları TONE3000\'den kendiniz indirip bu slotlara yükleyin (lisans yeniden dağıtımı yasaklar).',
  'sources': 'Kaynaklar',
  'close': 'Kapat',
  'loadWithNam': 'NAM ile yükle',
  'discardTitle': 'Değişiklikler atılsın mı?',
  'discardBody': '“{name}” kaydedilmemiş değişiklikler içeriyor. Başka bir preset açmak, pedalda olduğu gibi bunları siler.',
  'stay': 'Kal',
  'discard': 'At',
  'saveCodeTitle': 'Claude “{name}” presetini kaydetmek istiyor',
  'saveCodeBody': 'Kabul ediyorsanız bu kodu ona söyleyin:',
  'dontSave': 'Kaydetme',
  'mcpTitle': 'Ton asistanınız Claude',
  'mcpBody': 'MCP\'yi açın; Claude açık preseti, tarif kütüphanesini ve efekt kataloğunu görür ve tonu anında değiştirebilir. Her değişiklik burada görünür. Kaydetmek için bu pencerenin gösterdiği kod gerekir.',
  'mcpConfigLabel': 'Claude Desktop → Ayarlar → Geliştirici → claude_desktop_config.json',
  'copyConfig': 'Yapılandırmayı kopyala',
  'copied': 'Kopyalandı',
  'pickAlgorithmTitle': '{module}: bir algoritma seçin',
  'pickSearchHint': 'Ad veya ekipman, örn. “Marshall”',
  'cancel': 'İptal',
  'recipeMismatch': 'Tarif katalogla uyuşmuyor: {problem}',
  'loadedNamUnmeasured': '“{name}” NAM ile yüklendi. Ölçülmemiş klonlarda bas fazla olabilir ({clones}); EQ\'da basları azaltın.',
  'loadedNamNotes': 'NAM ile yüklendi: {notes}',
  'loaded': '“{name}” yüklendi. Değişiklikler kaydedilmedi.',
  'exported': 'Kaydedildi: {path}',
  'importedPreset': '“{name}” dosyadan yüklendi. Değişiklikler kaydedilmedi.',
  'importFailed': 'Dosya okunamadı: {error}',
  'recipeSaved': 'Tarif kaydedildi: {path}. Projeye eklemek için library/recipes klasörüne kopyalayın.',
  'helixApplied': '“{name}” Helix\'ten içe aktarıldı ({blocks} blok). Bu bir yaklaşık sonuçtur; kulakla ayarlayın.',
  'mcpStartFailed': 'MCP sunucusu {port} portunda başlatılamadı: {error}',
  'importPresetTitle': 'Preset içe aktar',
  'importHelixTitle': 'Helix\'ten içe aktar',
  'filesIn': '{folder} içindeki dosyalar',
  'noFiles': 'Dosya yok. Bu klasöre koyun veya aşağıya bir yol yazın.',
  'pathHint': 'Dosya yolu',
  'importAction': 'İçe aktar',
  'helixReport': 'Ne nereye gitti',
  'helixUnmapped': 'Dışarıda kalan',
  'helixNote': 'Eşleme yaklaşıktır: Helix ve Ampero\'nun modelleri ve zincirleri farklıdır. Başlangıç noktası olarak kullanın.',
  'fieldName': 'Tarif adı',
  'fieldArtist': 'Müzisyen (isteğe bağlı)',
  'fieldBand': 'Grup (isteğe bağlı)',
  'fieldEra': 'Dönem / albüm (isteğe bağlı)',
  'fieldIdea': 'Tonun fikri (1–2 cümle)',
  'fieldSourceTitle': 'Kaynak: başlık',
  'fieldSourceUrl': 'Kaynak: bağlantı',
  'instrument': 'Enstrüman',
  'recipeNeeds': 'Ad, fikir ve bir kaynak (başlık ve bağlantı) gereklidir.',
  'recipeWhere': '{path} konumuna kaydedilir ve hemen kütüphanede görünür.',
  'language': 'Dil',
  'mcpPort': 'MCP portu',
  'mcpAutoStart': 'Bağlanınca MCP\'yi başlat',
  'helperPath': 'MIDI yardımcısı (ampero-midi)',
  'helperFound': 'Bulundu: {path}',
  'helperMissing': 'Bulunamadı: macOS\'ta helper/ampero-midi\'yi derleyin (swift build -c release), Windows\'ta ampero-midi.exe\'yi uygulamanın yanında tutun; ya da yolu yazın.',
  'resetDemo': 'Demoyu kütüphaneden sıfırla',
  'resetDemoBody': 'Kayıtlı demo presetlerini siler ve slotları yeniden tariflerle doldurur.',
  'yourFiles': 'Dosyalarınız',
  'diagBody': 'Salt okunur: MIDI portlarını listeler, pedalla selamlaşır (model etiketini bulur) ve zinciri okur. Önce Ampero Editor\'ü kapatın. Pedala hiçbir şey yazılmaz.',
  'diagStart': 'Başlat',
  'diagRunning': 'Kontrol ediliyor…',
  'diagSaved': 'Rapor kaydedildi: {path}',
};
