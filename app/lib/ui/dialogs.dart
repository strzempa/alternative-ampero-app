import 'dart:convert';

import 'package:ampero_core/ampero_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import 'controls.dart';

Future<bool> confirmDiscard(BuildContext context, String name) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr.discardTitle),
        content: Text(tr.discardBody(name)),
        actions: [
          PillButton(label: tr.stay, style: PillStyle.ghost, onPressed: () => Navigator.pop(c, false)),
          PillButton(label: tr.discard, style: PillStyle.warn, onPressed: () => Navigator.pop(c, true)),
        ],
      ),
    ) ??
    false;

/// Save, asking first when the pedal's slot was only guessed at connect time.
Future<void> saveWithConfirm(BuildContext context, AppController app) async {
  final p = app.preset;
  if (p == null || !p.unsaved) return;
  if (!app.saveNeedsSlotConfirm) return app.save();
  final slot = app.slotLabel(p.slot);
  final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(tr.confirmSlotTitle(slot)),
          content: Text(tr.confirmSlotBody(p.name, slot)),
          actions: [
            PillButton(label: tr.stay, style: PillStyle.ghost, onPressed: () => Navigator.pop(c, false)),
            PillButton(label: tr.save, style: PillStyle.primary, onPressed: () => Navigator.pop(c, true)),
          ],
        ),
      ) ??
      false;
  if (ok) await app.confirmSlotAndSave();
}

/// The assistant asked to save: the player reads this code back to it (SaveGate).
Future<void> showSaveCodeDialog(BuildContext context, AppController app) {
  var closing = false;
  return showDialog<void>(
      context: context,
      builder: (c) => ListenableBuilder(
        listenable: app.mcp,
        builder: (c, _) {
          final code = app.mcp.pendingCode;
          // saved or cancelled: close this dialog once
          if (code == null && !closing) {
            closing = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (c.mounted) Navigator.of(c).pop();
            });
          }
          return AlertDialog(
            title: Row(children: [
              const Led(on: true, color: Palette.assistant),
              const SizedBox(width: Space.m),
              Expanded(child: Text(tr.saveCodeTitle(app.mcp.pendingPreset ?? ''))),
            ]),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(tr.saveCodeBody, style: const TextStyle(color: Palette.textDim)),
              const SizedBox(height: Space.l),
              SelectableText(code ?? '----',
                  style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 10,
                      color: Palette.assistant,
                      shadows: [Shadow(color: Color(0x884FD1C5), blurRadius: 18)])),
            ]),
            actions: [
              PillButton(label: tr.dontSave, style: PillStyle.ghost, onPressed: app.mcp.clearPending),
            ],
          );
        },
      ),
  );
}

Future<void> showMcpDialog(BuildContext context, AppController app) => showDialog<void>(
      context: context,
      builder: (c) => ListenableBuilder(
        listenable: app.mcp,
        builder: (c, _) => AlertDialog(
          title: Text(tr.mcpTitle),
          content: SizedBox(
            width: 520,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr.mcpBody, style: const TextStyle(color: Palette.textDim, height: 1.4)),
              const SizedBox(height: Space.l),
              Row(children: [
                PillSwitch(value: app.mcp.running, onChanged: app.setMcp),
                const SizedBox(width: Space.m),
                Expanded(child: Text(app.mcp.running ? app.mcp.url : tr.mcpOff, style: const TextStyle(color: Palette.textDim))),
              ]),
              if (app.mcp.error != null) ...[
                const SizedBox(height: Space.s),
                Text(app.mcp.error!, style: const TextStyle(color: Palette.warn)),
              ],
              const SizedBox(height: Space.l),
              SectionLabel(tr.mcpConfigLabel),
              const SizedBox(height: Space.s),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(Space.m),
                decoration: BoxDecoration(
                  color: Palette.background,
                  borderRadius: BorderRadius.circular(Sizes.radiusSmall),
                  border: Border.all(color: Palette.line),
                ),
                child: SelectableText(app.mcp.configSnippet,
                    style: const TextStyle(fontFamily: 'Menlo', fontSize: 12.5, height: 1.4)),
              ),
            ]),
          ),
          actions: [
            PillButton(
              label: tr.copyConfig,
              icon: Icons.copy_rounded,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: app.mcp.configSnippet));
                if (c.mounted) ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(tr.copied)));
              },
            ),
            PillButton(label: tr.close, style: PillStyle.ghost, onPressed: () => Navigator.pop(c)),
          ],
        ),
      ),
    );

/// Algorithm list for a module, searchable by name and by the real gear it models.
Future<String?> pickAlgorithm(BuildContext context, AmperoCatalog catalog, String module, {String? current}) {
  final all = [
    ...catalog.inModule(module),
    if (module == 'CAB')
      for (var n = 1; n <= 10; n++)
        if (catalog.userIr(n) != null) catalog.userIr(n)!,
  ];
  return showDialog<String>(
    context: context,
    builder: (c) => _AlgorithmPicker(module: module, all: all, current: current),
  );
}

