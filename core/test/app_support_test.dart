import 'package:ampero_core/ampero_core.dart';
import 'package:test/test.dart';

// Written for this test in the shape of Ampero Editor's XML (duplicate attribute, loose spacing,
// a comment, a menu); not taken from Hotone's files.
const _xml = '''
<PluginProperties><Modules>
  <Catalog Name ="EQ" >
    <!-- <Algorithm Name="Commented out"/> -->
    <Algorithm Module = "EQ" Name = "Test EQ" Name="Duplicate"  type = "1" ChildIndex="0"  BaseIndex="0"  Index = "3" >
      <Slider Name ="Gain" DefaultValue="12" ID="1" DisplayMax="12.0" DisplayMin="-12.0" Min="0" Max="24"/>
      <Knob Name ="Q" DefaultValue="9" ID="2" DisplayMin="0.1" DisplayMax="10" Min="0" Max="99" Step="0.1"/>
      <Combox Name ="Mode" DefaultValue="1" ID="3">
        <Menu Name="Soft"/>
        <Menu Name="Hard"/>
      </Combox>
    </Algorithm>
  </Catalog>
</Modules></PluginProperties>
''';

const _desc = '''<Algorithm Name="Test EQ" description="Based on the classic   Studio Box 9000, a desk EQ."/>''';

void main() {
  test('extractor reads algorithms, params, menus and descriptions', () {
    final json = extractCatalog(_xml, descriptionXml: _desc);
    final algs = json['algorithms'] as List;
    expect(algs, hasLength(1));
    final a = algs.single as Map;
    expect(a['name'], 'Test EQ');
    expect(a['module'], 'EQ');
    expect(a['index'], 3);
    expect(a['based_on'], 'Studio Box 9000');
    final params = a['params'] as List;
    expect(params.map((p) => p['kind']), ['slider', 'knob', 'menu']);
    expect(params[2]['options'], ['Soft', 'Hard']);
    expect(params[1]['step'], 0.1);
  });

  test('raw defaults become display values', () {
    final alg = AmperoCatalog.fromJson(extractCatalog(_xml)).find('EQ', 'Test EQ')!;
    expect(alg.param('Gain')!.initialValue, 0, reason: 'raw 12 of 0..24 is 0 dB');
    expect(alg.param('Q')!.initialValue, closeTo(1.0, 1e-9), reason: '0.1 + 9 * 0.1');
    expect(alg.param('Q')!.step, 0.1);
    expect(alg.param('Mode')!.initialValue, 'Hard');
    expect(alg.param('Gain')!.toRaw(-12), 0);
    expect(alg.param('Gain')!.toRaw(12), 24);
  });

  group('mock pedal slots', () {
    late MockAmperoDevice device;
    setUp(() => device = MockAmperoDevice(AmperoCatalog.load('test/fixtures/mini_catalog.json'), slots: 5));

    test('edits mark the preset unsaved, save stores it, switching drops unsaved edits', () async {
      var events = 0;
      device.changes.listen((_) => events++);
      await device.renamePreset('Edited');
      expect((await device.readCurrentPreset()).unsaved, isTrue);
      await device.savePreset();
      expect((await device.readCurrentPreset()).unsaved, isFalse);
      expect((await device.listPresets()).first, 'Edited');

      await device.renamePreset('Not saved');
      await device.selectPreset(1);
      await device.selectPreset(0);
      expect((await device.readCurrentPreset()).name, 'Edited');
      expect(events, greaterThanOrEqualTo(5));
    });

    test('applyChain sets a recipe and turns other modules off', () async {
      final r = RecipeLibrary.loadDirectory('../library/recipes').byId('iommi-early-sabbath')!;
      final used = await applyChain(device, r.chain);
      final p = await device.readCurrentPreset();
      expect(used, contains('AMP'));
      expect(p.blocks['RVB']!.enabled, isFalse);
      expect(p.unsaved, isTrue);
    });
  });
}
