// MCP tools for the Ampero Mini. Same spirit as Anagram App: every change is live
// and unsaved; saving needs the player's confirmation (docs/DECISIONS.md D9).

import 'dart:math';

import '../catalog/catalog.dart';
import '../device/device.dart';
import '../library/apply.dart';
import '../library/compensation.dart';
import '../library/recipe.dart';

typedef ToolHandler = Future<Object?> Function(Map<String, dynamic> args);

class McpTool {
  const McpTool({required this.name, required this.description, required this.inputSchema, required this.handler});

  final String name;
  final String description;
  final Map<String, Object?> inputSchema;
  final ToolHandler handler;

  Map<String, Object?> toJson() => {'name': name, 'description': description, 'inputSchema': inputSchema};
}

/// A tool call the assistant got wrong (bad module, unknown parameter...). Reported
/// back as an MCP tool error so the assistant can correct itself.
class ToolInputError implements Exception {
  ToolInputError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Holds a save until the player confirms it with a code only they can see.
class SaveGate {
  SaveGate({required this.onPending, this.onCancelled, this.maxAttempts = 3, Random? random})
      : _random = random ?? Random.secure();

  /// Shows the code to the player (terminal line in the CLI, a dialog in the app).
  final void Function(String code, String presetName) onPending;

  /// The pending save was dropped (too many wrong codes, or the player declined).
  final void Function()? onCancelled;

  /// Wrong codes allowed before the request is dropped, so a code cannot be guessed.
  final int maxAttempts;
  final Random _random;
  String? _code;
  int _wrong = 0;

  String request(String presetName) {
    _code = (1000 + _random.nextInt(9000)).toString();
    _wrong = 0;
    onPending(_code!, presetName);
    return _code!;
  }

  /// true: saved may proceed. false: wrong code; after [maxAttempts] the request is dropped.
  bool confirm(String code) {
    if (_code != null && code.trim() == _code) {
      _code = null;
      return true;
    }
    if (_code != null && ++_wrong >= maxAttempts) cancel();
    return false;
  }

  /// Drops the pending request; its code no longer works.
  void cancel() {
    if (_code == null) return;
    _code = null;
    onCancelled?.call();
  }

  bool get pending => _code != null;
}

/// get_tone_building_guide: what an assistant needs to know about building tones on the Mini.
const amperoToneGuide = '''
# Building tones on the Ampero Mini

## The chain is fixed
FX1 -> FX2 -> AMP -> NR -> CAB -> EQ -> FX3 -> DLY -> RVB. One algorithm per module, no parallel paths,
no scenes, one preset at a time. Only FX1 and FX2 sit before the amp: use them for compressor, boost,
drive, fuzz, wah, octave; put modulation in FX3 unless it must hit the amp (a phaser before a dirty amp).

## What goes where
- Drives: Green Drive (TS808), Black Tail (RAT), Big Pie (Big Muff), Face Fuzz (Fuzz Face), Bend Fuzz
  (Tone Bender), Blues Butter (Bluesbreaker), Zen Garden (Zendrive), Magic T (Timmy), Smooth Dist (DS-1),
  Affinity Boost / Enhancer (Xotic). Bass: Bass Crusher, Squeezer as a bass compressor.
- Amps: list_block_types with a brand ("Marshall", "Mesa", "Ampeg") finds the model. Many amps come as
  channels: Marshell 50 (normal) / 50+ (high treble) / 50 Jump.
- CAB: match the amp's real cabinet first; Mic Type, Position and Low/Hi Cut are the main tone tools.
  User IR 1-10 hold the player's own impulse responses.
- NR: Smart Gate after the amp; raise Threshold for high gain, keep it low for clean and bass.
- EQ: Graphic EQ (31 Hz-16 kHz, +/-12 dB) or Para EQ (4 bands + shelves) after the cab.

## Values
Knobs are usually 0-100 with 50 neutral on tone controls. Ranges and defaults: get_block_guide. Para EQ
gains are -12..+12 dB, delay Time is in ms (20-4000).

## Recipes and captures
list_recipes / get_tone_recipe hold sourced starting points (status draft = nobody tuned it on a real
pedal yet). Say it is a starting point. Recipes with captures can load NAM clones and IRs instead of
built-in blocks (apply_recipe variant "captures"), if the player loaded those files into the slots.
NAM captures converted by Ampero Editor come out bassier than the original; the Clone block's Bass knob
does not fix it: cut in the EQ module (start -3 to -6 dB below 125 Hz) unless a measured correction exists.

## Working with the player
You cannot hear. Change one thing at a time, ask the player to play and describe it (more/less gain,
brighter, boomier, thinner), then adjust. Ask about the instrument (pickups, active/passive bass, tuning)
and playing (pick/fingers) before fine-tuning. Nothing is saved until the player reads you the code.''';

/// What the assistant is told when it connects (CLI server and the app).
const amperoMcpInstructions = '''
You are connected to a Hotone Ampero Mini through the Alternative Ampero App.
You cannot hear: after each change ask the player to play and describe it.
Every change is live and unsaved. Saving needs a code the player reads to you (save_preset, then confirm_save).
Switching presets drops unsaved changes: list_presets / select_preset, and ask before discarding.
For a famous tone: list_recipes, get_tone_recipe, explain it in one sentence and say it is a starting point, then apply_recipe.
If the player has loaded the recipe's NAM captures, use apply_recipe with variant "captures".
Change one thing at a time with set_parameter; use get_block_guide for ranges.
New to this pedal: read get_tone_building_guide first.''';

const _moduleSchema = {'type': 'string', 'enum': amperoModules, 'description': 'Module slot'};

String _str(Map<String, dynamic> args, String key) {
  final v = args[key];
  if (v is! String || v.isEmpty) throw ToolInputError('"$key" is required');
  return v;
}

class AmperoTools {
  AmperoTools({
    required this.device,
    required this.catalog,
    required this.library,
    required this.saveGate,
    CompensationTable? compensation,
  }) : compensation = compensation ?? CompensationTable.empty();

