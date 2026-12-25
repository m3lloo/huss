import 'package:material_ui/material_ui.dart';

/// A theme colour the user can pick. Each has a bright variant for dark mode
/// and a deeper one for light mode so text in the accent stays readable.
class AccentOption {
  const AccentOption(this.name, this.dark, this.light);

  final String name;
  final Color dark;
  final Color light;
}

const accentOptions = <AccentOption>[
  AccentOption('Lime', Color(0xFFC7FF63), Color(0xFF5E9A00)),
  AccentOption('Violet', Color(0xFFB69CFF), Color(0xFF6D4AE0)),
  AccentOption('Sky', Color(0xFF6CCBFF), Color(0xFF0A7BC4)),
  AccentOption('Coral', Color(0xFFFF8F7A), Color(0xFFD8452B)),
  AccentOption('Pink', Color(0xFFFF8FC8), Color(0xFFC72C84)),
  AccentOption('Amber', Color(0xFFFFC857), Color(0xFFB87400)),
  AccentOption('Mint', Color(0xFF5CE8C0), Color(0xFF008C6B)),
  AccentOption('Rose', Color(0xFFFF6B8B), Color(0xFFD01D4A)),
  // Always the last one, because the others are remembered by their place.
  AccentOption('New Year', Color(0xFFFFD76E), Color(0xFF8A6100)),
];

/// Gold on midnight blue, or on champagne by day.
final newYearAccent = accentOptions.length - 1;

/// The resolved colours for the current brightness and accent.
class AppPalette {
  const AppPalette({
    required this.dark,
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.accent,
    this.newYear = false,
  });

  final bool dark;
  final Color background;
  final Color surface;
  final Color surfaceHigh;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color accent;

  /// With a sparkle here and there.
  final bool newYear;

  factory AppPalette.of({required bool dark, required int accentIndex}) {
    final a = accentOptions[accentIndex.clamp(0, accentOptions.length - 1)];
    if (accentIndex == newYearAccent) {
      return dark
          ? AppPalette(
              dark: true,
              newYear: true,
              background: const Color(0xFF0B0F26),
              surface: const Color(0xFF151B3A),
              surfaceHigh: const Color(0xFF1F274D),
              border: const Color(0xFF36406F),
              text: const Color(0xFFF8F6EE),
              textMuted: const Color(0xFFB7BCD8),
              accent: a.dark,
            )
          : AppPalette(
              dark: false,
              newYear: true,
              background: const Color(0xFFFBF5E7),
              surface: const Color(0xFFF4EBD5),
              surfaceHigh: const Color(0xFFFFFFFF),
              border: const Color(0xFFE2D4B3),
              text: const Color(0xFF14172E),
              textMuted: const Color(0xFF56556A),
              accent: a.light,
            );
    }
    // Every surface carries a little of the theme colour, so the app is never
    // plain black or plain white.
    Color warm(int base, double t) =>
        Color.lerp(Color(base), dark ? a.dark : a.light, t)!;
    return dark
        ? AppPalette(
            dark: true,
            background: warm(0xFF0F1214, 0.025),
            surface: warm(0xFF1A1E21, 0.035),
            surfaceHigh: warm(0xFF23292C, 0.04),
            border: warm(0xFF343B3E, 0.05),
            text: const Color(0xFFF4F6F5),
            textMuted: const Color(0xFFADB6B4),
            accent: a.dark,
          )
        : AppPalette(
            dark: false,
            background: warm(0xFFF5F4F0, 0.05),
            surface: warm(0xFFECEBE5, 0.06),
            surfaceHigh: const Color(0xFFFFFFFF),
            border: warm(0xFFD6D4CC, 0.08),
            text: const Color(0xFF111413),
            textMuted: const Color(0xFF515956),
            accent: a.light,
          );
  }

  static AppPalette current = AppPalette.of(dark: true, accentIndex: 0);
}

/// The colours of the running app. These read the current palette, so they
/// are not `const`: the theme controller rebuilds the app when they change.
abstract final class AppColors {
  static AppPalette get _p => AppPalette.current;

  static Color get background => _p.background;
  static Color get surface => _p.surface;
  static Color get surfaceHigh => _p.surfaceHigh;
  static Color get border => _p.border;

  /// The face of a card: lifted off the background in both modes.
  static Color get card => _p.dark ? _p.surface : _p.surfaceHigh;
  static Color get text => _p.text;
  static Color get textMuted => _p.textMuted;
  static Color get accent => _p.accent;

  /// Text and icons that sit on an accent-coloured fill.
  static Color get onAccent =>
      ThemeData.estimateBrightnessForColor(_p.accent) == Brightness.dark
      ? Colors.white
      : const Color(0xFF0B0D0D);

  /// A faint wash of the accent, for selected rows and tinted areas.
  static Color get accentSoft =>
      _p.accent.withValues(alpha: _p.dark ? 0.16 : 0.12);

  static Color get success =>
      _p.dark ? const Color(0xFF6EE7A0) : const Color(0xFF12803F);
  static Color get warning =>
      _p.dark ? const Color(0xFFFFC857) : const Color(0xFF9A6400);
  static Color get error =>
      _p.dark ? const Color(0xFFFF7A7A) : const Color(0xFFC62828);
}
