import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'app_pressable.dart';

/// Calendário mensal em que cada dia é colorido pela intensidade do lucro
/// (verde) ou do prejuízo (vermelho). Dias sem lançamento ficam neutros.
class ProfitCalendar extends StatelessWidget {
  const ProfitCalendar({
    super.key,
    required this.month,
    required this.values,
    required this.weekdayLabels,
    required this.formatValue,
    required this.dayLabel,
    this.onDayTap,
    this.lessLabel,
    this.moreLabel,
  });

  /// Qualquer data dentro do mês exibido.
  final DateTime month;

  /// Lucro por dia do mês (1..31). Dias ausentes não têm lançamento.
  final Map<int, double> values;

  /// Rótulos curtos de segunda a domingo.
  final List<String> weekdayLabels;
  final String Function(double value) formatValue;

  /// Texto acessível do dia (ex.: "12 de junho").
  final String Function(DateTime day) dayLabel;
  final ValueChanged<DateTime>? onDayTap;
  final String? lessLabel;
  final String? moreLabel;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1; // segunda = 0
    final cells = leading + daysInMonth;
    final rows = (cells / 7).ceil();

    final maxAbs = values.values.fold<double>(
      0,
      (max, v) => v.abs() > max ? v.abs() : max,
    );
    final now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              for (final label in weekdayLabels)
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textTertiary,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (var row = 0; row < rows; row++)
          Padding(
            padding: EdgeInsets.only(top: row == 0 ? 0 : 4),
            child: Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _cell(
                        row * 7 + col - leading + 1,
                        daysInMonth,
                        maxAbs,
                        now,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        if (lessLabel != null && moreLabel != null) ...[
          const SizedBox(height: AppSpacing.sm),
          ExcludeSemantics(child: _legend()),
        ],
      ],
    );
  }

  Widget _cell(int day, int daysInMonth, double maxAbs, DateTime now) {
    if (day < 1 || day > daysInMonth) {
      return const AspectRatio(aspectRatio: 1, child: SizedBox.shrink());
    }

    final date = DateTime(month.year, month.month, day);
    final value = values[day];
    final isToday =
        now.year == date.year && now.month == date.month && now.day == day;
    final isFuture = date.isAfter(now);

    final Color fill;
    final Color textColor;
    if (value == null) {
      fill = AppColors.backgroundSecondary;
      textColor = isFuture ? AppColors.textTertiary : AppColors.textSecondary;
    } else {
      final intensity = maxAbs == 0 ? 0.0 : (value.abs() / maxAbs);
      final base = value < 0 ? AppColors.loss : AppColors.profit;
      final alpha = 0.18 + 0.62 * intensity;
      fill = AppColors.tint(base, alpha);
      textColor = alpha > 0.55
          ? (AppColors.isDark ? AppColors.background : Colors.white)
          : AppColors.textPrimary;
    }

    final semantic = value == null
        ? dayLabel(date)
        : '${dayLabel(date)}: ${formatValue(value)}';

    return AspectRatio(
      aspectRatio: 1,
      child: AppPressable(
        onTap: onDayTap == null ? null : () => onDayTap!(date),
        haptic: AppHaptic.selection,
        semanticLabel: semantic,
        excludeChildSemantics: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: AppRadius.smAll,
            border: isToday
                ? Border.all(color: AppColors.accentForeground, width: 1.5)
                : null,
          ),
          child: Center(
            child: Text(
              '$day',
              style: AppTypography.caption.copyWith(
                color: textColor,
                fontWeight: value == null ? FontWeight.w400 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _legend() {
    Widget swatch(double alpha) => Container(
      width: 12,
      height: 12,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: AppColors.tint(AppColors.profit, alpha),
        borderRadius: BorderRadius.circular(3),
      ),
    );

    final style = AppTypography.caption.copyWith(color: AppColors.textTertiary);
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(lessLabel!, style: style),
        const SizedBox(width: AppSpacing.xxs),
        swatch(0.18),
        swatch(0.4),
        swatch(0.6),
        swatch(0.8),
        const SizedBox(width: AppSpacing.xxs),
        Text(moreLabel!, style: style),
      ],
    );
  }
}
