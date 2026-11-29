import 'dart:convert';

import 'package:ampero_core/ampero_core.dart';
import 'package:test/test.dart';

void main() {
  late MockAmperoDevice device;
  late McpServer server;
  String? shownCode;
  var nextId = 0;

  setUp(() {
    final catalog = AmperoCatalog.load('test/fixtures/mini_catalog.json');
    final library = RecipeLibrary.loadDirectory('../library/recipes');
    device = MockAmperoDevice(catalog);
    shownCode = null;
    final gate = SaveGate(onPending: (code, _) => shownCode = code);
    server = McpServer(
      tools: AmperoTools(device: device, catalog: catalog, library: library, saveGate: gate).tools,
      instructions: 'test',
    );
  });

  Future<Map<String, dynamic>> rpc(String method, [Map<String, dynamic>? params]) async {
    final reply = await server.handle({'jsonrpc': '2.0', 'id': ++nextId, 'method': method, if (params != null) 'params': params});
    return jsonDecode(jsonEncode(reply)) as Map<String, dynamic>;
  }

  Future<(bool, dynamic)> call(String tool, [Map<String, dynamic> args = const {}]) async {
    final r = await rpc('tools/call', {'name': tool, 'arguments': args});
    final result = r['result'] as Map<String, dynamic>;
    final text = (result['content'] as List).first['text'] as String;
    final isError = result['isError'] as bool;
    return (isError, isError ? text : jsonDecode(text));
  }

  test('initialize negotiates the protocol version', () async {
    final r = await rpc('initialize', {'protocolVersion': '2025-03-26', 'capabilities': {}, 'clientInfo': {'name': 't', 'version': '1'}});
    expect(r['result']['protocolVersion'], '2025-03-26');
    expect(r['result']['serverInfo']['name'], 'alternative-ampero-app');
    final old = await rpc('initialize', {'protocolVersion': '1999-01-01'});
    expect(old['result']['protocolVersion'], supportedProtocolVersions.first);
  });

  test('notifications get no reply', () async {
    expect(await server.handle({'jsonrpc': '2.0', 'method': 'notifications/initialized'}), isNull);
  });

  test('tools/list has the core tools', () async {
    final r = await rpc('tools/list');
    final names = [for (final t in r['result']['tools'] as List) t['name']];
    expect(names, containsAll(['get_current_preset', 'list_recipes', 'apply_recipe', 'set_parameter', 'save_preset', 'confirm_save']));
  });

  test('unknown method is a JSON-RPC error', () async {
    final r = await rpc('resources/list');
    expect(r['error']['code'], -32601);
  });

  test('apply_recipe sets the chain and turns other modules off', () async {
    final (err, out) = await call('apply_recipe', {'id': 'iommi-early-sabbath'});
    expect(err, isFalse, reason: '$out');
    final preset = (await device.readCurrentPreset()).toJson()['blocks'] as Map;
    expect(preset['FX1']['algorithm'], 'Enhancer');
    expect(preset['FX1']['enabled'], isTrue);
    expect(preset['AMP']['values']['Bass'], 10);
    expect(preset['RVB']['enabled'], isFalse);
    expect(device.saves, 0, reason: 'applying never saves');
  });

  test('apply_recipe with captures loads the clones and reports unmeasured ones', () async {
    final (err, out) = await call('apply_recipe', {'id': 'lemmy-motorhead-superbass', 'variant': 'captures'});
    expect(err, isFalse, reason: '$out');
    final preset = (await device.readCurrentPreset()).toJson()['blocks'] as Map;
    expect(preset['AMP']['algorithm'], 'Sound Clone 6');
    expect(out['nam_correction']['unmeasured_captures'], isNotEmpty);
    final (err2, _) = await call('apply_recipe', {'id': 'soad-malakian-toxicity', 'variant': 'captures'});
    expect(err2, isTrue, reason: 'recipe without captures');
  });

  test('select_preset refuses to drop unsaved changes unless told to', () async {
    await call('rename_preset', {'name': 'Edited'});
    final (err, msg) = await call('select_preset', {'slot': 2});
    expect(err, isTrue, reason: '$msg');
    final (err2, out) = await call('select_preset', {'slot': 2, 'discard_changes': true});
    expect(err2, isFalse, reason: '$out');
    expect(out['slot'], 2);
    final (_, list) = await call('list_presets');
    expect(list['open_slot'], 2);
  });

  test('set_parameter validates against the catalog', () async {
    await call('select_algorithm', {'module': 'AMP', 'algorithm': 'Ampage Classic'});
    final (ok1, _) = await call('set_parameter', {'module': 'amp', 'parameter': 'Midrange', 'value': '450Hz'});
    expect(ok1, isFalse);
    final (err2, msg2) = await call('set_parameter', {'module': 'AMP', 'parameter': 'Gain', 'value': 140});
    expect(err2, isTrue);
    expect(msg2, contains('between'));
    final (err3, msg3) = await call('set_parameter', {'module': 'AMP', 'parameter': 'Drive', 'value': 5});
    expect(err3, isTrue);
    expect(msg3, contains('has no'));
  });

  test('save needs the code shown to the player', () async {
    final (_, pending) = await call('save_preset');
    expect(pending['status'], 'pending');
    expect(shownCode, isNotNull);
    final (wrong, _) = await call('confirm_save', {'code': '0000'});
    expect(wrong, isTrue);
    expect(device.saves, 0);
    final (err, out) = await call('confirm_save', {'code': shownCode});
    expect(err, isFalse, reason: '$out');
    expect(device.saves, 1);
    final (again, _) = await call('confirm_save', {'code': shownCode});
    expect(again, isTrue, reason: 'a code works once');
  });

  test('three wrong codes drop the save request', () async {
    await call('save_preset');
    final first = shownCode;
    for (final c in ['0000', '0001', '0002']) {
      await call('confirm_save', {'code': c});
    }
    final (err, msg) = await call('confirm_save', {'code': first});
    expect(err, isTrue, reason: 'the old code no longer works');
    expect(msg, contains('no save is pending'));
    expect(device.saves, 0);
  });
}
