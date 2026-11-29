// The Ampero Mini effects catalog, generated locally by tools/extract_catalog.py
// from the user's own Ampero Editor install (docs/DECISIONS.md D5).

import 'dart:convert';
import 'dart:io';

const List<String> amperoModules = ['FX1', 'FX2', 'AMP', 'NR', 'CAB', 'EQ', 'FX3', 'DLY', 'RVB'];

enum ParamKind { knob, switch_, menu, slider, text }

ParamKind _kind(String s) => switch (s) {
      'knob' => ParamKind.knob,
      'switch' => ParamKind.switch_,
      'menu' => ParamKind.menu,
      'slider' => ParamKind.slider,
      _ => ParamKind.text,
    };

class ParamDef {
  const ParamDef({
    required this.id,
    required this.name,
    required this.kind,
    this.defaultValue,
    this.displayMin,
    this.displayMax,
    this.rawMin,
    this.rawMax,
    this.rawStep,
    this.options = const [],
  });

  factory ParamDef.fromJson(Map<String, dynamic> j) => ParamDef(
        id: (j['id'] as num?)?.toInt() ?? 0,
        name: j['name'] as String,
        kind: _kind(j['kind'] as String),
        defaultValue: j['default'] as num?,
        displayMin: j['display_min'] as num?,
        displayMax: j['display_max'] as num?,
        rawMin: j['min'] as num?,
        rawMax: j['max'] as num?,
        rawStep: j['step'] as num?,
        options: [for (final o in (j['options'] as List<dynamic>? ?? const [])) o as String],
      );

  final int id;
  final String name;
  final ParamKind kind;
  final num? defaultValue;
  final num? displayMin;
  final num? displayMax;

  /// The pedal's own range and step (catalog `min`/`max`/`step`); absent for plain 0-100 knobs.
  final num? rawMin;
  final num? rawMax;
  final num? rawStep;
  final List<String> options;

  /// Range shown to the player and used by recipes and tools.
  num get min => displayMin ?? 0;
  num get max => displayMax ?? (kind == ParamKind.switch_ ? 1 : 100);

  num get _rawLo => rawMin ?? 0;
  num get _rawHi => rawMax ?? (max - min);

  /// One step of the control in display units (1 for most knobs, 0.1 for Q, 10 Hz for Band 1).
  num get step {
    if (rawStep != null) return rawStep!;
    final span = _rawHi - _rawLo;
    return span > 0 ? (max - min) / span : 1;
  }

  /// The editor stores raw values (Para EQ gain 0..24 for -12..+12 dB); recipes use display values.
  num toDisplay(num raw) => _tidy(min + (raw - _rawLo) * step);

  num toRaw(num display) => ((display - min) / step).round() + _rawLo;

  static num _tidy(num v) {
    final r = (v * 1000000).round() / 1000000;
    return r == r.roundToDouble() ? r.round() : r;
  }

  /// The value a fresh block starts with: a number, or the option label for menus.
  Object get initialValue {
    if (kind == ParamKind.menu) {
      final i = (defaultValue ?? 0).toInt();
      return options.isEmpty ? i : options[i.clamp(0, options.length - 1).toInt()];
    }
    if (kind == ParamKind.switch_) return defaultValue ?? 0;
    return defaultValue == null ? min : toDisplay(defaultValue!).clamp(min, max);
  }

  /// Checks and normalises a value given by a recipe or a tool call.
  /// Returns the value to store, or throws [ArgumentError].
  Object normalise(Object value) {
    switch (kind) {
      case ParamKind.menu:
        if (value is String && options.contains(value)) return value;
        if (value is num && value.toInt() >= 0 && value.toInt() < options.length) return options[value.toInt()];
        throw ArgumentError('"$name" must be one of ${options.join(", ")}');
      case ParamKind.switch_:
        if (value is bool) return value ? 1 : 0;
        if (value == 0 || value == 1) return value as num;
        throw ArgumentError('"$name" is a switch: 0 or 1');
      case ParamKind.knob:
      case ParamKind.slider:
      case ParamKind.text:
        if (value is! num) throw ArgumentError('"$name" needs a number');
        if (value < min || value > max) throw ArgumentError('"$name" must be between $min and $max');
        return value;
    }
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'kind': kind == ParamKind.switch_ ? 'switch' : kind.name,
        'default': initialValue,
        if (kind != ParamKind.menu) 'min': min,
        if (kind != ParamKind.menu) 'max': max,
        if (kind != ParamKind.menu && step != 1) 'step': step,
        if (options.isNotEmpty) 'options': options,
      };
}

