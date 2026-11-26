import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/alert_model.dart';
import '../models/maintenance_model.dart';
import '../providers/transformer_provider.dart';
import '../theme/app_theme.dart';
import '../utilities/formatters.dart';
import '../widgets/demo_mode_banner.dart';
import '../widgets/lora_error_banner.dart';
import '../widgets/maintenance_workflow_sheet.dart';
import '../widgets/status_badge.dart';
import 'transformer_detail_screen.dart';

enum _AlertFilter {
  all('All'),
  critical('Critical'),
  warning('Warning'),
  resolved('Resolved');

  const _AlertFilter(this.label);
  final String label;
}

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  _AlertFilter _filter = _AlertFilter.all;

  List<AlertModel> _applyFilter(List<AlertModel> alerts) {
    switch (_filter) {
      case _AlertFilter.all:
        return alerts;
      case _AlertFilter.critical:
        return alerts
            .where(
              (a) =>
                  a.severity == AlertSeverity.critical &&
                  a.status != AlertStatus.resolved,
            )
            .toList();
      case _AlertFilter.warning:
        return alerts
            .where(
              (a) =>
                  a.severity == AlertSeverity.warning &&
                  a.status != AlertStatus.resolved,
            )
            .toList();
      case _AlertFilter.resolved:
        return alerts
            .where((a) => a.status == AlertStatus.resolved)
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransformerProvider>();
    final filtered = _applyFilter(provider.alerts);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Alerts & Faults',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${provider.activeAlertCount} active • ${provider.alerts.length} total',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const DemoModeBadge(compact: true),
              ],
            ),
          ),

          if (provider.isConnectionLost)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: LoraErrorBanner(onRetry: provider.resumeSimulation),
            ),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: _AlertFilter.values.map((f) {
                final selected = f == _filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f.label),
                    selected: selected,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          LucideIcons.checkCircle2,
                          size: 42,
                          color: AppColors.healthy,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No alerts in "${_filter.label}"',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'All monitored parameters are clear for this filter.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final alert = filtered[index];
                      final sevColor = Formatters.severityColor(alert.severity);
                      final isResolved = alert.status == AlertStatus.resolved;
                      final displayColor =
                          isResolved ? AppColors.healthy : sevColor;

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: AppColors.cardDecoration(
                          context,
                          radius: 22,
                          borderOverride: isResolved
                              ? null
                              : sevColor.withValues(alpha: 0.45),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  alert.severity == AlertSeverity.critical
                                      ? LucideIcons.shieldAlert
                                      : LucideIcons.alertTriangle,
                                  color: displayColor,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${alert.id} • ${alert.transformerId}',
                                  style: TextStyle(
                                    color: AppColors.primaryInk(context),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                StatusBadge(
                                  label: alert.severity.label,
                                  color: sevColor,
                                  small: true,
                                ),
                                const SizedBox(width: 6),
                                StatusBadge(
                                  label: alert.status.label,
                                  color: alert.status == AlertStatus.resolved
                                      ? AppColors.healthy
                                      : (alert.status ==
                                              AlertStatus.acknowledged
                                          ? AppColors.primaryInk(context)
                                          : sevColor),
                                  small: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              alert.title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${alert.transformerName} • ${alert.type.label} (${alert.readingValue})',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              alert.description,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: 13, height: 1.35),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Triggered ${Formatters.dateTimeShort(alert.timestamp)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontSize: 11.5),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => TransformerDetailScreen(
                                          transformerId: alert.transformerId,
                                        ),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  child: const Text('View Details'),
                                ),
                                if (alert.status == AlertStatus.active)
                                  FilledButton(
                                    onPressed: () {
                                      provider.acknowledgeAlert(alert.id);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Alert ${alert.id} acknowledged',
                                          ),
                                        ),
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          AppColors.primaryInk(context),
                                      foregroundColor: isDark
                                          ? AppColors.background
                                          : Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    child: const Text('Acknowledge'),
                                  ),
                                if (!isResolved)
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        MaintenanceWorkflowSheet.show(
                                      context,
                                      transformerId: alert.transformerId,
                                      defaultIssue:
                                          '${alert.title} (${alert.readingValue})',
                                      defaultPriority: alert.severity ==
                                              AlertSeverity.critical
                                          ? MaintenancePriority.urgent
                                          : MaintenancePriority.high,
                                      isOilReplenishment:
                                          alert.type == AlertType.lowOilLevel,
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    icon: const Icon(
                                      LucideIcons.wrench,
                                      size: 14,
                                    ),
                                    label: const Text('Create Task'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
