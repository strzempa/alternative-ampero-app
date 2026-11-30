// Dialogs for files and tools: preset import, Helix import, save as recipe, settings, diagnostics.
import 'dart:convert';
import 'dart:io';

import 'package:ampero_core/ampero_core.dart';
import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_controller.dart';
import '../state/paths.dart';
import '../theme.dart';
import 'controls.dart';

// ------------------------------------------------------------------ file picker (no plugin)

/// Lists matching files in [folder] (created if missing) and takes a typed path too. Returns a path.
Future<String?> _pickFile(BuildContext context, {required String title, required String folder, required List<String> ext}) {
  AppPaths.ensure(folder);
  final files = AppPaths.list(folder, ext);
  final path = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 520,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionLabel(tr.filesIn(folder)),
          const SizedBox(height: Space.s),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280),
            child: files.isEmpty
                ? Text(tr.noFiles, style: TextStyle(color: Palette.textDim))
                : ListView(shrinkWrap: true, children: [
                    for (final f in files)
                      ListTile(
                        dense: true,
                        shape: pillShape(),
                        leading: Icon(Icons.description_outlined, size: 18, color: Palette.textDim),
                        title: Text(f.uri.pathSegments.last),
                        onTap: () => Navigator.pop(c, f.path),
                      ),
                  ]),
          ),
          const SizedBox(height: Space.l),
          TextField(
            controller: path,
            decoration: InputDecoration(hintText: tr.pathHint),
            onSubmitted: (v) => Navigator.pop(c, v.trim().isEmpty ? null : v.trim()),
          ),
        ]),
      ),
      actions: [
        PillButton(label: tr.cancel, style: PillStyle.ghost, onPressed: () => Navigator.pop(c)),
        PillButton(
          label: tr.importAction,
          style: PillStyle.primary,
          onPressed: () => Navigator.pop(c, path.text.trim().isEmpty ? null : path.text.trim()),
        ),
      ],
    ),
  );
}

Future<void> showImportPresetDialog(BuildContext context, AppController app) async {
  final path = await _pickFile(context, title: tr.importPresetTitle, folder: AppPaths.presets, ext: ['.json']);
  if (path != null) await app.importPreset(path);
}

// ------------------------------------------------------------------ Helix

Future<void> showHelixDialog(BuildContext context, AppController app) async {
  final path = await _pickFile(context, title: tr.importHelixTitle, folder: AppPaths.imports, ext: ['.hlx', '.json']);
  if (path == null || !context.mounted) return;
  final h = app.readHelix(path);
  if (h == null || !context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text('${tr.importHelixTitle}: ${h.name}'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr.helixNote, style: TextStyle(color: Palette.textDim, height: 1.4)),
            const SizedBox(height: Space.l),
            SectionLabel(tr.helixReport),
            const SizedBox(height: Space.s),
            for (final line in h.report)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(line, style: const TextStyle(fontFamily: 'Menlo', fontSize: 12.5)),
              ),
            if (h.unmapped.isNotEmpty) ...[
              const SizedBox(height: Space.l),
              SectionLabel(tr.helixUnmapped),
              const SizedBox(height: Space.s),
              for (final line in h.unmapped)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(line, style: TextStyle(fontFamily: 'Menlo', fontSize: 12.5, color: Palette.textDim)),
                ),
            ],
          ]),
        ),
      ),
      actions: [
        PillButton(label: tr.cancel, style: PillStyle.ghost, onPressed: () => Navigator.pop(c)),
        PillButton(
          label: tr.loadIntoOpen,
          style: PillStyle.primary,
          onPressed: h.steps.isEmpty
              ? null
              : () {
                  Navigator.pop(c);
                  app.applyHelix(h);
                },
        ),
      ],
    ),
  );
}

// ------------------------------------------------------------------ save as recipe

Future<void> showSaveRecipeDialog(BuildContext context, AppController app) => showDialog<void>(
      context: context,
      builder: (c) => _SaveRecipeDialog(app: app),
    );

class _SaveRecipeDialog extends StatefulWidget {
  const _SaveRecipeDialog({required this.app});
  final AppController app;

  @override
  State<_SaveRecipeDialog> createState() => _SaveRecipeDialogState();
}

