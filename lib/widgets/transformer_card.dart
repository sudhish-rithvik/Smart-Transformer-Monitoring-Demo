import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../models/transformer_model.dart';
import '../theme/app_theme.dart';
import '../utilities/formatters.dart';
import 'status_badge.dart';

class TransformerCard extends StatelessWidget {
  final TransformerModel transformer;
  final VoidCallback onTap;

  const TransformerCard({
    super.key,
    required this.transformer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = Formatters.healthColor(transformer.health);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.surface : AppColors.lightSurface;
    final borderColor = transformer.health == HealthStatus.healthy
        ? (isDark ? AppColors.border : AppColors.lightBorder)
        : statusColor.withValues(alpha: 0.55);

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      LucideIcons.zap,
                      size: 19,
                      color: statusColor,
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
                              transformer.id,
                              style: const TextStyle(
                                color: AppColors.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '• ${transformer.ratingKva} kVA',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          transformer.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              LucideIcons.mapPin,
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                transformer.location,
                                style: Theme.of(context).textTheme.bodySmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(
                    label: transformer.health.label,
                    color: statusColor,
                    small: true,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceElevated
                      : AppColors.lightBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _MiniMetric(
                        icon: LucideIcons.thermometer,
                        label: 'Temp',
                        value: '${transformer.temperature.toStringAsFixed(1)}°C',
                        isAlert: transformer.temperature >= 40.0,
                        alertColor: AppColors.warning,
                      ),
                    ),
                    _VerticalDivider(isDark: isDark),
                    Expanded(
                      child: _MiniMetric(
                        icon: LucideIcons.activity,
                        label: 'Voltage',
                        value: '${transformer.voltage.toStringAsFixed(0)} V',
                        isAlert: transformer.voltage > 240.0 ||
                            transformer.voltage < 220.0,
                        alertColor: AppColors.warning,
                      ),
                    ),
                    _VerticalDivider(isDark: isDark),
                    Expanded(
                      child: _MiniMetric(
                        icon: LucideIcons.droplet,
                        label: 'Oil Level',
                        value: '${transformer.oilLevel.toStringAsFixed(0)}%',
                        isAlert: transformer.oilLevel < 40.0,
                        alertColor: AppColors.critical,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    LucideIcons.wifi,
                    size: 13,
                    color: AppColors.healthy,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    transformer.connectivity.label,
                    style: const TextStyle(
                      color: AppColors.healthy,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    LucideIcons.clock,
                    size: 12,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Updated ${Formatters.timeHms(transformer.lastUpdated)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                        ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    LucideIcons.chevronRight,
                    size: 15,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isAlert;
  final Color alertColor;

  const _MiniMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.isAlert,
    required this.alertColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 12,
              color: isAlert ? alertColor : AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isAlert ? alertColor : null,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  final bool isDark;

  const _VerticalDivider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: isDark ? AppColors.border : AppColors.lightBorder,
    );
  }
}
