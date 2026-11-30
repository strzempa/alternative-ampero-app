// The selected block: its algorithm (with the real gear it models), on/off, and every parameter.
import 'package:ampero_core/ampero_core.dart';
import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import 'controls.dart';
import 'dialogs.dart';
import 'knob.dart';

class BlockPanel extends StatelessWidget {
  const BlockPanel({super.key, required this.app, required this.module});
  final AppController app;
  final String module;

  @override
  Widget build(BuildContext context) {
    final block = app.preset?.blocks[module];
    final alg = app.algorithmOf(module);
    if (block == null || alg == null) {
      return Panel(child: Text(tr.pickBlock, style: const TextStyle(color: Palette.textDim)));
    }
    final color = Palette.module(module);
    final knobs = [for (final p in alg.params) if (p.kind != ParamKind.menu && p.kind != ParamKind.switch_) p];
    final menus = [for (final p in alg.params) if (p.kind == ParamKind.menu) p];
    final switches = [for (final p in alg.params) if (p.kind == ParamKind.switch_) p];

    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: 6),
            decoration: ShapeDecoration(color: color.withAlpha(36), shape: StadiumBorder(side: BorderSide(color: color))),
            child: Text(module, style: TextStyle(color: color, fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 12)),
          ),
          const SizedBox(width: Space.m),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => _pick(context),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Flexible(
                    child: Text(alg.name.isEmpty ? block.algorithm : alg.name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  ),
                  const Icon(Icons.expand_more_rounded, color: Palette.textDim),
                ]),
              ),
              if (alg.basedOn != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(tr.basedOn(alg.basedOn!), style: const TextStyle(color: Palette.textDim, fontSize: 12.5)),
                ),
            ]),
          ),
          PillSwitch(value: block.enabled, onChanged: (v) => app.setEnabled(module, v)),
        ]),
        if (alg.description != null && alg.description!.isNotEmpty) ...[
          const SizedBox(height: Space.m),
          Text(alg.description!,
              // the catalog's descriptions are English: keep them left to right in RTL languages too
              textDirection: TextDirection.ltr,
              style: const TextStyle(color: Palette.textDim, fontSize: 12.5, height: 1.4)),
        ],
        const SizedBox(height: Space.l),
        Opacity(
          opacity: block.enabled ? 1 : 0.55,
          child: Wrap(spacing: Space.l, runSpacing: Space.l, crossAxisAlignment: WrapCrossAlignment.end, children: [
            for (final p in knobs)
              RingKnob(
                key: ValueKey('$module/${alg.name}/${p.name}'),
                label: p.name,
                value: (block.values[p.name] as num?) ?? (p.initialValue as num),
                min: p.min,
                max: p.max,
                step: p.step,
                defaultValue: p.initialValue as num,
                color: color,
                onChanged: (v) => app.setParameter(module, p.name, v),
              ),
            for (final p in menus) _MenuParam(app: app, module: module, param: p, value: block.values[p.name], color: color),
            for (final p in switches)
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text(p.name, style: const TextStyle(fontSize: 12, color: Palette.textDim, fontWeight: FontWeight.w600)),
                const SizedBox(height: Space.s),
                PillSwitch(
                  value: (block.values[p.name] as num? ?? 0) != 0,
                  onChanged: (v) => app.setParameter(module, p.name, v ? 1 : 0),
                ),
              ]),
          ]),
        ),
        if (alg.params.isEmpty) Text(tr.noParams, style: const TextStyle(color: Palette.textDim)),
      ]),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final chosen = await pickAlgorithm(context, app.catalog!, module, current: app.preset!.blocks[module]!.algorithm);
    if (chosen != null) await app.selectAlgorithm(module, chosen);
  }
}

class _MenuParam extends StatelessWidget {
  const _MenuParam({required this.app, required this.module, required this.param, required this.value, required this.color});
  final AppController app;
  final String module;
  final ParamDef param;
  final Object? value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(param.name, style: const TextStyle(fontSize: 12, color: Palette.textDim, fontWeight: FontWeight.w600)),
        const SizedBox(height: Space.s),
        PopupMenuButton<String>(
          tooltip: param.name,
          initialValue: value as String?,
          color: Palette.surfaceHigher,
          onSelected: (v) => app.setParameter(module, param.name, v),
          itemBuilder: (_) => [for (final o in param.options) PopupMenuItem(value: o, child: Text(o))],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: 8),
            decoration: ShapeDecoration(color: Palette.background, shape: StadiumBorder(side: BorderSide(color: color.withAlpha(140)))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('${value ?? '—'}', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
              const SizedBox(width: Space.xs),
              const Icon(Icons.unfold_more_rounded, size: 16, color: Palette.textDim),
            ]),
          ),
        ),
      ]);
}