class _SaveRecipeDialogState extends State<_SaveRecipeDialog> {
  final _name = TextEditingController();
  final _artist = TextEditingController();
  final _band = TextEditingController();
  final _era = TextEditingController();
  final _idea = TextEditingController();
  final _srcTitle = TextEditingController();
  final _srcUrl = TextEditingController();
  late String _instrument;
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    final name = widget.app.preset?.name ?? '';
    _instrument = name.startsWith('B ') ? 'bass' : 'guitar';
    _name.text = PresetNameRules.strip(name);
  }

  @override
  void dispose() {
    for (final c in [_name, _artist, _band, _era, _idea, _srcTitle, _srcUrl]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _idea.text.trim().isNotEmpty &&
      _srcTitle.text.trim().isNotEmpty &&
      _srcUrl.text.trim().startsWith('http');

  Future<void> _save() async {
    setState(() => _tried = true);
    if (!_valid) return;
    final path = await widget.app.saveAsRecipe(
      name: _name.text,
      instrument: _instrument,
      idea: _idea.text,
      sourceTitle: _srcTitle.text,
      sourceUrl: _srcUrl.text,
      artist: _artist.text,
      band: _band.text,
      era: _era.text,
    );
    if (path != null && mounted) Navigator.pop(context);
  }

  Widget _field(TextEditingController c, String label, {int lines = 1}) => Padding(
        padding: const EdgeInsets.only(bottom: Space.m),
        child: TextField(
          controller: c,
          minLines: lines,
          maxLines: lines,
          decoration: InputDecoration(labelText: label),
          onChanged: (_) => setState(() {}),
        ),
      );

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(tr.menuSaveRecipe),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(tr.instrument, style: TextStyle(color: Palette.textDim)),
                const SizedBox(width: Space.m),
                for (final (label, value) in [(tr.guitar, 'guitar'), (tr.bass, 'bass')]) ...[
                  PillButton(
                    label: label,
                    dense: true,
                    style: _instrument == value ? PillStyle.primary : PillStyle.outline,
                    onPressed: () => setState(() => _instrument = value),
                  ),
                  const SizedBox(width: Space.s),
                ],
              ]),
              const SizedBox(height: Space.l),
              _field(_name, tr.fieldName),
              Row(children: [
                Expanded(child: _field(_artist, tr.fieldArtist)),
                const SizedBox(width: Space.m),
                Expanded(child: _field(_band, tr.fieldBand)),
              ]),
              _field(_era, tr.fieldEra),
              _field(_idea, tr.fieldIdea, lines: 2),
              _field(_srcTitle, tr.fieldSourceTitle),
              _field(_srcUrl, tr.fieldSourceUrl),
              if (_tried && !_valid) Text(tr.recipeNeeds, style: TextStyle(color: Palette.warn)),
              const SizedBox(height: Space.s),
              Text(tr.recipeWhere(AppPaths.recipes), style: TextStyle(color: Palette.textFaint, fontSize: 12)),
            ]),
          ),
        ),
        actions: [
          PillButton(label: tr.cancel, style: PillStyle.ghost, onPressed: () => Navigator.pop(context)),
          PillButton(label: tr.save, icon: Icons.save_outlined, style: PillStyle.primary, onPressed: _save),
        ],
      );
}

// ------------------------------------------------------------------ settings

Future<void> showSettingsDialog(BuildContext context, AppController app) => showDialog<void>(
      context: context,
      builder: (c) => _SettingsDialog(app: app),
    );

class _SettingsDialog extends StatefulWidget {
  const _SettingsDialog({required this.app});
  final AppController app;

