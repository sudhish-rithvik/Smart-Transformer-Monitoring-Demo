import 'package:flutter/material.dart';
import '../models/alert_model.dart';
import '../models/maintenance_model.dart';
import '../models/transformer_model.dart';
import '../theme/app_theme.dart';

class Formatters {
  Formatters._();

  static String timeHms(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  static String timeHm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String dateShort(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  static String dateTimeShort(DateTime dt) {
    return '${dateShort(dt)}, ${timeHm(dt)}';
  }

  static String relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 5) return 'Just now';
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  static Color healthColor(HealthStatus status) {
    switch (status) {
      case HealthStatus.healthy:
        return AppColors.healthy;
      case HealthStatus.warning:
        return AppColors.warning;
      case HealthStatus.critical:
        return AppColors.critical;
    }
  }

  static Color healthSoftColor(HealthStatus status) {
    switch (status) {
      case HealthStatus.healthy:
        return AppColors.healthySoft;
      case HealthStatus.warning:
        return AppColors.warningSoft;
      case HealthStatus.critical:
        return AppColors.criticalSoft;
    }
  }

  static Color severityColor(AlertSeverity severity) {
    return severity == AlertSeverity.critical
        ? AppColors.critical
        : AppColors.warning;
  }

  static Color priorityColor(MaintenancePriority priority) {
    switch (priority) {
      case MaintenancePriority.normal:
        return AppColors.accent;
      case MaintenancePriority.high:
        return AppColors.warning;
      case MaintenancePriority.urgent:
        return AppColors.critical;
    }
  }

  static Color maintenanceStatusColor(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.pending:
        return AppColors.warning;
      case MaintenanceStatus.inProgress:
        return AppColors.accent;
      case MaintenanceStatus.completed:
        return AppColors.healthy;
    }
  }
}
