import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../models/transformer_model.dart';
import '../theme/app_theme.dart';
import '../utilities/formatters.dart';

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
    final isOffline =
        transformer.connectivity == ConnectivityStatus.disconnected;
    final statusColor = isOffline
        ? AppColors.critical
        : Formatters.healthColor(transformer.health);
    final isHealthy = !isOffline && transformer.health == HealthStatus.healthy;
    final isTempAlert = !isOffline && transformer.temperature >= 40.0;
    final isVoltAlert = !isOffline &&
        (transformer.voltage > 240.0 || transformer.voltage < 220.0);
    final isOilAlert = !isOffline && transformer.oilLevel < 40.0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: AppColors.cardDecoration(
            context,
            radius: 24,
            borderOverride:
                isHealthy ? null : statusColor.withValues(alpha: 0.45),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppColors.softSurfaceColor(context),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isOffline ? LucideIcons.wifiOff : LucideIcons.zap,
                      size: 19,
                      color: isOffline
                          ? AppColors.critical
                          : AppColors.primaryInk(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${transformer.id} • ${transformer.ratingKva} kVA',
                          style: TextStyle(
                            color: AppColors.secondaryInk(context),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          transformer.name,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isHealthy
                          ? AppColors.primaryInk(context)
                          : statusColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isOffline ? 'Offline' : transformer.health.label,
                          style: TextStyle(
                            color: isHealthy &&
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                ? AppColors.background
                                : Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: isHealthy &&
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                ? AppColors.background
                                : Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    LucideIcons.mapPin,
                    size: 12,
                    color: AppColors.mutedInk(context),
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
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppColors.softSurfaceColor(context),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SensorPillItem(
                        icon: LucideIcons.thermometer,
                        label: 'Temp',
                        value:
                            '${transformer.temperature.toStringAsFixed(1)}°C',
                        isAlert: isTempAlert,
                        alertColor: AppColors.warning,
                        isOffline: isOffline,
                      ),
                    ),
                    _VertSep(),
                    Expanded(
                      child: _SensorPillItem(
                        icon: LucideIcons.activity,
                        label: 'Voltage',
                        value: '${transformer.voltage.toStringAsFixed(0)} V',
                        isAlert: isVoltAlert,
                        alertColor: AppColors.warning,
                        isOffline: isOffline,
                      ),
                    ),
                    _VertSep(),
                    Expanded(
                      child: _SensorPillItem(
                        icon: LucideIcons.droplet,
                        label: 'Oil',
                        value: '${transformer.oilLevel.toStringAsFixed(0)}%',
                        isAlert: isOilAlert,
                        alertColor: AppColors.critical,
                        isOffline: isOffline,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color:
                          isOffline ? AppColors.critical : AppColors.healthy,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isOffline ? 'Node unreachable' : transformer.connectivity.label,
                    style: TextStyle(
                      color: isOffline
                          ? AppColors.critical
                          : AppColors.secondaryInk(context),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    isOffline
                        ? '0 active nodes'
                        : 'Updated ${Formatters.timeHms(transformer.lastUpdated)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                        ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 15,
                    color: AppColors.mutedInk(context),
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

class _SensorPillItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isAlert;
  final Color alertColor;
  final bool isOffline;

  const _SensorPillItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.isAlert,
    required this.alertColor,
    required this.isOffline,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isAlert) ...[
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: alertColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Icon(
              icon,
              size: 12,
              color: isAlert
                  ? alertColor
                  : (isOffline
                      ? AppColors.mutedInk(context)
                      : AppColors.secondaryInk(context)),
            ),
            const SizedBox(width: 3),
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
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: isAlert
                ? alertColor
                : (isOffline
                    ? AppColors.mutedInk(context)
                    : AppColors.primaryInk(context)),
          ),
        ),
      ],
    );
  }
}

class _VertSep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      color: AppColors.borderColor(context),
    );
  }
}
