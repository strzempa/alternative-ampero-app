import 'dart:convert';
import 'dart:io';

import 'package:alternative_ampero_app/l10n.dart';
import 'package:alternative_ampero_app/l10n_more.dart';
import 'package:alternative_ampero_app/main.dart';
import 'package:alternative_ampero_app/state/app_controller.dart';
import 'package:alternative_ampero_app/state/catalog_source.dart';
import 'package:alternative_ampero_app/state/settings.dart';
import 'package:alternative_ampero_app/theme.dart';
import 'package:alternative_ampero_app/ui/chain_view.dart';
import 'package:alternative_ampero_app/ui/knob.dart';
import 'package:ampero_core/ampero_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

// The fixture catalog and the library come from the repository, read with dart:io.
const _catalog = '../core/test/fixtures/mini_catalog.json';

AppController _controller({String? demoFile, String? recipes}) => AppController(
      library: RecipeLibrary.loadDirectory('../library/recipes'),
      compensation: CompensationTable.empty(),
      catalogSource: CatalogSource(cacheFile: null),
      demoSlots: 30,
      demoFile: demoFile,
      userRecipesDir: recipes,
    );

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 5));

Future<AppController> _demo({String? demoFile, String? recipes}) async {
  final app = _controller(demoFile: demoFile, recipes: recipes);
  await app.loadCatalog(path: _catalog);
  await app.startDemo();
  await _settle();
  return app;
}

