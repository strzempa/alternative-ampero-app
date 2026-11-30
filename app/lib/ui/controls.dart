// The app's own controls: pill buttons with a valve glow, LEDs, a pill switch.
import 'package:flutter/material.dart';

import '../l10n.dart';
import '../theme.dart';

enum PillStyle { primary, outline, ghost, warn }

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.style = PillStyle.outline,
    this.tooltip,
    this.dense = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final PillStyle style;
  final String? tooltip;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final (Color fill, Color border, Color fg) = switch (style) {
      PillStyle.primary => (Palette.accent, Palette.accent, Palette.onAccent),
      PillStyle.outline => (Colors.transparent, Palette.line, Palette.text),
      PillStyle.ghost => (Colors.transparent, Colors.transparent, Palette.textDim),
      PillStyle.warn => (Colors.transparent, Palette.warn, Palette.warn),
    };
    final glow = enabled && style == PillStyle.primary && Palette.glow
        ? [BoxShadow(color: Palette.accent.withAlpha(90), blurRadius: 14, spreadRadius: 0.5)]
        : const <BoxShadow>[];
    final child = AnimatedOpacity(
      duration: const Duration(milliseconds: 120),
      opacity: enabled ? 1 : 0.38,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: fill,
          shape: pillShape(side: BorderSide(color: border)),
          shadows: glow,
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: pillShape(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: dense ? Space.m : Space.l, vertical: dense ? 6 : 10),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (icon != null) ...[Icon(icon, size: dense ? 16 : 18, color: fg), const SizedBox(width: Space.s)],
                Text(label,
                    style: TextStyle(
                        color: fg, fontWeight: FontWeight.w600, fontSize: dense ? 12.5 : 13.5, letterSpacing: 0.2)),
              ]),
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? child : Tooltip(message: tooltip!, child: child);
  }
}

/// A round LED; lit ones glow.
class Led extends StatelessWidget {
  const Led({super.key, required this.on, this.color, this.size = 10});

  final bool on;

  /// null = the theme's accent.
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Palette.accent;
    return AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? c : Palette.ledOff,
          boxShadow: on && Palette.glow ? [BoxShadow(color: c.withAlpha(150), blurRadius: size, spreadRadius: 1)] : null,
        ),
      );
  }
}

/// On/off as a pill with a sliding LED.
class PillSwitch extends StatelessWidget {
  const PillSwitch({super.key, required this.value, required this.onChanged, this.labelOn, this.labelOff});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? labelOn;
  final String? labelOff;

  @override
  Widget build(BuildContext context) => Semantics(
        toggled: value,
        button: true,
        child: GestureDetector(
          onTap: onChanged == null ? null : () => onChanged!(!value),
          child: MouseRegion(
            cursor: onChanged == null ? MouseCursor.defer : SystemMouseCursors.click,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 68,
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: ShapeDecoration(
                color: value ? Palette.accent.withAlpha(36) : Palette.surface,
                shape: pillShape(side: BorderSide(color: value ? Palette.accent : Palette.line)),
              ),
              child: Row(
                mainAxisAlignment: value ? MainAxisAlignment.end : MainAxisAlignment.start,
                children: value
                    ? [
                        // long words (УВІМК, EIN, ...) shrink instead of overflowing the pill
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(labelOn ?? tr.on,
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Palette.accent)),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Led(on: true),
                      ]
                    : [
                        const Led(on: false),
                        const SizedBox(width: 6),
                        // long words (УВІМК, EIN, ...) shrink instead of overflowing the pill
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(labelOff ?? tr.off,
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Palette.textDim)),
                          ),
                        ),
                      ],
              ),
            ),
          ),
        ),
      );
}

/// A panel with rounded corners and a hairline border.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(Space.l), this.color});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? Palette.surface,
          borderRadius: BorderRadius.circular(Sizes.radius),
          border: Border.all(color: Palette.line),
        ),
        child: child,
      );
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: TextStyle(fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.w700, color: Palette.textFaint),
      );
}

/// A preset name; "B " / "G " at the start (the library's convention, also seen on the pedal)
/// becomes a small coloured badge: bass teal, guitar amber.
class PresetName extends StatelessWidget {
  const PresetName(this.name, {super.key, this.style, this.badgeSize = 18});

  final String name;
  final TextStyle? style;
  final double badgeSize;

  static (String?, String) split(String name) {
    if (name.length > 2 && (name.startsWith('B ') || name.startsWith('G '))) return (name[0], name.substring(2));
    return (null, name);
  }

  @override
  Widget build(BuildContext context) {
    final (tag, rest) = split(name);
    final text = Text(rest, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    if (tag == null) return text;
    final color = tag == 'B' ? Palette.assistant : Palette.accent;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Tooltip(
        message: tag == 'B' ? tr.bass : tr.guitar,
        child: Container(
          width: badgeSize,
          height: badgeSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color.withAlpha(36), border: Border.all(color: color.withAlpha(160))),
          child: Text(tag, style: TextStyle(fontSize: badgeSize * 0.55, fontWeight: FontWeight.w800, color: color, height: 1)),
        ),
      ),
      SizedBox(width: badgeSize * 0.4),
      Flexible(child: text),
    ]);
  }
}
