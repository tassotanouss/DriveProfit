import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_tokens.dart';

/// Preferência de aparência do aparelho (escuro é o padrão do app).
class AppThemeController extends ValueNotifier<ThemeMode> {
  AppThemeController(super.value);

  static const _key = 'appThemeMode';

  static Future<AppThemeController> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppThemeController(_fromName(prefs.getString(_key)));
  }

  Future<void> setMode(ThemeMode mode) async {
    if (value == mode) return;
    value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }

  /// Paleta efetiva para o modo escolhido e o tema do sistema.
  AppPalette paletteFor(Brightness platformBrightness) {
    return switch (value) {
      ThemeMode.light => AppPalette.light,
      ThemeMode.dark => AppPalette.dark,
      ThemeMode.system =>
        platformBrightness == Brightness.light
            ? AppPalette.light
            : AppPalette.dark,
    };
  }

  static ThemeMode _fromName(String? name) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => ThemeMode.dark,
    );
  }
}

/// Dá acesso ao [AppThemeController] para telas como o Perfil.
class AppThemeScope extends InheritedNotifier<AppThemeController> {
  const AppThemeScope({
    super.key,
    required AppThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppThemeScope>();
    assert(scope != null, 'AppThemeScope not found in widget tree.');
    return scope!.notifier!;
  }
}
