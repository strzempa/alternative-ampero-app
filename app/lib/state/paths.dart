// Where the app keeps things: settings and the demo memory in Application Support, the player's own
// files (presets, recipes, imports, probe reports) in Documents so they are easy to find and share.
import 'dart:io';

abstract final class AppPaths {
  static String get _home => Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'] ?? '.';

  static String get support => Platform.isMacOS
      ? '$_home/Library/Application Support/Alternative Ampero App'
      : '$_home/.alternative_ampero_app';

  static String get documents => '$_home/Documents/Alternative Ampero';

  static String get settingsFile => '$support/settings.json';
  static String get demoFile => '$support/demo_presets.json';
  static String get presets => '$documents/presets';
  static String get recipes => '$documents/recipes';
  static String get imports => '$documents/import';
  static String get probes => '$documents/probe';

  static Directory ensure(String path) => Directory(path)..createSync(recursive: true);

  /// Files in [dir] with one of [extensions], newest first. A missing folder is empty.
  static List<File> list(String dir, List<String> extensions) {
    final d = Directory(dir);
    if (!d.existsSync()) return const [];
    final files = d
        .listSync()
        .whereType<File>()
        .where((f) => extensions.any((e) => f.path.toLowerCase().endsWith(e)))
        .toList()
      ..sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    return files;
  }

  /// A file name that is safe on macOS and Windows.
  static String safeName(String s) => s.replaceAll(RegExp(r'[\\/:*?"<>|]+'), '_').trim();

  /// The ampero-midi helper built in this repository, found by walking up from the app bundle
  /// (…/app/build/macos/…/Alternative Ampero.app/Contents/MacOS/…) or the working directory.
  static String? findHelper() {
    const rel = 'helper/ampero-midi/.build/release/ampero-midi';
    for (final start in [Platform.resolvedExecutable, Directory.current.path]) {
      var dir = Directory(start);
      for (var i = 0; i < 12; i++) {
        final f = File('${dir.path}/$rel');
        if (f.existsSync()) return f.path;
        final parent = dir.parent;
        if (parent.path == dir.path) break;
        dir = parent;
      }
    }
    return null;
  }
}