void main() {
  group('AppController', () {
    test('demo fills slots with the library and edits mark the preset unsaved', () async {
      final app = _controller();
      await app.loadCatalog(path: _catalog);
      expect(app.catalog, isNotNull, reason: app.catalogError);
      await app.startDemo();
      await Future<void>.delayed(Duration.zero);
      expect(app.connected, isTrue);
      expect(app.presetNames.take(3), everyElement(isNot('Empty')));
    expect(app.presetNames.take(19), everyElement(anyOf(startsWith('B '), startsWith('G '))));
      expect(app.preset!.unsaved, isFalse);

      await app.setParameter('AMP', app.algorithmOf('AMP')!.params.firstWhere((p) => p.kind == ParamKind.knob).name, 10);
      await Future<void>.delayed(Duration.zero);
      expect(app.preset!.unsaved, isTrue);
      await app.save();
      await Future<void>.delayed(Duration.zero);
      expect(app.preset!.unsaved, isFalse);
    });

    test('a recipe loads with its preset name, and with captures in their slots', () async {
      final app = _controller();
      await app.loadCatalog(path: _catalog);
      await app.startDemo();
      final r = app.library.byId('lemmy-motorhead-superbass')!;
      final messages = <String>[];
      app.messages.listen(messages.add);
      await app.applyRecipe(r, captures: true);
      await Future<void>.delayed(Duration.zero);
      expect(app.preset!.name, r.presetName);
      expect(app.preset!.blocks['AMP']!.algorithm, 'Sound Clone 6');
      expect(messages.single, contains('Unmeasured')); // English is the default language
    });

    test('a missing catalog is reported, not thrown', () async {
      final app = _controller();
      await app.loadCatalog(path: '/nonexistent/catalog.json');
      expect(app.catalog, isNull);
      expect(app.catalogError, isNotNull);
    });

    test('MCP server starts on the demo pedal and stops', () async {
      final app = _controller();
      await app.loadCatalog(path: _catalog);
      await app.startDemo();
      app.mcp.port = 0; // any free port
      await app.setMcp(true);
      expect(app.mcp.running, isTrue, reason: app.mcp.error);
      await app.setMcp(false);
      expect(app.mcp.running, isFalse);
    });

    test('a cancelled save request no longer accepts its code', () async {
      final gate = SaveGate(onPending: (_, __) {});
      gate.request('x');
      expect(gate.pending, isTrue);
      gate.cancel();
      expect(gate.pending, isFalse);
      expect(gate.confirm('1234'), isFalse);
    });
  });

  group('features', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('aaa_app_'));
    tearDown(() => tmp.deleteSync(recursive: true));

    test('undo and redo, including a change made through the device (as MCP does)', () async {
      final app = await _demo();
      final first = app.algorithmOf('AMP')!.params.firstWhere((p) => p.kind == ParamKind.knob).name;
      final before = app.preset!.blocks['AMP']!.values[first];
      await app.device!.setBlockEnabled('DLY', false);
      await Future<void>.delayed(const Duration(milliseconds: 450));
      await app.setParameter('AMP', first, 3);
      await Future<void>.delayed(const Duration(milliseconds: 450)); // separate undo steps
      await app.device!.setBlockEnabled('DLY', true); // like an MCP tool call
      await _settle();
      expect(app.canUndo, isTrue);
      await app.undo();
      await _settle();
      expect(app.preset!.blocks['DLY']!.enabled, isFalse);
      await app.undo();
      await _settle();
      expect(app.preset!.blocks['AMP']!.values[first], before);
      expect(app.canRedo, isTrue);
      await app.redo();
      await _settle();
      expect(app.preset!.blocks['AMP']!.values[first], 3);
      await app.openSlot(5);
      await _settle();
      expect(app.canUndo, isFalse, reason: 'a new slot starts a new history');
    });

    test('demo memory keeps saved presets and the tempo between runs', () async {
      final file = '${tmp.path}/demo.json';
      final a = await _demo(demoFile: file);
      await a.openSlot(25);
      await a.rename('G Kept');
      await a.save();
      await a.setBpm(97);
      await _settle();
      expect(File(file).existsSync(), isTrue);
      final b = await _demo(demoFile: file);
      expect(b.presetNames[25], 'G Kept');
      expect(b.bpm, 97);
      await b.resetDemo();
      await _settle();
      expect(b.presetNames[25], isNot('G Kept'));
    });

    test('export and import a preset file', () async {
      final app = await _demo();
      final path = await app.exportPreset(dir: tmp.path);
      expect(path, isNotNull);
      final saved = jsonDecode(File(path!).readAsStringSync()) as Map<String, dynamic>;
      expect(saved['format'], 'alternative-ampero-preset');
      final name = app.preset!.name;
      await app.openSlot(28);
      await _settle();
      expect(await app.importPreset(path), isTrue);
      await _settle();
      expect(app.preset!.name, name);
      expect(app.preset!.unsaved, isTrue);
    });

    test('save as recipe writes a valid recipe and adds it to the library', () async {
      final app = await _demo(recipes: tmp.path);
      final out = await app.saveAsRecipe(
        name: 'Test tone',
        instrument: 'bass',
        idea: 'A test.',
        sourceTitle: 'Example',
        sourceUrl: 'https://example.com',
        artist: 'Somebody',
      );
      expect(out, endsWith('somebody-test-tone.json'));
      final r = app.library.byId('somebody-test-tone')!;
      expect(r.presetName, startsWith('B '));
      expect(app.userRecipeIds, contains(r.id));
      final again = _controller(recipes: tmp.path)..loadUserRecipes();
      expect(again.library.byId('somebody-test-tone'), isNotNull);
    });

    test('Helix import proposes a chain and applies it', () async {
      final app = await _demo();
      final hlx = File('${tmp.path}/t.hlx')
        ..writeAsStringSync(jsonEncode({
          'data': {
            'meta': {'name': 'Brit Lead'},
            'tone': {
              'dsp0': {
                'block0': {'@model': 'HD2_DistScream808', '@position': 0, '@enabled': true, 'Drive': 0.3},
                'block1': {'@model': 'HD2_AmpBritPlexiBrt', '@position': 1, '@enabled': true, 'Drive': 0.6},
              },
            },
          },
        }));
      final h = app.readHelix(hlx.path)!;
      expect(h.steps.map((s) => s.module), containsAll(['FX1', 'AMP']));
      await app.applyHelix(h);
      await _settle();
      expect(app.preset!.name, 'Brit Lead');
      expect(app.preset!.blocks['AMP']!.algorithm, 'Marshell 50+');
    });

    test('tap tempo and the BPM range', () async {
      final app = await _demo();
      await app.setBpm(500);
      await _settle();
      expect(app.bpm, 300);
      await app.tap();
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await app.tap();
      await _settle();
      expect(app.bpm, inInclusiveRange(180, 260)); // about 240 BPM, timer jitter allowed
    });

    test('language setting switches the texts', () async {
      final app = _controller();
      await app.updateSettings((s) => s.language = 'en');
      expect(tr.save, 'Save');
      await app.updateSettings((s) => s.language = 'pl');
      expect(tr.save, 'Zapisz');
      await app.updateSettings((s) => s.language = 'de');
      expect(tr.save, 'Speichern');
      expect(tr.saveTooltip('P07-1'), '⌘S · speichert in P07-1');
      await app.updateSettings((s) => s.language = 'xx');
      expect(tr.save, 'Save', reason: 'unknown codes fall back to English');
    });

    test('theme setting restyles the app and survives a restart', () async {
      final app = _controller();
      expect(Palette.accent, valveGlow.accent);
      await app.updateSettings((s) => s.theme = 'helix');
      expect(Palette.accent, signalRed.accent);
      expect(Sizes.radius, signalRed.radius);
      expect(AppSettings.fromJson(app.settings.toJson()).theme, 'helix');
      expect(AppSettings.fromJson({'theme': 'nope'}).theme, 'valve');
      await app.updateSettings((s) => s.theme = 'valve');
    });

    test('every theme has a unique id and a colour for every module', () {
      expect(uiThemes.map((t) => t.id).toSet().length, uiThemes.length);
      for (final t in uiThemes) {
        expect(t.modules.keys, containsAll(['FX1', 'FX2', 'AMP', 'NR', 'CAB', 'EQ', 'FX3', 'DLY', 'RVB']), reason: t.id);
      }
    });

    test('every language translates every text and keeps the placeholders', () {
      final english = const LEn();
      for (final code in appLanguages.keys) {
        setLanguage(code);
        expect(tr.code, code);
        expect(tr.catalogInfo(12, 'X'), allOf(contains('12'), contains('X')));
        expect(tr.confirmSlotBody('NAME', 'P07-1'), allOf(contains('NAME'), contains('P07-1')));
        if (code != 'en') expect(tr.connect, isNot(english.connect), reason: code);
      }
      setLanguage('en');
    });

    test('32 languages, the right-to-left ones among them', () {
      expect(appLanguages.length, 32);
      expect(appLanguages.keys, containsAll(rtlLanguages));
    });
  });

  testWidgets('Arabic lays the app out right to left', (tester) async {
    late TextDirection direction;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: [for (final code in appLanguages.keys) Locale(code)],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Builder(builder: (context) {
        direction = Directionality.of(context);
        return const SizedBox();
      }),
    ));
    await tester.pumpAndSettle();
    expect(direction, TextDirection.rtl);
  });

  testWidgets('every theme draws the editor', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final app = _controller();
    await tester.runAsync(() async {
      await app.loadCatalog(path: _catalog);
      await app.startDemo();
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });
    await tester.pumpWidget(AmperoApp(app: app));
    for (final t in uiThemes) {
      await app.updateSettings((s) => s.theme = t.id);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: t.id);
      expect(find.byType(BlockCell), findsWidgets, reason: t.id);
      expect(Theme.of(tester.element(find.byType(BlockCell).first)).colorScheme.primary, t.accent, reason: t.id);
    }
    await app.updateSettings((s) => s.theme = 'valve');
  });

  testWidgets('connect screen, demo, select a block, turn a knob', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final app = _controller();
    await tester.runAsync(() => app.loadCatalog(path: _catalog));
    await tester.pumpWidget(AmperoApp(app: app));
    expect(find.text('Demo mode'), findsOneWidget);

    await tester.runAsync(() async {
      await app.startDemo();
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });
    await tester.pumpAndSettle();
    expect(find.byType(BlockCell), findsWidgets);
    expect(find.text('Save'), findsOneWidget);

    await tester.tap(find.byWidgetPredicate((w) => w is BlockCell && w.module == 'DLY'));
    await tester.pump(const Duration(milliseconds: 400)); // past the double-tap window
    await tester.pumpAndSettle();
    expect(app.selectedModule, 'DLY');

    final knob = find.byType(RingKnob).first;
    final before = (tester.widget<RingKnob>(knob)).value;
    await tester.drag(knob, const Offset(0, -60));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pumpAndSettle();
    expect(tester.widget<RingKnob>(find.byType(RingKnob).first).value, isNot(before));
    expect(find.text('Unsaved'), findsOneWidget);

    // undo from the strip brings the value back
    await tester.tap(find.byIcon(Icons.undo_rounded));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();
    expect(tester.widget<RingKnob>(find.byType(RingKnob).first).value, before);
  });
}
