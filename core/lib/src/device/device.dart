// What the MCP tools and the app talk to. A mock today; MidiAmperoDevice after the protocol
// is confirmed (docs/ROADMAP.md 0.1).

import 'dart:async';

import '../catalog/catalog.dart';

class BlockState {
  BlockState({required this.algorithm, required this.enabled, required this.values});

  String algorithm;
  bool enabled;
  final Map<String, Object> values;

  BlockState copy() => BlockState(algorithm: algorithm, enabled: enabled, values: Map.of(values));

  factory BlockState.fromJson(Map<String, dynamic> j) => BlockState(
        algorithm: j['algorithm'] as String,
        enabled: j['enabled'] as bool? ?? true,
        values: {for (final e in ((j['values'] as Map<String, dynamic>?) ?? const {}).entries) e.key: e.value as Object},
      );

  Map<String, Object?> toJson() => {'algorithm': algorithm, 'enabled': enabled, 'values': values};
}

class PresetState {
  PresetState({required this.name, required this.blocks, this.slot = 0, this.unsaved = false});

  String name;
  final Map<String, BlockState> blocks;

  /// Preset slot on the pedal, 0-based.
  int slot;

  /// Edited since it was loaded or saved.
  bool unsaved;

  PresetState copy() => PresetState(
        name: name,
        blocks: {for (final e in blocks.entries) e.key: e.value.copy()},
        slot: slot,
        unsaved: unsaved,
      );

  /// Reads [toJson] output (slot 1-based there) or a preset file without a slot.
  factory PresetState.fromJson(Map<String, dynamic> j) => PresetState(
        name: j['name'] as String? ?? 'Imported',
        slot: ((j['slot'] as num?)?.toInt() ?? 1) - 1,
        unsaved: j['unsaved_changes'] as bool? ?? false,
        blocks: {
          for (final e in ((j['blocks'] as Map<String, dynamic>?) ?? const {}).entries)
            e.key: BlockState.fromJson(e.value as Map<String, dynamic>),
        },
      );

  Map<String, Object?> toJson() => {
        'slot': slot + 1,
        'name': name,
        'unsaved_changes': unsaved,
        'blocks': {for (final m in amperoModules) if (blocks[m] != null) m: blocks[m]!.toJson()},
      };
}

abstract interface class AmperoDevice {
  /// Human-readable description, e.g. "mock pedal" or the MIDI port name.
  String get description;

  /// Fires after anything changes the pedal's state (an app edit, an MCP tool, the pedal itself).
  Stream<void> get changes;

  Future<PresetState> readCurrentPreset();
  Future<void> selectAlgorithm(String module, String algorithm);
  Future<void> setParameter(String module, String parameter, Object value);
  Future<void> setBlockEnabled(String module, bool enabled);
  Future<void> renamePreset(String name);

  /// Names of every preset slot, in order.
  Future<List<String>> listPresets();

  /// Opens another slot. Unsaved edits of the open preset are dropped, as on the pedal.
  Future<void> selectPreset(int slot);

  /// Writes the open preset to its slot. Callers must get the player's confirmation first.
  Future<void> savePreset();

  /// Global tempo in BPM (Ampero ID 0x20020, docs/PROTOCOL.md).
  Future<int> readBpm();
  Future<void> setBpm(int bpm);
}

/// Tempo range accepted by the tools and the app (the pedal's own limits are unconfirmed).
const int minBpm = 40;
const int maxBpm = 300;

/// In-memory pedal for development, tests and the app's demo mode. Validates everything
/// against the catalog, exactly as the real device layer will.
class MockAmperoDevice implements AmperoDevice {
  /// [initialSlots]: presets kept from an earlier run (the app's demo memory).
  MockAmperoDevice(this.catalog, {int slots = 50, List<PresetState>? initialSlots})
      : _slots = [
          for (var i = 0; i < slots; i++)
            if (initialSlots != null && i < initialSlots.length) (initialSlots[i].copy()..slot = i) else _initial(catalog, i),
        ] {
    _preset = _slots.first.copy();
  }

