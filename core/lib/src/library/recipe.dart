// Tone recipes from library/recipes/*.json (schema: library/schema.json).

import 'dart:convert';
import 'dart:io';

import '../catalog/catalog.dart';
import '../device/device.dart';

class RecipeStep {
  const RecipeStep({required this.module, required this.algorithm, this.enabled = true, this.settings = const {}, this.note});

  factory RecipeStep.fromJson(Map<String, dynamic> j) => RecipeStep(
        module: j['module'] as String,
        algorithm: j['algorithm'] as String,
        enabled: j['enabled'] as bool? ?? true,
        settings: {
          for (final e in ((j['settings'] as Map<String, dynamic>?) ?? const {}).entries) e.key: e.value as Object,
        },
        note: j['note'] as String?,
      );

  final String module;
  final String algorithm;
  final bool enabled;
  final Map<String, Object> settings;
  final String? note;
}

class Recipe {
  Recipe({
    required this.id,
    required this.name,
    required this.kind,
    required this.instrument,
    required this.idea,
    required this.confidence,
    required this.status,
    required this.chain,
    required this.json,
    this.artist,
    this.band,
    this.era,
    this.aliases = const [],
  });

  factory Recipe.fromJson(Map<String, dynamic> j) => Recipe(
        id: j['id'] as String,
        name: j['name'] as String,
        kind: j['kind'] as String,
        instrument: j['instrument'] as String,
        idea: j['idea'] as String,
        confidence: j['confidence'] as String,
        status: j['status'] as String,
        chain: [for (final s in j['chain'] as List<dynamic>) RecipeStep.fromJson(s as Map<String, dynamic>)],
        artist: j['artist'] as String?,
        band: j['band'] as String?,
        era: j['era'] as String?,
        aliases: [for (final a in (j['aliases'] as List<dynamic>? ?? const [])) a as String],
        json: j,
      );

  final String id;
  final String name;
  final String kind;
  final String instrument;
  final String idea;
  final String confidence;
  final String status;
  final List<RecipeStep> chain;
  final String? artist;
  final String? band;
  final String? era;
  final List<String> aliases;

  /// The full original JSON (sources, ask, notes, real_rig), returned as-is to the assistant.
  final Map<String, dynamic> json;

  bool matches(String query) {
    final q = query.toLowerCase();
    return [id, name, artist ?? '', band ?? '', ...aliases].any((s) => s.toLowerCase().contains(q));
  }

  Map<String, Object?> toSummary() => {
        'id': id,
        'name': name,
        'kind': kind,
        'instrument': instrument,
        'status': status,
        if (era != null) 'era': era,
      };

  /// Name for the pedal (16 characters max), when the recipe gives one.
  String? get presetName => json['preset_name'] as String?;

  /// Optional precise variant: NAM captures (Sound Clone slots) and IRs (user IR slots).
  List<RecipeStep> get captures => [
        for (final c in (json['captures'] as List<dynamic>? ?? const []))
          RecipeStep.fromJson(c as Map<String, dynamic>),
      ];

  static final _captureSlot = RegExp(r'^(Sound Clone|User IR) ([1-9]|10)$');

  /// Problems found when checking this recipe against [catalog]; empty when valid.
  List<String> validate(AmperoCatalog catalog) {
    final errors = <String>[];
    final used = <String>{};
    final steps = <(bool, RecipeStep)>[for (final s in chain) (false, s), for (final c in captures) (true, c)];
    for (final (isCapture, step) in steps) {
      final where = '${isCapture ? 'capture ' : ''}${step.module}/${step.algorithm}';
      if (!amperoModules.contains(step.module)) {
        errors.add('$where: unknown module');
        continue;
      }
      if (isCapture && !_captureSlot.hasMatch(step.algorithm)) {
        errors.add('$where: must be "Sound Clone N" or "User IR N"');
        continue;
      }
      if (!isCapture && !used.add(step.module)) errors.add('$where: module used twice');
      final isUserIr = isCapture && step.algorithm.startsWith('User IR');
      if (isUserIr && step.module != 'CAB') {
        errors.add('$where: user IRs go in CAB');
        continue;
      }
      final alg = catalog.find(step.module, step.algorithm);
      if (alg == null) {
        errors.add('$where: not in the catalog');
        continue;
      }
      for (final e in step.settings.entries) {
        final p = alg.param(e.key);
        if (p == null) {
          errors.add('$where: no parameter "${e.key}"');
          continue;
        }
        try {
          p.normalise(e.value);
        } on ArgumentError catch (err) {
          errors.add('$where: ${err.message}');
        }
      }
    }
    return errors;
  }
}

