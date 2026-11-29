// Line 6 Helix / HX Stomp preset (.hlx) -> a proposed Ampero Mini chain.
//
// A .hlx is JSON: data.tone.dsp0/dsp1 hold block0..N (and cab0..N) with "@model" ids such as
// "HD2_AmpBritPlexiBrt", "@enabled", "@position" and parameters as 0..1 floats. We map by keywords in
// the model id (the real gear it names), not by an exhaustive id table, and say what could not be
// mapped. The Mini's chain is fixed with two slots before the amp, so extra blocks are dropped and
// reported. Everything here is a proposal for the player to tune by ear.

import '../catalog/catalog.dart';
import '../library/recipe.dart';

class HelixImport {
  HelixImport({required this.name, required this.steps, required this.report, required this.unmapped});

  /// The Helix preset's name.
  final String name;

  /// Ampero chain to apply (with applyChain).
  final List<RecipeStep> steps;

  /// One line per mapped block: "Helix X -> AMP Marshell 50+".
  final List<String> report;

  /// Blocks with no Ampero equivalent, or with no free slot.
  final List<String> unmapped;
}

enum _Kind { amp, cab, drive, comp, wah, mod, delay, reverb, gate, eq, pitch, other }

class _Rule {
  const _Rule(this.kind, this.keywords, this.algorithm);
  final _Kind kind;
  final List<String> keywords;
  final String algorithm;
}

