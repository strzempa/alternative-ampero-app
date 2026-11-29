// Minimal MCP server: JSON-RPC 2.0 over Streamable HTTP (POST, JSON responses),
// bound to 127.0.0.1 only (docs/DECISIONS.md D10). No dependencies.

import 'dart:convert';
import 'dart:io';

import 'tools.dart';

const supportedProtocolVersions = ['2025-06-18', '2025-03-26', '2024-11-05'];

class McpServer {
  McpServer({required List<McpTool> tools, this.name = 'alternative-ampero-app', this.version = '0.1.0', this.instructions})
      : _tools = {for (final t in tools) t.name: t};

  final Map<String, McpTool> _tools;
  final String name;
  final String version;
  final String? instructions;

  /// Handles one JSON-RPC message. Returns null for notifications.
  Future<Map<String, Object?>?> handle(Map<String, dynamic> message) async {
    final id = message['id'];
    final method = message['method'];
    final isNotification = !message.containsKey('id');
    if (message['jsonrpc'] != '2.0' || method is! String) {
      return isNotification ? null : _error(id, -32600, 'Invalid Request');
    }
    final params = (message['params'] as Map<String, dynamic>?) ?? const {};
    if (isNotification) return null; // notifications/initialized, cancelled...

    switch (method) {
      case 'initialize':
        final requested = params['protocolVersion'] as String?;
        return _result(id, {
          'protocolVersion':
              supportedProtocolVersions.contains(requested) ? requested : supportedProtocolVersions.first,
          'capabilities': {'tools': {'listChanged': false}},
          'serverInfo': {'name': name, 'version': version},
          if (instructions != null) 'instructions': instructions,
        });
      case 'ping':
        return _result(id, {});
      case 'tools/list':
        return _result(id, {'tools': [for (final t in _tools.values) t.toJson()]});
      case 'tools/call':
        final tool = _tools[params['name']];
        if (tool == null) return _error(id, -32602, 'Unknown tool: ${params['name']}');
        final args = (params['arguments'] as Map<String, dynamic>?) ?? <String, dynamic>{};
        try {
          final out = await tool.handler(args);
          return _result(id, {
            'content': [
              {'type': 'text', 'text': const JsonEncoder.withIndent(' ').convert(out)},
            ],
            'isError': false,
          });
        } on ToolInputError catch (e) {
          return _result(id, {
            'content': [
              {'type': 'text', 'text': e.message},
            ],
            'isError': true,
          });
        }
      default:
        return _error(id, -32601, 'Method not found: $method');
    }
  }

  Map<String, Object?> _result(Object? id, Object? result) => {'jsonrpc': '2.0', 'id': id, 'result': result};

  Map<String, Object?> _error(Object? id, int code, String message) =>
      {'jsonrpc': '2.0', 'id': id, 'error': {'code': code, 'message': message}};
}

/// Serves [McpServer] at http://127.0.0.1:[port]/mcp.
class McpHttpServer {
  McpHttpServer(this.mcp);

  final McpServer mcp;
  HttpServer? _http;

  int? get port => _http?.port;

  Future<void> start({int port = 8737}) async {
    _http = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    _http!.listen(_serve);
  }

  Future<void> stop() async => _http?.close(force: true);

  static bool _localOrigin(String? origin) {
    if (origin == null) return true;
    final uri = Uri.tryParse(origin);
    return uri != null && (uri.host == '127.0.0.1' || uri.host == 'localhost');
  }

  Future<void> _serve(HttpRequest req) async {
    final res = req.response;
    try {
      if (req.uri.path != '/mcp') {
        res.statusCode = HttpStatus.notFound;
        return;
      }
      // DNS-rebinding protection: browsers send Origin; only local pages may talk to us.
      if (!_localOrigin(req.headers.value('origin'))) {
        res.statusCode = HttpStatus.forbidden;
        return;
      }
      if (req.method != 'POST') {
        res.statusCode = HttpStatus.methodNotAllowed;
        res.headers.set('Allow', 'POST');
        return;
      }
      final body = await utf8.decoder.bind(req).join();
      final Object? decoded;
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        res.statusCode = HttpStatus.badRequest;
        res.headers.contentType = ContentType.json;
        res.write(jsonEncode({'jsonrpc': '2.0', 'id': null, 'error': {'code': -32700, 'message': 'Parse error'}}));
        return;
      }
      final Object? reply;
      if (decoded is List) {
        final replies = <Map<String, Object?>>[];
        for (final m in decoded) {
          final r = await mcp.handle(m as Map<String, dynamic>);
          if (r != null) replies.add(r);
        }
        reply = replies.isEmpty ? null : replies;
      } else {
        reply = await mcp.handle(decoded as Map<String, dynamic>);
      }
      if (reply == null) {
        res.statusCode = HttpStatus.accepted;
        return;
      }
      res.headers.contentType = ContentType.json;
      res.write(jsonEncode(reply));
    } catch (e) {
      res.statusCode = HttpStatus.internalServerError;
      res.write('$e');
    } finally {
      await res.close();
    }
  }
}
