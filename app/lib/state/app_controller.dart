// Everything the window shows and does. One device at a time: the demo pedal or the real Ampero
// Mini over USB (MidiAmperoDevice, docs/PROTOCOL.md §8-§12).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ampero_core/ampero_core.dart';
import 'package:flutter/foundation.dart';

import '../l10n.dart';
import '../theme.dart';
import 'catalog_source.dart';
import 'mcp_host.dart';
import 'paths.dart';
import 'settings.dart';

enum ConnectionMode { disconnected, demo, pedal }

class AppController extends ChangeNotifier {
  AppController({
    required this.library,
    required this.compensation,
    CatalogSource? catalogSource,
    McpHost? mcp,
    AppSettings? settings,
    this.demoSlots = 50,
    this.demoFile,
    this.userRecipesDir,
    this.settingsFile,
  })  : catalogSource = catalogSource ?? CatalogSource(),
        mcp = mcp ?? McpHost(),
        settings = settings ?? AppSettings() {
    setLanguage(this.settings.language);
    setUiTheme(this.settings.theme);
    this.mcp.port = this.settings.mcpPort;
  }

  final RecipeLibrary library;
  final CompensationTable compensation;
  final CatalogSource catalogSource;
  final McpHost mcp;
  final AppSettings settings;
  final int demoSlots;

  /// Where the demo pedal's saved slots are kept between runs; null = not kept (tests).
  final String? demoFile;

  /// The player's own recipes ("save as recipe"); null = not written (tests).
  final String? userRecipesDir;

  /// Where settings are saved; null = not saved (tests).
  final String? settingsFile;

  /// Ids of recipes that came from [userRecipesDir].
  final Set<String> userRecipeIds = {};

  AmperoCatalog? catalog;
  String? catalogOrigin;
  String? catalogError;
  bool loadingCatalog = false;

  ConnectionMode mode = ConnectionMode.disconnected;
  AmperoDevice? device;
  StreamSubscription<void>? _changes;
  bool _refreshQueued = false;

  PresetState? preset;
  List<String> presetNames = const [];
  int bpm = 120;
  String selectedModule = 'AMP';
  bool libraryOpen = false;

  final _messages = StreamController<String>.broadcast();

  /// Short notices for the snackbar (errors, what a load or import did).
  Stream<String> get messages => _messages.stream;

  bool get connected => mode != ConnectionMode.disconnected && device != null;

  // ---------------------------------------------------------------- catalog, library

  Future<void> loadCatalog({String? path}) async {
    loadingCatalog = true;
    catalogError = null;
    notifyListeners();
    try {
      final r = await catalogSource.load(path: path);
      catalog = r.catalog;
      catalogOrigin = r.origin;
    } catch (e) {
      catalogError = e is FileSystemException
          ? [e.message, if (e.path != null && e.path!.isNotEmpty) e.path].join(': ')
          : '$e';
    } finally {
      loadingCatalog = false;
      notifyListeners();
    }
  }

  /// Adds the player's own recipes to the library.
  void loadUserRecipes() {
    final dir = userRecipesDir;
    if (dir == null) return;
    for (final f in AppPaths.list(dir, ['.json'])) {
      try {
        final r = Recipe.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
        library.addOrReplace(r);
        userRecipeIds.add(r.id);
      } catch (_) {
        // a broken file is skipped; the rest still loads
      }
    }
  }

  // ---------------------------------------------------------------- connection

  /// A virtual pedal: everything works, nothing is sent anywhere. Saved slots come back from the
  /// last run; the first run fills the slots from the library.
  Future<void> startDemo({bool fresh = false}) async {
    final cat = catalog;
    if (cat == null) return;
    final kept = fresh ? null : _readDemo(cat);
    final demo = MockAmperoDevice(cat, slots: demoSlots, initialSlots: kept?.slots);
    if (kept == null) {
      var slot = 0;
      for (final r in library.recipes) {
        if (slot >= demoSlots) break;
        if (userRecipeIds.contains(r.id) || r.validate(cat).isNotEmpty) continue;
        await demo.selectPreset(slot);
        await applyChain(demo, r.chain);
        await demo.renamePreset(r.presetName ?? _short(r.name));
        await demo.savePreset();
        slot++;
      }
      await demo.selectPreset(0);
    } else {
      await demo.setBpm(kept.bpm);
    }
    demo.saves = 0;
    _lastSavedDemo = null;
    _attach(demo, ConnectionMode.demo);
    if (settings.mcpAutoStart) await setMcp(true);
  }

  /// Deletes the demo memory and fills the slots from the library again.
  Future<void> resetDemo() async {
    final f = demoFile;
    if (f != null && File(f).existsSync()) File(f).deleteSync();
    if (mode == ConnectionMode.demo) await startDemo(fresh: true);
  }

