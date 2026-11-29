// Known command IDs and the safety deny list (docs/PROTOCOL.md §3-6, docs/DECISIONS.md D8).

import 'frame.dart';

/// IDs seen in the official editor. Meanings marked "likely" are not confirmed on a pedal.
abstract final class AmperoIds {
  /// Handshake: the pedal replies `01 05` (docs/PROTOCOL.md §8).
  static const handshake = 0x0500;

  /// Device info (reply `01 01 01`). Also used inside the update procedure: see [SafetyGuard].
  static const deviceInfo = 0x0501;

  /// Inside the firmware-update procedure. NEVER send.
  static const firmwareUpdateStep = 0x0502;

  /// Module order: read -> 9 module indices; write -> set the order (§8, §11).
  static const readSignalChain = 0x2060D;
  static const moduleOrder = 0x2060D;

  /// From static analysis only; the tempo is really CC 73/74 (§11). Not on any allow list.
  static const bpm = 0x20020;

  /// Read a stored preset: data [bank][program] (§12).
  static const presetRead = 0x20800;
  static const presetHeader = 0x20C00;
  static const presetHeaderAck = 0x20D00;
  static const presetChunk = 0x20E00;
  static const presetChunkAck = 0x20F00;
  static const presetEnd = 0x21000;

  /// Read the open (edited) preset: data [00 00] (§12).
  static const openRead = 0x20A00;
  static const openHeader = 0x21200;
  static const openHeaderAck = 0x21300;
  static const openChunk = 0x21400;
  static const openChunkAck = 0x21500;
  static const openEnd = 0x21600;

  /// Save the open preset to [bank][program] (§11).
  static const save = 0x20607;

  /// Rename: data [bank][program] + 16 ASCII bytes (§11).
  static const rename = 0x10000000;

  /// Set algorithm / parameter of module 1..9 (§10).
  static int setAlgorithm(int module) => 0x10000000 | (module << 16) | 0x01;
  static int setParameter(int module) => 0x10000000 | (module << 16) | 0x02;
}

class UnsafeCommandException implements Exception {
  UnsafeCommandException(this.message);
  final String message;
  @override
  String toString() => 'UnsafeCommandException: $message';
}

/// Last line of defence before anything reaches the pedal.
///
/// Denies firmware-update traffic outright. Read requests are allowed only from an
/// explicit allow list until the protocol is confirmed; writes must be enabled by
/// the transport (`allowWrites`) once their format is known.
class SafetyGuard {
  SafetyGuard({this.allowWrites = false, Set<int>? allowedReads, this.allowDeviceInfo = false, this.onlyWrites})
      : allowedReads = allowedReads ?? {AmperoIds.handshake, AmperoIds.readSignalChain};

  /// Everything the live editor needs, confirmed by captures (docs/PROTOCOL.md §8-§12).
  factory SafetyGuard.liveEditing() => SafetyGuard(
        allowWrites: true,
        allowDeviceInfo: true,
        allowedReads: {
          AmperoIds.handshake,
          AmperoIds.readSignalChain,
          AmperoIds.presetRead,
          AmperoIds.openRead,
        },
      );

  /// Reading presets only: the reads plus the acknowledgements the pedal waits for; no edits,
  /// no saves, no MIDI channel messages.
  factory SafetyGuard.readOnly() => SafetyGuard(
        allowWrites: true,
        allowDeviceInfo: true,
        allowedReads: {AmperoIds.handshake, AmperoIds.readSignalChain, AmperoIds.presetRead, AmperoIds.openRead},
        onlyWrites: {
          AmperoIds.presetHeaderAck,
          AmperoIds.presetChunkAck,
          AmperoIds.openHeaderAck,
          AmperoIds.openChunkAck,
        },
      );

  final bool allowWrites;
  final bool allowDeviceInfo;

  /// When set, writes are limited to these IDs and channel messages are refused.
  final Set<int>? onlyWrites;
  final Set<int> allowedReads;

  static const Set<int> denied = {AmperoIds.firmwareUpdateStep};

  /// Writes seen in captures of the official editor; nothing else is sent.
  static bool isConfirmedWrite(int id) {
    if (const {
      AmperoIds.presetHeaderAck,
      AmperoIds.presetChunkAck,
      AmperoIds.openHeaderAck,
      AmperoIds.openChunkAck,
      AmperoIds.save,
      AmperoIds.moduleOrder,
      AmperoIds.rename,
    }.contains(id)) {
      return true;
    }
    final module = (id >> 16) & 0xFF, sub = id & 0xFFFF;
    return (id >> 24) == 0x10 && module >= 1 && module <= 9 && (sub == 1 || sub == 2);
  }

  /// MIDI channel messages the editor uses (channel 1): Bank Select, Program Change, patch volume
  /// (CC 7), Pre/Post (CC 8), module on/off (CC 48-56), tempo (CC 73/74).
  static const Set<int> confirmedControllers = {0, 7, 8, 48, 49, 50, 51, 52, 53, 54, 55, 56, 73, 74};

  void check(AmperoCommand command, int id) {
    if (denied.contains(id)) {
      throw UnsafeCommandException('0x${id.toRadixString(16)} belongs to the firmware-update procedure');
    }
    switch (command) {
      case AmperoCommand.read:
        if (id == AmperoIds.deviceInfo && !allowDeviceInfo) {
          throw UnsafeCommandException('0x501 is allowed only after it is seen in a normal-connection capture');
        }
        if (id != AmperoIds.deviceInfo && !allowedReads.contains(id)) {
          throw UnsafeCommandException('read 0x${id.toRadixString(16)} is not on the allow list');
        }
      case AmperoCommand.write:
        if (!allowWrites) {
          throw UnsafeCommandException('writes are disabled');
        }
        if (onlyWrites != null && !onlyWrites!.contains(id)) {
          throw UnsafeCommandException('write 0x${id.toRadixString(16)} is not allowed in read-only mode');
        }
        if (!isConfirmedWrite(id)) {
          throw UnsafeCommandException('write 0x${id.toRadixString(16)} has not been confirmed by a capture');
        }
    }
  }

  /// Short MIDI messages (status + data): only channel 1, only Program Change and the confirmed CCs.
  void checkMidi(List<int> bytes) {
    if (!allowWrites) throw UnsafeCommandException('writes are disabled');
    if (onlyWrites != null) throw UnsafeCommandException('MIDI messages are not sent in read-only mode');
    if (bytes.length == 3 && bytes[0] == 0xB0 && confirmedControllers.contains(bytes[1]) && bytes[2] < 0x80) return;
    if (bytes.length == 2 && bytes[0] == 0xC0 && bytes[1] < 0x80) return;
    throw UnsafeCommandException('MIDI ${bytes.map((b) => b.toRadixString(16)).join(' ')} is not allowed');
  }
}
