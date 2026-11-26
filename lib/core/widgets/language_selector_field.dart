import 'package:flutter/material.dart';

import '../localization/app_locale_scope.dart';
import '../localization/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_tokens.dart';
import 'app_list_item.dart';
import 'app_pressable.dart';
import 'app_select_field.dart';

List<AppSelectOption<Locale>> _localeOptions() {
  return AppLocaleController.supportedLocales
      .map(
        (locale) => AppSelectOption(
          value: locale,
          label: AppLocalizations.languageLabel(locale),
          leading: locale.languageCode.toUpperCase(),
        ),
      )
      .toList();
}

Future<void> _pickLocale(
  BuildContext context, {
  ValueChanged<Locale>? onChanged,
}) async {
  final controller = AppLocaleScope.controllerOf(context);
  final title = AppLocalizations.of(context).text('Idioma do aplicativo');
  final locale = await showAppSelectSheet<Locale>(
    context: context,
    title: title,
    options: _localeOptions(),
    selected: controller.value,
  );
  if (locale == null) return;
  await controller.setLocale(locale);
  onChanged?.call(locale);
}

/// Linha de configuração de idioma (para listas de ajustes).
class LanguageSelectorField extends StatelessWidget {
  const LanguageSelectorField({super.key, this.onChanged});

  final ValueChanged<Locale>? onChanged;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);

    return AppListItem(
      icon: AppIcons.language,
      title: AppLocalizations.of(context).text('Idioma do aplicativo'),
      value: AppLocalizations.languageLabel(locale),
      valueColor: AppColors.textSecondary,
      onTap: () => _pickLocale(context, onChanged: onChanged),
    );
  }
}

/// Botão compacto de idioma para telas de acesso (canto superior).
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    final label = AppLocalizations.of(context).text('Idioma do aplicativo');

    return AppPressable(
      onTap: () => _pickLocale(context),
      haptic: AppHaptic.selection,
      semanticLabel: '$label: ${AppLocalizations.languageLabel(locale)}',
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        height: 36,
        margin: const EdgeInsets.all(6),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              AppIcons.language,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.xs - 2),
            Text(
              locale.languageCode.toUpperCase(),
              style: AppTypography.label.copyWith(color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
