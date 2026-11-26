import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../models/alert_model.dart';
import '../providers/transformer_provider.dart';
import '../theme/app_theme.dart';
import '../utilities/formatters.dart';
import '../widgets/demo_mode_banner.dart';
import '../widgets/lora_error_banner.dart';
import '../widgets/status_badge.dart';
import '../widgets/transformer_card.dart';
import '../widgets/transformer_illustration.dart';
import 'transformer_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenAlerts;
  final VoidCallback onOpenProfile;

  const HomeScreen({
    super.key,
    required this.onOpenAlerts,
    required this.onOpenProfile,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedFilter = 'All Units';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransformerProvider>();
    final transformers = provider.transformers;
    final recentAlerts = provider.alerts.take(4).toList();

    final filterTabs = [
      'All Units',
      ...transformers.map((t) => t.id),
    ];

    final filteredTransformers = _selectedFilter == 'All Units'
        ? transformers
        : transformers.where((t) => t.id == _selectedFilter).toList();

    final healthyRatio = provider.totalCount > 0
        ? provider.healthyCount / provider.totalCount
        : 0.0;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Minimalist Top Navigation Strip (matching reference)
                Row(
                  children: [
                    GestureDetector(
                      onTap: widget.onOpenProfile,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          LucideIcons.alignLeft,
                          size: 20,
                          color: AppColors.primaryInk(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: filterTabs.map((tab) {
                            final selected = tab == _selectedFilter;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedFilter = tab),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tab,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: selected
                                            ? AppColors.primaryInk(context)
                                            : AppColors.mutedInk(context),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      height: 2,
                                      width: selected ? 18 : 0,
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryInk(context),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onOpenAlerts,
                      tooltip: 'Alerts',
                      icon: Badge(
                        isLabelVisible: provider.activeAlertCount > 0,
                        label: Text('${provider.activeAlertCount}'),
                        backgroundColor: AppColors.critical,
                        child: Icon(
                          LucideIcons.bell,
                          size: 20,
                          color: AppColors.primaryInk(context),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Hero Welcome Section + Monochrome Vector Art
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Welcome Back',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.secondaryInk(context),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const DemoModeBadge(compact: true),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            AppConstants.defaultUserName,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${AppConstants.appName} • ${AppConstants.defaultUserRole}',
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const TransformerHeroIllustration(),
                  ],
                ),
                const SizedBox(height: 14),

                if (provider.isConnectionLost) ...[
                  LoraErrorBanner(onRetry: provider.resumeSimulation),
                  const SizedBox(height: 14),
                ],

                // System Overview Pill Card (matching "Estimated energy expenses" card)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppColors.cardDecoration(context, radius: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: AppColors.softSurfaceColor(context),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              LucideIcons.zap,
                              size: 16,
                              color: AppColors.primaryInk(context),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'System Health Overview',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  'Live monitoring across ${provider.totalCount} substations',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            LucideIcons.moreHorizontal,
                            size: 18,
                            color: AppColors.mutedInk(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Signature pill progress bar from reference
                      Container(
                        height: 44,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.pillTrackColor(context),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Stack(
                          children: [
                            if (!provider.isConnectionLost)
                              FractionallySizedBox(
                                widthFactor: healthyRatio.clamp(0.18, 1.0),
                                child: Container(
                                  height: 44,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryInk(context),
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Container(
                                      width: 2.5,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? AppColors.background
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            Positioned.fill(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${provider.healthyCount}/${provider.totalCount} Healthy',
                                      style: TextStyle(
                                        color: provider.isConnectionLost
                                            ? AppColors.primaryInk(context)
                                            : (Theme.of(context).brightness ==
                                                    Brightness.dark
                                                ? AppColors.background
                                                : Colors.white),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${provider.warningCount} Warn • ${provider.criticalCount} Crit',
                                      style: TextStyle(
                                        color: AppColors.primaryInk(context),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 4 dynamic summary pills
                      Row(
                        children: [
                          Expanded(
                            child: _MiniSummaryChip(
                              label: 'Total',
                              value: '${provider.totalCount}',
                              color: AppColors.primaryInk(context),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MiniSummaryChip(
                              label: 'Healthy',
                              value: '${provider.healthyCount}',
                              color: AppColors.healthy,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MiniSummaryChip(
                              label: 'Warning',
                              value: '${provider.warningCount}',
                              color: AppColors.warning,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MiniSummaryChip(
                              label: 'Critical',
                              value: '${provider.criticalCount}',
                              color: AppColors.critical,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Transformer List Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Monitored Transformers',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${filteredTransformers.length} Shown',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...filteredTransformers.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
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
                const SizedBox(height: 10),

                // Recent Alerts
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Alerts',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    TextButton(
                      onPressed: widget.onOpenAlerts,
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (recentAlerts.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppColors.cardDecoration(context, radius: 22),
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
                      padding: const EdgeInsets.only(bottom: 10),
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
                const SizedBox(height: 12),

                // System Connectivity Footer Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppColors.cardDecoration(context, radius: 22),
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
                      const SizedBox(height: 12),
                      _InfoLine(
                        label: 'Telemetry Mode',
                        value: provider.isConnectionLost
                            ? 'Disconnected (LoRA / Network)'
                            : 'Demo Mode Active (Live)',
                      ),
                      const SizedBox(height: 5),
                      _InfoLine(
                        label: 'Simulated Devices',
                        value:
                            '${provider.totalCount} of ${provider.fleetSize} Connected',
                      ),
                      const SizedBox(height: 5),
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

class _MiniSummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniSummaryChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.softSurfaceColor(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10.5,
                ),
            overflow: TextOverflow.ellipsis,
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
    final isResolved = alert.status == AlertStatus.resolved;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: AppColors.cardDecoration(
            context,
            radius: 20,
            borderOverride:
                isResolved ? null : color.withValues(alpha: 0.4),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (isResolved ? AppColors.healthy : color)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  alert.severity == AlertSeverity.critical
                      ? LucideIcons.shieldAlert
                      : LucideIcons.alertTriangle,
                  color: isResolved ? AppColors.healthy : color,
                  size: 17,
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
                          alert.transformerId,
                          style: TextStyle(
                            color: AppColors.primaryInk(context),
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
                color: isResolved ? AppColors.healthy : color,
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
