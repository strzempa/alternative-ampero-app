// Loading a recipe chain into the open preset: shared by the MCP tool and the app.

import '../catalog/catalog.dart';
import '../device/device.dart';
import 'recipe.dart';

/// Sets each step's module to its algorithm, values and on/off state, and turns off the modules
/// the chain does not use. Returns the modules it set. Nothing is saved.
Future<List<String>> applyChain(AmperoDevice device, List<RecipeStep> chain) async {
  final used = <String>[];
  for (final step in chain) {
    used.add(step.module);
    await device.selectAlgorithm(step.module, step.algorithm);
    for (final e in step.settings.entries) {
      await device.setParameter(step.module, e.key, e.value);
    }
    await device.setBlockEnabled(step.module, step.enabled);
  }
  final blocks = (await device.readCurrentPreset()).blocks;
  for (final m in amperoModules) {
    if (!used.contains(m) && blocks.containsKey(m)) await device.setBlockEnabled(m, false);
  }
  return used;
}

/// Brings the open preset back to [target] (undo, preset files): changes only what differs.
Future<void> restorePreset(AmperoDevice device, PresetState target) async {
  final current = await device.readCurrentPreset();
  for (final e in target.blocks.entries) {
    final module = e.key, want = e.value;
    final have = current.blocks[module];
    if (have == null) continue;
    if (have.algorithm != want.algorithm) await device.selectAlgorithm(module, want.algorithm);
    final now = (await device.readCurrentPreset()).blocks[module]!;
    for (final v in want.values.entries) {
      if (now.values[v.key] != v.value) await device.setParameter(module, v.key, v.value);
    }
    if (now.enabled != want.enabled) await device.setBlockEnabled(module, want.enabled);
  }
  if (current.name != target.name) await device.renamePreset(target.name);
}
