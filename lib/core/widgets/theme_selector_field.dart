import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme_controller.dart';
import '../theme/app_tokens.dart';
import 'app_list_item.dart';
import 'app_select_field.dart';

/// Linha de configuração de aparência: sistema, escuro ou claro.
class ThemeSelectorField extends StatelessWidget {
  const ThemeSelectorField({super.key});

  static String labelFor(ThemeMode mode, Translate tr) {
    return switch (mode) {
      ThemeMode.system => tr('Igual ao sistema'),
      ThemeMode.dark => tr('Escuro'),
      ThemeMode.light => tr('Claro'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context).text;
    final controller = AppThemeScope.of(context);

    return AppListItem(
      icon: AppIcons.appearance,
      title: tr('Aparência'),
      value: labelFor(controller.value, tr),
      valueColor: AppColors.textSecondary,
      onTap: () async {
        final mode = await showAppSelectSheet<ThemeMode>(
          context: context,
          title: tr('Aparência'),
          selected: controller.value,
          options: [
            for (final mode in const [
              ThemeMode.dark,
              ThemeMode.light,
              ThemeMode.system,
            ])
              AppSelectOption(value: mode, label: labelFor(mode, tr)),
          ],
        );
        if (mode != null) await controller.setMode(mode);
      },
    );
  }
}
