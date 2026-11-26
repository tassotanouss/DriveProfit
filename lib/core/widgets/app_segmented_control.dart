import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'app_pressable.dart';

class AppSegment<T> {
  const AppSegment({required this.value, required this.label});

  final T value;
  final String label;
}

/// Controle segmentado com indicador deslizante (estilo iOS).
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
  });

  final List<AppSegment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final index = segments.indexWhere((segment) => segment.value == value);
    final count = segments.length;
    final duration = AppMotion.of(context, AppMotion.base);

    return Container(
      height: 44,
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: duration,
            curve: AppMotion.curve,
            alignment: Alignment(
              count == 1
                  ? 0
                  : -1 + (2 * index.clamp(0, count - 1) / (count - 1)),
              0,
            ),
            child: FractionallySizedBox(
              widthFactor: 1 / count,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: AppRadius.smAll,
                  border: Border.all(color: AppColors.border),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final segment in segments)
                Expanded(
                  child: AppPressable(
                    pressedScale: 0.96,
                    haptic: AppHaptic.selection,
                    selected: segment.value == value,
                    semanticLabel: segment.label,
                    excludeChildSemantics: true,
                    onTap: () {
                      if (segment.value != value) onChanged(segment.value);
                    },
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: duration,
                        style: AppTypography.label.copyWith(
                          color: segment.value == value
                              ? AppColors.textPrimary
                              : AppColors.textTertiary,
                          fontWeight: segment.value == value
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                        child: Text(segment.label),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