  ({List<PresetState> slots, int bpm})? _readDemo(AmperoCatalog cat) {
    final f = demoFile;
    if (f == null || !File(f).existsSync()) return null;
    try {
      final j = jsonDecode(File(f).readAsStringSync()) as Map<String, dynamic>;
      final slots = [for (final s in j['slots'] as List) PresetState.fromJson(s as Map<String, dynamic>)];
      // presets made with another catalog version may name algorithms that no longer exist
      for (final p in slots) {
        for (final e in p.blocks.entries) {
          if (cat.find(e.key, e.value.algorithm) == null) return null;
        }
      }
      return (slots: slots, bpm: (j['bpm'] as num?)?.toInt() ?? 120);
    } catch (_) {
      return null;
    }
  }

  String? _lastSavedDemo;

  /// Kept after every save and tempo change (not on every knob move: unsaved edits are not kept).
  void _writeDemo() {
    final f = demoFile;
    final d = device;
    if (f == null || d is! MockAmperoDevice) return;
    final key = '${d.saves}/$bpm';
    if (key == _lastSavedDemo) return;
    _lastSavedDemo = key;
    final text = jsonEncode({
      'format': 'alternative-ampero-demo',
      'version': 1,
      'bpm': bpm,
      'slots': [for (final p in d.savedSlots) p.toJson()],
    });
    try {
      File(f)
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(text);
    } on FileSystemException {
      // losing the demo memory is not worth interrupting the player
    }
  }

  /// User slots the app may save to: all of them (P01-1 … P33-3). The factory bank is never written.
  static final pedalWritableSlots = {for (var i = 0; i < MidiAmperoDevice.slotCount; i++) i};

  bool connectingPedal = false;
  String? pedalError;
  MidiHelperTransport? _midi;

  /// The real pedal: starts the MIDI helper, reads the open preset and the preset names.
  Future<void> connectPedal() async {
    final cat = catalog;
    final helper = helperPath;
    if (cat == null || connectingPedal) return;
    connectingPedal = true;
    pedalError = null;
    notifyListeners();
    MidiHelperTransport? midi;
    try {
      if (helper == null) throw MidiHelperException(tr.helperMissing);
      midi = await MidiHelperTransport.start(executable: helper, allowWrites: true, guard: SafetyGuard.liveEditing());
      await midi.open();
      final pedal = MidiAmperoDevice(midi, cat, writableSlots: pedalWritableSlots, protectedSlots: const {});
      await pedal.connect();
      await pedal.listPresets();
      pedal.guessSlotFromNames();
      _midi = midi;
      _attach(pedal, ConnectionMode.pedal);
    } on Object catch (e) {
      await midi?.close();
      pedalError = '$e';
    } finally {
      connectingPedal = false;
      notifyListeners();
    }
  }

  /// The slot of the preset that was open on the pedal at connect time is only guessed from its
  /// name: the player confirms it before the first save.
  bool get saveNeedsSlotConfirm {
    final d = device;
    return d is MidiAmperoDevice && !d.slotSelected;
  }

  Future<void> confirmSlotAndSave() async {
    final d = device, p = preset;
    if (d is MidiAmperoDevice && p != null) d.confirmSlot(p.slot);
    await save();
  }

  /// "P07-1" on the pedal, "07" in the demo.
  String slotLabel(int slot) =>
      mode == ConnectionMode.pedal ? MidiAmperoDevice.label(slot) : (slot + 1).toString().padLeft(2, '0');

  void _attach(AmperoDevice d, ConnectionMode m) {
    _changes?.cancel();
    device = d;
    mode = m;
    _undo.clear();
    _redo.clear();
    _lastSnapshot = null;
    _changes = d.changes.listen((_) => _queueRefresh());
    _queueRefresh();
  }

  Future<void> disconnect() async {
    await mcp.stop();
    await _midi?.close();
    _midi = null;
    await _changes?.cancel();
    _changes = null;
    device = null;
    preset = null;
    presetNames = const [];
    _undo.clear();
    _redo.clear();
    mode = ConnectionMode.disconnected;
    notifyListeners();
  }

  /// Many changes arrive at once (a recipe load is dozens): read the pedal once per batch.
  void _queueRefresh() {
    if (_refreshQueued) return;
    _refreshQueued = true;
    scheduleMicrotask(() async {
      _refreshQueued = false;
      final d = device;
      if (d == null) return;
      final p = await d.readCurrentPreset();
      preset = p;
      presetNames = await d.listPresets();
      bpm = await d.readBpm();
      if (!_restoring) _recordHistory(p);
      notifyListeners();
      _writeDemo();
      if (mcp.pendingCode != null && p.unsaved == false) mcp.clearPending();
    });
  }

  // ---------------------------------------------------------------- undo / redo