// Checked in order; the first rule whose keyword is in the lowercased model id wins.
const _rules = <_Rule>[
  // amps (Helix names the real amp in the id)
  _Rule(_Kind.amp, ['plexi'], 'Marshell 50+'),
  _Rule(_Kind.amp, ['brit2204', '2204', '2203', 'jcm800'], 'Marshell 800'),
  _Rule(_Kind.amp, ['britj45', 'j45', 'jtm45'], 'Marshell 45+'),
  _Rule(_Kind.amp, ['jcm900', 'brit900'], 'Marshell 900'),
  _Rule(_Kind.amp, ['rectifire', 'recti'], 'Rector Dual M'),
  _Rule(_Kind.amp, ['caliiv', 'markiv', 'mkiv'], 'Messe IV Lead 1'),
  _Rule(_Kind.amp, ['caliiic', 'iicplus', 'iic+', 'mkiic'], 'Messe IIC+ 1'),
  _Rule(_Kind.amp, ['texasstar', 'lonestar'], 'Superstar Drive'),
  _Rule(_Kind.amp, ['essex', 'a30', 'ac30'], 'Voxy 30HW TB'),
  _Rule(_Kind.amp, ['usdeluxe', 'deluxe'], 'Black Prince'),
  _Rule(_Kind.amp, ['usdouble', 'twin'], 'Black Twin'),
  _Rule(_Kind.amp, ['tweedblues', 'bassman'], 'Baseman Bright'),
  _Rule(_Kind.amp, ['tweed'], 'Tweed Lux'),
  _Rule(_Kind.amp, ['panama', '5150', '6505'], 'Eddie 51'),
  _Rule(_Kind.amp, ['benzin', 'diezel', 'vh4'], 'Dizzle VH B'),
  _Rule(_Kind.amp, ['solo100', 'solo', 'soldano', 'slo'], 'Soloist 100 Lead'),
  _Rule(_Kind.amp, ['placater', 'friedman'], 'Fryman B1'),
  _Rule(_Kind.amp, ['matchstick', 'matchless'], 'Match 30 Clean'),
  _Rule(_Kind.amp, ['mandarin', 'rocker', 'orange'], 'Tangerine R100'),
  _Rule(_Kind.amp, ['meteor', 'engl', 'angl', 'revv'], 'Engle Saga 1'),
  _Rule(_Kind.amp, ['jazzrivet', 'jc120', 'jazz'], 'Jazz Clean'),
  _Rule(_Kind.amp, ['svbeast', 'svt', 'tuckngo'], 'Ampage Classic'),
  _Rule(_Kind.amp, ['b15', 'flip', 'cougar'], 'Ampage Flip'),
  _Rule(_Kind.amp, ['shiva', 'bogner', 'uber'], 'Glacian Drive'),
  // cabs
  _Rule(_Kind.cab, ['8x10'], 'Ampage 8x10'),
  _Rule(_Kind.cab, ['4x10sv', '4x10ampeg', 'svt410', '4x10svt'], 'Ampage 4x10'),
  _Rule(_Kind.cab, ['4x10'], 'Baseman 4x10'),
  _Rule(_Kind.cab, ['1x15'], 'Flip Top 1x15'),
  _Rule(_Kind.cab, ['uber'], 'Urban 4x12'),
  _Rule(_Kind.cab, ['cali', 'recti', 'mesa'], 'Rector 4x12'),
  _Rule(_Kind.cab, ['mandarin', 'orange'], 'Tang 4x12'),
  _Rule(_Kind.cab, ['xxl', 'soldano'], 'Soloist 4x12'),
  _Rule(_Kind.cab, ['greenback', '1960', 'brit'], 'UK Lead 4x12'),
  _Rule(_Kind.cab, ['blue', 'essex', 'silver'], 'Voxy 2x12'),
  _Rule(_Kind.cab, ['double', 'twin'], 'Black Twin 2x12'),
  _Rule(_Kind.cab, ['usdeluxe', '1x12us', 'deluxe'], 'Black Lux 1x12'),
  _Rule(_Kind.cab, ['4x12'], 'UK Lead 4x12'),
  _Rule(_Kind.cab, ['2x12'], 'Boutique 2x12'),
  _Rule(_Kind.cab, ['1x12'], 'UK G12M 1x12'),
  // drives and boosts
  _Rule(_Kind.drive, ['scream808', '808', 'tubescreamer', 'ts9'], 'Green Drive'),
  _Rule(_Kind.drive, ['teemah', 'timmy'], 'Magic T'),
  _Rule(_Kind.drive, ['minotaur', 'klon'], 'Magic T'),
  _Rule(_Kind.drive, ['kinky', 'epbooster'], 'Enhancer'),
  _Rule(_Kind.drive, ['deezone', 'ds1'], 'Smooth Dist'),
  _Rule(_Kind.drive, ['vermin', 'proco', 'rat2'], 'Black Tail'),
  _Rule(_Kind.drive, ['trianglefuzz', 'ramfuzz', 'muff'], 'Big Pie'),
  _Rule(_Kind.drive, ['arbitrator', 'fuzzface'], 'Face Fuzz'),
  _Rule(_Kind.drive, ['tonebender', 'bender'], 'Bend Fuzz'),
  _Rule(_Kind.drive, ['sovereign', 'heirapparent', 'bluesbreaker'], 'Blues Butter'),
  _Rule(_Kind.drive, ['horizon', 'precision'], 'Precise Attack'),
  _Rule(_Kind.drive, ['compulsive', 'stupor', 'ocd'], 'Super Drive'),
  _Rule(_Kind.drive, ['obsidian', 'darkglass', 'bass'], 'Bass Crusher'),
  _Rule(_Kind.drive, ['boost'], 'Affinity Boost'),
  _Rule(_Kind.drive, ['dist', 'drive', 'fuzz', 'od'], 'Green Drive'),
  // compressors, wahs
  _Rule(_Kind.comp, ['redsqueeze', 'dynacomp', 'ross'], 'Comprosso'),
  _Rule(_Kind.comp, ['compressor', 'comp', 'squeeze'], 'Squeezer'),
  _Rule(_Kind.wah, ['chrome', 'throaty', 'vox'], 'Voxy Wah'),
  _Rule(_Kind.wah, ['wah', 'teardrop', 'fassel'], 'Cry Wah'),
  // pitch
  _Rule(_Kind.pitch, ['whammy', 'pitchwham', 'pitch', 'octave'], 'Classic PS'),
  // modulation
  _Rule(_Kind.mod, ['70schorus', 'ce1'], 'Grand Choruium'),
  _Rule(_Kind.mod, ['trinity', 'dytronics'], 'Liquid C'),
  _Rule(_Kind.mod, ['chorus'], 'Aozora Chorus'),
  _Rule(_Kind.mod, ['scriptmodphase', 'script', 'phase90'], '90 Phaser'),
  _Rule(_Kind.mod, ['phaser', 'phase'], 'Green Phaser'),
  _Rule(_Kind.mod, ['vibe', 'univibe'], 'Revolver'),
  _Rule(_Kind.mod, ['flanger'], 'Jetter'),
  _Rule(_Kind.mod, ['trem'], 'Custom Trem'),
  // delay, reverb, gate, eq
  _Rule(_Kind.delay, ['adriatic', 'elephantman', 'memoryman'], 'Recaller'),
  _Rule(_Kind.delay, ['transistor', 'tape', 'cosmos', 'echoplex'], 'Mag Eko'),
  _Rule(_Kind.delay, ['bucket', 'analog'], 'Analog Eko'),
  _Rule(_Kind.delay, ['pingpong'], 'Ping Pong'),
  _Rule(_Kind.delay, ['reverse'], 'Backmask'),
  _Rule(_Kind.delay, ['multi'], 'Multi Head'),
  _Rule(_Kind.delay, ['vintagedigital'], 'Vintage Rack'),
  _Rule(_Kind.delay, ['delay', 'echo'], 'Pure Eko'),
  _Rule(_Kind.reverb, ['shimmer', 'glitz'], 'Shimmer'),
  _Rule(_Kind.reverb, ['plate'], 'Plate'),
  _Rule(_Kind.reverb, ['spring'], 'Spring'),
  _Rule(_Kind.reverb, ['hall'], 'Hall'),
  _Rule(_Kind.reverb, ['church', 'chamber', 'cave'], 'Church'),
  _Rule(_Kind.reverb, ['cloud', 'ganymede', 'searchlight', 'octo'], 'Cloud'),
  _Rule(_Kind.reverb, ['reverb', 'room'], 'Room'),
  _Rule(_Kind.gate, ['gate', 'noise'], 'Smart Gate'),
  _Rule(_Kind.eq, ['eq', 'graphic', 'parametric'], 'Graphic EQ'),
];

