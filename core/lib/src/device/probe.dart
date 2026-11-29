// First contact with a real pedal, read-only: shared by core/bin/ampero_probe.dart and the app's
// connection diagnostics. Lists ports, opens the Ampero, sends the handshake read (0x500) with each
// candidate model tag (P2) and, if one answers, reads the signal chain (0x2060D).

import 'dart:async';

import '../protocol/commands.dart';
import '../protocol/frame.dart';
import 'device.dart';
import 'midi_helper.dart';

/// Runs the probe; [log] gets readable lines as it goes. The returned map is what to save and send.
Future<Map<String, dynamic>> probeAmpero(
  MidiHelperTransport midi, {
  String portName = 'Ampero',
  List<String> tags = const ['2', 'P', 'd'],
  void Function(String line)? log,
}) async {
  void say(String s) => log?.call(s);
  List<Map<String, dynamic>> json(List<IncomingSysex> got) => [
        for (final m in got) {'t': m.millis, 'hex': hex(m.bytes), if (m.frame != null) 'frame': m.frame.toString()},
      ];
  void show(String what, List<IncomingSysex> got) {
    say('$what: ${got.isEmpty ? 'nothing' : '${got.length} message(s)'}');
    for (final m in got) {
      say('  ${m.millis} ms  ${hex(m.bytes)}');
    }
  }

  final report = <String, dynamic>{'started': DateTime.now().toIso8601String(), 'tags': <String, dynamic>{}};
  try {
    final ports = await midi.list();
    say('MIDI sources: ${ports.sources.isEmpty ? '(none)' : ports.sources.join(', ')}');
    say('MIDI destinations: ${ports.destinations.isEmpty ? '(none)' : ports.destinations.join(', ')}');
    report['ports'] = {'sources': ports.sources, 'destinations': ports.destinations};

    final opened = await midi.open(name: portName);
    say('opened ${opened['source']} / ${opened['destination']}');
    report['opened'] = opened;

    final unsolicited = <IncomingSysex>[];
    final sub = midi.incoming.listen(unsolicited.add);
    await Future<void>.delayed(const Duration(seconds: 1));
    await sub.cancel();
    show('unsolicited', unsolicited);
    report['unsolicited'] = json(unsolicited);

    String? answered;
    for (final tag in tags) {
      midi.codec = AmperoFrameCodec(modelTag: tag);
      final got = await midi.request(AmperoCommand.read, AmperoIds.handshake);
      show("handshake 0x500, tag '$tag'", got);
      (report['tags'] as Map<String, dynamic>)[tag] = {'handshake': json(got)};
      if (got.any((m) => m.frame != null)) answered ??= tag;
    }

    if (answered == null) {
      say('No Ampero frame came back. Keep Ampero Editor closed, check the USB cable, then record the '
          'editor with MIDI Monitor (docs/CAPTURE_SESSION.md).');
    } else {
      say('The pedal answers to MP-$answered (P2). Reading the signal chain...');
      midi.codec = AmperoFrameCodec(modelTag: answered);
      final chain = await midi.request(AmperoCommand.read, AmperoIds.readSignalChain,
          window: const Duration(milliseconds: 1500));
      show('signal chain 0x2060D', chain);
      report['answered_tag'] = answered;
      report['signal_chain'] = json(chain);
    }
  } on MidiHelperException catch (e) {
    say('error: ${e.message}');
    report['error'] = e.message;
  }
  return report;
}

// MidiAmperoDevice lives in live_device.dart.