class AlgorithmDef {
  const AlgorithmDef({
    required this.module,
    required this.name,
    required this.params,
    this.baseIndex,
    this.childIndex,
    this.index,
    this.basedOn,
    this.description,
  });

  factory AlgorithmDef.fromJson(Map<String, dynamic> j) => AlgorithmDef(
        module: j['module'] as String,
        name: j['name'] as String,
        params: [for (final p in j['params'] as List<dynamic>) ParamDef.fromJson(p as Map<String, dynamic>)],
        baseIndex: (j['base_index'] as num?)?.toInt(),
        childIndex: (j['child_index'] as num?)?.toInt(),
        index: (j['index'] as num?)?.toInt(),
        basedOn: j['based_on'] as String?,
        description: j['description'] as String?,
      );

  final String module;
  final String name;
  final List<ParamDef> params;
  final int? baseIndex;
  final int? childIndex;
  final int? index;
  final String? basedOn;
  final String? description;

  ParamDef? param(String name) {
    final wanted = name.toLowerCase();
    for (final p in params) {
      if (p.name.toLowerCase() == wanted) return p;
    }
    return null;
  }

  Map<String, Object?> toSummary() => {
        'module': module,
        'name': name,
        if (basedOn != null) 'based_on': basedOn,
      };

  Map<String, Object?> toJson() => {
        ...toSummary(),
        if (description != null) 'description': description,
        'params': [for (final p in params) p.toJson()],
      };
}

class AmperoCatalog {
  AmperoCatalog(List<AlgorithmDef> algorithms) : algorithms = List.unmodifiable(algorithms);

  factory AmperoCatalog.fromJson(Map<String, dynamic> j) => AmperoCatalog([
        for (final a in j['algorithms'] as List<dynamic>) AlgorithmDef.fromJson(a as Map<String, dynamic>),
      ]);

  static AmperoCatalog load(String path) =>
      AmperoCatalog.fromJson(jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>);

  final List<AlgorithmDef> algorithms;

  /// Algorithms available in [module], skipping empty placeholders.
  List<AlgorithmDef> inModule(String module) =>
      [for (final a in algorithms) if (a.module == module && a.name.isNotEmpty) a];

  AlgorithmDef? find(String module, String name) {
    final ir = RegExp(r'^user ir (\d+)$', caseSensitive: false).firstMatch(name.trim());
    if (ir != null && module == 'CAB') return userIr(int.parse(ir.group(1)!));
    final wanted = name.toLowerCase();
    for (final a in algorithms) {
      if (a.module == module && a.name.toLowerCase() == wanted) return a;
    }
    return null;
  }

  /// User IR slot [n] (1-10). The editor lists these as unnamed CAB algorithms, in slot order.
  AlgorithmDef? userIr(int n) {
    final slots = [for (final a in algorithms) if (a.module == 'CAB' && a.name.isEmpty) a]
      ..sort((a, b) => (a.index ?? 0).compareTo(b.index ?? 0));
    if (n < 1 || n > slots.length) return null;
    final a = slots[n - 1];
    return AlgorithmDef(
      module: 'CAB',
      name: 'User IR $n',
      params: a.params,
      baseIndex: a.baseIndex,
      childIndex: a.childIndex,
      index: a.index,
      description: 'User IR slot $n',
    );
  }

  /// Free-text search over names and the real gear each model is based on.
  List<AlgorithmDef> search(String query, {String? module}) {
    final q = query.toLowerCase();
    return [
      for (final a in algorithms)
        if (a.name.isNotEmpty &&
            (module == null || a.module == module) &&
            (a.name.toLowerCase().contains(q) || (a.basedOn?.toLowerCase().contains(q) ?? false)))
          a,
    ];
  }
}
