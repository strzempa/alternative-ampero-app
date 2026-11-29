import 'package:ampero_core/ampero_core.dart';
import 'package:test/test.dart';

// Expected bytes computed independently (Python) from docs/PROTOCOL.md §2.
List<int> bytes(String s) => [for (final b in s.split(' ')) int.parse(b, radix: 16)];

void main() {
  final codec = AmperoFrameCodec(modelTag: '2');

  test('read request: handshake 0x500', () {
    expect(codec.encode(AmperoCommand.read, AmperoIds.handshake), bytes('F0 21 25 7F 4D 50 2D 32 11 00 00 05 00 F7'));
  });

  test('read request carries data, as the editor sends it (0x20800 [bank][program])', () {
    expect(codec.encode(AmperoCommand.read, 0x500), bytes('F0 21 25 7F 4D 50 2D 32 11 00 00 05 00 F7'));
    expect(codec.encode(AmperoCommand.read, 0x20800, data: [1, 0x12]),
        bytes('F0 21 25 7F 4D 50 2D 32 11 00 02 08 00 01 12 F7'));
  });

  test('write request: BPM 120 as two bytes', () {
    expect(codec.encode(AmperoCommand.write, AmperoIds.bpm, data: [0x78, 0x00]),
        bytes('F0 21 25 7F 4D 50 2D 32 12 00 02 00 20 78 00 F7'));
  });

  test('write request pads data to the minimum length', () {
    expect(AmperoFrameCodec(modelTag: 'd').encode(AmperoCommand.write, 0x407, data: [5], minLength: 3),
        bytes('F0 21 25 7F 4D 50 2D 64 12 00 00 04 07 05 00 00 F7'));
  });

  test('refuses bytes that are not 7-bit', () {
    expect(() => codec.encode(AmperoCommand.write, 0x407, data: [0x80]), throwsA(isA<FrameFormatException>()));
    expect(() => codec.encode(AmperoCommand.read, 0x8000), throwsA(isA<FrameFormatException>()));
  });

  test('decode round-trips', () {
    final f = codec.decode(bytes('F0 21 25 7F 4D 50 2D 64 12 00 00 04 07 05 00 00 F7'));
    expect(f.modelTag, 'd');
    expect(f.command, AmperoCommand.write);
    expect(f.id, 0x407);
    expect(f.data, [5, 0, 0]);
  });

  test('decode rejects foreign SysEx', () {
    expect(() => codec.decode(bytes('F0 7E 7F 06 01 F7')), throwsA(isA<FrameFormatException>()));
    expect(() => codec.decode(bytes('F0 21 25 7F 4D 50 2D 32 13 00 00 05 00 F7')), throwsA(isA<FrameFormatException>()));
  });

  test('model tag must be one ASCII character', () {
    expect(() => AmperoFrameCodec(modelTag: 'MP'), throwsArgumentError);
  });
}
