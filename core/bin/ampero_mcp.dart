// Alternative Ampero App MCP server.
//
//   dart run bin/ampero_mcp.dart --mock --catalog ../build/catalog/mp50.json --library ../library/recipes
//
// Only --mock works until the MIDI protocol is confirmed (docs/ROADMAP.md 0.1).

import 'dart:io';

import 'package:ampero_core/ampero_core.dart';

Future<void> main(List<String> argv) async {
  String? arg(String name, [String? fallback]) {
    final i = argv.indexOf(name);
    return i >= 0 && i + 1 < argv.length ? argv[i + 1] : fallback;
  }

  if (argv.contains('--help') || argv.contains('-h')) {
    stdout.writeln('usage: ampero_mcp --mock [--catalog FILE] [--library DIR] [--compensation FILE] [--port 8737]');
    return;
  }
  if (!argv.contains('--mock')) {
    stderr.writeln('Only --mock is available until the USB MIDI protocol is confirmed (docs/ROADMAP.md).');
    exitCode = 64;
    return;
  }

  final catalogPath = arg('--catalog', '../build/catalog/mp50.json')!;
  if (!File(catalogPath).existsSync()) {
    stderr.writeln('Catalog not found at $catalogPath. Run: python3 tools/extract_catalog.py');
    exitCode = 66;
    return;
  }
  final catalog = AmperoCatalog.load(catalogPath);
  final library = RecipeLibrary.loadDirectory(arg('--library', '../library/recipes')!);
  for (final r in library.recipes) {
    final problems = r.validate(catalog);
    if (problems.isNotEmpty) stderr.writeln('warning: recipe ${r.id}: ${problems.join("; ")}');
  }

  final compensation = CompensationTable.load(arg('--compensation', '../library/compensation.json')!);
  final device = MockAmperoDevice(catalog);
  final gate = SaveGate(onPending: (code, preset) {
    stdout.writeln('\n>>> The assistant wants to SAVE "$preset". Tell it this code to confirm: $code\n');
  });
  final tools = AmperoTools(device: device, catalog: catalog, library: library, saveGate: gate, compensation: compensation);
  final server = McpHttpServer(McpServer(tools: tools.tools, instructions: amperoMcpInstructions));
  final port = int.tryParse(arg('--port', '8737')!) ?? 8737;
  await server.start(port: port);
  stdout.writeln('Alternative Ampero App MCP server (${device.description})');
  stdout.writeln('  ${catalog.algorithms.length} algorithms, ${library.recipes.length} recipes, ${compensation.length} measured clones');
  stdout.writeln('  http://127.0.0.1:${server.port}/mcp   (Ctrl+C to stop)');
}
