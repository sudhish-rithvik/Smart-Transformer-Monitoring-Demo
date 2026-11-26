import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../models/alert_model.dart';
import '../providers/transformer_provider.dart';
import '../theme/app_theme.dart';
import '../utilities/formatters.dart';
import '../widgets/demo_mode_banner.dart';
import '../widgets/status_badge.dart';
import '../widgets/transformer_card.dart';
import 'transformer_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenAlerts;
  final VoidCallback onOpenProfile;

  const HomeScreen({
    super.key,
    required this.onOpenAlerts,
    required this.onOpenProfile,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransformerProvider>();
    final transformers = provider.transformers;
    final recentAlerts = provider.alerts.take(4).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Icon(
                        LucideIcons.shieldCheck,
                        color: AppColors.accent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                AppConstants.appName,
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              const SizedBox(width: 8),
                              const DemoModeBadge(compact: true),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Welcome, ${AppConstants.defaultUserName} • ${AppConstants.defaultUserRole}',
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onOpenAlerts,
                      tooltip: 'Alerts',
                      icon: Badge(
                        isLabelVisible: provider.activeAlertCount > 0,
                        label: Text('${provider.activeAlertCount}'),
                        backgroundColor: AppColors.critical,
                        child: const Icon(LucideIcons.bell, size: 21),
                      ),
                    ),
                    IconButton(
                      onPressed: onOpenProfile,
                      tooltip: 'Profile & Settings',
                      icon: const CircleAvatar(
                        radius: 15,
                        backgroundColor: AppColors.surfaceHighlight,
                        child: Icon(
                          LucideIcons.user,
                          size: 16,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // System Overview (4 dynamic stat cards)
                Text(
                  'System Overview',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.05,
                  children: [
                    _OverviewStatCard(
                      label: 'Total Transformers',
                      value: '${provider.totalCount}',
                      color: AppColors.accent,
                      icon: LucideIcons.cpu,
                    ),
                    _OverviewStatCard(
                      label: 'Healthy',
                      value: '${provider.healthyCount}',
                      color: AppColors.healthy,
                      icon: LucideIcons.checkCircle2,
                    ),
                    _OverviewStatCard(
                      label: 'Warning',
                      value: '${provider.warningCount}',
                      color: AppColors.warning,
                      icon: LucideIcons.alertTriangle,
                    ),
                    _OverviewStatCard(
                      label: 'Critical',
                      value: '${provider.criticalCount}',
                      color: AppColors.critical,
                      icon: LucideIcons.shieldAlert,
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Transformer List
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Monitored Transformers',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${transformers.length} Assets',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...transformers.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TransformerCard(
                      transformer: t,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                TransformerDetailScreen(transformerId: t.id),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Recent Alerts
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Alerts',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    TextButton(
                      onPressed: onOpenAlerts,
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (recentAlerts.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            isDark ? AppColors.border : AppColors.lightBorder,
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          LucideIcons.checkCircle2,
                          color: AppColors.healthy,
                          size: 18,
                        ),
                        SizedBox(width: 10),
                        Text('All transformers operating within normal limits.'),
                      ],
                    ),
                  )
                else
                  ...recentAlerts.map(
                    (alert) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _RecentAlertTile(
                        alert: alert,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TransformerDetailScreen(
                                transformerId: alert.transformerId,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                const SizedBox(height: 14),

                // System Connectivity Card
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            provider.isSimulationRunning
                                ? LucideIcons.radio
                                : LucideIcons.pauseCircle,
                            size: 16,
                            color: provider.isSimulationRunning
                                ? AppColors.healthy
                                : AppColors.warning,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'System Connectivity',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const Spacer(),
                          const DemoModeBadge(compact: true),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _InfoLine(
                        label: 'Telemetry Mode',
                        value: provider.isSimulationRunning
                            ? 'Demo Mode Active (Live Simulation)'
                            : 'Demo Mode Paused',
                      ),
                      const SizedBox(height: 4),
                      _InfoLine(
                        label: 'Simulated Devices',
                        value:
                            '${provider.totalCount} of ${provider.totalCount} Connected',
                      ),
                      const SizedBox(height: 4),
                      _InfoLine(
                        label: 'Last Simulation Update',
                        value: Formatters.timeHms(
                          provider.lastSimulationUpdate,
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _OverviewStatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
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
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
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

class _RecentAlertTile extends StatelessWidget {
  final AlertModel alert;
  final VoidCallback onTap;

  const _RecentAlertTile({
    required this.alert,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = Formatters.severityColor(alert.severity);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: isDark ? AppColors.surface : AppColors.lightSurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: alert.status == AlertStatus.resolved
                  ? (isDark ? AppColors.border : AppColors.lightBorder)
                  : color.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: [
              Icon(
                alert.severity == AlertSeverity.critical
                    ? LucideIcons.shieldAlert
                    : LucideIcons.alertTriangle,
                color: alert.status == AlertStatus.resolved
                    ? AppColors.healthy
                    : color,
                size: 19,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          alert.transformerId,
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            alert.title,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${alert.readingValue} • ${Formatters.relativeTime(alert.timestamp)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(
                label: alert.status.label,
                color: alert.status == AlertStatus.resolved
                    ? AppColors.healthy
                    : color,
                small: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;

  const _InfoLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          value,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
