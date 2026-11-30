// A ring knob: drag up/down (Shift for fine), scroll, or double-click for the default.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

class RingKnob extends StatefulWidget {
  const RingKnob({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
    this.defaultValue,
    this.color,
    this.size = Sizes.knob,
  });

  final String label;
  final num value;
  final num min;
  final num max;
  final num step;
  final num? defaultValue;
  final ValueChanged<num> onChanged;

  /// null = the theme's accent.
  final Color? color;
  final double size;

  @override
  State<RingKnob> createState() => _RingKnobState();
}

class _RingKnobState extends State<RingKnob> {
  double? _dragValue;

  num get _shown => _dragValue ?? widget.value;

  num _snap(double v) {
    final clamped = v.clamp(widget.min.toDouble(), widget.max.toDouble());
    final steps = ((clamped - widget.min) / widget.step).round();
    final snapped = widget.min + steps * widget.step;
    final r = (snapped * 1000000).round() / 1000000;
    return r == r.roundToDouble() ? r.round() : r;
  }

  void _nudge(double deltaSteps) {
    final base = (_dragValue ?? widget.value).toDouble();
    final next = _snap(base + deltaSteps * widget.step);
    if (next != _snap(base)) widget.onChanged(next);
    setState(() => _dragValue = null);
  }

  String _format(num v) {
    if (widget.step >= 1) return v.round().toString();
    final decimals = widget.step >= 0.1 ? 1 : 2;
    return v.toStringAsFixed(decimals);
  }

  @override
  Widget build(BuildContext context) {
    final range = (widget.max - widget.min).toDouble();
    final frac = range <= 0 ? 0.0 : ((_shown - widget.min) / range).clamp(0.0, 1.0).toDouble();
    return Semantics(
      label: widget.label,
      value: _format(_shown),
      slider: true,
      child: SizedBox(
        width: widget.size + 16,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Palette.textDim, fontWeight: FontWeight.w600)),
          const SizedBox(height: Space.xs),
          Listener(
            onPointerSignal: (e) {
              if (e is PointerScrollEvent) _nudge(e.scrollDelta.dy < 0 ? 1 : -1);
            },
            child: GestureDetector(
              onDoubleTap: widget.defaultValue == null ? null : () => widget.onChanged(widget.defaultValue!),
              onVerticalDragStart: (_) => setState(() => _dragValue = widget.value.toDouble()),
              onVerticalDragUpdate: (d) {
                final fine = HardwareKeyboard.instance.isShiftPressed;
                final perPixel = range / (fine ? 600 : 160);
                final raw = (_dragValue ?? widget.value).toDouble() - d.delta.dy * perPixel;
                final clamped = raw.clamp(widget.min.toDouble(), widget.max.toDouble());
                final before = _snap((_dragValue ?? widget.value).toDouble());
                setState(() => _dragValue = clamped);
                final after = _snap(clamped);
                if (after != before) widget.onChanged(after);
              },
              onVerticalDragEnd: (_) => setState(() => _dragValue = null),
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeUpDown,
                child: CustomPaint(
                  size: Size.square(widget.size),
                  painter: _RingPainter(frac: frac, color: widget.color ?? Palette.accent, bipolar: widget.min < 0 && widget.max > 0,
                      zeroFrac: range <= 0 ? 0 : (-widget.min / range).toDouble()),
                ),
              ),
            ),
          ),
          const SizedBox(height: Space.xs),
          Text(_format(_dragValue == null ? widget.value : _snap(_dragValue!.toDouble())),
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: widget.color ?? Palette.accent, fontFeatures: const [FontFeature.tabularFigures()])),
        ]),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.frac, required this.color, required this.bipolar, required this.zeroFrac});

  final double frac;
  final Color color;
  final bool bipolar;
  final double zeroFrac;

  static const _start = math.pi * 0.75; // 7:30
  static const _sweep = math.pi * 1.5; // to 4:30

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 5;
    final rect = Rect.fromCircle(center: c, radius: r);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = Palette.knobStroke
      ..strokeCap = Palette.squareEdges ? StrokeCap.butt : StrokeCap.round
      ..color = Palette.surfaceHigher;
    canvas.drawArc(rect, _start, _sweep, false, track);

    final from = bipolar ? zeroFrac : 0.0;
    final a0 = _start + _sweep * math.min(from, frac);
    final a1 = _sweep * (frac - from).abs();
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..color = color.withAlpha(50)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final value = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = Palette.knobStroke
      ..strokeCap = Palette.squareEdges ? StrokeCap.butt : StrokeCap.round
      ..color = color;
    if (a1 > 0.001) {
      if (Palette.glow) canvas.drawArc(rect, a0, a1, false, glow);
      canvas.drawArc(rect, a0, a1, false, value);
    }

    // the cap: a dark disc with a pointer
    canvas.drawCircle(c, r - 10, Paint()..color = Palette.surfaceHigh);
    canvas.drawCircle(
        c,
        r - 10,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Palette.line);
    final angle = _start + _sweep * frac;
    final p0 = c + Offset(math.cos(angle), math.sin(angle)) * (r - 22);
    final p1 = c + Offset(math.cos(angle), math.sin(angle)) * (r - 13);
    canvas.drawLine(
        p0,
        p1,
        Paint()
          ..color = Palette.text
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.frac != frac || old.color != color || old.bipolar != bipolar || old.zeroFrac != zeroFrac;
}
