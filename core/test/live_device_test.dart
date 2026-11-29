import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ampero_core/ampero_core.dart';
import 'package:test/test.dart';

final codec = AmperoFrameCodec(modelTag: '2');

/// 460-byte preset blob in the pedal's layout (docs/PROTOCOL.md §9).
List<int> blob(String name, Map<int, (int code, List<int> raw)> modules, {int tempo = 120, Set<int> off = const {}}) {
  final b = List<int>.filled(460, 0);
  b[3] = 50;
  for (var i = 0; i < name.length; i++) {
    b[4 + i] = name.codeUnitAt(i);
  }
  for (final e in modules.entries) {
    final o = 95 + 33 * e.key;
    b[o] = off.contains(e.key) ? 0 : 1;
    b[o + 1] = e.value.$1 >> 7;
    b[o + 2] = e.value.$1 & 0x7F;
    for (var i = 0; i < e.value.$2.length; i++) {
      b[o + 3 + 2 * i] = e.value.$2[i] >> 7;
      b[o + 4 + 2 * i] = e.value.$2[i] & 0x7F;
    }
  }
  b[395] = tempo;
  for (var i = 0; i < 9; i++) {
    b[410 + 2 * i] = i;
  }
  return b;
}

List<int> nibbles(List<int> bytes) => [for (final x in bytes) ...[x >> 4, x & 0x0F]];

/// Plays the pedal: answers 0x20A00 / 0x20800 with header, five chunks and end.
class FakePedal {
  FakePedal(this.open, {Map<int, List<int>>? stored}) : stored = stored ?? {} {
    requests.stream.listen(_onRequest);
  }

  List<int> open;
  final Map<int, List<int>> stored;
  final requests = StreamController<String>();
  final replies = StreamController<String>();
  final sent = <List<int>>[];

  void _event(int id, List<int> data) =>
      replies.add(jsonEncode({'event': 'sysex', 'hex': hex(codec.encode(AmperoCommand.write, id, data: data))}));

  void _send(int header, int chunk, int end, List<int> a, List<int> data) {
    _event(header, [a[0], a[1], 7, 0x18, 1, 0x40]);
    for (var part = 0; part < 5; part++) {
      _event(chunk, [a[0], a[1], 0, part, ...nibbles(data.sublist(92 * part, 92 * (part + 1)))]);
    }
    _event(end, [a[0], a[1], 0, 5]);
  }

  void _onRequest(String line) {
    final r = jsonDecode(line) as Map<String, dynamic>;
    replies.add(jsonEncode({'op': r['op'], 'ok': true}));
    if (r['op'] != 'send') return;
    final bytes = [for (final h in (r['hex'] as String).split(' ')) int.parse(h, radix: 16)];
    sent.add(bytes);
    if (bytes.first != 0xF0) return;
    final f = codec.decode(bytes);
    if (f.command != AmperoCommand.read) return;
    switch (f.id) {
      case AmperoIds.handshake:
        _event(AmperoIds.handshake, [1, 5]);
      case AmperoIds.openRead:
        _send(AmperoIds.openHeader, AmperoIds.openChunk, AmperoIds.openEnd, [1, 0], open);
      case AmperoIds.presetRead:
        final data = stored[f.data[1]] ?? blob('EMPTY', {});
        _send(AmperoIds.presetHeader, AmperoIds.presetChunk, AmperoIds.presetEnd, f.data, data);
    }
  }

  List<AmperoFrame> get frames => [for (final b in sent) if (b.first == 0xF0) codec.decode(b)];
  List<List<int>> get midi => [for (final b in sent) if (b.first != 0xF0) b];
}

