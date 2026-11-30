// Themes: the whole look of the app in one object. Widgets ask for a role (Palette.accent,
// Sizes.radius), never a raw value, so a theme switch (Settings > Theme) restyles everything.
//
// Some themes are inspired by the look of well-known modelers. They borrow a mood (colours,
// corner shapes, how much glow), not logos, artwork or layouts, and imply no affiliation:
// Quad Cortex, Helix, Darkglass and Axe-Fx are trademarks of their owners.
import 'package:flutter/material.dart';

class UiTheme {
  const UiTheme({
    required this.id,
    required this.name,
    this.inspiredBy,
    this.brightness = Brightness.dark,
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.surfaceHigher,
    required this.line,
    required this.text,
    required this.textDim,
    required this.textFaint,
    required this.accent,
    required this.onAccent,
    required this.assistant,
    required this.warn,
    required this.ledOff,
    required this.modules,
    this.radius = 14,
    this.radiusSmall = 8,
    this.glow = true,
    this.squareEdges = false,
    this.knobStroke = 5,
  });

  final String id;

  /// Shown as is in every language (a proper name).
  final String name;

  /// The product whose look the theme borrows, if any.
  final String? inspiredBy;
  final Brightness brightness;
  final Color background, surface, surfaceHigh, surfaceHigher, line;
  final Color text, textDim, textFaint;
  final Color accent, onAccent, assistant, warn, ledOff;

  /// One colour per module family: the stripe on each block, the knobs of the selected block.
  final Map<String, Color> modules;
  final double radius, radiusSmall;

  /// Soft light around lit things (LEDs, the primary button, the selected block, knob arcs).
  final bool glow;

  /// Flat ends on knob arcs instead of round ones.
  final bool squareEdges;
  final double knobStroke;
}

/// The default: a dark studio rack with amber tube light.
const valveGlow = UiTheme(
  id: 'valve',
  name: 'Valve Glow',
  background: Color(0xFF0F1216),
  surface: Color(0xFF171B22),
  surfaceHigh: Color(0xFF1F252F),
  surfaceHigher: Color(0xFF283040),
  line: Color(0xFF2C3442),
  text: Color(0xFFECE8E1),
  textDim: Color(0xFF8E97A7),
  textFaint: Color(0xFF5C6575),
  accent: Color(0xFFFFB547),
  onAccent: Color(0xFF1B1204),
  assistant: Color(0xFF4FD1C5),
  warn: Color(0xFFFF6B5E),
  ledOff: Color(0xFF3A4250),
  modules: {
    'FX1': Color(0xFFFF7A45),
    'FX2': Color(0xFFFF7A45),
    'AMP': Color(0xFFFFB547),
    'NR': Color(0xFF9AA3B2),
    'CAB': Color(0xFFC8A27A),
    'EQ': Color(0xFF7BD88F),
    'FX3': Color(0xFFB48CFF),
    'DLY': Color(0xFF5AA9FF),
    'RVB': Color(0xFF4FD1C5),
  },
);

/// Pitch black with big rounded tiles in vivid colours and white highlights.
const quadNight = UiTheme(
  id: 'quad',
  name: 'Quad Night',
  inspiredBy: 'Neural DSP Quad Cortex',
  background: Color(0xFF000000),
  surface: Color(0xFF111113),
  surfaceHigh: Color(0xFF1C1C20),
  surfaceHigher: Color(0xFF2A2A30),
  line: Color(0xFF26262B),
  text: Color(0xFFFFFFFF),
  textDim: Color(0xFF9A9AA3),
  textFaint: Color(0xFF5F5F68),
  accent: Color(0xFFF2F2F5),
  onAccent: Color(0xFF000000),
  assistant: Color(0xFF3DDCFF),
  warn: Color(0xFFFF4D5E),
  ledOff: Color(0xFF2E2E34),
  modules: {
    'FX1': Color(0xFFFF9F0A),
    'FX2': Color(0xFFFF9F0A),
    'AMP': Color(0xFFFF453A),
    'NR': Color(0xFFFFD60A),
    'CAB': Color(0xFFBF5AF2),
    'EQ': Color(0xFF8E8E93),
    'FX3': Color(0xFF0A84FF),
    'DLY': Color(0xFF30D158),
    'RVB': Color(0xFF64D2FF),
  },
  radius: 20,
  radiusSmall: 12,
  knobStroke: 6,
);