_Kind _kindOf(String id) {
  if (id.contains('cab') && !id.contains('ampcab')) return _Kind.cab;
  if (id.contains('amp') && !id.contains('ampeq')) return _Kind.amp;
  if (id.contains('dist') || id.contains('drive') || id.contains('fuzz') || id.contains('boost')) return _Kind.drive;
  if (id.contains('compressor') || id.contains('comp')) return _Kind.comp;
  if (id.contains('wah')) return _Kind.wah;
  if (id.contains('pitch') || id.contains('whammy')) return _Kind.pitch;
  if (id.contains('delay') || id.contains('echo')) return _Kind.delay;
  if (id.contains('reverb')) return _Kind.reverb;
  if (id.contains('gate')) return _Kind.gate;
  if (id.contains('eq')) return _Kind.eq;
  if (['chorus', 'phaser', 'flanger', 'trem', 'vibe', 'rotary', 'mod'].any(id.contains)) return _Kind.mod;
  return _Kind.other;
}

_Rule? _match(String id, _Kind kind) {
  for (final r in _rules) {
    if (r.kind == kind && r.keywords.any(id.contains)) return r;
  }
  return null;
}

// Helix parameter names for each Ampero parameter, in order of preference.
const _synonyms = <String, List<String>>{
  'Gain': ['Drive', 'Gain', 'Distortion', 'Fuzz', 'Sustain'],
  'Fuzz': ['Fuzz', 'Drive', 'Gain', 'Sustain'],
  'Sustain': ['Sustain', 'Drive', 'Threshold'],
  'Bass': ['Bass', 'Low'],
  'Middle': ['Mid', 'Middle'],
  'Treble': ['Treble', 'High'],
  'Presence': ['Presence'],
  'Tone': ['Tone', 'Treble'],
  'Master': ['Master', 'ChVol'],
  'Output': ['Master', 'ChVol', 'Level', 'Output'],
  'Level': ['Level', 'Output'],
  'Mix': ['Mix'],
  'Feedback': ['Feedback'],
  'Time': ['Time'],
  'Decay': ['Decay'],
  'Pre Delay': ['Predelay', 'PreDelay'],
  'Rate': ['Speed', 'Rate'],
  'Depth': ['Depth'],
  'Threshold': ['Threshold'],
};

Object? _convert(ParamDef p, Object helix) {
  if (p.kind == ParamKind.menu) return null; // menus differ between brands
  if (helix is bool) return p.kind == ParamKind.switch_ ? (helix ? 1 : 0) : null;
  if (helix is! num) return null;
  num v;
  if (p.name == 'Time') {
    v = helix <= 10 ? helix * 1000 : helix; // Helix stores delay time in seconds
  } else if (p.name == 'Pre Delay') {
    v = helix <= 1 ? helix * 1000 : helix;
  } else if (helix >= 0 && helix <= 1 && p.max > 1) {
    v = p.min + helix * (p.max - p.min); // Helix knobs are 0..1
  } else {
    v = helix;
  }
  final snapped = p.min + ((v - p.min) / p.step).round() * p.step;
  final clamped = snapped.clamp(p.min, p.max);
  return clamped == clamped.roundToDouble() ? clamped.round() : clamped;
}

Map<String, Object> _settings(AlgorithmDef alg, Map<String, dynamic> block) {
  final out = <String, Object>{};
  final volumeIsGain = alg.module == 'AMP' && alg.param('Gain') == null && alg.param('Volume') != null;
  for (final p in alg.params) {
    final names = p.name == 'Volume'
        ? (volumeIsGain ? ['Drive', 'Gain'] : ['Level', 'ChVol', 'Volume', 'Output'])
        : (_synonyms[p.name] ?? [p.name]);
    for (final n in names) {
      final raw = block[n];
      if (raw == null) continue;
      final v = _convert(p, raw as Object);
      if (v != null) {
        out[p.name] = v;
        break;
      }
    }
  }
  return out;
}