  final AmperoDevice device;
  final AmperoCatalog catalog;
  final RecipeLibrary library;
  final SaveGate saveGate;
  final CompensationTable compensation;

  String _module(Map<String, dynamic> args) {
    final m = _str(args, 'module').toUpperCase();
    if (!amperoModules.contains(m)) throw ToolInputError('module must be one of ${amperoModules.join(", ")}');
    return m;
  }

  Future<T> _device<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ArgumentError catch (e) {
      throw ToolInputError('${e.message}');
    }
  }

  List<McpTool> get tools => [
        McpTool(
          name: 'get_current_preset',
          description: 'Read the preset open on the pedal: every module slot, its algorithm, whether it is on, '
              'and every parameter value. Call this first, and again after the player edits on the pedal.',
          inputSchema: {'type': 'object', 'properties': {}},
          handler: (_) async => {
            'device': device.description,
            'preset': (await device.readCurrentPreset()).toJson(),
          },
        ),
        McpTool(
          name: 'list_presets',
          description: 'Names of every preset slot on the pedal (1-based), and which one is open.',
          inputSchema: {'type': 'object', 'properties': {}},
          handler: (_) async {
            final names = await device.listPresets();
            final open = await device.readCurrentPreset();
            return {
              'open_slot': open.slot + 1,
              'presets': [for (var i = 0; i < names.length; i++) {'slot': i + 1, 'name': names[i]}],
            };
          },
        ),
        McpTool(
          name: 'select_preset',
          description: 'Open another preset slot (1-based). Unsaved changes of the open preset are lost, so this '
              'refuses when there are any unless discard_changes is true: ask the player first.',
          inputSchema: {
            'type': 'object',
            'properties': {
              'slot': {'type': 'integer', 'minimum': 1},
              'discard_changes': {'type': 'boolean', 'default': false},
            },
            'required': ['slot'],
          },
          handler: (args) async {
            final slot = args['slot'];
            if (slot is! int) throw ToolInputError('"slot" must be a whole number');
            final open = await device.readCurrentPreset();
            if (open.unsaved && args['discard_changes'] != true) {
              throw ToolInputError('the open preset has unsaved changes; ask the player, then save_preset or '
                  'call again with discard_changes: true');
            }
            await _device(() => device.selectPreset(slot - 1));
            return (await device.readCurrentPreset()).toJson();
          },
        ),
        McpTool(
          name: 'get_tone_building_guide',
          description: 'How to build tones on the Ampero Mini: the fixed chain, what each module is for, the '
              'limits, how to read the recipe library and NAM captures, how to work with the player. Read once '
              'per session before building a tone from scratch.',
          inputSchema: {'type': 'object', 'properties': {}},
          handler: (_) async => {'guide': amperoToneGuide},
        ),
        McpTool(
          name: 'get_global_settings',
          description: 'Global pedal settings that are not part of a preset (tempo).',
          inputSchema: {'type': 'object', 'properties': {}},
          handler: (_) async => {'bpm': await device.readBpm(), 'bpm_range': [minBpm, maxBpm]},
        ),
        McpTool(
          name: 'set_bpm',
          description: 'Set the global tempo (delays and modulation synced to tempo follow it). Live; global, '
              'not saved with a preset.',
          inputSchema: {
            'type': 'object',
            'properties': {'bpm': {'type': 'integer', 'minimum': minBpm, 'maximum': maxBpm}},
            'required': ['bpm'],
          },
          handler: (args) async {
            final bpm = args['bpm'];
            if (bpm is! num || bpm != bpm.roundToDouble()) throw ToolInputError('"bpm" must be a whole number');
            await _device(() => device.setBpm(bpm.toInt()));
            return {'bpm': await device.readBpm()};
          },
        ),
        McpTool(
          name: 'list_block_types',
          description: 'List the algorithms available in a module (or search all modules) with the real gear '
              'each one is modelled on. Use it to find e.g. the Big Muff or the Ampeg SVT model.',
          inputSchema: {
            'type': 'object',
            'properties': {
              'module': _moduleSchema,
              'query': {'type': 'string', 'description': 'Text to search in names and real-gear references'},
            },
          },
          handler: (args) async {
            final module = args['module'] is String ? (args['module'] as String).toUpperCase() : null;
            final query = args['query'] as String?;
            final list = query != null && query.isNotEmpty
                ? catalog.search(query, module: module)
                : (module != null ? catalog.inModule(module) : catalog.algorithms.where((a) => a.name.isNotEmpty).toList());
            return {'count': list.length, 'algorithms': [for (final a in list) a.toSummary()]};
          },
        ),
        McpTool(
          name: 'get_block_guide',
          description: 'Everything about one algorithm: description, real gear, and every parameter with its '
              'range, default and options. Call before setting parameters you have not used yet.',
          inputSchema: {
            'type': 'object',
            'properties': {'module': _moduleSchema, 'algorithm': {'type': 'string'}},
            'required': ['module', 'algorithm'],
          },
          handler: (args) async {
            final module = _module(args);
            final alg = catalog.find(module, _str(args, 'algorithm'));
            if (alg == null) throw ToolInputError('no such algorithm in $module; use list_block_types');
            return alg.toJson();
          },
        ),
        McpTool(
          name: 'list_recipes',
          description: 'List the ready-made tone recipes (famous players and styles). Each is a starting point '
              'with sources; status "draft" means nobody has tuned it on a real pedal yet.',
          inputSchema: {
            'type': 'object',
            'properties': {
              'instrument': {'type': 'string', 'enum': ['guitar', 'bass']},
              'query': {'type': 'string', 'description': 'Player, band, song or style'},
            },
          },
          handler: (args) async {
            final found = library.search(query: args['query'] as String?, instrument: args['instrument'] as String?);
            return {'count': found.length, 'recipes': [for (final r in found) r.toSummary()]};
          },
        ),
        McpTool(
          name: 'get_tone_recipe',
          description: 'The full recipe: idea, the real rig with sources, the Ampero chain with values, the '
              'confidence note and questions worth asking the player. Read it before apply_recipe.',
          inputSchema: {
            'type': 'object',
            'properties': {'id': {'type': 'string'}},
            'required': ['id'],
          },
          handler: (args) async {
            final r = library.byId(_str(args, 'id'));
            if (r == null) throw ToolInputError('no recipe with that id; use list_recipes');
            return r.json;
          },
        ),
        McpTool(
          name: 'apply_recipe',
          description: 'Load a recipe into the open preset, live: sets each listed module to its algorithm and '
              'values and turns off the modules the recipe does not use. Nothing is saved. '
              'variant "captures" uses the recipe\'s NAM captures and IRs instead of the built-in blocks they '
              'replace (the player must have loaded them into those slots) and adds the measured EQ correction '
              'for the extra low end that NAM conversion in Ampero Editor introduces.',
          inputSchema: {
            'type': 'object',
            'properties': {
              'id': {'type': 'string'},
              'variant': {'type': 'string', 'enum': ['built_in', 'captures'], 'default': 'built_in'},
            },
            'required': ['id'],
          },
          handler: (args) async {
            final r = library.byId(_str(args, 'id'));
            if (r == null) throw ToolInputError('no recipe with that id; use list_recipes');
            final problems = r.validate(catalog);
            if (problems.isNotEmpty) throw ToolInputError('recipe does not match this catalog: ${problems.join("; ")}');
            final variant = (args['variant'] as String?) ?? 'built_in';
            if (variant != 'built_in' && variant != 'captures') {
              throw ToolInputError('"variant" must be built_in or captures');
            }
            CaptureVariant? captures;
            if (variant == 'captures') {
              if (r.captures.isEmpty) throw ToolInputError('this recipe has no captures; use variant built_in');
              captures = buildCaptureVariant(r, compensation);
            }
            final chain = captures?.chain ?? r.chain;
            late final List<String> used;
            await _device(() async => used = await applyChain(device, chain));
            return {
              'applied': r.id,
              'variant': variant,
              'unsaved': true,
              'modules_set': used.toList(),
              'confidence': r.confidence,
              if (captures != null) 'nam_correction': captures.toReport(),
              'ask_the_player': r.json['ask'] ?? const [],
            };
          },
        ),
        McpTool(
          name: 'select_algorithm',
          description: 'Put a different algorithm in a module slot (e.g. AMP -> "Ampage Classic"). Its parameters '
              'start at their defaults. Live, unsaved.',
          inputSchema: {
            'type': 'object',
            'properties': {'module': _moduleSchema, 'algorithm': {'type': 'string'}},
            'required': ['module', 'algorithm'],
          },
          handler: (args) async {
            final module = _module(args);
            await _device(() => device.selectAlgorithm(module, _str(args, 'algorithm')));
            return (await device.readCurrentPreset()).blocks[module]!.toJson();
          },
        ),
        McpTool(
          name: 'set_parameter',
          description: 'Set one parameter of the algorithm in a module. Knobs take a number in the range from '
              'get_block_guide (usually 0-100), switches 0/1, menus the option label. Live, unsaved.',
          inputSchema: {
            'type': 'object',
            'properties': {
              'module': _moduleSchema,
              'parameter': {'type': 'string'},
              'value': {'type': ['number', 'string', 'boolean']},
            },
            'required': ['module', 'parameter', 'value'],
          },
          handler: (args) async {
            final module = _module(args);
            final value = args['value'];
            if (value == null) throw ToolInputError('"value" is required');
            await _device(() => device.setParameter(module, _str(args, 'parameter'), value as Object));
            return (await device.readCurrentPreset()).blocks[module]!.toJson();
          },
        ),
        McpTool(
          name: 'set_block_enabled',
          description: 'Turn a module on or off. Live, unsaved.',
          inputSchema: {
            'type': 'object',
            'properties': {'module': _moduleSchema, 'enabled': {'type': 'boolean'}},
            'required': ['module', 'enabled'],
          },
          handler: (args) async {
            final module = _module(args);
            final enabled = args['enabled'];
            if (enabled is! bool) throw ToolInputError('"enabled" must be true or false');
            await _device(() => device.setBlockEnabled(module, enabled));
            return {'module': module, 'enabled': enabled};
          },
        ),
        McpTool(
          name: 'rename_preset',
          description: 'Rename the open preset. Live, unsaved.',
          inputSchema: {
            'type': 'object',
            'properties': {'name': {'type': 'string', 'maxLength': 16}},
            'required': ['name'],
          },
          handler: (args) async {
            await _device(() => device.renamePreset(_str(args, 'name')));
            return {'name': args['name']};
          },
        ),
        McpTool(
          name: 'save_preset',
          description: 'Ask to save the open preset to its slot. This does NOT save yet: a 4-digit code appears '
              'on the player\'s screen. Ask the player for it, then call confirm_save with it.',
          inputSchema: {'type': 'object', 'properties': {}},
          handler: (_) async {
            final preset = await device.readCurrentPreset();
            saveGate.request(preset.name);
            return {
              'status': 'pending',
              'message': 'Ask the player to read the 4-digit code shown by the Ampero app/server and call confirm_save.',
            };
          },
        ),
        McpTool(
          name: 'confirm_save',
          description: 'Finish a save started by save_preset, with the code the player read to you. Never guess '
              'the code.',
          inputSchema: {
            'type': 'object',
            'properties': {'code': {'type': 'string'}},
            'required': ['code'],
          },
          handler: (args) async {
            if (!saveGate.pending) throw ToolInputError('no save is pending; call save_preset first');
            if (!saveGate.confirm(_str(args, 'code'))) {
              throw ToolInputError(saveGate.pending
                  ? 'wrong code; ask the player again'
                  : 'wrong code too many times: the save request was dropped. Ask the player, then save_preset again');
            }
            await device.savePreset();
            return {'saved': true};
          },
        ),
      ];
}