/// Charcoal greys, square corners, a red accent and the classic colour per effect category.
const signalRed = UiTheme(
  id: 'helix',
  name: 'Signal Red',
  inspiredBy: 'Line 6 Helix',
  background: Color(0xFF161616),
  surface: Color(0xFF202020),
  surfaceHigh: Color(0xFF2B2B2B),
  surfaceHigher: Color(0xFF383838),
  line: Color(0xFF3A3A3A),
  text: Color(0xFFEDEDED),
  textDim: Color(0xFFA0A0A0),
  textFaint: Color(0xFF6A6A6A),
  accent: Color(0xFFE8333C),
  onAccent: Color(0xFFFFFFFF),
  assistant: Color(0xFF39B8E6),
  warn: Color(0xFFFFB020),
  ledOff: Color(0xFF444444),
  modules: {
    'FX1': Color(0xFFF2A900),
    'FX2': Color(0xFFF2A900),
    'AMP': Color(0xFFD7262E),
    'NR': Color(0xFFF5D90A),
    'CAB': Color(0xFF9B1C1C),
    'EQ': Color(0xFFBDBDBD),
    'FX3': Color(0xFF3A7FD5),
    'DLY': Color(0xFF43A047),
    'RVB': Color(0xFFF07C1A),
  },
  radius: 4,
  radiusSmall: 2,
  glow: false,
  squareEdges: true,
  knobStroke: 4,
);

/// Black and white, hairline borders, no glow: minimal and stark.
const monolith = UiTheme(
  id: 'darkglass',
  name: 'Monolith',
  inspiredBy: 'Darkglass Electronics',
  background: Color(0xFF050505),
  surface: Color(0xFF0E0E0E),
  surfaceHigh: Color(0xFF1A1A1A),
  surfaceHigher: Color(0xFF262626),
  line: Color(0xFF2B2B2B),
  text: Color(0xFFF5F5F5),
  textDim: Color(0xFF9E9E9E),
  textFaint: Color(0xFF616161),
  accent: Color(0xFFFFFFFF),
  onAccent: Color(0xFF000000),
  assistant: Color(0xFF8FD3E8),
  warn: Color(0xFFFF453A),
  ledOff: Color(0xFF303030),
  modules: {
    'FX1': Color(0xFFE0E0E0),
    'FX2': Color(0xFFE0E0E0),
    'AMP': Color(0xFFFFFFFF),
    'NR': Color(0xFF8A8A8A),
    'CAB': Color(0xFFBDBDBD),
    'EQ': Color(0xFF9E9E9E),
    'FX3': Color(0xFFD0D0D0),
    'DLY': Color(0xFFB0B0B0),
    'RVB': Color(0xFFC4C4C4),
  },
  radius: 2,
  radiusSmall: 2,
  glow: false,
  squareEdges: true,
  knobStroke: 2.5,
);

/// Deep blue-grey with an electric blue highlight.
const deepBlue = UiTheme(
  id: 'axe',
  name: 'Deep Blue',
  inspiredBy: 'Fractal Audio Axe-Fx',
  background: Color(0xFF0B121C),
  surface: Color(0xFF111B27),
  surfaceHigh: Color(0xFF182535),
  surfaceHigher: Color(0xFF213246),
  line: Color(0xFF223246),
  text: Color(0xFFE6EEF7),
  textDim: Color(0xFF8A9BB0),
  textFaint: Color(0xFF55667B),
  accent: Color(0xFF3FA9F5),
  onAccent: Color(0xFF031220),
  assistant: Color(0xFF5EE0B5),
  warn: Color(0xFFFF6B6B),
  ledOff: Color(0xFF2A3A4E),
  modules: {
    'FX1': Color(0xFFFFB14E),
    'FX2': Color(0xFFFFB14E),
    'AMP': Color(0xFF3FA9F5),
    'NR': Color(0xFF8A9BB0),
    'CAB': Color(0xFF7FA7D6),
    'EQ': Color(0xFF5EE0B5),
    'FX3': Color(0xFFA78BFA),
    'DLY': Color(0xFF4DD0E1),
    'RVB': Color(0xFF7C9CFF),
  },
  radius: 8,
  radiusSmall: 6,
  knobStroke: 4,
);

