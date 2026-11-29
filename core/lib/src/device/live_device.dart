// The real pedal over USB MIDI (docs/PROTOCOL.md §8-§12). Everything sent here was seen in
// captures of the official editor; SafetyGuard.liveEditing() refuses anything else.

import 'dart:async';

import '../catalog/catalog.dart';
import '../protocol/commands.dart';
import '../protocol/frame.dart';
import '../protocol/messages.dart';
import 'device.dart';
import 'midi_helper.dart';

class AmperoDeviceException implements Exception {
  AmperoDeviceException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Ids of one read sequence: the pedal sends a header, five chunks and an end frame, and each
/// header and chunk must be acknowledged (§12).
class _ReadIds {
  const _ReadIds(this.request, this.header, this.headerAck, this.chunk, this.chunkAck, this.end);
  final int request, header, headerAck, chunk, chunkAck, end;
}

const _openIds = _ReadIds(AmperoIds.openRead, AmperoIds.openHeader, AmperoIds.openHeaderAck, AmperoIds.openChunk,
    AmperoIds.openChunkAck, AmperoIds.openEnd);
const _storedIds = _ReadIds(AmperoIds.presetRead, AmperoIds.presetHeader, AmperoIds.presetHeaderAck,
    AmperoIds.presetChunk, AmperoIds.presetChunkAck, AmperoIds.presetEnd);

/// User bank only: P01-1 … P33-3 are slots 0-98 (Program Change 0-98 after Bank Select 1).
class MidiAmperoDevice implements AmperoDevice {
  /// [midi] must use SafetyGuard.liveEditing(). Saving is refused except to [writableSlots]
  /// (0-based), and never to [protectedSlots].
  MidiAmperoDevice(this.midi, this.catalog,
      {this.writableSlots = const {}, this.protectedSlots = const {0}, this.timeout = const Duration(seconds: 5)}) {
    midi.codec = AmperoFrameCodec(modelTag: '2');
  }

  static const userBank = 1;

  static String label(int slot) => slotLabel(slot);
  static const slotCount = 99;

  final MidiHelperTransport midi;
  final AmperoCatalog catalog;
  final Set<int> writableSlots;
  final Set<int> protectedSlots;
  final Duration timeout;
  final _changes = StreamController<void>.broadcast();

  PresetState? _preset;
  PresetBlob? _blob;
  int _slot = -1;

  /// True once this session has selected the slot itself; saving needs it.
  bool _slotSelected = false;
  int _bpm = 120;
  List<String>? _names;

  /// The raw dump of the open preset, for diagnostics.
  PresetBlob? get lastBlob => _blob;

  @override
  String get description => 'Ampero Mini · USB';

  @override
  Stream<void> get changes => _changes.stream;

  /// Handshake (0x500 -> 01 05), then reads the open preset.
  Future<void> connect() async {
    final got = await midi.request(AmperoCommand.read, AmperoIds.handshake, window: const Duration(milliseconds: 500));
    if (!got.any((m) => m.frame?.id == AmperoIds.handshake)) {
      throw AmperoDeviceException('the pedal did not answer the handshake');
    }
    await readCurrentPreset(refresh: true);
  }

  /// Whether saving knows its slot from this session (a selection or [confirmSlot]).
  bool get slotSelected => _slotSelected;

  /// The player confirmed which slot the open preset is (e.g. the one guessed from its name).
  void confirmSlot(int slot) {
    if (slot < 0 || slot >= slotCount) throw ArgumentError('slot must be 1-$slotCount');
    _slot = slot;
    _slotSelected = true;
    _preset?.slot = slot;
  }

  /// After [listPresets]: shows the open preset at the slot with the same name, when exactly one
  /// has it. Only for display: saving still needs [selectPreset] in this session.
  void guessSlotFromNames() {
    final names = _names, p = _preset;
    if (names == null || p == null || _slotSelected) return;
    final hits = [for (var i = 0; i < names.length; i++) if (names[i] == p.name) i];
    if (hits.length == 1) {
      _slot = hits.single;
      p.slot = _slot;
      _changes.add(null);
    }
  }

  Future<List<int>> _read(_ReadIds ids, List<int> data) async {
    final parts = <int, List<int>>{};
    final done = Completer<void>();
    final acks = <Future<void>>[];
    final sub = midi.incoming.listen((m) {
      final f = m.frame;
      if (f == null || done.isCompleted) return;
      final d = f.data;
      if (f.id == ids.header && d.length >= 2) {
        acks.add(midi.send(AmperoCommand.write, ids.headerAck, data: [d[0], d[1], 1]));
      } else if (f.id == ids.chunk && d.length > 4) {
        parts[d[3]] = fromNibbles(d.sublist(4));
        acks.add(midi.send(AmperoCommand.write, ids.chunkAck, data: [d[0], d[1], d[2], d[3], 1]));
      } else if (f.id == ids.end) {
        done.complete();
      }
    });
    try {
      await midi.send(AmperoCommand.read, ids.request, data: data);
      await done.future.timeout(timeout,
          onTimeout: () => throw AmperoDeviceException('the pedal stopped sending the preset (${parts.length}/5 parts)'));
      await Future.wait(acks);
    } finally {
      await sub.cancel();
    }
    if (!const [0, 1, 2, 3, 4].every(parts.containsKey)) {
      throw AmperoDeviceException('incomplete preset: parts ${parts.keys.toList()..sort()}');
    }
    final blob = [for (var i = 0; i < 5; i++) ...parts[i]!];
    if (blob.length < 428) throw AmperoDeviceException('preset too short (${blob.length} bytes)');
    return blob;
  }

