import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';
import 'app_pressable.dart';

class ChartBar {
  const ChartBar({required this.label, required this.value, this.detail});

  /// Rótulo curto do eixo (ex.: "Seg", "12/06").
  final String label;
  final double value;

  /// Rótulo longo mostrado ao selecionar (ex.: data completa).
  final String? detail;
}

/// Gráfico de barras com linha de base em zero (valores negativos descem),
/// seleção por toque e leitura do valor selecionado no topo.
class AppBarChart extends StatefulWidget {
  const AppBarChart({
    super.key,
    required this.bars,
    required this.formatValue,
    this.height = 160,
  });

  final List<ChartBar> bars;
  final String Function(double value) formatValue;
  final double height;

  @override
  State<AppBarChart> createState() => _AppBarChartState();
}

class _AppBarChartState extends State<AppBarChart> {
  int? _selected;

  int get _selectedIndex {
    final last = widget.bars.length - 1;
    return (_selected ?? last).clamp(0, last);
  }

  @override
  void didUpdateWidget(covariant AppBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bars.length != widget.bars.length) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final bars = widget.bars;
    if (bars.isEmpty) return const SizedBox.shrink();

    final maxPositive = bars.fold<double>(
      0,
      (max, bar) => bar.value > max ? bar.value : max,
    );
    final maxNegative = bars.fold<double>(
      0,
      (max, bar) => -bar.value > max ? -bar.value : max,
    );
    final range = (maxPositive + maxNegative) == 0
        ? 1.0
        : maxPositive + maxNegative;
    final baselineFraction = maxPositive == 0 && maxNegative == 0
        ? 1.0
        : maxPositive / range;

    final selected = bars[_selectedIndex];
    final selectedColor = selected.value < 0
        ? AppColors.loss
        : AppColors.textPrimary;
    final labelEvery = (bars.length / 7).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          liveRegion: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                widget.formatValue(selected.value),
                style: AppTypography.metric.copyWith(color: selectedColor),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    selected.detail ?? selected.label,
                    style: AppTypography.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: widget.height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final chartHeight = constraints.maxHeight;
              final baselineY = chartHeight * baselineFraction;

              return Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: baselineY.clamp(0, chartHeight - 1),
                    child: const Divider(),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < bars.length; i++)
                        Expanded(
                          child: _Bar(
                            bar: bars[i],
                            selected: i == _selectedIndex,
                            heightFactor: bars[i].value.abs() / range,
                            baselineY: baselineY,
                            chartHeight: chartHeight,
                            semanticValue: widget.formatValue(bars[i].value),
                            onTap: () => setState(() => _selected = i),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ExcludeSemantics(
          child: Row(
            children: [
              for (var i = 0; i < bars.length; i++)
                Expanded(
                  child: Text(
                    _showAxisLabel(i, bars.length, labelEvery)
                        ? bars[i].label
                        : '',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    softWrap: false,
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      color: i == _selectedIndex
                          ? AppColors.textPrimary
                          : AppColors.textTertiary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Mostra no máximo ~7 rótulos, sempre incluindo o último, sem encostar
/// o penúltimo rótulo no último.
bool _showAxisLabel(int index, int count, int every) {
  final last = count - 1;
  if (index == last) return true;
  return index % every == 0 && last - index >= every;
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.bar,
    required this.selected,
    required this.heightFactor,
    required this.baselineY,
    required this.chartHeight,
    required this.semanticValue,
    required this.onTap,
  });

  final ChartBar bar;
  final bool selected;
  final double heightFactor;
  final double baselineY;
  final double chartHeight;
  final String semanticValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final negative = bar.value < 0;
    final barHeight = bar.value == 0
        ? 2.0
        : (heightFactor * chartHeight).clamp(3.0, chartHeight);

    final Color color;
    if (negative) {
      color = selected ? AppColors.loss : AppColors.tint(AppColors.loss, 0.45);
    } else {
      color = selected
          ? AppColors.accentForeground
          : AppColors.tint(AppColors.textSecondary, 0.22);
    }

    return AppPressable(
      onTap: onTap,
      haptic: AppHaptic.selection,
      pressedScale: 1,
      selected: selected,
      semanticLabel: '${bar.detail ?? bar.label}: $semanticValue',
      excludeChildSemantics: true,
      child: Stack(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: barHeight),
            duration: AppMotion.of(context, AppMotion.slow),
            curve: AppMotion.curve,
            builder: (context, animatedHeight, _) {
              return Positioned(
                left: 0,
                right: 0,
                top: negative ? baselineY : baselineY - animatedHeight,
                height: animatedHeight,
                child: Center(
                  child: FractionallySizedBox(
                    widthFactor: 0.62,
                    child: AnimatedContainer(
                      duration: AppMotion.of(context, AppMotion.base),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.vertical(
                          top: negative
                              ? Radius.zero
                              : const Radius.circular(4),
                          bottom: negative
                              ? const Radius.circular(4)
                              : Radius.zero,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