  static const _historyLimit = 100;
  final List<PresetState> _undo = [];
  final List<PresetState> _redo = [];
  PresetState? _lastSnapshot;
  bool _restoring = false;
  DateTime? _lastPush;

  /// Changes closer together than this are one undo step (a knob drag, a burst of tool calls).
  static const _mergeWindow = Duration(milliseconds: 400);

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  /// Every change to the open preset (from the window or from Claude) becomes one undo step per
  /// batch. Opening another slot starts a new history.
  void _recordHistory(PresetState now) {
    final last = _lastSnapshot;
    final snap = now.copy();
    if (last == null || last.slot != now.slot) {
      _undo.clear();
      _redo.clear();
    } else if (jsonEncode(last.toJson()['blocks']) != jsonEncode(now.toJson()['blocks']) || last.name != now.name) {
      final t = DateTime.now();
      final merge = _lastPush != null && t.difference(_lastPush!) < _mergeWindow && _undo.isNotEmpty;
      if (!merge) {
        _undo.add(last);
        if (_undo.length > _historyLimit) _undo.removeAt(0);
      }
      _lastPush = t;
      _redo.clear();
    }
    _lastSnapshot = snap;
  }

  Future<void> undo() => _step(_undo, _redo);
  Future<void> redo() => _step(_redo, _undo);

  Future<void> _step(List<PresetState> from, List<PresetState> to) async {
    final d = device;
    if (d == null || from.isEmpty) return;
    final target = from.removeLast();
    final current = (await d.readCurrentPreset()).copy();
    _restoring = true;
    try {
      await restorePreset(d, target);
    } on ArgumentError catch (e) {
      _messages.add('${e.message}');
    } finally {
      to.add(current);
      _lastSnapshot = (await d.readCurrentPreset()).copy();
      _lastPush = null;
      _restoring = false;
      _queueRefresh();
    }
  }

  // ---------------------------------------------------------------- editing

  AlgorithmDef? algorithmOf(String module) {
    final block = preset?.blocks[module];
    if (block == null) return null;
    return catalog?.find(module, block.algorithm);
  }

  void selectModule(String module) {
    selectedModule = module;
    notifyListeners();
  }

  void toggleLibrary() {
    libraryOpen = !libraryOpen;
    notifyListeners();
  }

  Future<void> selectAlgorithm(String module, String algorithm) =>
      _run(() => device!.selectAlgorithm(module, algorithm));

  Future<void> setParameter(String module, String parameter, Object value) =>
      _run(() => device!.setParameter(module, parameter, value));

  Future<void> setEnabled(String module, bool enabled) => _run(() => device!.setBlockEnabled(module, enabled));

  Future<void> rename(String name) => _run(() => device!.renamePreset(name.trim()));

  /// The player saves directly; only the assistant needs a code (SaveGate).
  Future<void> save() => _run(() => device!.savePreset());

  Future<void> openSlot(int slot) => _run(() => device!.selectPreset(slot));

  /// Drops unsaved changes by reopening the slot.
  Future<void> revert() async {
    final p = preset;
    if (p != null) await openSlot(p.slot);
  }

  Future<void> setBpm(int value) => _run(() => device!.setBpm(value.clamp(minBpm, maxBpm)));

  final List<DateTime> _taps = [];

  /// Tap tempo: the average of the last taps, reset after two seconds without one.
  Future<void> tap() async {
    final now = DateTime.now();
    if (_taps.isNotEmpty && now.difference(_taps.last).inMilliseconds > 2000) _taps.clear();
    _taps.add(now);
    if (_taps.length > 5) _taps.removeAt(0);
    if (_taps.length < 2) return;
    final ms = _taps.last.difference(_taps.first).inMilliseconds / (_taps.length - 1);
    if (ms > 0) await setBpm((60000 / ms).round());
  }

  Future<void> applyRecipe(Recipe r, {bool captures = false}) async {
    final cat = catalog;
    if (cat == null || device == null) return;
    final problems = r.validate(cat);
    if (problems.isNotEmpty) {
      _messages.add(tr.recipeMismatch(problems.first));
      return;
    }
    CaptureVariant? variant;
    if (captures) variant = buildCaptureVariant(r, compensation);
    await _run(() async {
      await applyChain(device!, variant?.chain ?? r.chain);
      await device!.renamePreset(r.presetName ?? _short(r.name));
    });
    final name = r.presetName ?? r.name;
    if (variant != null && variant.unmeasured.isNotEmpty) {
      _messages.add(tr.loadedNamUnmeasured(name, variant.unmeasured.length));
    } else if (variant != null && variant.notes.isNotEmpty) {
      _messages.add(tr.loadedNamNotes(variant.notes.join('; ')));
    } else {
      _messages.add(tr.loaded(name));
    }
  }

  // ---------------------------------------------------------------- files

