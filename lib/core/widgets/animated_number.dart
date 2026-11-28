import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_tokens.dart';

/// Texto numérico que faz uma contagem suave ao aparecer e ao mudar de valor.
///
/// Leitores de tela recebem só o valor final. Com "reduzir movimento" ativo,
/// o valor aparece direto.
class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration = const Duration(milliseconds: 650),
  });

  final double value;
  final String Function(double value) format;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final finalText = format(value);

    return Semantics(
      label: finalText,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: AppMotion.of(context, duration),
        curve: Curves.easeOutCubic,
        builder: (context, animated, _) {
          // Garante o texto exato no fim (sem erro de arredondamento).
          final text = animated == value ? finalText : format(animated);
          return Text(text, maxLines: 1, style: style);
        },
      ),
    );
  }
}

/// Variação percentual compacta (ex.: "↗ 12% vs. ontem").
///
/// [current] e [previous] são comparados; sem base anterior (zero) não mostra
/// porcentagem, só o rótulo "sem comparação".
class DeltaBadge extends StatelessWidget {
  const DeltaBadge({
    super.key,
    required this.current,
    required this.previous,
    required this.label,
    required this.emptyLabel,
    this.higherIsBetter = true,
  });

  final double current;
  final double previous;

  /// Texto depois da porcentagem (ex.: "vs. ontem").
  final String label;

  /// Mostrado quando não há base para comparar.
  final String emptyLabel;
  final bool higherIsBetter;

  @override
  Widget build(BuildContext context) {
    if (previous == 0) {
      return Text(
        emptyLabel,
        style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
      );
    }

    final delta = (current - previous) / previous.abs();
    final up = delta >= 0;
    final good = up == higherIsBetter;
    final neutral = delta.abs() < 0.005;
    final color = neutral
        ? AppColors.textSecondary
        : good
        ? AppColors.success
        : AppColors.error;
    final percent = (delta.abs() * 100).clamp(0, 999).toStringAsFixed(0);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!neutral) ...[
          Icon(
            up ? AppIcons.arrowUp : AppIcons.arrowDown,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 2),
        ],
        Text(
          '$percent%',
          style: AppTypography.caption.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ),
      ],
    );
  }
}