  @override
  State<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<_SettingsDialog> {
  late final _port = TextEditingController(text: '${widget.app.settings.mcpPort}');
  late final _helper = TextEditingController(text: widget.app.settings.helperPath ?? '');

  @override
  void dispose() {
    _port.dispose();
    _helper.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final port = int.tryParse(_port.text.trim());
    final helper = _helper.text.trim();
    await widget.app.updateSettings((s) {
      if (port != null && port > 1023 && port < 65536) s.mcpPort = port;
      s.helperPath = helper.isEmpty ? null : helper;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final s = app.settings;
    final found = app.helperPath;
    return AlertDialog(
      title: Text(tr.menuSettings),
      content: SizedBox(
        width: 540,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectionLabel(tr.language),
            const SizedBox(height: Space.s),
            Wrap(spacing: Space.s, runSpacing: Space.s, children: [
              for (final MapEntry(key: code, value: label) in appLanguages.entries)
                PillButton(
                  label: label,
                  dense: true,
                  style: s.language == code ? PillStyle.primary : PillStyle.outline,
                  onPressed: () async {
                    await app.updateSettings((x) => x.language = code);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
            ]),
            const SizedBox(height: Space.l),
            SectionLabel(tr.theme),
            const SizedBox(height: Space.s),
            Wrap(spacing: Space.s, runSpacing: Space.s, children: [
              for (final t in uiThemes)
                _ThemeTile(
                  theme: t,
                  selected: s.theme == t.id,
                  onTap: () async {
                    await app.updateSettings((x) => x.theme = t.id);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
            ]),
            const SizedBox(height: Space.l),
            SectionLabel('MCP'),
            const SizedBox(height: Space.s),
            Row(children: [
              SizedBox(
                width: 120,
                child: TextField(
                  controller: _port,
                  decoration: InputDecoration(labelText: tr.mcpPort),
                  onSubmitted: (_) => _apply(),
                ),
              ),
              const SizedBox(width: Space.l),
              PillSwitch(
                value: s.mcpAutoStart,
                onChanged: (v) async {
                  await app.updateSettings((x) => x.mcpAutoStart = v);
                  setState(() {});
                },
              ),
              const SizedBox(width: Space.m),
              Expanded(child: Text(tr.mcpAutoStart, style: TextStyle(color: Palette.textDim))),
            ]),
            const SizedBox(height: Space.l),
            SectionLabel(tr.helperPath),
            const SizedBox(height: Space.s),
            TextField(
              controller: _helper,
              decoration: const InputDecoration(hintText: '…/helper/ampero-midi/.build/release/ampero-midi'),
              onSubmitted: (_) async {
                await _apply();
                setState(() {});
              },
            ),
            const SizedBox(height: Space.xs),
            Text(found != null ? tr.helperFound(found) : tr.helperMissing,
                style: TextStyle(fontSize: 12, color: found != null ? Palette.textDim : Palette.warn)),
            if (app.mode == ConnectionMode.demo) ...[
              const SizedBox(height: Space.l),
              SectionLabel(tr.demo),
              const SizedBox(height: Space.s),
              Text(tr.resetDemoBody, style: TextStyle(color: Palette.textDim)),
              const SizedBox(height: Space.s),
              PillButton(
                label: tr.resetDemo,
                style: PillStyle.warn,
                dense: true,
                onPressed: () async {
                  await app.resetDemo();
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
            const SizedBox(height: Space.l),
            SectionLabel(tr.yourFiles),
            const SizedBox(height: Space.s),
            SelectableText(AppPaths.documents, style: TextStyle(color: Palette.textDim, fontSize: 12.5)),
          ]),
        ),
      ),
      actions: [
        PillButton(
          label: tr.close,
          style: PillStyle.primary,
          onPressed: () async {
            await _apply();
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ diagnostics

Future<void> showDiagnosticsDialog(BuildContext context, AppController app) => showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => _DiagnosticsDialog(app: app),
    );

class _DiagnosticsDialog extends StatefulWidget {
  const _DiagnosticsDialog({required this.app});
  final AppController app;

  @override
  State<_DiagnosticsDialog> createState() => _DiagnosticsDialogState();
}

class _DiagnosticsDialogState extends State<_DiagnosticsDialog> {
  final _lines = <String>[];
  bool _running = false;

  Future<void> _run() async {
    final helper = widget.app.helperPath;
    setState(() {
      _running = true;
      _lines.clear();
    });
    if (helper == null) {
      setState(() {
        _lines.add(tr.helperMissing);
        _running = false;
      });
      return;
    }
    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
    final dir = AppPaths.ensure(AppPaths.probes).path;
    MidiHelperTransport? midi;
    try {
      midi = await MidiHelperTransport.start(executable: helper, logPath: '$dir/probe-$stamp.log');
      final report = await probeAmpero(midi, log: (l) {
        if (mounted) setState(() => _lines.add(l));
      });
      final out = '$dir/probe-$stamp.json';
      File(out).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(report));
      _lines.add('');
      _lines.add(tr.diagSaved(out));
    } catch (e) {
      _lines.add('$e');
    } finally {
      await midi?.close();
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(tr.diagnostics),
        content: SizedBox(
          width: 620,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr.diagBody, style: TextStyle(color: Palette.textDim, height: 1.4)),
            const SizedBox(height: Space.l),
            Container(
              height: 300,
              width: double.infinity,
              padding: const EdgeInsets.all(Space.m),
              decoration: BoxDecoration(
                color: Palette.background,
                borderRadius: BorderRadius.circular(Sizes.radiusSmall),
                border: Border.all(color: Palette.line),
              ),
              child: SingleChildScrollView(
                reverse: true,
                child: SelectableText(_lines.isEmpty ? '—' : _lines.join('\n'),
                    style: const TextStyle(fontFamily: 'Menlo', fontSize: 12, height: 1.4)),
              ),
            ),
          ]),
        ),
        actions: [
          PillButton(label: tr.close, style: PillStyle.ghost, onPressed: _running ? null : () => Navigator.pop(context)),
          PillButton(
            label: _running ? tr.diagRunning : tr.diagStart,
            icon: Icons.play_arrow_rounded,
            style: PillStyle.primary,
            onPressed: _running ? null : _run,
          ),
        ],
      );
}

/// A theme preview: its own colours, whatever the current theme is.
class _ThemeTile extends StatelessWidget {
  const _ThemeTile({required this.theme, required this.selected, required this.onTap});

  final UiTheme theme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(t.radius),
        child: Container(
          width: 164,
          padding: const EdgeInsets.all(Space.m),
          decoration: BoxDecoration(
            color: t.background,
            borderRadius: BorderRadius.circular(t.radius),
            border: Border.all(color: selected ? Palette.accent : t.line, width: selected ? 2 : 1),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              for (final m in ['FX1', 'AMP', 'CAB', 'DLY', 'RVB'])
                Container(
                  width: 22,
                  height: 6,
                  margin: const EdgeInsetsDirectional.only(end: 4),
                  decoration: BoxDecoration(color: t.modules[m], borderRadius: BorderRadius.circular(t.radiusSmall)),
                ),
            ]),
            const SizedBox(height: Space.s),
            Row(children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(shape: BoxShape.circle, color: t.accent),
              ),
              const SizedBox(width: Space.s),
              Expanded(
                child: Text(t.name,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: t.text, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
            ]),
            const SizedBox(height: 2),
            Text(t.inspiredBy == null ? ' ' : tr.themeInspired(t.inspiredBy!),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: t.textDim, fontSize: 11)),
          ]),
        ),
    );
  }
}
