// Player settings, kept in Application Support as JSON.
import 'dart:convert';
import 'dart:io';

import '../l10n.dart';
import '../theme.dart';

import 'paths.dart';

class AppSettings {
  AppSettings({this.language = 'en', this.theme = 'valve', this.mcpPort = 8737, this.mcpAutoStart = false, this.helperPath});

  String language;

  /// A [UiTheme] id.
  String theme;
  int mcpPort;
  bool mcpAutoStart;

  /// Path to the ampero-midi helper; null = look for it next to the app.
  String? helperPath;

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        language: appLanguages.containsKey(j['language']) ? j['language'] as String : 'en',
        theme: isUiTheme(j['theme'] as String?) ? j['theme'] as String : 'valve',
        mcpPort: (j['mcp_port'] as num?)?.toInt() ?? 8737,
        mcpAutoStart: j['mcp_auto_start'] as bool? ?? false,
        helperPath: (j['helper_path'] as String?)?.trim().isEmpty == true ? null : j['helper_path'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'language': language,
        'theme': theme,
        'mcp_port': mcpPort,
        'mcp_auto_start': mcpAutoStart,
        if (helperPath != null) 'helper_path': helperPath,
      };

  static AppSettings load([String? path]) {
    final f = File(path ?? AppPaths.settingsFile);
    try {
      if (f.existsSync()) return AppSettings.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
    } catch (_) {
      // a damaged settings file falls back to defaults
    }
    return AppSettings();
  }

  void save([String? path]) {
    try {
      final f = File(path ?? AppPaths.settingsFile)..parent.createSync(recursive: true);
      f.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(toJson()));
    } on FileSystemException {
      // settings are a convenience; failing to write them is not fatal
    }
  }
}
