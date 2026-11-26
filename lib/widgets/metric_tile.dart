import 'package:flutter/material.dart';

import '../models/transformer_model.dart';
import '../theme/app_theme.dart';
import '../utilities/formatters.dart';
import 'status_badge.dart';

class MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final String normalRange;
  final IconData icon;
  final HealthStatus status;
  final double progress;
  final bool selected;
  final VoidCallback? onTap;

  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.normalRange,
    required this.icon,
    required this.status,
    required this.progress,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = Formatters.healthColor(status);
    final barColor = status == HealthStatus.healthy
        ? AppColors.primaryInk(context)
        : statusColor;
    final borderColor = selected
        ? AppColors.primaryInk(context)
        : (status == HealthStatus.healthy
            ? null
            : statusColor.withValues(alpha: 0.45));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: AppColors.cardDecoration(
            context,
            radius: 22,
            borderOverride: borderColor,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.softSurfaceColor(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 17, color: barColor),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  StatusBadge(
                    label: status.label,
                    color: statusColor,
                    small: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryInk(context),
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    unit,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Pill progress bar matching reference energy bar
              Container(
                height: 10,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.pillTrackColor(context),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress.clamp(0.06, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Normal: $normalRange',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
