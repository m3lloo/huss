import 'package:material_ui/material_ui.dart';

import '../widgets/block.dart';
import 'app_colors.dart';

/// Body font and heading font.
const bodyFont = 'Jakarta';
const displayFont = 'Bricolage';

abstract final class AppTheme {
  /// A block that sinks while it is pressed and lies flat when disabled.
  static WidgetStateProperty<OutlinedBorder> _blockShape(
    Color face,
    Color off,
  ) => WidgetStateProperty.resolveWith((s) {
    final disabled = s.contains(WidgetState.disabled);
    return BlockBorder(
      edge: edgeOf(disabled ? off : face),
      radius: 18,
      depth: disabled || s.contains(WidgetState.pressed) ? 1 : 4,
    );
  });

  /// Builds the theme from whatever [AppPalette.current] is.
  static ThemeData build() {
    final p = AppPalette.current;
    final brightness = p.dark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: AppColors.onAccent,
      secondary: p.accent,
      onSecondary: AppColors.onAccent,
      surface: p.background,
      onSurface: p.text,
      error: AppColors.error,
      onError: Colors.white,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.surfaceHigh,
      outline: p.border,
    );
    TextStyle display(double size, [FontWeight w = FontWeight.w800]) =>
        TextStyle(
          fontFamily: displayFont,
          fontSize: size,
          fontWeight: w,
          letterSpacing: -size * 0.025,
          height: 1.05,
          color: p.text,
        );
    final text = TextTheme(
      displayLarge: display(56),
      displayMedium: display(44),
      displaySmall: display(34),
      headlineLarge: display(30),
      headlineMedium: display(26),
      headlineSmall: display(22),
      titleLarge: display(20, FontWeight.w700),
      titleMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: p.text,
      ),
      titleSmall: TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: p.text,
      ),
      bodyLarge: TextStyle(fontFamily: bodyFont, fontSize: 16, color: p.text),
      bodyMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        color: p.textMuted,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        color: p.textMuted,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFont,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: p.text,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: p.textMuted,
      ),
      labelSmall: TextStyle(
        fontFamily: bodyFont,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: p.textMuted,
      ),
    );

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: bodyFont,
      textTheme: text,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      dividerColor: p.border,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: display(22, FontWeight.w700),
        iconTheme: IconThemeData(color: p.text),
      ),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        labelStyle: TextStyle(color: p.textMuted),
        floatingLabelStyle: TextStyle(
          color: p.accent,
          fontWeight: FontWeight.w700,
        ),
        border: border(Colors.transparent),
        enabledBorder: border(Colors.transparent),
        focusedBorder: border(p.accent, 2),
        errorBorder: border(AppColors.error),
        focusedErrorBorder: border(AppColors.error, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: AppColors.onAccent,
          disabledBackgroundColor: p.surface,
          disabledForegroundColor: p.textMuted,
          minimumSize: const Size.fromHeight(56),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ).copyWith(shape: _blockShape(p.accent, p.surface)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.text,
          minimumSize: const Size.fromHeight(56),
          backgroundColor: AppColors.card,
          disabledForegroundColor: p.textMuted,
          side: BorderSide.none,
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 4),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ).copyWith(shape: _blockShape(AppColors.card, AppColors.card)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.onAccent
              : p.textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.accent : p.surfaceHigh,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.accent : p.border,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surface,
        selectedColor: p.accent,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        labelStyle: TextStyle(
          fontFamily: bodyFont,
          fontWeight: FontWeight.w700,
          color: p.text,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.text,
        contentTextStyle: TextStyle(
          fontFamily: bodyFont,
          color: p.background,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surfaceHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: display(22, FontWeight.w700),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surfaceHigh,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
      listTileTheme: ListTileThemeData(
        iconColor: p.textMuted,
        textColor: p.text,
      ),
    );
  }
}
