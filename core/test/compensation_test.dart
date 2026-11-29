import 'package:ampero_core/ampero_core.dart';
import 'package:test/test.dart';

// The NAM-conversion correction: captures replace built-in blocks, measured clones add EQ.

const _url6 = 'https://www.tone3000.com/tones/1977-marshall-super-bass-6708';
const _urlFx = 'https://www.tone3000.com/tones/darkglass-alpha-omega-ultra-2420';

Map<String, double> _bass(double low) =>
    {'31Hz': low, '63Hz': low, '125Hz': low / 2, '250Hz': 0, '500Hz': 0, '1kHz': 0, '2kHz': 0, '4kHz': 0, '8kHz': 0, '16kHz': 0};

void main() {
  final library = RecipeLibrary.loadDirectory('../library/recipes');
  final catalog = AmperoCatalog.load('test/fixtures/mini_catalog.json');

  test('user IR slots resolve to the unnamed CAB algorithms', () {
    expect(catalog.find('CAB', 'User IR 1')?.name, 'User IR 1');
    expect(catalog.find('CAB', 'User IR 10')?.name, 'User IR 10');
    expect(catalog.find('CAB', 'User IR 11'), isNull);
    expect(catalog.find('AMP', 'User IR 1'), isNull);
  });

  test('no measurement: captures go in, nothing is guessed, the clone is reported', () {
    final v = buildCaptureVariant(library.byId('lemmy-motorhead-superbass')!, CompensationTable.empty());
    final amp = v.chain.firstWhere((s) => s.module == 'AMP');
    expect(amp.algorithm, 'Sound Clone 6');
    expect(v.chain.where((s) => s.module == 'EQ'), isEmpty);
    expect(v.unmeasured.single, contains('Sound Clone 6'));
    expect(v.toReport()['warning'], isNotNull);
  });

  test('a measured clone with no EQ in the recipe gets a Graphic EQ', () {
    final table = CompensationTable({_url6: _bass(-6)});
    final v = buildCaptureVariant(library.byId('lemmy-motorhead-superbass')!, table);
    final eq = v.chain.firstWhere((s) => s.module == 'EQ');
    expect(eq.algorithm, 'Graphic EQ');
    expect(eq.enabled, isTrue);
    expect(eq.settings['31Hz'], -6);
    expect(eq.settings['125Hz'], -3);
    expect(eq.settings['1kHz'], 0);
    expect(v.unmeasured, isEmpty);
  });

  test('a recipe with Para EQ keeps its bands; the correction goes into the shelves', () {
    final r = library.byId('qotsa-dist')!;
    final before = r.chain.firstWhere((s) => s.module == 'EQ');
    final v = buildCaptureVariant(r, CompensationTable({_urlFx: _bass(-6)}));
    final eq = v.chain.firstWhere((s) => s.module == 'EQ');
    expect(eq.algorithm, 'Para EQ');
    for (final k in before.settings.keys.where((k) => !k.contains('Shelf'))) {
      expect(eq.settings[k], before.settings[k], reason: k);
    }
    final lo = (before.settings['Lo Shelf'] as num?) ?? 0;
    expect(eq.settings['Lo Shelf'], (lo - 5).clamp(-12, 12)); // mean of -6, -6, -3 = -5
  });

  test('two measured clones add up and stay inside the EQ range', () {
    final table = CompensationTable({_url6: _bass(-8), _urlFx: _bass(-8)});
    final v = buildCaptureVariant(library.byId('muse-fuzz-wolstenholme')!, table);
    expect(v.correction['31Hz'], -16);
    final eq = v.chain.firstWhere((s) => s.module == 'EQ');
    expect(eq.settings['Lo Shelf'], greaterThanOrEqualTo(-12));
  });

  test('the corrected chain is accepted by the device', () async {
    final device = MockAmperoDevice(catalog);
    final v = buildCaptureVariant(library.byId('tool-drive-chancellor')!, CompensationTable({_urlFx: _bass(-4)}));
    for (final s in v.chain) {
      await device.selectAlgorithm(s.module, s.algorithm);
      for (final e in s.settings.entries) {
        await device.setParameter(s.module, e.key, e.value);
      }
    }
    final blocks = (await device.readCurrentPreset()).blocks;
    expect(blocks['CAB']!.algorithm, 'User IR 1');
    expect(blocks['AMP']!.algorithm, 'Sound Clone 7');
  });
}
