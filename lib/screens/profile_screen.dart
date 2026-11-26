import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../constants/thresholds.dart';
import '../providers/transformer_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/demo_mode_banner.dart';
import '../widgets/lora_error_banner.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _showLoraErrorDialog(
    BuildContext context,
    TransformerProvider provider,
  ) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(LucideIcons.wifiOff, color: AppColors.critical, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Connection Error',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: const Text(
          'Unable to connect with network / LoRA and find nodes. All readings have been reset to 0.',
          style: TextStyle(fontSize: 13.5, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              provider.resumeSimulation();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Connected back to Demo Mode.'),
                ),
              );
            },
            child: const Text('Resume Demo'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.critical,
              foregroundColor: Colors.white,
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransformerProvider>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Profile & Settings',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const DemoModeBadge(),
            ],
          ),
          const SizedBox(height: 16),

          // User Profile Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppColors.cardDecoration(context, radius: 24),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.softSurfaceColor(context),
                  child: Icon(
                    LucideIcons.user,
                    size: 25,
                    color: AppColors.primaryInk(context),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.defaultUserName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppConstants.defaultUserRole,
                        style: TextStyle(
                          color: AppColors.primaryInk(context),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppConstants.defaultDepartment,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Simulation Controls
          Text(
            'Simulation Controls (Live Demo)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppColors.cardDecoration(context, radius: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      provider.isConnectionLost
                          ? LucideIcons.wifiOff
                          : LucideIcons.play,
                      size: 16,
                      color: provider.isConnectionLost
                          ? AppColors.critical
                          : AppColors.healthy,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        provider.isConnectionLost
                            ? 'Unable to connect with network / LoRA (0 Nodes)'
                            : 'Simulation Running (2.5s interval)',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                          color: provider.isConnectionLost
                              ? AppColors.critical
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
                if (provider.isConnectionLost) ...[
                  const SizedBox(height: 12),
                  LoraErrorBanner(
                    onRetry: () {
                      provider.resumeSimulation();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Reconnected. Demo mode active.'),
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          if (provider.isSimulationRunning) {
                            provider.pauseSimulation();
                            _showLoraErrorDialog(context, provider);
                          } else {
                            provider.resumeSimulation();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Reconnected. Demo mode active.'),
                              ),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        icon: Icon(
                          provider.isSimulationRunning
                              ? LucideIcons.pause
                              : LucideIcons.play,
                          size: 15,
                        ),
                        label: Text(
                          provider.isSimulationRunning
                              ? 'Pause'
                              : 'Resume',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await provider.resetDemo();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'All transformer readings and demo data reset.',
                                ),
                              ),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        icon: const Icon(LucideIcons.rotateCcw, size: 15),
                        label: const Text('Reset All'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      avatar: const Icon(
                        LucideIcons.alertTriangle,
                        size: 15,
                        color: AppColors.warning,
                      ),
                      label: const Text('Trigger High Voltage (TR-003)'),
                      onPressed: () {
                        provider.triggerHighVoltageScenario('TR-003');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('High voltage scenario triggered on TR-003'),
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(
                        LucideIcons.shieldAlert,
                        size: 15,
                        color: AppColors.critical,
                      ),
                      label: const Text('Trigger Low Oil (TR-004)'),
                      onPressed: () {
                        provider.triggerLowOilScenario('TR-004');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Low oil scenario triggered on TR-004'),
                          ),
                        );
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(
                        LucideIcons.checkCircle2,
                        size: 15,
                        color: AppColors.healthy,
                      ),
                      label: const Text('Restore Healthy (TR-003 & TR-004)'),
                      onPressed: () {
                        provider.restoreHealthyCondition('TR-003');
                        provider.restoreHealthyCondition('TR-004');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Restored healthy operating conditions'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Preferences
          Text(
            'Preferences',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Container(
            decoration: AppColors.cardDecoration(context, radius: 22),
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  title: const Text('Alert Notifications'),
                  subtitle: const Text(
                    'Show visual indicators for new threshold crossings',
                  ),
                  value: provider.notificationsEnabled,
                  onChanged: provider.setNotificationsEnabled,
                ),
                const Divider(),
                SwitchListTile.adaptive(
                  title: const Text('Critical Low-Oil Popups'),
                  subtitle: const Text(
                    'Display modal alert when oil drops below 40%',
                  ),
                  value: provider.criticalPopupsEnabled,
                  onChanged: provider.setCriticalPopupsEnabled,
                ),
                const Divider(),
                SwitchListTile.adaptive(
                  title: const Text('Dark Control-Room Theme'),
                  subtitle: const Text(
                    'Switch between minimalist light and dark surfaces',
                  ),
                  value: provider.isDarkMode,
                  onChanged: provider.setDarkMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // App Info & Disclaimer
          Text(
            'Application Information',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppColors.cardDecoration(context, radius: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _InfoRow(label: 'Application', value: AppConstants.appName),
                const SizedBox(height: 6),
                const _InfoRow(label: 'Version', value: AppConstants.appVersion),
                const SizedBox(height: 6),
                const _InfoRow(
                  label: 'Data Source',
                  value: 'MockTransformerDataSource (Offline)',
                ),
                const SizedBox(height: 10),
                const Divider(),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      LucideIcons.info,
                      size: 16,
                      color: AppColors.secondaryInk(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        SensorThresholds.disclaimer,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(height: 1.4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await provider.resetDemo();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Demo reset to initial state.'),
                    ),
                  );
                }
              },
              icon: const Icon(LucideIcons.rotateCcw, size: 16),
              label: const Text('Reset Demo Data'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.critical,
                side: BorderSide(
                  color: AppColors.critical.withValues(alpha: 0.45),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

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