  int _bpm = 120;

  /// Every slot as saved (not the open preset's unsaved edits).
  List<PresetState> get savedSlots => [for (final p in _slots) p.copy()];

  final AmperoCatalog catalog;
  final List<PresetState> _slots;
  late PresetState _preset;
  final List<String> log = [];
  int saves = 0;
  final _changes = StreamController<void>.broadcast(sync: true);

  @override
  String get description => 'mock pedal (nothing is sent to a real Ampero)';

  @override
  Stream<void> get changes => _changes.stream;

  void _changed({bool edit = true}) {
    if (edit) _preset.unsaved = true;
    _changes.add(null);
  }

  static PresetState _initial(AmperoCatalog catalog, int slot) {
    final blocks = <String, BlockState>{};
    for (final module in amperoModules) {
      final algs = catalog.inModule(module);
      if (algs.isEmpty) continue;
      blocks[module] = _fresh(algs.first, enabled: module == 'AMP' || module == 'CAB');
    }
    return PresetState(name: slot == 0 ? 'Mock preset' : 'Empty', blocks: blocks, slot: slot);
  }

  static BlockState _fresh(AlgorithmDef alg, {required bool enabled}) => BlockState(
        algorithm: alg.name,
        enabled: enabled,
        values: {for (final p in alg.params) p.name: p.initialValue},
      );

  AlgorithmDef _algorithmOf(String module) {
    final block = _preset.blocks[module];
    if (block == null) throw ArgumentError('unknown module "$module"');
    return catalog.find(module, block.algorithm)!;
  }

  @override
  Future<PresetState> readCurrentPreset() async => _preset;

  @override
  Future<void> selectAlgorithm(String module, String algorithm) async {
    final alg = catalog.find(module, algorithm);
    if (alg == null) throw ArgumentError('"$algorithm" is not available in $module');
    final wasEnabled = _preset.blocks[module]?.enabled ?? true;
    _preset.blocks[module] = _fresh(alg, enabled: wasEnabled);
    log.add('select $module=${alg.name}');
    _changed();
  }

  @override
  Future<void> setParameter(String module, String parameter, Object value) async {
    final alg = _algorithmOf(module);
    final p = alg.param(parameter);
    if (p == null) {
      throw ArgumentError('${alg.name} has no "$parameter" (has: ${alg.params.map((p) => p.name).join(", ")})');
    }
    _preset.blocks[module]!.values[p.name] = p.normalise(value);
    log.add('set $module.${p.name}=$value');
    _changed();
  }

  @override
  Future<void> setBlockEnabled(String module, bool enabled) async {
    final block = _preset.blocks[module];
    if (block == null) throw ArgumentError('unknown module "$module"');
    block.enabled = enabled;
    log.add('enable $module=$enabled');
    _changed();
  }

  @override
  Future<void> renamePreset(String name) async {
    _preset.name = name;
    log.add('rename $name');
    _changed();
  }

  @override
  Future<void> savePreset() async {
    saves++;
    _preset.unsaved = false;
    _slots[_preset.slot] = _preset.copy();
    log.add('save ${_preset.slot + 1}');
    _changed(edit: false);
  }

  @override
  Future<int> readBpm() async => _bpm;

  @override
  Future<void> setBpm(int bpm) async {
    if (bpm < minBpm || bpm > maxBpm) throw ArgumentError('BPM must be $minBpm-$maxBpm');
    _bpm = bpm;
    log.add('bpm $bpm');
    _changed(edit: false);
  }

  @override
  Future<List<String>> listPresets() async => [for (final p in _slots) p.name];

  @override
  Future<void> selectPreset(int slot) async {
    if (slot < 0 || slot >= _slots.length) throw ArgumentError('slot must be 1-${_slots.length}');
    _preset = _slots[slot].copy()..unsaved = false;
    log.add('select preset ${slot + 1}');
    _changed(edit: false);
  }
}
