import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_colors.dart';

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
    return c;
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
    accent = i;
    notifyListeners();
    unawaited(_prefs?.setInt('accent', i));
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
