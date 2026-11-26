import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/alert_model.dart';
import '../models/maintenance_model.dart';

/// Lightweight offline persistence using SharedPreferences.
class PersistenceService {
  static const _alertsKey = 'tg_alerts_v1';
  static const _tasksKey = 'tg_maintenance_tasks_v1';
  static const _notificationsKey = 'tg_notifications_enabled';
  static const _popupsKey = 'tg_critical_popups_enabled';
  static const _darkModeKey = 'tg_dark_mode';

  Future<List<AlertModel>?> loadAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_alertsKey);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => AlertModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAlerts(List<AlertModel> alerts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _alertsKey,
      jsonEncode(alerts.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<MaintenanceTask>?> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_tasksKey);
    if (raw == null) return null;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => MaintenanceTask.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTasks(List<MaintenanceTask> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _tasksKey,
      jsonEncode(tasks.map((e) => e.toJson()).toList()),
    );
  }

  Future<({bool notifications, bool criticalPopups, bool darkMode})>
      loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      notifications: prefs.getBool(_notificationsKey) ?? true,
      criticalPopups: prefs.getBool(_popupsKey) ?? true,
      darkMode: prefs.getBool(_darkModeKey) ?? false,
    );
  }

  Future<void> savePreferences({
    required bool notifications,
    required bool criticalPopups,
    required bool darkMode,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, notifications);
    await prefs.setBool(_popupsKey, criticalPopups);
    await prefs.setBool(_darkModeKey, darkMode);
  }

  Future<void> clearDemoData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_alertsKey);
    await prefs.remove(_tasksKey);
  }
}
