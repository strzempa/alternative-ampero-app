// Where the effects catalog comes from. Hotone's files are not ours to ship (docs/SOURCES.md), so
// the app builds the catalog from the player's own Ampero Editor install and caches it.
import 'dart:convert';
import 'dart:io';

import 'package:ampero_core/ampero_core.dart';

import '../l10n.dart';

class CatalogResult {
  CatalogResult(this.catalog, this.origin);
  final AmperoCatalog catalog;

  /// Shown to the player: where the catalog was read from.
  final String origin;
}

class CatalogSource {
  CatalogSource({String? cacheFile}) : cacheFile = cacheFile ?? _defaultCache();

  final String? cacheFile;

  static String? _defaultCache() {
    final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
    if (home == null) return null;
    if (Platform.isWindows) {
      return '${Platform.environment['APPDATA'] ?? home}/Alternative Ampero App/catalog_mp50.json';
    }
    return Platform.isMacOS
        ? '$home/Library/Application Support/Alternative Ampero App/catalog_mp50.json'
        : '$home/.alternative_ampero_app/catalog_mp50.json';
  }

  /// [path]: a catalog .json, or a folder with algorithm_50.xml. Without it: the AMPERO_CATALOG
  /// environment variable, then Ampero Editor's install, then the cache of an earlier run.
  Future<CatalogResult> load({String? path}) async {
    final explicit = path ?? Platform.environment['AMPERO_CATALOG'];
    if (explicit != null && explicit.trim().isNotEmpty) return _fromPath(explicit.trim());

    final editor = findAmperoEditorData();
    if (editor != null) {
      final json = extractCatalogFromDir(editor);
      _writeCache(json);
      return CatalogResult(AmperoCatalog.fromJson(json), 'Ampero Editor (${editor.path})');
    }
    final cache = cacheFile;
    if (cache != null && File(cache).existsSync()) {
      return CatalogResult(AmperoCatalog.load(cache), '${tr.catalogCache} ($cache)');
    }
    throw FileSystemException(tr.catalogNotFound);
  }

  CatalogResult _fromPath(String path) {
    final type = FileSystemEntity.typeSync(path);
    if (type == FileSystemEntityType.directory) {
      if (!File('$path/algorithm_50.xml').existsSync()) {
        throw FileSystemException(tr.catalogNoXml, path);
      }
      final json = extractCatalogFromDir(Directory(path));
      _writeCache(json);
      return CatalogResult(AmperoCatalog.fromJson(json), path);
    }
    if (type == FileSystemEntityType.file) {
      if (path.endsWith('.xml')) return _fromPath(File(path).parent.path);
      return CatalogResult(AmperoCatalog.load(path), path);
    }
    throw FileSystemException(tr.catalogNoPath, path);
  }

  void _writeCache(Map<String, dynamic> json) {
    final cache = cacheFile;
    if (cache == null) return;
    try {
      File(cache)
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(jsonEncode(json));
    } on FileSystemException {
      // a missing cache only means extracting again next time
    }
  }
}
