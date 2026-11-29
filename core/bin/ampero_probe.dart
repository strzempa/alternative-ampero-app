// First contact with the pedal, read-only. Lists MIDI ports, opens the Ampero, sends the
// handshake read (0x500) with each candidate model tag (P2: '2', 'P' or 'd'), then reads the
// signal chain (0x2060D) with the tag that answered. Prints and saves everything received.
// Never writes: no --allow-writes is passed to the helper, and SafetyGuard allows only these reads.
//
//   dart run bin/ampero_probe.dart [--helper PATH] [--name Ampero] [--tag 2|P|d|all] [--out FILE]

import 'dart:convert';
import 'dart:io';

import 'package:ampero_core/ampero_core.dart';

Future<void> main(List<String> argv) async {
  String? arg(String name, [String? fallback]) {
    final i = argv.indexOf(name);
    return i >= 0 && i + 1 < argv.length ? argv[i + 1] : fallback;
  }

  if (argv.contains('--help')) {
    stdout.writeln('usage: ampero_probe [--helper PATH] [--name Ampero] [--tag 2|P|d|all] [--out FILE]');
    return;
  }
  const built = '../helper/ampero-midi/.build/release/ampero-midi';
  final helper = arg('--helper', File(built).existsSync() ? built : 'ampero-midi')!;
  final stamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
  final out = arg('--out', 'probe-$stamp.json')!;
  final tagArg = arg('--tag', 'all')!;
  final tags = tagArg == 'all' ? ['2', 'P', 'd'] : [tagArg];

  final midi = await MidiHelperTransport.start(executable: helper, logPath: out.replaceAll('.json', '.log'));
  try {
    final report = await probeAmpero(midi, portName: arg('--name', 'Ampero')!, tags: tags, log: stdout.writeln);
    if (report['error'] != null) exitCode = 1;
    File(out).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(report));
    stdout.writeln('\nsaved $out (send it over: it decides P2 and starts P3)');
  } finally {
    await midi.close();
  }
}
