import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'app_card.dart';

/// Célula de métrica para grades bento.
class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.valueColor,
    this.caption,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: AppColors.textTertiary),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: AppTypography.metric.copyWith(color: valueColor),
              ),
            ),
            if (caption != null) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(caption!, style: AppTypography.caption),
            ],
          ],
        ),
      ),
    );
  }
}

/// Grade simples de 2 colunas (4 em telas largas) com espaçamento uniforme.
class BentoGrid extends StatelessWidget {
  const BentoGrid({super.key, required this.children, this.wideColumns = 4});

  final List<Widget> children;
  final int wideColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? wideColumns : 2;
        const gap = AppSpacing.sm;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
