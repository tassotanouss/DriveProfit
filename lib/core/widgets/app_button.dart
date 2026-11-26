import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'app_pressable.dart';

enum AppButtonVariant { primary, secondary, ghost, destructive }

enum AppButtonSize { regular, compact }

/// Botão do Design System.
///
/// - `primary`: ação principal da tela (uma por tela, no máximo).
/// - `secondary`: ação alternativa com mesmo peso de leitura.
/// - `ghost`: ação terciária / link.
/// - `destructive`: ações irreversíveis.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool loading;
  final bool expand;

  bool get _enabled => onPressed != null && !loading;

  @override
  Widget build(BuildContext context) {
    final (
      Color background,
      Color foreground,
      Color? border,
    ) = switch (variant) {
      AppButtonVariant.primary => (AppColors.accent, AppColors.onAccent, null),
      AppButtonVariant.secondary => (
        AppColors.surfaceElevated,
        AppColors.textPrimary,
        AppColors.border,
      ),
      AppButtonVariant.ghost => (
        Colors.transparent,
        AppColors.textPrimary,
        null,
      ),
      AppButtonVariant.destructive => (
        AppColors.tint(AppColors.error),
        AppColors.error,
        null,
      ),
    };

    final compact = size == AppButtonSize.compact;
    final height = compact ? 40.0 : 52.0;
    final textStyle = (compact ? AppTypography.label : AppTypography.bodyStrong)
        .copyWith(color: foreground, fontWeight: FontWeight.w600);

    final Widget? leading = loading
        ? SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : icon == null
        ? null
        : Icon(icon, size: compact ? 18 : 20, color: foreground);

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[leading, const SizedBox(width: AppSpacing.xs)],
        Flexible(
          child: Text(
            label,
            style: textStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );

    return AnimatedOpacity(
      opacity: onPressed == null ? 0.4 : 1,
      duration: AppMotion.of(context, AppMotion.base),
      child: AppPressable(
        onTap: _enabled ? onPressed : null,
        haptic: variant == AppButtonVariant.primary
            ? AppHaptic.light
            : AppHaptic.selection,
        semanticLabel: label,
        excludeChildSemantics: true,
        borderRadius: AppRadius.mdAll,
        child: Container(
          height: height,
          width: expand ? double.infinity : null,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? AppSpacing.md : AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppRadius.mdAll,
            border: border == null ? null : Border.all(color: border),
          ),
          child: content,
        ),
      ),
    );
  }
}

enum AppIconButtonVariant { plain, filled }

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.variant = AppIconButtonVariant.plain,
    this.color,
    this.size = AppSpacing.minTouchTarget,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final AppIconButtonVariant variant;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final filled = variant == AppIconButtonVariant.filled;

    return Tooltip(
      message: semanticLabel,
      excludeFromSemantics: true,
      child: AnimatedOpacity(
        opacity: onPressed == null ? 0.4 : 1,
        duration: AppMotion.of(context, AppMotion.base),
        child: AppPressable(
          onTap: onPressed,
          haptic: AppHaptic.selection,
          semanticLabel: semanticLabel,
          excludeChildSemantics: true,
          pressedScale: 0.92,
          borderRadius: BorderRadius.circular(size / 2),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: Container(
                width: filled ? 40 : size,
                height: filled ? 40 : size,
                decoration: filled
                    ? BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      )
                    : null,
                child: Icon(
                  icon,
                  size: 20,
                  color: color ?? AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
