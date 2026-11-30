// The signal chain: IN → FX1 … RVB → OUT, one block per module, in the Mini's fixed order.
import 'package:ampero_core/ampero_core.dart';
import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_controller.dart';
import '../theme.dart';
import 'controls.dart';

class ChainView extends StatelessWidget {
  const ChainView({super.key, required this.app});
  final AppController app;

  @override
  Widget build(BuildContext context) {
    final blocks = app.preset?.blocks ?? const {};
    final modules = [for (final m in amperoModules) if (blocks.containsKey(m)) m];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Space.l),
      child: Row(children: [
        const _Jack('IN'),
        for (final m in modules) ...[
          _Wire(lit: true),
          BlockCell(
            module: m,
            block: blocks[m]!,
            selected: app.selectedModule == m,
            onTap: () => app.selectModule(m),
            onToggle: () => app.setEnabled(m, !blocks[m]!.enabled),
          ),
        ],
        _Wire(lit: true),
        const _Jack('OUT'),
      ]),
    );
  }
}

class BlockCell extends StatelessWidget {
  const BlockCell({
    super.key,
    required this.module,
    required this.block,
    required this.selected,
    required this.onTap,
    required this.onToggle,
  });

  final String module;
  final BlockState block;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final color = Palette.module(module);
    final on = block.enabled;
    return Semantics(
      button: true,
      selected: selected,
      label: '$module ${block.algorithm}, ${on ? tr.on : tr.off}',
      child: GestureDetector(
        onTap: onTap,
        onDoubleTap: onToggle,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: Sizes.blockWidth,
            height: Sizes.blockHeight,
            decoration: BoxDecoration(
              color: on ? Palette.surfaceHigh : Palette.background,
              borderRadius: BorderRadius.circular(Sizes.radius),
              border: Border.all(color: selected ? Palette.accent : Palette.line, width: selected ? 2 : 1),
              boxShadow: selected && Palette.glow ? [BoxShadow(color: Palette.accent.withAlpha(60), blurRadius: 16)] : null,
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                height: 5,
                margin: const EdgeInsets.fromLTRB(Space.m, Space.s, Space.m, 0),
                decoration: BoxDecoration(
                  color: on ? color : color.withAlpha(60),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(Space.m, Space.s, Space.s, 0),
                child: Row(children: [
                  Text(module,
                      style: TextStyle(
                          fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w800, color: on ? color : Palette.textFaint)),
                  const Spacer(),
                  Tooltip(
                    message: on ? tr.blockOnTooltip : tr.blockOffTooltip,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onToggle,
                      child: Padding(padding: const EdgeInsets.all(6), child: Led(on: on, color: color, size: 9)),
                    ),
                  ),
                ]),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Space.m, 2, Space.m, Space.s),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      block.algorithm,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 13, height: 1.2, fontWeight: FontWeight.w600, color: on ? Palette.text : Palette.textFaint),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Wire extends StatelessWidget {
  const _Wire({required this.lit});
  final bool lit;

  @override
  Widget build(BuildContext context) => Container(
        width: 14,
        height: 2,
        color: lit ? Palette.accent.withAlpha(120) : Palette.line,
      );
}

class _Jack extends StatelessWidget {
  const _Jack(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Palette.background,
            border: Border.all(color: Palette.accent, width: 2),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Palette.textDim, letterSpacing: 1)),
      ]);
}
