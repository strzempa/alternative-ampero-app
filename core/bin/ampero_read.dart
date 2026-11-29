// Reads presets from the pedal and changes nothing: SafetyGuard.readOnly() lets through only the
// read requests and the acknowledgements the pedal waits for (docs/PROTOCOL.md §12).
//
//   dart run bin/ampero_read.dart                 the open preset
//   dart run bin/ampero_read.dart --list          names of all user presets
//   [--helper PATH] [--catalog FILE|DIR] [--out DIR]
//
// Each read is saved as JSON with the raw 460 bytes, to compare reads later.

import 'dart:convert';
import 'dart:io';

import 'package:ampero_core/ampero_core.dart';

Future<void> main(List<String> argv) async {
  String? arg(String name, [String? fallback]) {
    final i = argv.indexOf(name);
    return i >= 0 && i + 1 < argv.length ? argv[i + 1] : fallback;
  }

  const built = '../helper/ampero-midi/.build/release/ampero-midi';
  final helper = arg('--helper', File(built).existsSync() ? built : 'ampero-midi')!;
  final catalog = _catalog(arg('--catalog'));
  if (catalog == null) {
    stderr.writeln('No catalog: install Ampero Editor in /Applications or pass --catalog');
    exitCode = 1;
    return;
  }
  final outDir = Directory(arg('--out', '../../reads')!)..createSync(recursive: true);

  // --allow-writes only so the helper passes the acknowledgements; the Dart guard limits them.
  final midi = await MidiHelperTransport.start(executable: helper, allowWrites: true, guard: SafetyGuard.readOnly());
  try {
    final port = await midi.open();
    stdout.writeln('port: ${port['source']}');
    final device = MidiAmperoDevice(midi, catalog);
    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;

    if (argv.contains('--list')) {
      final names = await device.listPresets();
      for (var i = 0; i < names.length; i++) {
        stdout.writeln('${slotLabel(i)}  ${names[i]}');
      }
      return;
    }

    await device.connect();
    final p = await device.readCurrentPreset();
    final blob = device.lastBlob!;
    stdout.writeln('\n"${p.name}"  tempo ${blob.tempo}  volume ${blob.patchVolume}  order ${blob.order}');
    for (var k = 0; k < amperoModules.length; k++) {
      final m = amperoModules[k];
      final b = p.blocks[m]!;
      final values = b.values.entries.take(6).map((e) => '${e.key} ${e.value}').join(', ');
      stdout.writeln('${m.padRight(4)} ${b.enabled ? 'on ' : 'off'}  ${b.algorithm.padRight(18)} $values');
    }
    final file = File('${outDir.path}/open-$stamp.json');
    file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert({
      'preset': p.toJson(),
      'bytes': blob.bytes,
    }));
    stdout.writeln('\nsaved ${file.absolute.path}');
  } on Object catch (e) {
    stderr.writeln('error: $e');
    exitCode = 1;
  } finally {
    await midi.close();
  }
}

AmperoCatalog? _catalog(String? path) {
  if (path != null && File(path).existsSync()) return AmperoCatalog.load(path);
  final dir = path != null ? Directory(path) : findAmperoEditorData();
  if (dir == null || !dir.existsSync()) return null;
  return AmperoCatalog.fromJson(extractCatalogFromDir(dir));
}
