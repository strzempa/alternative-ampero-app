// Writes the recipe library to the pedal's user presets, one recipe per slot: guitar recipes
// first, then bass, from P01-2 on. P01-1 is never touched. Each slot gets the default module
// order, the recipe's built-in chain and its preset name, then it is saved and read back.
//
//   dart run bin/ampero_load_library.dart [--first P01-2] [--library DIR] [--helper PATH] [--catalog FILE|DIR]
//
// Close the app and Ampero Editor first: only one program should talk to the pedal.

import 'dart:io';

import 'package:ampero_core/ampero_core.dart';

import 'ampero_edit.dart' show loadCatalog, parseSlot;

Future<void> main(List<String> argv) async {
  String? arg(String name, [String? fallback]) {
    final i = argv.indexOf(name);
    return i >= 0 && i + 1 < argv.length ? argv[i + 1] : fallback;
  }

  const built = '../helper/ampero-midi/.build/release/ampero-midi';
  final helper = arg('--helper', File(built).existsSync() ? built : 'ampero-midi')!;
  final catalog = loadCatalog(arg('--catalog'));
  if (catalog == null) {
    stderr.writeln('No catalog: install Ampero Editor in /Applications or pass --catalog');
    exitCode = 1;
    return;
  }
  final library = RecipeLibrary.loadDirectory(arg('--library', '../library/recipes')!);
  final recipes = [
    ...library.recipes.where((r) => r.instrument != 'bass'),
    ...library.recipes.where((r) => r.instrument == 'bass'),
  ];
  final first = parseSlot(arg('--first', 'P01-2')!);
  if (first == 0) {
    stderr.writeln('P01-1 is never written');
    exitCode = 64;
    return;
  }
  final slots = {for (var i = 0; i < recipes.length; i++) first + i};
  if (slots.any((s) => s >= MidiAmperoDevice.slotCount)) {
    stderr.writeln('not enough slots after ${slotLabel(first)} for ${recipes.length} recipes');
    exitCode = 64;
    return;
  }

  final midi = await MidiHelperTransport.start(executable: helper, allowWrites: true, guard: SafetyGuard.liveEditing());
  final failed = <String>[];
  try {
    await midi.open();
    final device = MidiAmperoDevice(midi, catalog, writableSlots: slots);
    await device.connect();
    for (var i = 0; i < recipes.length; i++) {
      final r = recipes[i], slot = first + i;
      final name = r.presetName ?? PresetNameRules.strip(r.name);
      stdout.write('${slotLabel(slot)}  ${name.padRight(16)} ');
      try {
        await device.selectPreset(slot);
        await device.setModuleOrder(const [0, 1, 2, 3, 4, 5, 6, 7, 8]);
        await applyChain(device, r.chain);
        await device.renamePreset(name);
        await device.savePreset();
        // read back what is stored
        await device.selectPreset(slot);
        final back = await device.readCurrentPreset();
        final wrong = [
          for (final step in r.chain)
            if (back.blocks[step.module]?.algorithm != catalog.find(step.module, step.algorithm)?.name) step.module,
        ];
        if (back.name != name || wrong.isNotEmpty || device.lastBlob!.order.join() != '012345678') {
          throw AmperoDeviceException('read back differs: name "${back.name}", modules $wrong, '
              'order ${device.lastBlob!.order}');
        }
        stdout.writeln('ok');
      } on Object catch (e) {
        stdout.writeln('FAILED: $e');
        failed.add(slotLabel(slot));
      }
    }
  } on Object catch (e) {
    stderr.writeln('error: $e');
    exitCode = 1;
  } finally {
    await midi.close();
  }
  stdout.writeln(failed.isEmpty ? '\nall ${recipes.length} saved' : '\nfailed: ${failed.join(', ')}');
  if (failed.isNotEmpty) exitCode = 1;
}
