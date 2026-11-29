// What the live editor sends, and how a preset from the pedal is read (docs/PROTOCOL.md §9-§12).
// Every format here was seen in captures of Ampero Editor 1.6.0 with firmware 2.2.

import '../catalog/catalog.dart';
import '../device/device.dart';
import 'commands.dart';

/// Module number in messages: FX1 = 1 … RVB = 9 (the default chain order).
int moduleNumber(String module) {
  final i = amperoModules.indexOf(module);
  if (i < 0) throw ArgumentError('unknown module $module');
  return i + 1;
}

/// The pedal's algorithm code: catalog base_index + child_index (unique within a module).
int algorithmCode(AlgorithmDef a) => (a.baseIndex ?? 0) + (a.childIndex ?? 0);

/// The catalog entry for a code from the pedal, or null.
AlgorithmDef? algorithmByCode(AmperoCatalog catalog, String module, int code) {
  for (final a in catalog.inModule(module)) {
    if (algorithmCode(a) == code) return a;
  }
  // user IR slots are unnamed in the catalog and left out of inModule
  for (var n = 1;; n++) {
    final ir = catalog.userIr(n);
    if (ir == null || module != 'CAB') break;
    if (algorithmCode(ir) == code) return ir;
  }
  return null;
}

/// 14-bit value as two 7-bit bytes, high first.
List<int> split14(int v) {
  if (v < 0 || v > 0x3FFF) throw ArgumentError('value $v does not fit 14 bits');
  return [(v >> 7) & 0x7F, v & 0x7F];
}

/// A SysEx write the guard has to allow, or a short MIDI message.
class OutMessage {
  OutMessage.sysex(this.id, this.data) : midi = null;
  OutMessage.midi(List<int> this.midi)
      : id = null,
        data = const [];

  final int? id;
  final List<int> data;
  final List<int>? midi;

  bool get isMidi => midi != null;
}

abstract final class AmperoMessages {
  static OutMessage setAlgorithm(String module, AlgorithmDef a) =>
      OutMessage.sysex(AmperoIds.setAlgorithm(moduleNumber(module)), split14(algorithmCode(a)));

  /// [raw] in the pedal's scale (ParamDef.toRaw), [param] = index in the catalog order.
  static OutMessage setParameter(String module, AlgorithmDef a, int param, int raw) => OutMessage.sysex(
        AmperoIds.setParameter(moduleNumber(module)),
        [...split14(algorithmCode(a)), param, ...split14(raw)],
      );

  static OutMessage moduleOnOff(String module, bool on) =>
      OutMessage.midi([0xB0, 47 + moduleNumber(module), on ? 127 : 0]);

  /// bank 0 = factory, 1 = user; program 0-98 = P01-1 … P33-3.
  static List<OutMessage> selectPreset(int bank, int program) => [
        OutMessage.midi([0xB0, 0, bank]),
        OutMessage.midi([0xC0, program]),
      ];

  static OutMessage rename(int bank, int program, String name) {
    final ascii = [
      for (final c in name.codeUnits.take(16)) (c >= 0x20 && c < 0x7F) ? c : 0x3F,
    ];
    return OutMessage.sysex(AmperoIds.rename, [bank, program, ...ascii, for (var i = ascii.length; i < 16; i++) 0]);
  }

  /// The editor sends save, then the name again.
  static List<OutMessage> save(int bank, int program, String name) => [
        OutMessage.sysex(AmperoIds.save, [bank, program]),
        rename(bank, program, name),
      ];

  static List<OutMessage> tempo(int bpm) {
    final b = split14(bpm);
    return [OutMessage.midi([0xB0, 73, b[0]]), OutMessage.midi([0xB0, 74, b[1]])];
  }

  static OutMessage patchVolume(int v) => OutMessage.midi([0xB0, 7, v.clamp(0, 100)]);

  static OutMessage prePost({required bool pre}) => OutMessage.midi([0xB0, 8, pre ? 1 : 0]);

  /// [order] = 9 module indices (0 = FX1) in chain order.
  static OutMessage moduleOrder(List<int> order) {
    if (order.length != 9 || order.toSet().length != 9 || order.any((m) => m < 0 || m > 8)) {
      throw ArgumentError('order must be a permutation of 0-8');
    }
    return OutMessage.sysex(AmperoIds.moduleOrder, order);
  }
}

/// Nibbles (high first) to bytes: the payload encoding of preset chunks.
List<int> fromNibbles(List<int> n) => [for (var i = 0; i + 1 < n.length; i += 2) ((n[i] & 0x0F) << 4) | (n[i + 1] & 0x0F)];

/// A preset as the pedal sends it: 5 chunks joined into 460 bytes (§9).
class PresetBlob {
  PresetBlob(this.bytes);
  final List<int> bytes;

  /// Module k is 33 bytes from 95 + 33·k: [on/off] [algorithm code, 14-bit] [15 parameters, 14-bit].
  /// 14-bit = two 7-bit bytes, high first, like the live edit messages (docs/PROTOCOL.md §9).
  static const moduleOffset = 95;
  static const moduleSize = 33;

  String get name {
    final raw = bytes.sublist(4, 20);
    final end = raw.indexOf(0);
    return String.fromCharCodes(end < 0 ? raw : raw.sublist(0, end)).trim();
  }

  int get patchVolume => bytes[3];

  /// One byte in every capture so far (200 BPM = 200); above 255 not seen yet.
  int get tempo => (bytes[394] << 8) | bytes[395];

  /// Chain order as module indices (0 = FX1).
  List<int> get order => [for (var i = 0; i < 9; i++) bytes[410 + 2 * i]];

  int _word(int o) => (bytes[o] << 7) | bytes[o + 1];

  int algorithmCodeOf(int module) => _word(moduleOffset + moduleSize * module + 1);

  bool enabledOf(int module) => bytes[moduleOffset + moduleSize * module] != 0;

  List<int> rawParamsOf(int module) {
    final o = moduleOffset + moduleSize * module + 3;
    return [for (var i = 0; i < 15; i++) _word(o + 2 * i)];
  }

  /// Decoded with the catalog.
  PresetState toPreset(AmperoCatalog catalog, {required int slot}) {
    final blocks = <String, BlockState>{};
    for (var k = 0; k < amperoModules.length; k++) {
      final module = amperoModules[k];
      final alg = algorithmByCode(catalog, module, algorithmCodeOf(k));
      if (alg == null) {
        blocks[module] = BlockState(algorithm: '? code ${algorithmCodeOf(k)}', enabled: enabledOf(k), values: {});
        continue;
      }
      final raw = rawParamsOf(k);
      final values = <String, Object>{};
      for (var i = 0; i < alg.params.length && i < raw.length; i++) {
        final p = alg.params[i];
        values[p.name] = switch (p.kind) {
          ParamKind.menu => raw[i] < p.options.length ? p.options[raw[i]] : p.options.first,
          ParamKind.switch_ => raw[i] == 0 ? 0 : 1,
          _ => p.toDisplay(raw[i]).clamp(p.min, p.max),
        };
      }
      blocks[module] = BlockState(algorithm: alg.name, enabled: enabledOf(k), values: values);
    }
    return PresetState(name: name, blocks: blocks, slot: slot);
  }
}
