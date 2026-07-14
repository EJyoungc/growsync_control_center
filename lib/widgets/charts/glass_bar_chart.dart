import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/radii.dart';
import '../glass/glass_panel.dart';

class GlassBarChart extends StatelessWidget {
  const GlassBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.highlightIndex,
    this.tooltipBuilder,
    this.barColor = AppColors.accentGold,
    this.maxY,
    this.height = 180,
  });

  final List<double> values;
  final List<String> labels;
  final int? highlightIndex;
  final Widget Function(int index)? tooltipBuilder;
  final Color barColor;
  final double? maxY;
  final double height;

  @override
  Widget build(BuildContext context) {
    final peak = maxY ?? (values.isEmpty ? 10 : values.reduce((a, b) => a > b ? a : b) * 1.25);
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          BarChart(
            BarChartData(
              maxY: peak,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final i = value.toInt();
                      if (i < 0 || i >= labels.length) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          labels[i],
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 10,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: List.generate(values.length, (i) {
                final active = highlightIndex == null || highlightIndex == i;
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: values[i],
                      width: 14,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      color: active
                          ? barColor
                          : barColor.withValues(alpha: 0.35),
                    ),
                  ],
                );
              }),
            ),
          ),
          if (highlightIndex != null &&
              tooltipBuilder != null &&
              highlightIndex! >= 0 &&
              highlightIndex! < values.length)
            Positioned(
              top: 0,
              left: 12,
              right: 12,
              child: Align(
                alignment: Alignment.topCenter,
                child: tooltipBuilder!(highlightIndex!),
              ),
            ),
        ],
      ),
    );
  }
}

class ChartTooltipCard extends StatelessWidget {
  const ChartTooltipCard({super.key, required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      borderRadius: BorderRadius.circular(AppRadii.md),
      opacity: 0.75,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: lines
            .map(
              (l) => Text(
                l,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