  @override
  Future<PresetState> readCurrentPreset({bool refresh = false}) async {
    if (_preset != null && !refresh) return _preset!;
    final blob = PresetBlob(await _read(_openIds, const [0, 0]));
    final previous = _preset;
    _blob = blob;
    _bpm = blob.tempo;
    _preset = blob.toPreset(catalog, slot: _slot < 0 ? 0 : _slot)
      ..unsaved = previous?.unsaved ?? false;
    _changes.add(null);
    return _preset!;
  }

  PresetState get _open {
    final p = _preset;
    if (p == null) throw AmperoDeviceException('no preset read yet: connect first');
    return p;
  }

  Future<void> _edited() async {
    _open.unsaved = true;
    _changes.add(null);
  }

  @override
  Future<void> selectAlgorithm(String module, String algorithm) async {
    final alg = catalog.find(module, algorithm);
    if (alg == null) throw ArgumentError('"$algorithm" is not available in $module');
    await midi.sendMessage(AmperoMessages.setAlgorithm(module, alg));
    // the pedal loads the model's own defaults: read them back
    final unsaved = _open.unsaved;
    await readCurrentPreset(refresh: true);
    _open.unsaved = unsaved;
    await _edited();
  }

  @override
  Future<void> setParameter(String module, String parameter, Object value) async {
    final block = _open.blocks[module];
    if (block == null) throw ArgumentError('unknown module "$module"');
    final alg = catalog.find(module, block.algorithm);
    if (alg == null) throw AmperoDeviceException('$module: "${block.algorithm}" is not in the catalog');
    final index = alg.params.indexWhere((p) => p.name.toLowerCase() == parameter.toLowerCase());
    if (index < 0) {
      throw ArgumentError('${alg.name} has no "$parameter" (has: ${alg.params.map((p) => p.name).join(", ")})');
    }
    final p = alg.params[index];
    final v = p.normalise(value);
    final raw = switch (p.kind) {
      ParamKind.menu => p.options.indexOf(v as String),
      ParamKind.switch_ => (v as num).toInt(),
      _ => p.toRaw(v as num).toInt(),
    };
    await midi.sendMessage(AmperoMessages.setParameter(module, alg, index, raw));
    block.values[p.name] = v;
    await _edited();
  }

  @override
  Future<void> setBlockEnabled(String module, bool enabled) async {
    final block = _open.blocks[module];
    if (block == null) throw ArgumentError('unknown module "$module"');
    await midi.sendMessage(AmperoMessages.moduleOnOff(module, enabled));
    block.enabled = enabled;
    await _edited();
  }

  /// Only in the app: the pedal gets the name with [savePreset] (the editor sends the rename
  /// frame together with save, and it names a stored slot).
  @override
  Future<void> renamePreset(String name) async {
    _open.name = name;
    await _edited();
  }

  /// Reads the name of every user preset (one read per slot, a few seconds in all).
  @override
  Future<List<String>> listPresets({bool refresh = false}) async {
    if (_names != null && !refresh) return List.of(_names!);
    final names = <String>[];
    for (var p = 0; p < slotCount; p++) {
      names.add(PresetBlob(await _read(_storedIds, [userBank, p])).name);
    }
    _names = names;
    return List.of(names);
  }

  @override
  Future<void> selectPreset(int slot) async {
    if (slot < 0 || slot >= slotCount) throw ArgumentError('slot must be 1-$slotCount');
    for (final m in AmperoMessages.selectPreset(userBank, slot)) {
      await midi.sendMessage(m);
    }
    _slot = slot;
    _slotSelected = true;
    _preset = null; // on/off and unsaved edits belong to the old preset
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final p = await readCurrentPreset(refresh: true);
    p.unsaved = false;
  }

  @override
  Future<void> savePreset() async {
    final p = _open;
    _checkWritable();
    for (final m in AmperoMessages.save(userBank, _slot, p.name)) {
      await midi.sendMessage(m);
    }
    p.unsaved = false;
    _names?[_slot] = p.name;
    _changes.add(null);
  }

  void _checkWritable() {
    if (_slot < 0 || !_slotSelected) {
      throw AmperoDeviceException('open the preset from the list first, so it is clear which slot is written');
    }
    if (protectedSlots.contains(_slot) || !writableSlots.contains(_slot)) {
      throw AmperoDeviceException('writing to ${slotLabel(_slot)} is not allowed in this session');
    }
  }

  /// Chain order as 9 module indices (0 = FX1), e.g. the default 0..8. Live, unsaved.
  Future<void> setModuleOrder(List<int> order) async {
    await midi.sendMessage(AmperoMessages.moduleOrder(order));
    await _edited();
  }

  @override
  Future<int> readBpm() async => _bpm;

  @override
  Future<void> setBpm(int bpm) async {
    if (bpm < minBpm || bpm > maxBpm) throw ArgumentError('BPM must be $minBpm-$maxBpm');
    for (final m in AmperoMessages.tempo(bpm)) {
      await midi.sendMessage(m);
    }
    _bpm = bpm;
    await _edited();
  }

  Future<void> close() => midi.close();
}

/// P01-1 for slot 0 … P33-3 for slot 98.
String slotLabel(int slot) => 'P${(slot ~/ 3 + 1).toString().padLeft(2, '0')}-${slot % 3 + 1}';
