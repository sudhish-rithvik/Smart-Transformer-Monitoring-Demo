import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/transformer_model.dart';
import '../theme/app_theme.dart';
import '../utilities/formatters.dart';

enum SensorChartMetric {
  temperature('Temperature', '°C', 20, 55),
  voltage('Voltage', 'V', 195, 280),
  oilLevel('Oil Level', '%', 0, 100);

  const SensorChartMetric(
    this.label,
    this.unit,
    this.minY,
    this.maxY,
  );

  final String label;
  final String unit;
  final double minY;
  final double maxY;
}

class SensorHistoryChart extends StatelessWidget {
  final List<SensorReadingPoint> history;
  final SensorChartMetric metric;
  final TimeRangeFilter timeRange;
  final Color lineColor;
  final double? thresholdValue;
  final String? thresholdLabel;

  const SensorHistoryChart({
    super.key,
    required this.history,
    required this.metric,
    required this.timeRange,
    required this.lineColor,
    this.thresholdValue,
    this.thresholdLabel,
  });

  List<SensorReadingPoint> _filteredPoints() {
    if (history.isEmpty) return [];
    final cutoff = DateTime.now().subtract(timeRange.duration);
    final filtered =
        history.where((p) => p.timestamp.isAfter(cutoff)).toList();
    final source = filtered.isNotEmpty ? filtered : history;

    // Downsample to at most 36 points for clean rendering
    if (source.length <= 36) return source;
    final step = (source.length / 36).ceil();
    final sampled = <SensorReadingPoint>[];
    for (int i = 0; i < source.length; i += step) {
      sampled.add(source[i]);
    }
    if (sampled.last != source.last) {
      sampled.add(source.last);
    }
    return sampled;
  }

  double _extractValue(SensorReadingPoint p) {
    switch (metric) {
      case SensorChartMetric.temperature:
        return p.temperature;
      case SensorChartMetric.voltage:
        return p.voltage;
      case SensorChartMetric.oilLevel:
        return p.oilLevel;
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = _filteredPoints();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gridColor = isDark ? AppColors.borderSubtle : AppColors.lightBorder;
    final labelColor =
        isDark ? AppColors.textMuted : AppColors.lightTextSecondary;

    if (points.isEmpty) {
      return const SizedBox(
        height: 170,
        child: Center(child: Text('No telemetry history available')),
      );
    }

    final spots = List<FlSpot>.generate(
      points.length,
      (i) => FlSpot(i.toDouble(), _extractValue(points[i])),
    );

    final intervalY = (metric.maxY - metric.minY) / 4;

    return SizedBox(
      height: 185,
      child: LineChart(
        LineChartData(
          minY: metric.minY,
          maxY: metric.maxY,
          minX: 0,
          maxX: (points.length - 1).toDouble().clamp(1.0, double.infinity),
          clipData: const FlClipData.all(),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: intervalY,
            getDrawingHorizontalLine: (_) => FlLine(
              color: gridColor,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          extraLinesData: thresholdValue != null
              ? ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: thresholdValue!,
                      color: AppColors.warning.withValues(alpha: 0.75),
                      strokeWidth: 1.2,
                      dashArray: [5, 4],
                      label: thresholdLabel != null
                          ? HorizontalLineLabel(
                              show: true,
                              alignment: Alignment.topRight,
                              style: const TextStyle(
                                color: AppColors.warning,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                              labelResolver: (_) => thresholdLabel!,
                            )
                          : null,
                    ),
                  ],
                )
              : null,
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 42,
                interval: intervalY,
                getTitlesWidget: (value, meta) {
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      value.toStringAsFixed(0),
                      style: TextStyle(color: labelColor, fontSize: 10.5),
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: ((points.length - 1) / 3).clamp(1.0, 100.0),
                getTitlesWidget: (value, meta) {
                  final idx = value.round();
                  if (idx < 0 || idx >= points.length) {
                    return const SizedBox.shrink();
                  }
                  final dt = points[idx].timestamp;
                  final text = timeRange == TimeRangeFilter.sevenDays
                      ? '${dt.day}/${dt.month}'
                      : Formatters.timeHm(dt);
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      text,
                      style: TextStyle(color: labelColor, fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => AppColors.surfaceHighlight,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((s) {
                  final idx = s.spotIndex.clamp(0, points.length - 1);
                  final ts = Formatters.timeHm(points[idx].timestamp);
                  return LineTooltipItem(
                    '${s.y.toStringAsFixed(1)} ${metric.unit}\n$ts',
                    const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.25,
              color: lineColor,
              barWidth: 2.3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: lineColor.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