class RecipeLibrary {
  RecipeLibrary(List<Recipe> recipes) : recipes = List.of(recipes);

  static RecipeLibrary loadDirectory(String path) {
    final dir = Directory(path);
    if (!dir.existsSync()) return RecipeLibrary([]);
    final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    return RecipeLibrary([
      for (final f in files) Recipe.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>),
    ]);
  }

  /// From JSON texts, e.g. recipes bundled as app assets.
  factory RecipeLibrary.fromJsonStrings(Iterable<String> texts) {
    final recipes = [for (final t in texts) Recipe.fromJson(jsonDecode(t) as Map<String, dynamic>)]
      ..sort((a, b) => a.id.compareTo(b.id));
    return RecipeLibrary(recipes);
  }

  final List<Recipe> recipes;

  /// Adds a recipe, replacing one with the same id (the player's own recipes).
  void addOrReplace(Recipe r) {
    recipes.removeWhere((x) => x.id == r.id);
    recipes
      ..add(r)
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  Recipe? byId(String id) {
    for (final r in recipes) {
      if (r.id == id) return r;
    }
    return null;
  }

  List<Recipe> search({String? query, String? instrument}) => [
        for (final r in recipes)
          if ((instrument == null || r.instrument == instrument) && (query == null || r.matches(query))) r,
      ];
}

/// id-safe slug: "Kirk Hammett Ride" -> "kirk-hammett-ride".
String recipeSlug(String text) {
  const from = 'ąćęłńóśźżäöüéèáàíìúù';
  const to = 'acelnoszzaoueeaaiiuu';
  final lower = text.toLowerCase().split('').map((c) {
    final i = from.indexOf(c);
    return i >= 0 ? to[i] : c;
  }).join();
  return lower.replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
}

/// A draft recipe from the open preset ("save as recipe"): the enabled blocks with every value.
/// Disabled blocks are left out because apply_recipe turns off whatever a recipe does not list.
Map<String, dynamic> recipeJsonFromPreset(
  PresetState preset, {
  required String name,
  required String instrument,
  required String idea,
  required List<Map<String, String>> sources,
  String? artist,
  String? band,
  String? era,
  String? confidence,
}) {
  final prefix = instrument == 'bass' ? 'B ' : 'G ';
  final bare = PresetNameRules.strip(preset.name);
  final presetName = (prefix + bare).length > 16 ? (prefix + bare).substring(0, 16) : prefix + bare;
  return {
    'id': recipeSlug([if (artist != null && artist.isNotEmpty) artist, name].join(' ')),
    'name': '${band ?? artist ?? name} - $name - starting point',
    'preset_name': presetName.trimRight(),
    'kind': artist != null && artist.isNotEmpty ? 'player' : 'style',
    'instrument': instrument,
    if (artist != null && artist.isNotEmpty) 'artist': artist,
    if (band != null && band.isNotEmpty) 'band': band,
    if (era != null && era.isNotEmpty) 'era': era,
    'idea': idea,
    'confidence': confidence ??
        'Starting point made in Alternative Ampero App from a preset; not checked against sources yet. Tune by ear.',
    'status': 'draft',
    'chain': [
      for (final m in amperoModules)
        if (preset.blocks[m] != null && preset.blocks[m]!.enabled)
          {'module': m, 'algorithm': preset.blocks[m]!.algorithm, 'settings': Map.of(preset.blocks[m]!.values)},
    ],
    'sources': [for (final s in sources) {'title': s['title'], 'url': s['url'], if (s['used_for'] != null) 'used_for': s['used_for']}],
  };
}

abstract final class PresetNameRules {
  /// Without the "B " / "G " instrument prefix.
  static String strip(String name) =>
      name.length > 2 && (name.startsWith('B ') || name.startsWith('G ')) ? name.substring(2) : name;
}
