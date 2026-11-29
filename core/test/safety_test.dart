import 'package:ampero_core/ampero_core.dart';
import 'package:test/test.dart';

void main() {
  test('firmware-update step is always denied, even with writes enabled', () {
    final guard = SafetyGuard(allowWrites: true, allowDeviceInfo: true);
    expect(() => guard.check(AmperoCommand.write, AmperoIds.firmwareUpdateStep), throwsA(isA<UnsafeCommandException>()));
    expect(() => guard.check(AmperoCommand.read, AmperoIds.firmwareUpdateStep), throwsA(isA<UnsafeCommandException>()));
  });

  test('default guard: allow-listed reads only, no writes, no 0x501', () {
    final guard = SafetyGuard();
    guard.check(AmperoCommand.read, AmperoIds.handshake);
    guard.check(AmperoCommand.read, AmperoIds.readSignalChain);
    expect(() => guard.check(AmperoCommand.read, AmperoIds.deviceInfo), throwsA(isA<UnsafeCommandException>()));
    expect(() => guard.check(AmperoCommand.read, 0x1234), throwsA(isA<UnsafeCommandException>()));
    expect(() => guard.check(AmperoCommand.write, AmperoIds.bpm), throwsA(isA<UnsafeCommandException>()));
  });

  test('live editing: confirmed writes and MIDI only', () {
    final guard = SafetyGuard.liveEditing();
    guard.check(AmperoCommand.write, AmperoIds.setParameter(8));
    guard.check(AmperoCommand.write, AmperoIds.setAlgorithm(1));
    guard.check(AmperoCommand.write, AmperoIds.save);
    guard.check(AmperoCommand.read, AmperoIds.deviceInfo);
    guard.check(AmperoCommand.read, AmperoIds.presetRead);
    expect(() => guard.check(AmperoCommand.write, AmperoIds.bpm), throwsA(isA<UnsafeCommandException>()),
        reason: 'not seen in any capture');
    expect(() => guard.check(AmperoCommand.write, AmperoIds.setParameter(10)), throwsA(isA<UnsafeCommandException>()));
    guard.checkMidi([0xB0, 48, 127]);
    guard.checkMidi([0xC0, 18]);
    expect(() => guard.checkMidi([0xB0, 61, 99]), throwsA(isA<UnsafeCommandException>()));
    expect(() => guard.checkMidi([0xB1, 48, 127]), throwsA(isA<UnsafeCommandException>()), reason: 'channel 2');
    expect(() => SafetyGuard().checkMidi([0xC0, 1]), throwsA(isA<UnsafeCommandException>()));
  });

  test('read-only: only the acknowledgements a preset read needs', () {
    final guard = SafetyGuard.readOnly();
    guard.check(AmperoCommand.read, AmperoIds.openRead);
    guard.check(AmperoCommand.write, AmperoIds.openChunkAck);
    expect(() => guard.check(AmperoCommand.write, AmperoIds.save), throwsA(isA<UnsafeCommandException>()));
    expect(() => guard.check(AmperoCommand.write, AmperoIds.setParameter(3)), throwsA(isA<UnsafeCommandException>()));
    expect(() => guard.checkMidi([0xC0, 18]), throwsA(isA<UnsafeCommandException>()));
  });
}