  /// Writes the open preset as JSON; returns the path.
  Future<String?> exportPreset({String? dir}) async {
    final p = preset;
    if (p == null) return null;
    final folder = AppPaths.ensure(dir ?? AppPaths.presets).path;
    final path = '$folder/${(p.slot + 1).toString().padLeft(2, '0')} ${AppPaths.safeName(p.name)}.ampero.json';
    final json = {
      'format': 'alternative-ampero-preset',
      'version': 1,
      'device': 'Ampero Mini',
      'preset': {'name': p.name, 'blocks': p.toJson()['blocks']},
    };
    File(path).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
    _messages.add(tr.exported(path));
    return path;
  }

  /// Loads a preset file into the open slot (unsaved).
  Future<bool> importPreset(String path) async {
    final d = device, cat = catalog;
    if (d == null || cat == null) return false;
    try {
      final j = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      final target = PresetState.fromJson((j['preset'] ?? j) as Map<String, dynamic>);
      for (final e in target.blocks.entries) {
        if (cat.find(e.key, e.value.algorithm) == null) throw FormatException('${e.key}: ${e.value.algorithm}?');
      }
      await _run(() => restorePreset(d, target));
      _messages.add(tr.importedPreset(target.name));
      return true;
    } catch (e) {
      _messages.add(tr.importFailed(e is FormatException ? e.message : '$e'));
      return false;
    }
  }

  /// Reads a .hlx and proposes an Ampero chain (not applied yet).
  HelixImport? readHelix(String path) {
    final cat = catalog;
    if (cat == null) return null;
    try {
      return importHelix(jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>, cat);
    } catch (e) {
      _messages.add(tr.importFailed('$e'));
      return null;
    }
  }

  Future<void> applyHelix(HelixImport h) async {
    if (device == null) return;
    await _run(() async {
      await applyChain(device!, h.steps);
      await device!.renamePreset(h.name.length > 16 ? h.name.substring(0, 16) : h.name);
    });
    _messages.add(tr.helixApplied(h.name, h.steps.length));
  }

  /// "Save as recipe": writes the draft to the player's recipe folder and adds it to the library.
  Future<String?> saveAsRecipe({
    required String name,
    required String instrument,
    required String idea,
    required String sourceTitle,
    required String sourceUrl,
    String? artist,
    String? band,
    String? era,
  }) async {
    final p = preset, cat = catalog;
    if (p == null || cat == null) return null;
    final json = recipeJsonFromPreset(
      p,
      name: name.trim(),
      instrument: instrument,
      idea: idea.trim(),
      artist: artist?.trim(),
      band: band?.trim(),
      era: era?.trim(),
      sources: [
        {'title': sourceTitle.trim(), 'url': sourceUrl.trim()},
      ],
    );
    final r = Recipe.fromJson(json);
    final problems = r.validate(cat);
    if (problems.isNotEmpty) {
      _messages.add(tr.recipeMismatch(problems.first));
      return null;
    }
    library.addOrReplace(r);
    userRecipeIds.add(r.id);
    String? path;
    final dir = userRecipesDir;
    if (dir != null) {
      path = '${AppPaths.ensure(dir).path}/${r.id}.json';
      File(path).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(json)}\n');
      _messages.add(tr.recipeSaved(path));
    }
    notifyListeners();
    return path ?? r.id;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (device == null) return;
    try {
      await action();
    } on ArgumentError catch (e) {
      _messages.add('${e.message}');
    } on UnsupportedError catch (e) {
      _messages.add('${e.message}');
    } on AmperoDeviceException catch (e) {
      _messages.add(e.message);
    } on MidiHelperException catch (e) {
      _messages.add(e.message);
    } on UnsafeCommandException catch (e) {
      _messages.add(e.message);
    }
  }

  // ---------------------------------------------------------------- MCP, settings

  Future<void> setMcp(bool on) async {
    if (!on) return mcp.stop();
    final d = device, cat = catalog;
    if (d == null || cat == null) return;
    mcp.port = settings.mcpPort;
    await mcp.start(device: d, catalog: cat, library: library, compensation: compensation);
    if (mcp.error != null) _messages.add(mcp.error!);
  }

  Future<void> updateSettings(void Function(AppSettings s) change) async {
    final oldPort = settings.mcpPort;
    change(settings);
    if (settingsFile != null) settings.save(settingsFile);
    setLanguage(settings.language);
    setUiTheme(settings.theme);
    if (mcp.running && settings.mcpPort != oldPort) await setMcp(true);
    notifyListeners();
  }

  String? get helperPath => settings.helperPath ?? AppPaths.findHelper();

  static String _short(String name) {
    final s = name.split(' - ').first.trim();
    return s.length <= 16 ? s : s.substring(0, 16);
  }

  @override
  void dispose() {
    _changes?.cancel();
    mcp.stop();
    _messages.close();
    super.dispose();
  }
}
