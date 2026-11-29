import 'package:ampero_core/ampero_core.dart';
import 'package:test/test.dart';

// Undo / preset files, tempo, recipes from presets, Helix import.

void main() {
  final catalog = AmperoCatalog.load('test/fixtures/mini_catalog.json');
  final library = RecipeLibrary.loadDirectory('../library/recipes');

  test('PresetState survives JSON, and restorePreset brings a preset back', () async {
    final device = MockAmperoDevice(catalog, slots: 3);
    final before = (await device.readCurrentPreset()).copy();
    expect(PresetState.fromJson(before.toJson()).toJson(), before.toJson());

    await applyChain(device, library.byId('soad-malakian-toxicity')!.chain);
    await device.renamePreset('Changed');
    expect((await device.readCurrentPreset()).toJson()['blocks'], isNot(before.toJson()['blocks']));

    await restorePreset(device, before);
    final after = await device.readCurrentPreset();
    expect(after.toJson()['blocks'], before.toJson()['blocks']);
    expect(after.name, before.name);
  });

  test('demo memory: saved slots go back into a new mock pedal', () async {
    final a = MockAmperoDevice(catalog, slots: 4);
    await a.selectPreset(2);
    await a.renamePreset('Kept');
    await a.savePreset();
    final b = MockAmperoDevice(catalog, slots: 4, initialSlots: a.savedSlots);
    expect((await b.listPresets())[2], 'Kept');
  });

  test('tempo: range checked, global (does not mark the preset unsaved)', () async {
    final device = MockAmperoDevice(catalog, slots: 2);
    await device.setBpm(96);
    expect(await device.readBpm(), 96);
    expect((await device.readCurrentPreset()).unsaved, isFalse);
    expect(() => device.setBpm(10), throwsArgumentError);
  });

  test('a recipe made from a preset passes validation', () async {
    final device = MockAmperoDevice(catalog, slots: 2);
    await applyChain(device, library.byId('qotsa-homme-songs-for-the-deaf')!.chain);
    await device.renamePreset('My Desert Tone');
    final json = recipeJsonFromPreset(
      await device.readCurrentPreset(),
      name: 'Desert rhythm',
      instrument: 'guitar',
      artist: 'Josh Homme',
      idea: 'Ampeg-style grit.',
      sources: [{'title': 'Interview', 'url': 'https://example.com'}],
    );
    expect(json['id'], 'josh-homme-desert-rhythm');
    expect(json['preset_name'], 'G My Desert Tone');
    final r = Recipe.fromJson(json);
    expect(r.validate(catalog), isEmpty);
    expect(r.chain.every((s) => s.enabled), isTrue);
    library.addOrReplace(r);
    expect(library.byId('josh-homme-desert-rhythm'), isNotNull);
  });

  test('recipeSlug folds Polish letters', () {
    expect(recipeSlug('Żółta Łódź 2'), 'zolta-lodz-2');
  });

  group('Helix import', () {
    // written for this test in the shape of a .hlx (ids follow Line 6's naming)
    final hlx = {
      'data': {
        'meta': {'name': 'Plexi Lead'},
        'tone': {
          'dsp0': {
            'block0': {'@model': 'HD2_DistScream808', '@position': 0, '@enabled': true, 'Drive': 0.2, 'Tone': 0.6, 'Level': 0.8},
            'block1': {'@model': 'HD2_DistArbitratorFuzz', '@position': 1, '@enabled': false, 'Fuzz': 0.9},
            'block2': {'@model': 'HD2_CompressorRedSqueeze', '@position': 2, '@enabled': true},
            'block3': {
              '@model': 'HD2_AmpBritPlexiBrt', '@position': 3, '@enabled': true,
              'Drive': 0.7, 'Bass': 0.4, 'Mid': 0.65, 'Treble': 0.55, 'Presence': 0.5, 'Master': 1.0,
            },
            'cab0': {'@model': 'HD2_Cab4x12Greenback25', '@position': 3},
            'block4': {'@model': 'HD2_DelayTransistorTape', '@position': 4, '@enabled': true, 'Time': 0.38, 'Mix': 0.25},
            'block5': {'@model': 'HD2_ReverbPlate', '@position': 5, '@enabled': true, 'Mix': 0.2},
            'block6': {'@model': 'HD2_LooperOneSwitch', '@position': 6},
          },
        },
      },
    };

    test('maps blocks to modules with converted values and reports the rest', () {
      final r = importHelix(hlx, catalog);
      final byModule = {for (final s in r.steps) s.module: s};
      expect(r.name, 'Plexi Lead');
      expect(byModule['FX1']?.algorithm, 'Green Drive');
      expect(byModule['FX1']?.settings['Gain'], 20);
      expect(byModule['FX2']?.algorithm, 'Face Fuzz');
      expect(byModule['FX2']?.enabled, isFalse);
      expect(byModule['AMP']?.algorithm, 'Marshell 50+');
      expect(byModule['AMP']?.settings['Middle'], 65);
      expect(r.unmapped.any((u) => u.contains('RedSqueeze')), isTrue, reason: 'no third slot before the amp');
      expect(r.unmapped.any((u) => u.contains('Looper')), isTrue);
    });

    test('the imported chain applies to the pedal', () async {
      final device = MockAmperoDevice(catalog, slots: 2);
      final r = importHelix(hlx, catalog);
      await applyChain(device, r.steps);
      final p = await device.readCurrentPreset();
      expect(p.blocks['AMP']!.algorithm, r.steps.firstWhere((s) => s.module == 'AMP').algorithm);
    });
  });
}
