import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_icons.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';

/// Campo de texto com rótulo fixo acima (mais legível que label flutuante),
/// estados de foco/erro/desabilitado e alternância de senha embutida.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.obscureText = false,
    this.validator,
    this.suffixIcon,
    this.prefixIcon,
    this.prefixText,
    this.readOnly = false,
    this.enabled = true,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.helperText,
    this.autovalidateMode,
    this.inputFormatters,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.bottomSpacing = AppSpacing.md,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;

  /// Quando `true`, exibe um botão para mostrar/ocultar o conteúdo.
  final bool obscureText;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final IconData? prefixIcon;
  final String? prefixText;
  final bool readOnly;
  final bool enabled;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? helperText;
  final AutovalidateMode? autovalidateMode;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final double bottomSpacing;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    final suffix = widget.obscureText
        ? AppIconButton(
            icon: _obscured ? AppIcons.visibilityOff : AppIcons.visibility,
            semanticLabel: _obscured ? 'Mostrar senha' : 'Ocultar senha',
            color: AppColors.textTertiary,
            onPressed: () => setState(() => _obscured = !_obscured),
          )
        : widget.suffixIcon;

    return Padding(
      padding: EdgeInsets.only(bottom: widget.bottomSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Text(widget.label, style: AppTypography.label),
          ),
          const SizedBox(height: AppSpacing.xs),
          Semantics(
            label: widget.label,
            child: TextFormField(
              controller: widget.controller,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction ?? TextInputAction.next,
              obscureText: _obscured,
              enableSuggestions: !widget.obscureText,
              autocorrect: !widget.obscureText,
              validator: widget.validator,
              autovalidateMode: widget.autovalidateMode,
              inputFormatters: widget.inputFormatters,
              autofillHints: widget.autofillHints,
              textCapitalization: widget.textCapitalization,
              readOnly: widget.readOnly,
              enabled: widget.enabled,
              onTap: widget.onTap,
              onChanged: widget.onChanged,
              onFieldSubmitted: widget.onSubmitted,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              style: AppTypography.body.copyWith(
                color: widget.readOnly
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: InputDecoration(
                hintText: widget.hint,
                helperText: widget.helperText,
                prefixText: widget.prefixText,
                prefixIcon: widget.prefixIcon == null
                    ? null
                    : Icon(widget.prefixIcon, size: 20),
                suffixIcon: suffix,
                fillColor: widget.readOnly
                    ? AppColors.backgroundSecondary
                    : AppColors.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          style: AppTypography.body,
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            fillColor: AppColors.backgroundSecondary,
            prefixIcon: const Icon(AppIcons.search, size: 20),
            suffixIcon: value.text.isEmpty
                ? null
                : AppIconButton(
                    icon: AppIcons.clear,
                    semanticLabel: 'Limpar busca',
                    color: AppColors.textTertiary,
                    onPressed: () {
                      controller.clear();
                      onChanged?.call('');
                    },
                  ),
          ),
        );
      },
    );
  }
}
