// Live edits on the pedal, one command per argument, then the open preset is read back.
// Nothing is saved unless "save" is given; saving is allowed to every user slot, and only after
// "select" in the same run.
//
//   dart run bin/ampero_edit.dart "select P07-1" "on FX1" "set DLY Time 600"
//
// Commands: select Pxx-y | on MODULE | off MODULE | set MODULE PARAM VALUE | algo MODULE NAME
//           | tempo BPM | save
// [--helper PATH] [--catalog FILE|DIR] before the commands.

import 'dart:io';

import 'package:ampero_core/ampero_core.dart';

/// Every user slot (the player released P01-1 on 2026-11-29).
final writable = {for (var i = 0; i < MidiAmperoDevice.slotCount; i++) i};

Future<void> main(List<String> argv) async {
  final args = List.of(argv);
  String? opt(String name) {
    final i = args.indexOf(name);
    if (i < 0 || i + 1 >= args.length) return null;
    final v = args[i + 1];
    args.removeRange(i, i + 2);
    return v;
  }

  const built = '../helper/ampero-midi/.build/release/ampero-midi';
  final helper = opt('--helper') ?? (File(built).existsSync() ? built : 'ampero-midi');
  final catalog = loadCatalog(opt('--catalog'));
  if (catalog == null) {
    stderr.writeln('No catalog: install Ampero Editor in /Applications or pass --catalog');
    exitCode = 1;
    return;
  }
  if (args.isEmpty) {
    stderr.writeln('usage: ampero_edit "select P07-1" "on FX1" "set DLY Time 600" ... ("save" to any user slot)');
    exitCode = 64;
    return;
  }

  final midi = await MidiHelperTransport.start(executable: helper, allowWrites: true, guard: SafetyGuard.liveEditing());
  try {
    await midi.open();
    final device = MidiAmperoDevice(midi, catalog, writableSlots: writable, protectedSlots: const {});
    await device.connect();
    for (final command in args) {
      final w = command.trim().split(RegExp(r'\s+'));
      stdout.writeln('> $command');
      switch (w.first.toLowerCase()) {
        case 'select':
          await device.selectPreset(parseSlot(w[1]));
        case 'on' || 'off':
          await device.setBlockEnabled(w[1].toUpperCase(), w.first.toLowerCase() == 'on');
        case 'set':
          final raw = w.sublist(3).join(' ');
          await device.setParameter(w[1].toUpperCase(), w[2], num.tryParse(raw) ?? raw);
        case 'algo':
          await device.selectAlgorithm(w[1].toUpperCase(), w.sublist(2).join(' '));
        case 'tempo':
          await device.setBpm(int.parse(w[1]));
        case 'save':
          await device.savePreset();
        default:
          throw ArgumentError('unknown command "${w.first}"');
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    printPreset(await device.readCurrentPreset(refresh: true), device.lastBlob!);
  } on Object catch (e) {
    stderr.writeln('error: $e');
    exitCode = 1;
  } finally {
    await midi.close();
  }
}

/// "P07-1" -> 18.
int parseSlot(String s) {
  final m = RegExp(r'^P?(\d{1,2})-([123])$', caseSensitive: false).firstMatch(s.trim());
  if (m == null) throw ArgumentError('preset like P07-1, got "$s"');
  final slot = (int.parse(m.group(1)!) - 1) * 3 + int.parse(m.group(2)!) - 1;
  if (slot < 0 || slot >= MidiAmperoDevice.slotCount) throw ArgumentError('no preset $s');
  return slot;
}

AmperoCatalog? loadCatalog(String? path) {
  if (path != null && File(path).existsSync()) return AmperoCatalog.load(path);
  final dir = path != null ? Directory(path) : findAmperoEditorData();
  if (dir == null || !dir.existsSync()) return null;
  return AmperoCatalog.fromJson(extractCatalogFromDir(dir));
}

void printPreset(PresetState p, PresetBlob blob) {
  stdout.writeln('\n"${p.name}"  tempo ${blob.tempo}  volume ${blob.patchVolume}  order ${blob.order}');
  for (final m in amperoModules) {
    final b = p.blocks[m]!;
    final values = b.values.entries.take(6).map((e) => '${e.key} ${e.value}').join(', ');
    stdout.writeln('${m.padRight(4)} ${b.enabled ? 'on ' : 'off'}  ${b.algorithm.padRight(18)} $values');
  }
}