/// Light: for a sunny room or a stage in daylight.
const studioLight = UiTheme(
  id: 'light',
  name: 'Studio Light',
  brightness: Brightness.light,
  background: Color(0xFFF2F0EB),
  surface: Color(0xFFFFFFFF),
  surfaceHigh: Color(0xFFECE9E2),
  surfaceHigher: Color(0xFFE0DCD3),
  line: Color(0xFFD6D1C7),
  text: Color(0xFF1C1E22),
  textDim: Color(0xFF5D626B),
  textFaint: Color(0xFF8E939B),
  accent: Color(0xFFD9761E),
  onAccent: Color(0xFFFFFFFF),
  assistant: Color(0xFF13897F),
  warn: Color(0xFFD64535),
  ledOff: Color(0xFFCBC6BC),
  modules: {
    'FX1': Color(0xFFE5622E),
    'FX2': Color(0xFFE5622E),
    'AMP': Color(0xFFD9761E),
    'NR': Color(0xFF7A808A),
    'CAB': Color(0xFFA67C52),
    'EQ': Color(0xFF3E9E57),
    'FX3': Color(0xFF8060D8),
    'DLY': Color(0xFF2F7FD8),
    'RVB': Color(0xFF13897F),
  },
  glow: false,
);

/// Every theme, in the order Settings shows them.
const uiThemes = [valveGlow, quadNight, signalRed, monolith, deepBlue, studioLight];

/// The theme in use (like tr for the language); AmperoApp rebuilds everything when it changes.
UiTheme uiTheme = valveGlow;

void setUiTheme(String id) => uiTheme = uiThemes.firstWhere((t) => t.id == id, orElse: () => valveGlow);

bool isUiTheme(String? id) => uiThemes.any((t) => t.id == id);

abstract final class Palette {
  static Color get background => uiTheme.background;
  static Color get surface => uiTheme.surface;
  static Color get surfaceHigh => uiTheme.surfaceHigh;
  static Color get surfaceHigher => uiTheme.surfaceHigher;
  static Color get line => uiTheme.line;
  static Color get text => uiTheme.text;
  static Color get textDim => uiTheme.textDim;
  static Color get textFaint => uiTheme.textFaint;

  /// Selection, values, the primary action.
  static Color get accent => uiTheme.accent;
  static Color get onAccent => uiTheme.onAccent;

  /// MCP / assistant activity.
  static Color get assistant => uiTheme.assistant;

  /// Unsaved changes, destructive actions.
  static Color get warn => uiTheme.warn;

  static Color get ledOff => uiTheme.ledOff;

  static Map<String, Color> get modules => uiTheme.modules;

  static Color module(String m) => modules[m] ?? accent;

  static bool get glow => uiTheme.glow;
  static bool get squareEdges => uiTheme.squareEdges;
  static double get knobStroke => uiTheme.knobStroke;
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
  static double get radius => uiTheme.radius;
  static double get radiusSmall => uiTheme.radiusSmall;
}

ThemeData buildTheme() {
  final t = uiTheme;
  final scheme = ColorScheme.fromSeed(seedColor: t.accent, brightness: t.brightness).copyWith(
    primary: t.accent,
    onPrimary: t.onAccent,
    secondary: t.assistant,
    surface: t.surface,
    onSurface: t.text,
    error: t.warn,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: t.brightness);
  final field = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(t.radiusSmall)),
    borderSide: BorderSide(color: t.line),
  );
  return base.copyWith(
    scaffoldBackgroundColor: t.background,
    dividerColor: t.line,
    textTheme: base.textTheme.apply(bodyColor: t.text, displayColor: t.text),
    iconTheme: IconThemeData(color: t.textDim),
    dialogTheme: DialogThemeData(
      backgroundColor: t.surfaceHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(t.radius))),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: t.surfaceHigher,
      contentTextStyle: TextStyle(color: t.text),
      behavior: SnackBarBehavior.floating,
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: t.surface,
      border: field,
      enabledBorder: field,
      focusedBorder: field.copyWith(borderSide: BorderSide(color: t.accent)),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: t.surfaceHigher, borderRadius: BorderRadius.all(Radius.circular(t.radiusSmall))),
      textStyle: TextStyle(color: t.text, fontSize: 12),
    ),
  );
}

/// The shape of pills (buttons, chips, the preset list's selection): round ends, or nearly
/// square in the square-edged themes.
OutlinedBorder pillShape({BorderSide side = BorderSide.none}) => uiTheme.squareEdges
    ? RoundedRectangleBorder(side: side, borderRadius: BorderRadius.all(Radius.circular(uiTheme.radiusSmall + 2)))
    : StadiumBorder(side: side);