/// Maps a parsed .hlx onto the Mini. Only algorithms present in [catalog] are used.
HelixImport importHelix(Map<String, dynamic> hlx, AmperoCatalog catalog) {
  final data = hlx['data'] as Map<String, dynamic>? ?? hlx;
  final tone = data['tone'] as Map<String, dynamic>? ?? const {};
  final meta = data['meta'] as Map<String, dynamic>? ?? const {};
  final name = (meta['name'] as String?)?.trim().isNotEmpty == true ? meta['name'] as String : 'Helix import';

  // blocks in signal order: dsp0 then dsp1, by @position (path 0 before path 1)
  final blocks = <Map<String, dynamic>>[];
  for (final dsp in ['dsp0', 'dsp1']) {
    final d = tone[dsp] as Map<String, dynamic>?;
    if (d == null) continue;
    final here = <Map<String, dynamic>>[];
    for (final e in d.entries) {
      if (e.value is Map<String, dynamic> && (e.key.startsWith('block') || e.key.startsWith('cab'))) {
        final b = e.value as Map<String, dynamic>;
        if (b['@model'] is String) here.add({...b, '@key': e.key});
      }
    }
    here.sort((a, b) {
      final pa = ((a['@path'] as num?) ?? 0).compareTo((b['@path'] as num?) ?? 0);
      if (pa != 0) return pa;
      final ka = (a['@key'] as String).startsWith('cab') ? 1 : 0;
      final kb = (b['@key'] as String).startsWith('cab') ? 1 : 0;
      final pos = ((a['@position'] as num?) ?? 0).compareTo((b['@position'] as num?) ?? 0);
      return pos != 0 ? pos : ka.compareTo(kb);
    });
    blocks.addAll(here);
  }

  final byModule = <String, RecipeStep>{};
  final report = <String>[];
  final unmapped = <String>[];
  var ampSeen = false;
  final pre = ['FX1', 'FX2'];

  void place(String module, AlgorithmDef alg, Map<String, dynamic> block, String model) {
    byModule[module] = RecipeStep(
      module: module,
      algorithm: alg.name,
      enabled: block['@enabled'] as bool? ?? true,
      settings: _settings(alg, block),
      note: 'from Helix $model',
    );
    report.add('$model -> $module ${alg.name}');
  }

  for (final b in blocks) {
    final model = b['@model'] as String;
    final id = model.toLowerCase().replaceAll(RegExp('^hd2_'), '').replaceAll(RegExp('[^a-z0-9+]'), '');
    final kind = (b['@key'] as String).startsWith('cab') ? _Kind.cab : _kindOf(id);
    final rule = _match(id, kind);
    if (rule == null) {
      unmapped.add('$model: no Ampero equivalent');
      continue;
    }
    String? module;
    switch (kind) {
      case _Kind.amp:
        module = byModule.containsKey('AMP') ? null : 'AMP';
        ampSeen = true;
      case _Kind.cab:
        module = byModule.containsKey('CAB') ? null : 'CAB';
      case _Kind.gate:
        module = byModule.containsKey('NR') ? null : 'NR';
      case _Kind.eq:
        module = byModule.containsKey('EQ') ? null : 'EQ';
      case _Kind.delay:
        module = byModule.containsKey('DLY') ? null : 'DLY';
      case _Kind.reverb:
        module = byModule.containsKey('RVB') ? null : 'RVB';
      case _Kind.drive || _Kind.comp || _Kind.wah:
        module = pre.firstWhere((m) => !byModule.containsKey(m), orElse: () => '');
        if (module.isEmpty) module = null;
      case _Kind.mod || _Kind.pitch:
        // before the amp it may take a free FX1/FX2 slot, otherwise FX3
        final free = ampSeen ? null : pre.where((m) => !byModule.containsKey(m)).firstOrNull;
        module = free ?? (byModule.containsKey('FX3') ? null : 'FX3');
      case _Kind.other:
        module = null;
    }
    if (module == null) {
      unmapped.add('$model: no free ${kind.name} slot on the Mini');
      continue;
    }
    final alg = catalog.find(module, rule.algorithm);
    if (alg == null) {
      unmapped.add('$model: ${rule.algorithm} is not in this catalog');
      continue;
    }
    place(module, alg, b, model);
  }

  final steps = [for (final m in amperoModules) if (byModule[m] != null) byModule[m]!];
  return HelixImport(name: name, steps: steps, report: report, unmapped: unmapped);
}
