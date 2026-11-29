// The capture variant of a recipe, with a measured EQ correction for each NAM-converted Sound Clone.
//
// Ampero Editor's NAM -> .clo conversion is reported to add low end that the Clone block's own Bass
// knob cannot remove. tools/clone_calibrate.py measures the difference per capture and stores it in
// library/compensation.json (dB per Graphic EQ band, 0 at 1 kHz). Here it is folded into the EQ
// module when a recipe is applied with its captures. See docs/NAM_BASS.md.

import 'dart:convert';
import 'dart:io';

import 'recipe.dart';

const graphicEqBands = ['31Hz', '63Hz', '125Hz', '250Hz', '500Hz', '1kHz', '2kHz', '4kHz', '8kHz', '16kHz'];
const _limitDb = 12.0;

class CompensationTable {
  CompensationTable(Map<String, Map<String, double>> byUrl) : _byUrl = Map.unmodifiable(byUrl);

  factory CompensationTable.empty() => CompensationTable(const {});

  factory CompensationTable.fromJson(Map<String, dynamic> j) {
    final out = <String, Map<String, double>>{};
    for (final e in ((j['captures'] as Map<String, dynamic>?) ?? const {}).entries) {
      final bands = (e.value as Map<String, dynamic>)['bands_db'] as Map<String, dynamic>? ?? const {};
      out[e.key] = {for (final b in bands.entries) b.key: (b.value as num).toDouble()};
    }
    return CompensationTable(out);
  }

  /// A missing file means nothing has been measured yet.
  static CompensationTable load(String path) {
    final f = File(path);
    if (!f.existsSync()) return CompensationTable.empty();
    return CompensationTable.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
  }

  final Map<String, Map<String, double>> _byUrl;

  Map<String, double>? forUrl(String url) => _byUrl[url];
  int get length => _byUrl.length;
}

class CaptureVariant {
  CaptureVariant({required this.chain, required this.correction, required this.notes, required this.unmeasured});

  final List<RecipeStep> chain;

  /// Sum of the corrections of every measured Sound Clone in the chain, dB per Graphic EQ band.
  final Map<String, double> correction;

  /// What was changed to apply the correction, or why part of it could not be.
  final List<String> notes;

  /// Sound Clones without a measurement: expect more low end than the original capture.
  final List<String> unmeasured;

  Map<String, dynamic> toReport() => {
        'correction_db': correction,
        'notes': notes,
        if (unmeasured.isNotEmpty)
          'unmeasured_captures': unmeasured,
        if (unmeasured.isNotEmpty)
          'warning': 'These clones are not measured yet. NAM conversion in Ampero Editor tends to add low '
              'end; measure them with tools/clone_calibrate.py, or cut the bass by ear in the EQ module.',
      };
}

/// Whole dB (Graphic EQ and Para EQ store -12..+12 as 0..24) inside the +/-12 dB range.
int _clamp(double v) => v.round().clamp(-_limitDb.toInt(), _limitDb.toInt()).toInt();

double _mean(Map<String, double> c, List<String> bands) =>
    bands.map((b) => c[b] ?? 0).reduce((a, b) => a + b) / bands.length;

/// The recipe's chain with its captures in place of the built-in blocks they replace, and the
/// measured correction of every Sound Clone folded into the EQ module.
CaptureVariant buildCaptureVariant(Recipe recipe, CompensationTable table) {
  final byModule = <String, RecipeStep>{for (final s in recipe.chain) s.module: s};
  final correction = {for (final b in graphicEqBands) b: 0.0};
  final notes = <String>[];
  final unmeasured = <String>[];

  for (final c in (recipe.json['captures'] as List<dynamic>? ?? const [])) {
    final cap = c as Map<String, dynamic>;
    final step = RecipeStep.fromJson(cap);
    final replaced = byModule[step.module];
    byModule[step.module] = RecipeStep(
      module: step.module,
      algorithm: step.algorithm,
      enabled: replaced?.enabled ?? true,
      settings: step.settings,
      note: step.note,
    );
    if (!step.algorithm.startsWith('Sound Clone')) continue; // user IRs are not converted
    final measured = table.forUrl(cap['url'] as String);
    if (measured == null) {
      unmeasured.add('${step.module}/${step.algorithm}: ${cap['title']}');
      continue;
    }
    for (final b in graphicEqBands) {
      correction[b] = correction[b]! + (measured[b] ?? 0);
    }
  }

  final needed = correction.values.any((v) => v.round() != 0);
  if (needed) {
    final eq = byModule['EQ'];
    if (eq == null || eq.algorithm == 'Graphic EQ') {
      final settings = <String, Object>{...?eq?.settings};
      for (final b in graphicEqBands) {
        settings[b] = _clamp(((settings[b] as num?)?.toDouble() ?? 0) + correction[b]!);
      }
      byModule['EQ'] = RecipeStep(
          module: 'EQ', algorithm: 'Graphic EQ', settings: settings, note: 'NAM conversion correction');
      notes.add(eq == null ? 'added Graphic EQ with the correction' : 'added the correction to the Graphic EQ');
    } else if (eq.algorithm == 'Para EQ') {
      // Keep the recipe's parametric bands; the correction goes into the shelves.
      final settings = <String, Object>{...eq.settings};
      final low = _mean(correction, const ['31Hz', '63Hz', '125Hz']);
      final high = _mean(correction, const ['8kHz', '16kHz']);
      settings['Lo Shelf'] = _clamp(((settings['Lo Shelf'] as num?)?.toDouble() ?? 0) + low);
      settings['Hi Shelf'] = _clamp(((settings['Hi Shelf'] as num?)?.toDouble() ?? 0) + high);
      byModule['EQ'] = RecipeStep(module: 'EQ', algorithm: 'Para EQ', settings: settings, note: eq.note);
      notes.add('Para EQ: Lo Shelf ${_signed(low)} dB, Hi Shelf ${_signed(high)} dB');
      for (final b in const ['250Hz', '500Hz', '2kHz', '4kHz']) {
        if (correction[b]!.abs() >= 2) notes.add('not corrected (Para EQ busy): $b ${_signed(correction[b]!)} dB');
      }
    } else {
      notes.add('EQ module holds ${eq.algorithm}; correction not applied. Switch EQ to Graphic EQ to apply it.');
    }
    // The new EQ steps above are enabled; say so when the recipe had the EQ off.
    if (eq != null && !eq.enabled && !identical(byModule['EQ'], eq)) {
      notes.add('turned the EQ module on for the correction');
    }
  }

  return CaptureVariant(
    chain: byModule.values.toList(),
    correction: correction,
    notes: notes,
    unmeasured: unmeasured,
  );
}

String _signed(double v) => '${v.round() >= 0 ? '+' : ''}${v.round()}';
