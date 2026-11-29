// SysEx frames of the Ampero editor protocol (docs/PROTOCOL.md §2).
//
//   F0 | 21 25 7F | 'M' 'P' '-' tag | cmd | id (4 bytes, big-endian) | data... | F7
//
// Everything between F0 and F7 must be 7-bit. Hypothesis P1 in docs/DECISIONS.md:
// confirmed only by static analysis so far.

/// Command byte at offset 7 of the payload.
enum AmperoCommand {
  /// Request / read (`0x11`).
  read(0x11),

  /// Set / write (`0x12`).
  write(0x12);

  const AmperoCommand(this.code);
  final int code;

  static AmperoCommand? fromCode(int code) {
    for (final c in values) {
      if (c.code == code) return c;
    }
    return null;
  }
}

/// One decoded frame.
class AmperoFrame {
  const AmperoFrame({required this.modelTag, required this.command, required this.id, this.data = const []});

  /// The fourth byte of "MP-x": `'2'`, `'P'` or `'d'` (P2: which one is the Mini is still open).
  final String modelTag;
  final AmperoCommand command;
  final int id;
  final List<int> data;

  @override
  String toString() =>
      'AmperoFrame(MP-$modelTag, ${command.name}, 0x${id.toRadixString(16)}, data: ${hex(data)})';
}

class FrameFormatException implements Exception {
  FrameFormatException(this.message);
  final String message;
  @override
  String toString() => 'FrameFormatException: $message';
}

/// Builds and parses frames. Pure Dart, no I/O.
class AmperoFrameCodec {
  AmperoFrameCodec({this.modelTag = '2'}) {
    if (modelTag.length != 1 || modelTag.codeUnitAt(0) > 0x7F) {
      throw ArgumentError.value(modelTag, 'modelTag', 'one ASCII character');
    }
  }

  /// Model tag sent in every frame. Default `'2'` until a capture says otherwise.
  final String modelTag;

  static const int sysexStart = 0xF0;
  static const int sysexEnd = 0xF7;
  static const List<int> header = [0x21, 0x25, 0x7F, 0x4D, 0x50, 0x2D]; // 21 25 7F 'M' 'P' '-'

  /// Full SysEx message including F0 and F7.
  List<int> encode(AmperoCommand command, int id, {List<int> data = const [], int minLength = 0}) {
    if (id < 0 || id > 0x7FFFFFFF) {
      throw ArgumentError.value(id, 'id', 'out of range');
    }
    final idBytes = [(id >> 24) & 0xFF, (id >> 16) & 0xFF, (id >> 8) & 0xFF, id & 0xFF];
    final payload = <int>[
      ...header,
      modelTag.codeUnitAt(0),
      command.code,
      ...idBytes,
      // reads carry data too (0x20800 [bank][program], 0x20500 [slot]); docs/PROTOCOL.md §12
      ...data,
      for (var i = data.length; i < minLength; i++) 0,
    ];
    for (var i = 0; i < payload.length; i++) {
      if (payload[i] > 0x7F) {
        throw FrameFormatException('byte ${payload[i].toRadixString(16)} at $i is not 7-bit');
      }
    }
    return [sysexStart, ...payload, sysexEnd];
  }

  /// Parses a full SysEx message (with or without F0/F7).
  AmperoFrame decode(List<int> message) {
    var bytes = message;
    if (bytes.isNotEmpty && bytes.first == sysexStart) bytes = bytes.sublist(1);
    if (bytes.isNotEmpty && bytes.last == sysexEnd) bytes = bytes.sublist(0, bytes.length - 1);
    if (bytes.length < 12) {
      throw FrameFormatException('too short (${bytes.length} bytes)');
    }
    for (var i = 0; i < header.length; i++) {
      if (bytes[i] != header[i]) {
        throw FrameFormatException('not an Ampero frame (byte $i = 0x${bytes[i].toRadixString(16)})');
      }
    }
    final command = AmperoCommand.fromCode(bytes[7]);
    if (command == null) {
      throw FrameFormatException('unknown command 0x${bytes[7].toRadixString(16)}');
    }
    final id = (bytes[8] << 24) | (bytes[9] << 16) | (bytes[10] << 8) | bytes[11];
    return AmperoFrame(
      modelTag: String.fromCharCode(bytes[6]),
      command: command,
      id: id,
      data: List.unmodifiable(bytes.sublist(12)),
    );
  }
}

String hex(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join(' ');
