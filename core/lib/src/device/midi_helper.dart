// Talks to the pedal through the ampero-midi helper (helper/ampero-midi, CoreMIDI), which runs as
// a child process and speaks JSON lines on stdin/stdout. See docs/MIDI_HELPER.md.

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import '../protocol/commands.dart';
import '../protocol/frame.dart';
import '../protocol/messages.dart';

class MidiHelperException implements Exception {
  MidiHelperException(this.message);
  final String message;
  @override
  String toString() => 'MidiHelperException: $message';
}

/// A SysEx message from the pedal, decoded when it is an Ampero frame.
class IncomingSysex {
  IncomingSysex(this.bytes, this.millis, this.frame);
  final List<int> bytes;
  final int millis;

  /// null when the message is not an Ampero editor frame.
  final AmperoFrame? frame;
}

/// The helper built in this repository, relative to core/: the Swift one on macOS
/// (helper/ampero-midi) or the Go one on Windows (helper/ampero-midi-win, experimental).
String defaultHelperPath() {
  final candidates = Platform.isWindows
      ? ['../helper/ampero-midi-win/ampero-midi.exe', 'ampero-midi.exe']
      : ['../helper/ampero-midi/.build/release/ampero-midi'];
  for (final c in candidates) {
    if (File(c).existsSync()) return c;
  }
  return Platform.isWindows ? 'ampero-midi.exe' : 'ampero-midi';
}

class MidiHelperTransport {
  /// For tests: any line sink + line stream pair that behaves like the helper.
  MidiHelperTransport.fromStreams({
    required StreamSink<String> requests,
    required Stream<String> replies,
    AmperoFrameCodec? codec,
    SafetyGuard? guard,
    Process? process,
  })  : _requests = requests,
        codec = codec ?? AmperoFrameCodec(),
        guard = guard ?? SafetyGuard(),
        _process = process {
    _subscription = replies.listen(_onLine, onDone: _onDone);
  }

  /// Starts the helper binary. [allowWrites] is passed on to it; the [guard] still decides.
  static Future<MidiHelperTransport> start({
    String executable = 'ampero-midi',
    bool allowWrites = false,
    String? logPath,
    AmperoFrameCodec? codec,
    SafetyGuard? guard,
  }) async {
    final Process process;
    try {
      process = await Process.start(executable, [
        if (allowWrites) '--allow-writes',
        if (logPath != null) ...['--log', logPath],
      ]);
    } on ProcessException catch (e) {
      throw MidiHelperException('cannot start $executable (build it: see docs/MIDI_HELPER.md): ${e.message}');
    }
    process.stderr.transform(utf8.decoder).listen(stderr.write);
    final lines = StreamController<String>();
    process.stdin.done.ignore();
    final sink = _ProcessLineSink(process.stdin);
    process.stdout.transform(utf8.decoder).transform(const LineSplitter()).listen(lines.add, onDone: lines.close);
    return MidiHelperTransport.fromStreams(
        requests: sink, replies: lines.stream, codec: codec, guard: guard, process: process);
  }

  /// Not final: the first session tries each model tag (P2) on one connection.
  AmperoFrameCodec codec;
  final SafetyGuard guard;
  final StreamSink<String> _requests;
  final Process? _process;
  late final StreamSubscription<String> _subscription;
  final _pending = Queue<Completer<Map<String, dynamic>>>();
  final _incoming = StreamController<IncomingSysex>.broadcast();
  final _setupChanged = StreamController<void>.broadcast();
  bool _closed = false;

  /// Every SysEx message from the pedal.
  Stream<IncomingSysex> get incoming => _incoming.stream;

  /// A MIDI device was plugged in or removed.
  Stream<void> get setupChanged => _setupChanged.stream;

