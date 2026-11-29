// Builds the effects catalog from the player's own Ampero Editor install (algorithm_50.xml and
// description50_en.xml). Same rules as tools/extract_catalog.py; the Hotone files are read on the
// player's machine and never shipped (docs/SOURCES.md). The XML has duplicate attributes and loose
// spacing, so it is read with regular expressions, not an XML parser.

import 'dart:io';

/// Where Ampero Editor keeps its data, per platform.
const List<String> amperoEditorDataDirs = [
  '/Library/Application Support/Hotone/Ampero Editor/File',
  'C:/Program Files/Hotone/Ampero Editor/File',
  'C:/Program Files (x86)/Hotone/Ampero Editor/File',
  'C:/Program Files/Hotone/Ampero Editor',
  'C:/Program Files (x86)/Hotone/Ampero Editor',
];

/// The first folder holding algorithm_50.xml: [extra] first, then the default places and the
/// user's own Library folder.
Directory? findAmperoEditorData({List<String> extra = const []}) {
  final env = Platform.environment;
  final home = env['HOME'];
  for (final path in [
    ...extra,
    ...amperoEditorDataDirs,
    if (home != null) '$home/Library/Application Support/Hotone/Ampero Editor/File',
    // Windows: where the editor keeps algorithm_50.xml is not confirmed yet (experimental support)
    for (final v in ['ProgramData', 'APPDATA', 'LOCALAPPDATA'])
      if (env[v] != null) ...['${env[v]}/Hotone/Ampero Editor/File', '${env[v]}/Hotone/Ampero Editor'],
  ]) {
    if (File('$path/algorithm_50.xml').existsSync()) return Directory(path);
  }
  return null;
}

/// Reads the catalog from an Ampero Editor data folder; the result loads with AmperoCatalog.fromJson.
Map<String, dynamic> extractCatalogFromDir(Directory dir) {
  final algorithms = File('${dir.path}/algorithm_50.xml').readAsStringSync();
  String? descriptions;
  for (final name in ['description50_en.xml', 'description50.xml']) {
    final f = File('${dir.path}/$name');
    if (f.existsSync()) {
      descriptions = f.readAsStringSync();
      break;
    }
  }
  return extractCatalog(algorithms, descriptionXml: descriptions, source: dir.path);
}

const _kinds = {'Knob': 'knob', 'Switch': 'switch', 'Combox': 'menu', 'Slider': 'slider', 'TextEditor': 'text'};
const _paramAttrs = {
  'DefaultValue': 'default',
  'DisplayMin': 'display_min',
  'DisplayMax': 'display_max',
  'Min': 'min',
  'Max': 'max',
  'Step': 'step',
  'valueType': 'value_type',
};
final _attr = RegExp(r'(\w[\w+-]*)\s*=\s*"([^"]*)"');
final _tag = RegExp(r'<(/?)(\w+)([^>]*?)(/?)>', dotAll: true);
final _comment = RegExp(r'<!--.*?-->', dotAll: true);
final _descTag = RegExp(r'<Algorithm\b([^>]*?)/?>', dotAll: true);
final _basedOn = RegExp(
  r'(?:based on|inspired by|modeled after|emulat\w+)\s+(?:the\s+)?(?:sound characteristics of\s+(?:the\s+)?)?'
  r'(?:legendary\s+|famous\s+|classic\s+)?([^.;,]+)',
  caseSensitive: false,
);

Map<String, String> _attrs(String body) {
  final out = <String, String>{};
  for (final m in _attr.allMatches(body)) {
    out.putIfAbsent(m.group(1)!, () => m.group(2)!.trim()); // first one wins on duplicates
  }
  return out;
}

Object? _number(String? value) {
  if (value == null || value.isEmpty) return null;
  final d = double.tryParse(value);
  if (d == null) return value;
  return d == d.truncateToDouble() && d.abs() < 1e15 ? d.toInt() : d;
}

Map<String, dynamic> extractCatalog(String algorithmXml, {String? descriptionXml, String source = ''}) {
  final text = algorithmXml.replaceAll(_comment, '');
  final algorithms = <Map<String, dynamic>>[];
  String? module;
  Map<String, dynamic>? current;
  Map<String, dynamic>? control;
  for (final m in _tag.allMatches(text)) {
    final closing = m.group(1)!.isNotEmpty;
    final tag = m.group(2)!;
    final a = _attrs(m.group(3)!);
    final selfClosing = m.group(4)!.isNotEmpty;
    if (tag == 'Catalog' && !closing) {
      module = a['Name'];
    } else if (tag == 'Algorithm') {
      if (closing) {
        current = null;
      } else {
        current = {
          'module': module,
          'name': (a['Name'] ?? '').trim(),
          'type': _number(a['type']),
          'base_index': _number(a['BaseIndex']),
          'child_index': _number(a['ChildIndex']),
          'index': _number(a['Index']),
          'params': <Map<String, dynamic>>[],
        };
        algorithms.add(current);
      }
    } else if (_kinds.containsKey(tag) && current != null) {
      if (closing) {
        control = null;
        continue;
      }
      final p = <String, dynamic>{'id': _number(a['ID']), 'name': (a['Name'] ?? '').trim(), 'kind': _kinds[tag]};
      for (final e in _paramAttrs.entries) {
        if (a.containsKey(e.key)) p[e.value] = _number(a[e.key]);
      }
      (current['params'] as List).add(p);
      control = selfClosing ? null : p;
    } else if (tag == 'Menu' && control != null && !closing) {
      ((control['options'] ??= <String>[]) as List).add((a['Name'] ?? '').trim());
    }
  }

  if (descriptionXml != null) {
    final descriptions = <String, Map<String, String?>>{};
    for (final m in _descTag.allMatches(descriptionXml)) {
      final a = _attrs(m.group(1)!);
      final name = (a['Name'] ?? '').trim();
      if (name.isEmpty) continue;
      final desc = (a['description'] ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
      final based = _basedOn.firstMatch(desc);
      descriptions[name] = {
        'description': desc,
        'based_on': based == null ? null : based.group(1)!.replaceAll(RegExp('[®™*]'), '').trim(),
      };
    }
    for (final alg in algorithms) {
      final d = descriptions[alg['name']];
      if (d != null) {
        alg['based_on'] = d['based_on'];
        alg['description'] = d['description'];
      }
    }
  }
  return {'device': 'Ampero Mini', 'model': 'MP50', 'source': source, 'algorithms': algorithms};
}
