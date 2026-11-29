// "Valve glow": a dark studio rack with amber tube light. Every colour and size the UI uses
// lives here; widgets ask for a role (Palette.accent), never a raw value.
import 'package:flutter/material.dart';

abstract final class Palette {
  static const background = Color(0xFF0F1216);
  static const surface = Color(0xFF171B22);
  static const surfaceHigh = Color(0xFF1F252F);
  static const surfaceHigher = Color(0xFF283040);
  static const line = Color(0xFF2C3442);
  static const text = Color(0xFFECE8E1);
  static const textDim = Color(0xFF8E97A7);
  static const textFaint = Color(0xFF5C6575);

  /// Tube glow: selection, values, the primary action.
  static const accent = Color(0xFFFFB547);
  static const onAccent = Color(0xFF1B1204);

  /// MCP / assistant activity.
  static const assistant = Color(0xFF4FD1C5);

  /// Unsaved changes, destructive actions.
  static const warn = Color(0xFFFF6B5E);

  static const ledOff = Color(0xFF3A4250);

  /// One colour per module family, used for the stripe on each block.
  static const modules = <String, Color>{
    'FX1': Color(0xFFFF7A45),
    'FX2': Color(0xFFFF7A45),
    'AMP': Color(0xFFFFB547),
    'NR': Color(0xFF9AA3B2),
    'CAB': Color(0xFFC8A27A),
    'EQ': Color(0xFF7BD88F),
    'FX3': Color(0xFFB48CFF),
    'DLY': Color(0xFF5AA9FF),
    'RVB': Color(0xFF4FD1C5),
  };

  static Color module(String m) => modules[m] ?? accent;
}

abstract final class Space {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class Sizes {
  static const double topBar = 56;
  static const double presetList = 272;
  static const double libraryPanel = 360;
  static const double blockWidth = 112;
  static const double blockHeight = 104;
  static const double knob = 76;
  static const double radius = 14;
  static const double radiusSmall = 8;
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.accent,
    brightness: Brightness.dark,
  ).copyWith(
    primary: Palette.accent,
    onPrimary: Palette.onAccent,
    secondary: Palette.assistant,
    surface: Palette.surface,
    onSurface: Palette.text,
    error: Palette.warn,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: Brightness.dark);
  return base.copyWith(
    scaffoldBackgroundColor: Palette.background,
    dividerColor: Palette.line,
    textTheme: base.textTheme.apply(bodyColor: Palette.text, displayColor: Palette.text),
    dialogTheme: const DialogThemeData(
      backgroundColor: Palette.surfaceHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(Sizes.radius))),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Palette.surfaceHigher,
      contentTextStyle: TextStyle(color: Palette.text),
      behavior: SnackBarBehavior.floating,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: Palette.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(Sizes.radiusSmall)),
        borderSide: BorderSide(color: Palette.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(Sizes.radiusSmall)),
        borderSide: BorderSide(color: Palette.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(Sizes.radiusSmall)),
        borderSide: BorderSide(color: Palette.accent),
      ),
    ),
    tooltipTheme: const TooltipThemeData(
      decoration: BoxDecoration(color: Palette.surfaceHigher, borderRadius: BorderRadius.all(Radius.circular(6))),
      textStyle: TextStyle(color: Palette.text, fontSize: 12),
    ),
  );
}
