import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_colors.dart';
import 'new_year.dart';

/// Light / dark / system and the accent colour. Saved on the phone.
class ThemeController extends ChangeNotifier {
  ThemeController([this._prefs]);

  final SharedPreferences? _prefs;

  ThemeMode mode = ThemeMode.system;
  int accent = 0;

  static Future<ThemeController> load() async {
    final p = await SharedPreferences.getInstance();
    final c = ThemeController(p);
    final m = p.getString('themeMode');
    c.mode = ThemeMode.values.firstWhere(
      (e) => e.name == m,
      orElse: () => ThemeMode.system,
    );
    c.accent = (p.getInt('accent') ?? 0).clamp(0, accentOptions.length - 1);
    c._dressUp();
    return c;
  }

  /// Around New Year the app dresses up by itself, once a year. After it the
  /// colour from before comes back, unless another one was chosen meanwhile.
  void _dressUp() {
    final p = _prefs;
    if (p == null) return;
    final before = p.getInt(_before);
    if (NewYear.season()) {
      if (p.getInt(_dressed) == NewYear.year()) return;
      unawaited(p.setInt(_dressed, NewYear.year()));
      if (accent == newYearAccent) return;
      unawaited(p.setInt(_before, accent));
      _wear(newYearAccent);
    } else if (before != null) {
      unawaited(p.remove(_before));
      if (accent == newYearAccent) {
        _wear(before.clamp(0, accentOptions.length - 1));
      }
    }
  }

  /// HUSS can stay open for days, so the season may have begun or ended since.
  void newDay() {
    final was = accent;
    _dressUp();
    if (accent != was) notifyListeners();
  }

  static const _before = 'accentBeforeNewYear', _dressed = 'dressedForNewYear';

  void _wear(int i) {
    accent = i;
    unawaited(_prefs?.setInt('accent', i));
  }

  bool isDark(Brightness platform) => switch (mode) {
    ThemeMode.dark => true,
    ThemeMode.light => false,
    ThemeMode.system => platform == Brightness.dark,
  };

  /// Points [AppColors] at the right palette. Called before every build.
  void applyTo(Brightness platform) {
    AppPalette.current = AppPalette.of(
      dark: isDark(platform),
      accentIndex: accent,
    );
  }

  void setMode(ThemeMode m) {
    mode = m;
    notifyListeners();
    unawaited(_prefs?.setString('themeMode', m.name));
  }

  void setAccent(int i) {
    _wear(i);
    // Chosen by hand: it stays.
    unawaited(_prefs?.remove(_before));
    notifyListeners();
  }
}

final themeControllerProvider = Provider<ThemeController>(
  (ref) => ThemeController(),
);

/// Marks every widget dirty so code that reads [AppColors] directly repaints
/// with the new palette.
void rebuildEverything(Element root) {
  void visit(Element e) {
    e.markNeedsBuild();
    e.visitChildren(visit);
  }

  visit(root);
}
