import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_tokens.dart';
import 'app_bottom_sheet.dart';
import 'app_pressable.dart';

class AppSelectOption<T> {
  const AppSelectOption({
    required this.value,
    required this.label,
    this.leading,
  });

  final T value;
  final String label;
  final String? leading;
}

/// Seleção em bottom sheet (substitui dropdowns de web). Integra com `Form`.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.hint,
    this.helperText,
    this.validator,
    this.autovalidateMode,
    this.bottomSpacing = AppSpacing.md,
  });

  final String label;
  final List<AppSelectOption<T>> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final String? hint;
  final String? helperText;
  final FormFieldValidator<T>? validator;
  final AutovalidateMode? autovalidateMode;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: FormField<T>(
        // A chave reinicia o estado quando o valor muda por fora.
        key: ValueKey(value),
        initialValue: value,
        validator: validator,
        autovalidateMode: autovalidateMode,
        builder: (state) {
          final selected = options
              .where((option) => option.value == state.value)
              .firstOrNull;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(child: Text(label, style: AppTypography.label)),
              const SizedBox(height: AppSpacing.xs),
              AppPressable(
                pressedScale: 1,
                haptic: AppHaptic.selection,
                semanticLabel: '$label: ${selected?.label ?? hint ?? ''}',
                excludeChildSemantics: true,
                onTap: () async {
                  FocusManager.instance.primaryFocus?.unfocus();
                  final result = await showAppSelectSheet<T>(
                    context: context,
                    title: label,
                    options: options,
                    selected: state.value,
                  );
                  if (result != null) {
                    state.didChange(result);
                    onChanged(result);
                  }
                },
                child: InputDecorator(
                  isEmpty: selected == null,
                  decoration: InputDecoration(
                    hintText: hint,
                    helperText: helperText,
                    errorText: state.errorText,
                    suffixIcon: const Icon(AppIcons.chevronDown, size: 22),
                  ),
                  child: selected == null
                      ? null
                      : Text(
                          selected.label,
                          style: AppTypography.body,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Future<T?> showAppSelectSheet<T>({
  required BuildContext context,
  required String title,
  required List<AppSelectOption<T>> options,
  T? selected,
}) {
  return showAppBottomSheet<T>(
    context: context,
    title: title,
    builder: (sheetContext) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            AppPressable(
              haptic: AppHaptic.selection,
              selected: option.value == selected,
              semanticLabel: option.label,
              excludeChildSemantics: true,
              onTap: () => Navigator.of(sheetContext).pop(option.value),
              child: Container(
                constraints: const BoxConstraints(minHeight: 52),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                margin: const EdgeInsets.only(bottom: AppSpacing.xxs),
                decoration: BoxDecoration(
                  color: option.value == selected
                      ? AppColors.surface
                      : Colors.transparent,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Row(
                  children: [
                    if (option.leading != null) ...[
                      SizedBox(
                        width: 36,
                        child: Text(
                          option.leading!,
                          style: AppTypography.label,
                        ),
                      ),
                    ],
                    Expanded(
                      child: Text(option.label, style: AppTypography.body),
                    ),
                    if (option.value == selected)
                      Icon(
                        AppIcons.check,
                        color: AppColors.accentForeground,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
