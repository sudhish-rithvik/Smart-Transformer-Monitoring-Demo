import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../constants/thresholds.dart';
import '../models/alert_model.dart';
import '../models/maintenance_model.dart';
import '../models/transformer_model.dart';
import '../providers/transformer_provider.dart';
import '../services/fault_detection_service.dart';
import '../theme/app_theme.dart';
import '../utilities/formatters.dart';
import '../widgets/demo_mode_banner.dart';
import '../widgets/low_oil_alert_dialog.dart';
import '../widgets/maintenance_workflow_sheet.dart';
import '../widgets/metric_tile.dart';
import '../widgets/sensor_history_chart.dart';
import '../widgets/status_badge.dart';

class TransformerDetailScreen extends StatefulWidget {
  final String transformerId;

  const TransformerDetailScreen({
    super.key,
    required this.transformerId,
  });

  @override
  State<TransformerDetailScreen> createState() =>
      _TransformerDetailScreenState();
}

class _TransformerDetailScreenState extends State<TransformerDetailScreen> {
  TimeRangeFilter _selectedRange = TimeRangeFilter.oneHour;
  final FaultDetectionService _faultEvaluator = FaultDetectionService();
  bool _checkedLowOilPopup = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_checkedLowOilPopup) {
      _checkedLowOilPopup = true;
      final provider = context.read<TransformerProvider>();
      final tr = provider.getById(widget.transformerId);
      final alerts = provider.alertsForTransformer(widget.transformerId);
      final activeLowOil = alerts.where(
        (a) =>
            a.type == AlertType.lowOilLevel && a.status == AlertStatus.active,
      );
      if (tr != null &&
          activeLowOil.isNotEmpty &&
          provider.criticalPopupsEnabled) {
        final alert = activeLowOil.first;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          LowOilAlertDialog.show(
            context,
            transformer: tr,
            onAcknowledge: () => provider.acknowledgeAlert(alert.id),
            onViewTransformer: () => provider.acknowledgeAlert(alert.id),
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransformerProvider>();
    final transformer = provider.getById(widget.transformerId);

    if (transformer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Transformer Details')),
        body: const Center(child: Text('Transformer not found.')),
      );
    }

    final tempStatus = _faultEvaluator.evaluateTemperature(transformer.temperature);
    final voltStatus = _faultEvaluator.evaluateVoltage(transformer.voltage);
    final oilStatus = _faultEvaluator.evaluateOilLevel(transformer.oilLevel);

    final activeAlerts = provider.alertsForTransformer(transformer.id);
    final pendingTasks = provider
        .tasksForTransformer(transformer.id)
        .where((t) => t.status != MaintenanceStatus.completed)
        .toList();

    final healthColor = Formatters.healthColor(transformer.health);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('${transformer.id} Details'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: DemoModeBadge(compact: true),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Basic Information & Health Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: healthColor.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: healthColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        LucideIcons.zap,
                        color: healthColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            transformer.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${transformer.location} • ${transformer.ratingKva} kVA',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: transformer.health.label,
                      color: healthColor,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.wifi,
                          size: 14,
                          color: AppColors.healthy,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          transformer.connectivity.label,
                          style: const TextStyle(
                            color: AppColors.healthy,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Updated ${Formatters.timeHms(transformer.lastUpdated)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Fault Diagnostics Banner if Voltage or Oil is abnormal
          if (voltStatus != HealthStatus.healthy) ...[
            _DiagnosticCallout(
              title: 'HIGH VOLTAGE DIAGNOSTIC',
              color: AppColors.warning,
              icon: LucideIcons.alertTriangle,
              rows: [
                ('Current Voltage', '${transformer.voltage.toStringAsFixed(1)} V'),
                ('Normal Operating Range', '220–240 V'),
                (
                  'Voltage Deviation',
                  '${(transformer.voltage - 230.0) >= 0 ? '+' : ''}${(transformer.voltage - 230.0).toStringAsFixed(1)} V from nominal 230 V',
                ),
              ],
              message:
                  'Voltage exceeds the configured operating range. Inspect the incoming supply, feeder tap settings, and load balance.',
            ),
            const SizedBox(height: 12),
          ],

          if (oilStatus != HealthStatus.healthy) ...[
            _DiagnosticCallout(
              title: 'LOW OIL LEVEL DIAGNOSTIC',
              color: AppColors.critical,
              icon: LucideIcons.shieldAlert,
              rows: [
                ('Current Oil Level', '${transformer.oilLevel.toStringAsFixed(0)}%'),
                ('Minimum Configured Level', '40%'),
                (
                  'Deficit',
                  '${(40.0 - transformer.oilLevel).clamp(0, 40).toStringAsFixed(0)}% below minimum',
                ),
              ],
              message:
                  'Transformer oil level is critically low and requires inspection by qualified maintenance personnel before any approved replenishment.',
            ),
            const SizedBox(height: 12),
          ],

          // Live Sensor Readings
          Text(
            'Live Sensor Readings',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          MetricTile(
            label: 'Winding / Oil Temperature',
            value: transformer.temperature.toStringAsFixed(1),
            unit: '°C',
            normalRange: '< ${SensorThresholds.tempWarningMin.toStringAsFixed(0)} °C',
            icon: LucideIcons.thermometer,
            status: tempStatus,
            progress: (transformer.temperature - 20) / 40,
          ),
          const SizedBox(height: 10),
          MetricTile(
            label: 'Phase Voltage',
            value: transformer.voltage.toStringAsFixed(1),
            unit: 'V',
            normalRange:
                '${SensorThresholds.voltageNormalMin.toStringAsFixed(0)}–${SensorThresholds.voltageNormalMax.toStringAsFixed(0)} V',
            icon: LucideIcons.activity,
            status: voltStatus,
            progress: (transformer.voltage - 180) / 100,
          ),
          const SizedBox(height: 10),
          MetricTile(
            label: 'Conservator Oil Level',
            value: transformer.oilLevel.toStringAsFixed(0),
            unit: '%',
            normalRange:
                '> ${SensorThresholds.oilNormalMin.toStringAsFixed(0)}% (Min ${SensorThresholds.oilCriticalBelow.toStringAsFixed(0)}%)',
            icon: LucideIcons.droplet,
            status: oilStatus,
            progress: transformer.oilLevel / 100,
          ),
          const SizedBox(height: 20),

          // Sensor History & Time Filter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sensor History',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                _selectedRange.label,
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: TimeRangeFilter.values.map((range) {
                final selected = range == _selectedRange;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(range.label),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedRange = range),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          _ChartCard(
            title: 'Temperature (°C)',
            child: SensorHistoryChart(
              history: transformer.history,
              metric: SensorChartMetric.temperature,
              timeRange: _selectedRange,
              lineColor: AppColors.accent,
              thresholdValue: SensorThresholds.tempWarningMin,
              thresholdLabel: '40°C Warn',
            ),
          ),
          const SizedBox(height: 12),
          _ChartCard(
            title: 'Voltage (V)',
            child: SensorHistoryChart(
              history: transformer.history,
              metric: SensorChartMetric.voltage,
              timeRange: _selectedRange,
              lineColor: AppColors.warning,
              thresholdValue: SensorThresholds.voltageNormalMax,
              thresholdLabel: '240V Max',
            ),
          ),
          const SizedBox(height: 12),
          _ChartCard(
            title: 'Oil Level (%)',
            child: SensorHistoryChart(
              history: transformer.history,
              metric: SensorChartMetric.oilLevel,
              timeRange: _selectedRange,
              lineColor: AppColors.healthy,
              thresholdValue: SensorThresholds.oilCriticalBelow,
              thresholdLabel: '40% Min',
            ),
          ),
          const SizedBox(height: 20),

          // Active Alerts for this Transformer
          Text(
            'Active Alerts (${activeAlerts.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          if (activeAlerts.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColors.border : AppColors.lightBorder,
                ),
              ),
              child: const Text('No active alerts for this transformer.'),
            )
          else
            ...activeAlerts.map(
              (alert) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Formatters.severityColor(alert.severity)
                        .withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            alert.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        StatusBadge(
                          label: alert.status.label,
                          color: Formatters.severityColor(alert.severity),
                          small: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      alert.description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (alert.status == AlertStatus.active)
                          OutlinedButton(
                            onPressed: () =>
                                provider.acknowledgeAlert(alert.id),
                            child: const Text('Acknowledge'),
                          ),
                        if (alert.status == AlertStatus.active)
                          const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: () => MaintenanceWorkflowSheet.show(
                            context,
                            transformerId: transformer.id,
                            defaultIssue:
                                '${alert.title} (${alert.readingValue})',
                            defaultPriority:
                                alert.severity == AlertSeverity.critical
                                    ? MaintenancePriority.urgent
                                    : MaintenancePriority.high,
                            isOilReplenishment:
                                alert.type == AlertType.lowOilLevel,
                          ),
                          icon: const Icon(LucideIcons.wrench, size: 15),
                          label: const Text('Create Inspection'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Maintenance Information
          Text(
            'Maintenance Information',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColors.border : AppColors.lightBorder,
              ),
            ),
            child: Column(
              children: [
                _MaintRow(
                  label: 'Last Maintenance',
                  value: Formatters.dateShort(transformer.lastMaintenance),
                ),
                const SizedBox(height: 8),
                _MaintRow(
                  label: 'Next Scheduled',
                  value:
                      Formatters.dateShort(transformer.nextScheduledMaintenance),
                ),
                const SizedBox(height: 8),
                _MaintRow(
                  label: 'Pending Inspections',
                  value: '${pendingTasks.length}',
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => MaintenanceWorkflowSheet.show(
                      context,
                      transformerId: transformer.id,
                      defaultIssue: transformer.id == 'TR-004'
                          ? 'Urgent oil-level inspection & replenishment check'
                          : 'Routine electrical inspection for ${transformer.id}',
                      defaultPriority: transformer.health == HealthStatus.critical
                          ? MaintenancePriority.urgent
                          : MaintenancePriority.normal,
                      isOilReplenishment: transformer.id == 'TR-004' &&
                          transformer.oilLevel < 40,
                    ),
                    icon: const Icon(LucideIcons.plus, size: 16),
                    label: const Text('Schedule Inspection Task'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiagnosticCallout extends StatelessWidget {
  final String title;
  final Color color;
  final IconData icon;
  final List<(String, String)> rows;
  final String message;

  const _DiagnosticCallout({
    required this.title,
    required this.color,
    required this.icon,
    required this.rows,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...rows.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(r.$1, style: Theme.of(context).textTheme.bodySmall),
                  Text(
                    r.$2,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _ChartCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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

class _MaintRow extends StatelessWidget {
  final String label;
  final String value;

  const _MaintRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