class _AlgorithmPicker extends StatefulWidget {
  const _AlgorithmPicker({required this.module, required this.all, this.current});
  final String module;
  final List<AlgorithmDef> all;
  final String? current;

  @override
  State<_AlgorithmPicker> createState() => _AlgorithmPickerState();
}

class _AlgorithmPickerState extends State<_AlgorithmPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final q = _q.toLowerCase();
    final shown = [
      for (final a in widget.all)
        if (q.isEmpty || a.name.toLowerCase().contains(q) || (a.basedOn ?? '').toLowerCase().contains(q)) a,
    ];
    final color = Palette.module(widget.module);
    return AlertDialog(
      title: Text(tr.pickAlgorithmTitle(widget.module)),
      content: SizedBox(
        width: 480,
        height: 520,
        child: Column(children: [
          TextField(
            autofocus: true,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: tr.pickSearchHint),
            onChanged: (v) => setState(() => _q = v),
          ),
          const SizedBox(height: Space.m),
          Expanded(
            child: ListView.builder(
              itemCount: shown.length,
              itemBuilder: (c, i) {
                final a = shown[i];
                final selected = a.name == widget.current;
                return ListTile(
                  dense: true,
                  shape: const StadiumBorder(),
                  selected: selected,
                  selectedTileColor: color.withAlpha(30),
                  leading: Led(on: selected, color: color, size: 8),
                  title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: a.basedOn == null ? null : Text(a.basedOn!, style: const TextStyle(color: Palette.textDim)),
                  onTap: () => Navigator.pop(context, a.name),
                );
              },
            ),
          ),
        ]),
      ),
      actions: [PillButton(label: tr.cancel, style: PillStyle.ghost, onPressed: () => Navigator.pop(context))],
    );
  }
}

Future<void> showRecipeDialog(BuildContext context, AppController app, Recipe r) {
  final j = r.json;
  final rig = (j['real_rig'] as Map<String, dynamic>?) ?? const {};
  final sources = (j['sources'] as List<dynamic>?) ?? const [];
  final captures = (j['captures'] as List<dynamic>?) ?? const [];
  String rigText(Object? v) => v is List ? v.join(', ') : '$v';
  return showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(r.name.replaceFirst(' - starting point', '')),
      content: SizedBox(
        width: 600,
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.idea, style: const TextStyle(fontSize: 15, height: 1.45)),
            const SizedBox(height: Space.l),
            if (rig.isNotEmpty) ...[
              SectionLabel(tr.realRig),
              const SizedBox(height: Space.s),
              for (final e in rig.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: '${e.key}: ', style: const TextStyle(color: Palette.textDim)),
                    TextSpan(text: rigText(e.value)),
                  ])),
                ),
              const SizedBox(height: Space.l),
            ],
            SectionLabel(tr.confidence),
            const SizedBox(height: Space.s),
            Text(r.confidence, style: const TextStyle(color: Palette.textDim, height: 1.4)),
            if (captures.isNotEmpty) ...[
              const SizedBox(height: Space.l),
              SectionLabel(tr.namVariant),
              const SizedBox(height: Space.s),
              for (final cp in captures.cast<Map<String, dynamic>>())
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('${cp['module']} / ${cp['algorithm']}: ${cp['title']}', style: const TextStyle(fontSize: 13)),
                ),
              Text(tr.namFilesNote, style: const TextStyle(color: Palette.textFaint, fontSize: 12)),
            ],
            const SizedBox(height: Space.l),
            SectionLabel(tr.sources),
            const SizedBox(height: Space.s),
            for (final s in sources.cast<Map<String, dynamic>>())
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: SelectableText('${s['title']}\n${s['url']}',
                    style: const TextStyle(fontSize: 12.5, color: Palette.textDim, height: 1.35)),
              ),
          ]),
        ),
      ),
      actions: [
        PillButton(label: tr.close, style: PillStyle.ghost, onPressed: () => Navigator.pop(c)),
        if (captures.isNotEmpty)
          PillButton(
            label: tr.loadWithNam,
            icon: Icons.memory_rounded,
            onPressed: () {
              Navigator.pop(c);
              app.applyRecipe(r, captures: true);
            },
          ),
        PillButton(
          label: tr.load,
          icon: Icons.download_rounded,
          style: PillStyle.primary,
          onPressed: () {
            Navigator.pop(c);
            app.applyRecipe(r);
          },
        ),
      ],
    ),
  );
}

/// Pretty JSON for debugging views.
String prettyJson(Object? o) => const JsonEncoder.withIndent('  ').convert(o);