void main() {
  final catalog = AmperoCatalog.load('${Directory.current.path}/test/fixtures/mini_catalog.json');
  final preset = blob('TEST', {
    0: (0, [25, 50]), // FX1 Comprosso
    2: (55, [40, 65, 65]), // AMP Marshell 50
    7: (2, [30, 40, 480]), // DLY Pure Eko, time raw 480 = 500 ms
  }, tempo: 200, off: {0});

  Future<(MidiAmperoDevice, FakePedal)> connect({Set<int> writable = const {}}) async {
    final pedal = FakePedal(preset);
    final midi = MidiHelperTransport.fromStreams(
        requests: pedal.requests.sink, replies: pedal.replies.stream, guard: SafetyGuard.liveEditing());
    final device = MidiAmperoDevice(midi, catalog, writableSlots: writable, timeout: const Duration(seconds: 1));
    await device.connect();
    return (device, pedal);
  }

  test('reads the open preset and acknowledges every part', () async {
    final (device, pedal) = await connect();
    final p = await device.readCurrentPreset();
    expect(p.name, 'TEST');
    expect(p.blocks['FX1']!.algorithm, 'Comprosso');
    expect(p.blocks['FX1']!.values['Sustain'], 25);
    expect(p.blocks['FX1']!.enabled, isFalse);
    expect(p.blocks['AMP']!.algorithm, 'Marshell 50');
    expect(p.blocks['AMP']!.enabled, isTrue);
    expect(p.blocks['DLY']!.values['Time'], 500);
    expect(await device.readBpm(), 200);
    final acks = pedal.frames.where((f) => f.id == AmperoIds.openChunkAck).map((f) => f.data).toList();
    expect(acks, [for (var i = 0; i < 5; i++) [1, 0, 0, i, 1]]);
    expect(pedal.frames.where((f) => f.id == AmperoIds.openHeaderAck).single.data, [1, 0, 1]);
  });

  test('live edits use the captured formats', () async {
    final (device, pedal) = await connect();
    await device.setParameter('DLY', 'Time', 500);
    final f = pedal.frames.last;
    expect(f.id, 0x10080002);
    expect(f.data, [0, 2, 2, 480 >> 7, 480 & 0x7F]);
    await device.setBlockEnabled('FX1', false);
    expect(pedal.midi.last, [0xB0, 48, 0]);
    await device.setBpm(140);
    expect(pedal.midi.sublist(pedal.midi.length - 2), [
      [0xB0, 73, 1],
      [0xB0, 74, 12],
    ]);
    expect((await device.readCurrentPreset()).unsaved, isTrue);
  });

  test('selecting a preset sends Bank Select 1 + Program Change and re-reads', () async {
    final (device, pedal) = await connect();
    await device.selectPreset(18);
    expect(pedal.midi.sublist(pedal.midi.length - 2), [
      [0xB0, 0, 1],
      [0xC0, 18],
    ]);
    expect(slotLabel(18), 'P07-1');
  });

  test('saving only to an allowed slot, never to P01-1', () async {
    final (device, pedal) = await connect(writable: {18});
    await device.selectPreset(0);
    await expectLater(device.savePreset(), throwsA(isA<AmperoDeviceException>()));
    await device.selectPreset(5);
    await expectLater(device.savePreset(), throwsA(isA<AmperoDeviceException>()));
    await device.selectPreset(18);
    final before = pedal.frames.length;
    await device.renamePreset('NEW NAME');
    expect(pedal.frames.length, before, reason: 'renaming alone sends nothing');
    await device.savePreset();
    expect(pedal.frames.last.data.sublist(2, 10), 'NEW NAME'.codeUnits);
    final save = pedal.frames.lastWhere((f) => f.id == AmperoIds.save);
    expect(save.data, [1, 18]);
    expect(pedal.frames.last.id, AmperoIds.rename);
  });

  test('lists user preset names', () async {
    final pedal = FakePedal(preset, stored: {0: blob('MY PRESET', {}), 18: blob('TEST', {})});
    final midi = MidiHelperTransport.fromStreams(
        requests: pedal.requests.sink, replies: pedal.replies.stream, guard: SafetyGuard.liveEditing());
    final device = MidiAmperoDevice(midi, catalog, timeout: const Duration(seconds: 1));
    final names = await device.listPresets();
    expect(names, hasLength(99));
    expect(names[0], 'MY PRESET');
    expect(names[18], 'TEST');
  });

  test('a slot guessed from the name is shown but cannot be saved to', () async {
    final pedal = FakePedal(preset, stored: {18: blob('TEST', {})});
    final midi = MidiHelperTransport.fromStreams(
        requests: pedal.requests.sink, replies: pedal.replies.stream, guard: SafetyGuard.liveEditing());
    final device = MidiAmperoDevice(midi, catalog, writableSlots: {18}, timeout: const Duration(seconds: 1));
    await device.connect();
    await device.listPresets();
    device.guessSlotFromNames();
    expect((await device.readCurrentPreset()).slot, 18);
    await expectLater(device.savePreset(), throwsA(isA<AmperoDeviceException>()));
    device.confirmSlot(18);
    await device.savePreset();
    expect(pedal.frames.lastWhere((f) => f.id == AmperoIds.save).data, [1, 18]);
  });

  test('the guard refuses a transport without live editing', () async {
    final pedal = FakePedal(preset);
    final midi = MidiHelperTransport.fromStreams(requests: pedal.requests.sink, replies: pedal.replies.stream);
    final device = MidiAmperoDevice(midi, catalog);
    await expectLater(device.connect(), throwsA(anything));
  });
}
