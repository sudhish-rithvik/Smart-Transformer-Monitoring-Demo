import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../constants/thresholds.dart';
import '../models/transformer_model.dart';
import '../providers/transformer_provider.dart';
import '../theme/app_theme.dart';
import '../utilities/formatters.dart';
import '../widgets/demo_mode_banner.dart';
import '../widgets/sensor_history_chart.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedTransformerId = 'TR-001';
  TimeRangeFilter _selectedRange = TimeRangeFilter.oneHour;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransformerProvider>();
    final transformers = provider.transformers;
    final selectedTransformer =
        provider.getById(_selectedTransformerId) ?? transformers.first;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Fleet Analytics',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const DemoModeBadge(compact: true),
            ],
          ),
          const SizedBox(height: 14),

          // Summary KPI Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.0,
            children: [
              _KpiCard(
                label: 'Avg Temperature',
                value: '${provider.averageTemperature.toStringAsFixed(1)} °C',
                icon: LucideIcons.thermometer,
                color: AppColors.accent,
              ),
              _KpiCard(
                label: 'Avg Voltage',
                value: '${provider.averageVoltage.toStringAsFixed(1)} V',
                icon: LucideIcons.activity,
                color: AppColors.warning,
              ),
              _KpiCard(
                label: 'Lowest Oil Level',
                value: '${provider.lowestOilLevel.toStringAsFixed(0)}%',
                icon: LucideIcons.droplet,
                color: provider.lowestOilLevel < 40
                    ? AppColors.critical
                    : AppColors.healthy,
              ),
              _KpiCard(
                label: 'Abnormal Units',
                value: '${provider.abnormalTransformerCount} / ${provider.totalCount}',
                icon: LucideIcons.alertTriangle,
                color: provider.abnormalTransformerCount > 0
                    ? AppColors.warning
                    : AppColors.healthy,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Comparison Bar Charts
          Text(
            'Cross-Transformer Comparison',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          _ComparisonBarCard(
            title: 'Temperature Comparison (°C)',
            transformers: transformers,
            maxY: 55,
            valueExtractor: (t) => t.temperature,
            barColorExtractor: (t) =>
                t.temperature >= 40 ? AppColors.warning : AppColors.accent,
            unit: '°C',
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _ComparisonBarCard(
            title: 'Voltage Comparison (V)',
            transformers: transformers,
            maxY: 290,
            valueExtractor: (t) => t.voltage,
            barColorExtractor: (t) =>
                (t.voltage > 240 || t.voltage < 220)
                    ? AppColors.warning
                    : AppColors.accent,
            unit: 'V',
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _ComparisonBarCard(
            title: 'Oil Level Comparison (%)',
            transformers: transformers,
            maxY: 100,
            valueExtractor: (t) => t.oilLevel,
            barColorExtractor: (t) => t.oilLevel < 40
                ? AppColors.critical
                : (t.oilLevel <= 60 ? AppColors.warning : AppColors.healthy),
            unit: '%',
            isDark: isDark,
          ),
          const SizedBox(height: 22),

          // Individual Transformer History
          Text(
            'Individual Sensor History',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: transformers.map((t) {
                final selected = t.id == selectedTransformer.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(t.id),
                    selected: selected,
                    onSelected: (_) =>
                        setState(() => _selectedTransformerId = t.id),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: TimeRangeFilter.values.map((r) {
                final selected = r == _selectedRange;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(r.label),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedRange = r),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          _HistoryContainer(
            title: '${selectedTransformer.id} – Temperature (°C)',
            isDark: isDark,
            child: SensorHistoryChart(
              history: selectedTransformer.history,
              metric: SensorChartMetric.temperature,
              timeRange: _selectedRange,
              lineColor: AppColors.accent,
              thresholdValue: SensorThresholds.tempWarningMin,
              thresholdLabel: '40°C',
            ),
          ),
          const SizedBox(height: 12),
          _HistoryContainer(
            title: '${selectedTransformer.id} – Voltage (V)',
            isDark: isDark,
            child: SensorHistoryChart(
              history: selectedTransformer.history,
              metric: SensorChartMetric.voltage,
              timeRange: _selectedRange,
              lineColor: AppColors.warning,
              thresholdValue: SensorThresholds.voltageNormalMax,
              thresholdLabel: '240V',
            ),
          ),
          const SizedBox(height: 12),
          _HistoryContainer(
            title: '${selectedTransformer.id} – Oil Level (%)',
            isDark: isDark,
            child: SensorHistoryChart(
              history: selectedTransformer.history,
              metric: SensorChartMetric.oilLevel,
              timeRange: _selectedRange,
              lineColor: Formatters.healthColor(selectedTransformer.health),
              thresholdValue: SensorThresholds.oilCriticalBelow,
              thresholdLabel: '40% Min',
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.border : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonBarCard extends StatelessWidget {
  final String title;
  final List<TransformerModel> transformers;
  final double maxY;
  final double Function(TransformerModel) valueExtractor;
  final Color Function(TransformerModel) barColorExtractor;
  final String unit;
  final bool isDark;

  const _ComparisonBarCard({
    required this.title,
    required this.transformers,
    required this.maxY,
    required this.valueExtractor,
    required this.barColorExtractor,
    required this.unit,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final gridColor = isDark ? AppColors.borderSubtle : AppColors.lightBorder;
    final labelColor =
        isDark ? AppColors.textMuted : AppColors.lightTextSecondary;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.border : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 14),
          SizedBox(
            height: 175,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                minY: 0,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: gridColor,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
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
                      reservedSize: 38,
                      interval: maxY / 4,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        axisSide: meta.axisSide,
                        child: Text(
                          value.toStringAsFixed(0),
                          style: TextStyle(color: labelColor, fontSize: 10.5),
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= transformers.length) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            transformers[idx].id,
                            style: TextStyle(
                              color: labelColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppColors.surfaceHighlight,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final tr = transformers[group.x];
                      return BarTooltipItem(
                        '${tr.id}: ${rod.toY.toStringAsFixed(1)} $unit',
                        const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                barGroups: List.generate(transformers.length, (i) {
                  final tr = transformers[i];
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: valueExtractor(tr),
                        color: barColorExtractor(tr),
                        width: 24,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryContainer extends StatelessWidget {
  final String title;
  final bool isDark;
  final Widget child;

  const _HistoryContainer({
    required this.title,
    required this.isDark,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.border : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
