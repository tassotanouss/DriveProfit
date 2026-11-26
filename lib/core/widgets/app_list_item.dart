import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_tokens.dart';
import 'app_pressable.dart';

/// Linha de lista. Use dentro de [AppListGroup] para agrupar com divisores.
class AppListItem extends StatelessWidget {
  const AppListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.value,
    this.valueColor,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.emphasized = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// Valor à direita (ex.: moeda). Ignorado se [trailing] for informado.
  final String? value;
  final Color? valueColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  /// Destaca o valor (ex.: linha de total).
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final titleColor = destructive ? AppColors.error : AppColors.textPrimary;

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 20,
                color: destructive ? AppColors.error : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTypography.body.copyWith(color: titleColor),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: AppTypography.caption),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.sm),
              trailing!,
            ] else if (value != null) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                value!,
                textAlign: TextAlign.right,
                style:
                    (emphasized
                            ? AppTypography.headline
                            : AppTypography.bodyStrong)
                        .copyWith(
                          color: valueColor ?? AppColors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
              ),
            ],
            if (onTap != null) ...[
              const SizedBox(width: AppSpacing.xxs),
              Icon(
                AppIcons.chevronRight,
                size: 20,
                color: destructive ? AppColors.error : AppColors.textTertiary,
              ),
            ],
          ],
        ),
      ),
    );

    if (onTap == null) {
      return MergeSemantics(child: row);
    }

    return AppPressable(
      onTap: onTap,
      haptic: AppHaptic.selection,
      pressedScale: 1,
      borderRadius: AppRadius.lgAll,
      child: MergeSemantics(child: row),
    );
  }
}

class AppListGroup extends StatelessWidget {
  const AppListGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(
          const Divider(indent: AppSpacing.md, endIndent: AppSpacing.md),
        );
      }
      items.add(children[i]);
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, children: items),
    );
  }
}
