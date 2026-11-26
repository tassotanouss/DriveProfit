import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'app_pressable.dart';

enum AppCardVariant {
  /// Superfície padrão (#1A1A1A) com borda de 1px.
  surface,

  /// Sem preenchimento, apenas borda. Para agrupar sem pesar.
  outlined,

  /// Superfície elevada (#222222), para destaque pontual.
  elevated,
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.variant = AppCardVariant.surface,
    this.onTap,
    this.semanticLabel,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final AppCardVariant variant;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final color = switch (variant) {
      AppCardVariant.surface => AppColors.surface,
      AppCardVariant.outlined => Colors.transparent,
      AppCardVariant.elevated => AppColors.surfaceElevated,
    };

    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: borderColor ?? AppColors.border),
      ),
      child: child,
    );

    if (onTap == null) return card;

    return AppPressable(
      onTap: onTap,
      haptic: AppHaptic.selection,
      semanticLabel: semanticLabel,
      borderRadius: AppRadius.lgAll,
      child: card,
    );
  }
}
