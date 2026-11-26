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
import '../widgets/lora_error_banner.dart';
import '../widgets/low_oil_alert_dialog.dart';
import '../widgets/maintenance_workflow_sheet.dart';
import '../widgets/metric_tile.dart';
import '../widgets/radial_gauge_dial.dart';
import '../widgets/sensor_history_chart.dart';
import '../widgets/status_badge.dart';

enum _DetailViewTab { liveDial, statistics }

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
  _DetailViewTab _viewTab = _DetailViewTab.liveDial;
  late SensorChartMetric _dialMetric;
  TimeRangeFilter _selectedRange = TimeRangeFilter.oneHour;
  final FaultDetectionService _faultEvaluator = FaultDetectionService();
  bool _checkedLowOilPopup = false;

  @override
  void initState() {
    super.initState();
    // Default the hero dial to each transformer's headline metric.
    if (widget.transformerId == 'TR-003') {
      _dialMetric = SensorChartMetric.voltage;
    } else if (widget.transformerId == 'TR-004') {
      _dialMetric = SensorChartMetric.oilLevel;
    } else {
      _dialMetric = SensorChartMetric.temperature;
    }
  }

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

    final tempStatus =
        _faultEvaluator.evaluateTemperature(transformer.temperature);
    final voltStatus = _faultEvaluator.evaluateVoltage(transformer.voltage);
    final oilStatus = _faultEvaluator.evaluateOilLevel(transformer.oilLevel);

    final activeAlerts = provider.alertsForTransformer(transformer.id);
    final pendingTasks = provider
        .tasksForTransformer(transformer.id)
        .where((t) => t.status != MaintenanceStatus.completed)
        .toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            // Reference-style Detail Header (Back pill on left, Title/Subtitle on right)
            Row(
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: AppColors.cardDecoration(
                        context,
                        radius: 14,
                      ),
                      child: Icon(
                        LucideIcons.chevronLeft,
                        size: 20,
                        color: AppColors.primaryInk(context),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const DemoModeBadge(compact: true),
                          const SizedBox(width: 8),
                          Text(
                            transformer.id,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${transformer.name} • ${transformer.location}',
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Segmented Pill Switcher (matches "[ Temperature | Statistics ]")
            Container(
              padding: const EdgeInsets.all(4),
              decoration: AppColors.cardDecoration(context, radius: 30),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentedPillButton(
                      icon: LucideIcons.gauge,
                      label: _dialMetric.label,
                      selected: _viewTab == _DetailViewTab.liveDial,
                      onTap: () =>
                          setState(() => _viewTab = _DetailViewTab.liveDial),
                    ),
                  ),
                  Expanded(
                    child: _SegmentedPillButton(
                      icon: LucideIcons.barChart2,
                      label: 'Statistics',
                      selected: _viewTab == _DetailViewTab.statistics,
                      onTap: () =>
                          setState(() => _viewTab = _DetailViewTab.statistics),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            if (provider.isConnectionLost) ...[
              LoraErrorBanner(onRetry: provider.resumeSimulation),
              const SizedBox(height: 16),
            ],

            if (_viewTab == _DetailViewTab.liveDial) ...[
              // Hero Radial Dial Gauge
              _buildHeroDial(
                transformer,
                provider.isConnectionLost,
                tempStatus,
                voltStatus,
                oilStatus,
              ),
              const SizedBox(height: 12),

              // Two-Column Current Readings (matches "Current temp. | Current humidity")
              Row(
                children: [
                  Expanded(
                    child: _SecondaryReadoutBox(
                      label: 'Temperature',
                      value: '${transformer.temperature.toStringAsFixed(1)}°C',
                      status: tempStatus,
                      selected: _dialMetric == SensorChartMetric.temperature,
                      onTap: () => setState(
                        () => _dialMetric = SensorChartMetric.temperature,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SecondaryReadoutBox(
                      label: 'Voltage',
                      value: '${transformer.voltage.toStringAsFixed(0)} V',
                      status: voltStatus,
                      selected: _dialMetric == SensorChartMetric.voltage,
                      onTap: () => setState(
                        () => _dialMetric = SensorChartMetric.voltage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SecondaryReadoutBox(
                      label: 'Oil Level',
                      value: '${transformer.oilLevel.toStringAsFixed(0)}%',
                      status: oilStatus,
                      selected: _dialMetric == SensorChartMetric.oilLevel,
                      onTap: () => setState(
                        () => _dialMetric = SensorChartMetric.oilLevel,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Bottom Action Pills Row (mirrors "[ Automatic ] [ - ] [ + ]")
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _ActionPillButton(
                      label: transformer.health == HealthStatus.healthy
                          ? 'Schedule Check'
                          : 'Create Inspection',
                      icon: LucideIcons.wrench,
                      filled: transformer.health != HealthStatus.healthy,
                      onTap: () => MaintenanceWorkflowSheet.show(
                        context,
                        transformerId: transformer.id,
                        defaultIssue: transformer.id == 'TR-004' &&
                                transformer.oilLevel < 40
                            ? 'Urgent oil-level inspection (${transformer.oilLevel.toStringAsFixed(0)}%)'
                            : (transformer.voltage > 240
                                ? 'High-voltage inspection (${transformer.voltage.toStringAsFixed(1)} V)'
                                : 'Routine electrical inspection (${transformer.id})'),
                        defaultPriority:
                            transformer.health == HealthStatus.critical
                                ? MaintenancePriority.urgent
                                : (transformer.health == HealthStatus.warning
                                    ? MaintenancePriority.high
                                    : MaintenancePriority.normal),
                        isOilReplenishment:
                            transformer.id == 'TR-004' &&
                                transformer.oilLevel < 40,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ActionPillButton(
                      label: 'History',
                      icon: LucideIcons.barChart3,
                      onTap: () =>
                          setState(() => _viewTab = _DetailViewTab.statistics),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Fault Diagnostics if abnormal (hidden when disconnected at 0)
              if (!provider.isConnectionLost &&
                  voltStatus != HealthStatus.healthy) ...[
                _DiagnosticCallout(
                  title: 'HIGH VOLTAGE DIAGNOSTIC',
                  color: AppColors.warning,
                  icon: LucideIcons.alertTriangle,
                  rows: [
                    (
                      'Current Voltage',
                      '${transformer.voltage.toStringAsFixed(1)} V',
                    ),
                    ('Normal Operating Range', '220–240 V'),
                    (
                      'Voltage Deviation',
                      '${(transformer.voltage - 230.0) >= 0 ? '+' : ''}${(transformer.voltage - 230.0).toStringAsFixed(1)} V',
                    ),
                  ],
                  message:
                      'Voltage exceeds the configured operating range. Inspect the incoming supply and tap changer settings.',
                ),
                const SizedBox(height: 12),
              ],
              if (!provider.isConnectionLost &&
                  oilStatus != HealthStatus.healthy) ...[
                _DiagnosticCallout(
                  title: 'LOW OIL LEVEL DIAGNOSTIC',
                  color: AppColors.critical,
                  icon: LucideIcons.shieldAlert,
                  rows: [
                    (
                      'Current Oil Level',
                      '${transformer.oilLevel.toStringAsFixed(0)}%',
                    ),
                    ('Minimum Configured Level', '40%'),
                    (
                      'Deficit',
                      '${(40.0 - transformer.oilLevel).clamp(0, 40).toStringAsFixed(0)}% below minimum',
                    ),
                  ],
                  message:
                      'Transformer oil level is critically low and requires inspection by qualified personnel before any approved replenishment.',
                ),
                const SizedBox(height: 12),
              ],

              // Active Alerts Card
              if (activeAlerts.isNotEmpty) ...[
                Text(
                  'Active Alerts (${activeAlerts.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                ...activeAlerts.map(
                  (alert) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(15),
                    decoration: AppColors.cardDecoration(
                      context,
                      radius: 22,
                      borderOverride: Formatters.severityColor(alert.severity)
                          .withValues(alpha: 0.45),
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
                            if (alert.status == AlertStatus.active) ...[
                              OutlinedButton(
                                onPressed: () =>
                                    provider.acknowledgeAlert(alert.id),
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                child: const Text('Acknowledge'),
                              ),
                              const SizedBox(width: 8),
                            ],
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
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primaryInk(context),
                                foregroundColor: isDark
                                    ? AppColors.background
                                    : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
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
              ],

              // Asset & Maintenance Summary Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppColors.cardDecoration(context, radius: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Asset & Maintenance',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        StatusBadge(
                          label: transformer.health.label,
                          color: Formatters.healthColor(transformer.health),
                          small: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _MaintRow(
                      label: 'Rated Capacity',
                      value: '${transformer.ratingKva} kVA',
                    ),
                    const SizedBox(height: 6),
                    _MaintRow(
                      label: 'Connectivity',
                      value:
                          '${transformer.connectivity.label} (${Formatters.timeHms(transformer.lastUpdated)})',
                    ),
                    const SizedBox(height: 6),
                    _MaintRow(
                      label: 'Last Maintenance',
                      value: Formatters.dateShort(transformer.lastMaintenance),
                    ),
                    const SizedBox(height: 6),
                    _MaintRow(
                      label: 'Next Scheduled',
                      value: Formatters.dateShort(
                        transformer.nextScheduledMaintenance,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _MaintRow(
                      label: 'Pending Inspections',
                      value: '${pendingTasks.length}',
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Statistics Tab (Detailed Metrics + Time-Filtered Charts)
              MetricTile(
                label: 'Winding / Oil Temperature',
                value: transformer.temperature.toStringAsFixed(1),
                unit: '°C',
                normalRange:
                    '< ${SensorThresholds.tempWarningMin.toStringAsFixed(0)} °C',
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
              const SizedBox(height: 18),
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
                        onSelected: (_) =>
                            setState(() => _selectedRange = range),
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
                  lineColor: AppColors.primaryInk(context),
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
                  lineColor: voltStatus == HealthStatus.healthy
                      ? AppColors.primaryInk(context)
                      : AppColors.warning,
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
                  lineColor: oilStatus == HealthStatus.healthy
                      ? AppColors.healthy
                      : AppColors.critical,
                  thresholdValue: SensorThresholds.oilCriticalBelow,
                  thresholdLabel: '40% Min',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeroDial(
    TransformerModel transformer,
    bool isOffline,
    HealthStatus tempStatus,
    HealthStatus voltStatus,
    HealthStatus oilStatus,
  ) {
    if (isOffline) {
      return RadialGaugeDial(
        valueText: '0',
        unitText: _dialMetric.unit,
        minLabel: '0',
        maxLabel: '0',
        statusLabel: 'Offline',
        progress: 0.0,
        status: HealthStatus.critical,
      );
    }
    switch (_dialMetric) {
      case SensorChartMetric.temperature:
        return RadialGaugeDial(
          valueText: transformer.temperature.toStringAsFixed(1),
          unitText: '°C',
          minLabel: '16°C',
          maxLabel: '55°C',
          statusLabel: tempStatus == HealthStatus.healthy
              ? 'Normal'
              : tempStatus.label,
          progress: (transformer.temperature - 16) / (55 - 16),
          status: tempStatus,
        );
      case SensorChartMetric.voltage:
        return RadialGaugeDial(
          valueText: transformer.voltage.toStringAsFixed(0),
          unitText: 'V',
          minLabel: '190V',
          maxLabel: '280V',
          statusLabel: voltStatus == HealthStatus.healthy
              ? 'Normal'
              : 'High Voltage',
          progress: (transformer.voltage - 190) / (280 - 190),
          status: voltStatus,
        );
      case SensorChartMetric.oilLevel:
        return RadialGaugeDial(
          valueText: transformer.oilLevel.toStringAsFixed(0),
          unitText: '%',
          minLabel: '0%',
          maxLabel: '100%',
          statusLabel: oilStatus == HealthStatus.healthy
              ? 'Normal'
              : (oilStatus == HealthStatus.critical ? 'Critical Low' : 'Low'),
          progress: transformer.oilLevel / 100,
          status: oilStatus,
        );
    }
  }
}

class _SegmentedPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentedPillButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = AppColors.primaryInk(context);
    final activeFg = isDark ? AppColors.background : Colors.white;
    final inactiveFg = AppColors.secondaryInk(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: selected ? activeFg : inactiveFg),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: selected ? activeFg : inactiveFg,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondaryReadoutBox extends StatelessWidget {
  final String label;
  final String value;
  final HealthStatus status;
  final bool selected;
  final VoidCallback onTap;

  const _SecondaryReadoutBox({
    required this.label,
    required this.value,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = status == HealthStatus.healthy
        ? AppColors.primaryInk(context)
        : Formatters.healthColor(status);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: AppColors.cardDecoration(
          context,
          radius: 18,
          borderOverride: selected ? AppColors.primaryInk(context) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                if (status != HealthStatus.healthy) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionPillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  const _ActionPillButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = filled
        ? AppColors.primaryInk(context)
        : AppColors.cardColor(context);
    final fg = filled
        ? (isDark ? AppColors.background : Colors.white)
        : AppColors.primaryInk(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          decoration: filled
              ? BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(24),
                )
              : AppColors.cardDecoration(context, radius: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: fg,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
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
      padding: const EdgeInsets.all(15),
      decoration: AppColors.cardDecoration(
        context,
        radius: 22,
        borderOverride: color.withValues(alpha: 0.45),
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
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: AppColors.cardDecoration(context, radius: 22),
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
