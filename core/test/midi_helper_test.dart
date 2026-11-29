import 'dart:async';
import 'dart:convert';

import 'package:ampero_core/ampero_core.dart';
import 'package:test/test.dart';

/// A stand-in for the ampero-midi process: answers requests, can push events.
class FakeHelper {
  final requests = StreamController<String>();
  final replies = StreamController<String>();
  final sent = <Map<String, dynamic>>[];

  FakeHelper() {
    requests.stream.listen((line) {
      final r = jsonDecode(line) as Map<String, dynamic>;
      sent.add(r);
      switch (r['op']) {
        case 'list':
          reply({'op': 'list', 'ok': true, 'sources': ['Ampero Mini'], 'destinations': ['Ampero Mini']});
        case 'open':
          reply({'op': 'open', 'ok': true, 'source': 'Ampero Mini', 'destination': 'Ampero Mini'});
        case 'send':
          reply({'op': 'send', 'ok': true});
          // the pedal answers with a frame carrying the same id
          event({'event': 'sysex', 'hex': (r['hex'] as String).replaceFirst(' 11 ', ' 12 '), 't': 5});
        default:
          reply({'op': r['op'], 'ok': true});
      }
    });
  }

  void reply(Map<String, dynamic> m) => replies.add(jsonEncode(m));
  void event(Map<String, dynamic> m) => replies.add(jsonEncode(m));
}

void main() {
  test('list, open, request: replies stay in order and frames are decoded', () async {
    final fake = FakeHelper();
    final t = MidiHelperTransport.fromStreams(requests: fake.requests.sink, replies: fake.replies.stream);
    final ports = await t.list();
    expect(ports.sources, ['Ampero Mini']);
    await t.open();
    final got = await t.request(AmperoCommand.read, AmperoIds.handshake, window: const Duration(milliseconds: 20));
    expect(got, hasLength(1));
    expect(got.single.frame!.id, AmperoIds.handshake);
    expect(fake.sent.last['hex'], startsWith('F0 21 25 7F 4D 50 2D 32 11 00 00 05 00'));
  });

  test('the safety guard runs before anything reaches the helper', () async {
    final fake = FakeHelper();
    final t = MidiHelperTransport.fromStreams(requests: fake.requests.sink, replies: fake.replies.stream);
    await expectLater(t.send(AmperoCommand.read, AmperoIds.firmwareUpdateStep), throwsA(isA<UnsafeCommandException>()));
    await expectLater(t.send(AmperoCommand.write, AmperoIds.bpm, data: [0, 120]), throwsA(isA<UnsafeCommandException>()));
    expect(fake.sent, isEmpty);
  });

  test('helper errors surface as exceptions', () async {
    final requests = StreamController<String>();
    final replies = StreamController<String>();
    requests.stream.listen((_) => replies.add(jsonEncode({'op': 'open', 'ok': false, 'error': 'no device'})));
    final t = MidiHelperTransport.fromStreams(requests: requests.sink, replies: replies.stream);
    await expectLater(t.open(), throwsA(isA<MidiHelperException>()));
  });
}