  void _onLine(String line) {
    if (line.trim().isEmpty) return;
    final Map<String, dynamic> msg;
    try {
      msg = jsonDecode(line) as Map<String, dynamic>;
    } on FormatException {
      return;
    }
    switch (msg['event']) {
      case 'sysex':
        final bytes = _parseHex(msg['hex'] as String);
        AmperoFrame? frame;
        try {
          frame = codec.decode(bytes);
        } on FrameFormatException {
          frame = null;
        }
        _incoming.add(IncomingSysex(bytes, (msg['t'] as num?)?.toInt() ?? 0, frame));
        return;
      case 'setup_changed':
        _setupChanged.add(null);
        return;
    }
    // A reply: the helper answers requests one by one, in order.
    if (_pending.isNotEmpty) _pending.removeFirst().complete(msg);
  }

  void _onDone() {
    _closed = true;
    while (_pending.isNotEmpty) {
      _pending.removeFirst().completeError(MidiHelperException('helper exited'));
    }
    _incoming.close();
    _setupChanged.close();
  }

  Future<Map<String, dynamic>> _call(Map<String, dynamic> request) async {
    if (_closed) throw MidiHelperException('helper is not running');
    final c = Completer<Map<String, dynamic>>();
    _pending.add(c);
    _requests.add(jsonEncode(request));
    final reply = await c.future.timeout(const Duration(seconds: 10), onTimeout: () {
      _pending.remove(c); // keep later replies matched to their requests
      throw MidiHelperException('no reply to ${request['op']}');
    });
    if (reply['ok'] != true) throw MidiHelperException('${request['op']}: ${reply['error']}');
    return reply;
  }

  /// MIDI port names, to find the pedal.
  Future<({List<String> sources, List<String> destinations})> list() async {
    final r = await _call({'op': 'list'});
    return (
      sources: [for (final s in r['sources'] as List) s as String],
      destinations: [for (final d in r['destinations'] as List) d as String],
    );
  }

  /// Opens the first source and destination whose name contains [name].
  Future<Map<String, dynamic>> open({String name = 'Ampero'}) => _call({'op': 'open', 'name': name});

  /// Sends one frame after the [guard] has allowed it.
  Future<void> send(AmperoCommand command, int id, {List<int> data = const []}) async {
    guard.check(command, id);
    await _call({'op': 'send', 'hex': hex(codec.encode(command, id, data: data))});
  }

  /// Sends Program Change or a Control Change on channel 1 after the [guard] has allowed it.
  Future<void> sendMidi(List<int> bytes) async {
    guard.checkMidi(bytes);
    await _call({'op': 'send', 'hex': hex(bytes)});
  }

  /// Sends a SysEx write or a short MIDI message built by AmperoMessages.
  Future<void> sendMessage(OutMessage m) =>
      m.isMidi ? sendMidi(m.midi!) : send(AmperoCommand.write, m.id!, data: m.data);

  /// Sends a frame and collects what the pedal sends back within [window].
  ///
  /// Replies are not matched to requests yet: how the pedal answers is exactly what the first
  /// session has to find out (docs/PROTOCOL.md §7). Everything received in the window is returned.
  Future<List<IncomingSysex>> request(AmperoCommand command, int id,
      {List<int> data = const [], Duration window = const Duration(milliseconds: 800)}) async {
    final got = <IncomingSysex>[];
    final sub = incoming.listen(got.add);
    try {
      await send(command, id, data: data);
      await Future<void>.delayed(window);
    } finally {
      await sub.cancel();
    }
    return got;
  }

  Future<void> close() async {
    if (!_closed) {
      try {
        await _call({'op': 'close'});
      } on MidiHelperException {
        // already gone
      }
    }
    await _requests.close();
    await _subscription.cancel();
    _process?.kill();
  }
}

List<int> _parseHex(String text) {
  final digits = text.replaceAll(RegExp(r'\s'), '');
  return [for (var i = 0; i + 1 < digits.length; i += 2) int.parse(digits.substring(i, i + 2), radix: 16)];
}

class _ProcessLineSink implements StreamSink<String> {
  _ProcessLineSink(this._stdin);
  final IOSink _stdin;

  @override
  void add(String line) => _stdin.writeln(line);
  @override
  void addError(Object error, [StackTrace? stackTrace]) => _stdin.addError(error, stackTrace);
  @override
  Future<void> addStream(Stream<String> stream) => stream.forEach(add);
  @override
  Future<void> close() => _stdin.close();
  @override
  Future<void> get done => _stdin.done;
}
