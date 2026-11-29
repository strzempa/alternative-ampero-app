// The MCP server inside the app: the same tools as core/bin/ampero_mcp.dart, on the same device
// the window shows, so the player sees every change the assistant makes.
import 'package:ampero_core/ampero_core.dart';
import 'package:flutter/foundation.dart';

import '../l10n.dart';

class McpHost extends ChangeNotifier {
  McpHttpServer? _server;
  SaveGate? _gate;
  int port = 8737;
  String? error;

  /// The code the player reads to the assistant to confirm a save, while one is pending.
  String? pendingCode;
  String? pendingPreset;

  bool get running => _server != null;
  String get url => 'http://127.0.0.1:$port/mcp';

  String get configSnippet => '''{
  "mcpServers": {
    "ampero": { "command": "npx", "args": ["-y", "mcp-remote", "$url"] }
  }
}''';

  Future<void> start({
    required AmperoDevice device,
    required AmperoCatalog catalog,
    required RecipeLibrary library,
    required CompensationTable compensation,
  }) async {
    await stop();
    final gate = SaveGate(
      onPending: (code, preset) {
        pendingCode = code;
        pendingPreset = preset;
        notifyListeners();
      },
      // too many wrong codes: the request is gone, so is the dialog
      onCancelled: () {
        pendingCode = null;
        pendingPreset = null;
        notifyListeners();
      },
    );
    _gate = gate;
    final tools = AmperoTools(
        device: device, catalog: catalog, library: library, saveGate: gate, compensation: compensation);
    final server = McpHttpServer(McpServer(tools: tools.tools, instructions: amperoMcpInstructions));
    try {
      await server.start(port: port);
      _server = server;
      error = null;
    } catch (e) {
      error = tr.mcpStartFailed(port, '$e');
    }
    notifyListeners();
  }

  Future<void> stop() async {
    final s = _server;
    _server = null;
    _gate?.cancel();
    _gate = null;
    pendingCode = null;
    if (s != null) await s.stop();
    notifyListeners();
  }

  /// The player declined (or the preset was saved): the code stops working too.
  void clearPending() {
    _gate?.cancel();
    pendingCode = null;
    pendingPreset = null;
    notifyListeners();
  }
}
