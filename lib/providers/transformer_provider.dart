import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../models/alert_model.dart';
import '../models/maintenance_model.dart';
import '../models/transformer_model.dart';
import '../services/fault_detection_service.dart';
import '../services/persistence_service.dart';
import '../services/transformer_data_source.dart';

class TransformerProvider extends ChangeNotifier {
  final TransformerDataSource _dataSource;
  final FaultDetectionService _faultService;
  final PersistenceService _persistence;

  StreamSubscription<List<TransformerModel>>? _subscription;

  List<TransformerModel> _transformers = [];
  List<AlertModel> _alerts = [];
  List<MaintenanceTask> _tasks = [];

  bool _notificationsEnabled = true;
  bool _criticalPopupsEnabled = true;
  bool _isDarkMode = false;
  bool _isNetworkDisconnected = false;
  bool _lowOilPopupShownThisSession = false;
  int _taskCounter = 3;

  TransformerProvider({
    required TransformerDataSource dataSource,
    required FaultDetectionService faultService,
    required PersistenceService persistence,
  })  : _dataSource = dataSource,
        _faultService = faultService,
        _persistence = persistence {
    _transformers = _dataSource.currentTransformers;
    _init();
  }

  Future<void> _init() async {
    final prefs = await _persistence.loadPreferences();
    _notificationsEnabled = prefs.notifications;
    _criticalPopupsEnabled = prefs.criticalPopups;
    _isDarkMode = prefs.darkMode;

    final savedAlerts = await _persistence.loadAlerts();
    final savedTasks = await _persistence.loadTasks();

    if (savedAlerts != null && savedAlerts.isNotEmpty) {
      _alerts = _faultService.reconcileAlerts(
        transformers: _transformers,
        existingAlerts: savedAlerts,
      );
    } else {
      _alerts = _faultService.reconcileAlerts(
        transformers: _transformers,
        existingAlerts: [],
      );
    }

    if (savedTasks != null && savedTasks.isNotEmpty) {
      _tasks = savedTasks;
      for (final t in _tasks) {
        final numPart = int.tryParse(t.id.replaceAll('MNT-', ''));
        if (numPart != null && numPart >= _taskCounter) {
          _taskCounter = numPart + 1;
        }
      }
    } else {
      _tasks = _seedInitialTasks();
    }

    _subscription = _dataSource.transformerStream.listen(_onTelemetryUpdate);
    _dataSource.start();
    notifyListeners();
  }

  List<MaintenanceTask> _seedInitialTasks() {
    final now = DateTime.now();
    return [
      MaintenanceTask(
        id: 'MNT-001',
        transformerId: 'TR-003',
        transformerName: 'Workshop Transformer',
        issue: 'Pending high-voltage inspection (265 V vs 220–240 V range)',
        priority: MaintenancePriority.high,
        assignedEngineer: AppConstants.engineers[0],
        createdDate: now.subtract(const Duration(minutes: 40)),
        status: MaintenanceStatus.pending,
        remarks: 'Awaiting feeder voltage verification and tap-changer check.',
      ),
      MaintenanceTask(
        id: 'MNT-002',
        transformerId: 'TR-004',
        transformerName: 'Administrative Block Transformer',
        issue: 'Urgent oil-level inspection (18% vs 40% minimum threshold)',
        priority: MaintenancePriority.urgent,
        assignedEngineer: AppConstants.engineers[1],
        createdDate: now.subtract(const Duration(minutes: 15)),
        status: MaintenanceStatus.pending,
        remarks:
            'Inspect tank gaskets, sight glass, and drain valve for leakage.',
        isOilReplenishment: true,
      ),
    ];
  }

  void _onTelemetryUpdate(List<TransformerModel> updated) {
    _transformers = updated;
    if (!_isNetworkDisconnected) {
      _alerts = _faultService.reconcileAlerts(
        transformers: _transformers,
        existingAlerts: _alerts,
      );
      _persistence.saveAlerts(_alerts);
    }
    notifyListeners();
  }

  // Getters
  List<TransformerModel> get transformers => List.unmodifiable(_transformers);
  List<AlertModel> get alerts => List.unmodifiable(_alerts);
  List<MaintenanceTask> get tasks => List.unmodifiable(_tasks);

  bool get isSimulationRunning => _dataSource.isRunning;
  bool get isConnectionLost => _isNetworkDisconnected;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get criticalPopupsEnabled => _criticalPopupsEnabled;
  bool get isDarkMode => _isDarkMode;

  int get totalCount => _isNetworkDisconnected ? 0 : _transformers.length;
  int get fleetSize => _transformers.length;
  int get healthyCount => _isNetworkDisconnected
      ? 0
      : _transformers.where((t) => t.health == HealthStatus.healthy).length;
  int get warningCount => _isNetworkDisconnected
      ? 0
      : _transformers.where((t) => t.health == HealthStatus.warning).length;
  int get criticalCount => _isNetworkDisconnected
      ? 0
      : _transformers.where((t) => t.health == HealthStatus.critical).length;

  int get activeAlertCount => _isNetworkDisconnected
      ? 0
      : _alerts.where((a) => a.status == AlertStatus.active).length;

  int get openAlertCount => _isNetworkDisconnected
      ? 0
      : _alerts.where((a) => a.status != AlertStatus.resolved).length;

  DateTime get lastSimulationUpdate => _transformers.isNotEmpty
      ? _transformers.first.lastUpdated
      : DateTime.now();

  double get averageTemperature {
    if (_isNetworkDisconnected || _transformers.isEmpty) return 0;
    final sum = _transformers.fold<double>(0, (s, t) => s + t.temperature);
    return sum / _transformers.length;
  }

  double get averageVoltage {
    if (_isNetworkDisconnected || _transformers.isEmpty) return 0;
    final sum = _transformers.fold<double>(0, (s, t) => s + t.voltage);
    return sum / _transformers.length;
  }

  double get lowestOilLevel {
    if (_isNetworkDisconnected || _transformers.isEmpty) return 0;
    return _transformers
        .map((t) => t.oilLevel)
        .reduce((a, b) => a < b ? a : b);
  }

  int get abnormalTransformerCount => _isNetworkDisconnected
      ? 0
      : _transformers.where((t) => t.health != HealthStatus.healthy).length;

  List<MaintenanceTask> get pendingTasks =>
      _tasks.where((t) => t.status == MaintenanceStatus.pending).toList();
  List<MaintenanceTask> get inProgressTasks =>
      _tasks.where((t) => t.status == MaintenanceStatus.inProgress).toList();
  List<MaintenanceTask> get completedTasks =>
      _tasks.where((t) => t.status == MaintenanceStatus.completed).toList();

  TransformerModel? getById(String id) {
    final idx = _transformers.indexWhere((t) => t.id == id);
    return idx == -1 ? null : _transformers[idx];
  }

  List<AlertModel> alertsForTransformer(String transformerId) {
    return _alerts
        .where(
          (a) =>
              a.transformerId == transformerId &&
              a.status != AlertStatus.resolved,
        )
        .toList();
  }

  List<MaintenanceTask> tasksForTransformer(String transformerId) {
    return _tasks.where((t) => t.transformerId == transformerId).toList();
  }

  AlertModel? get unacknowledgedLowOilAlert {
    final idx = _alerts.indexWhere(
      (a) =>
          a.type == AlertType.lowOilLevel && a.status == AlertStatus.active,
    );
    return idx == -1 ? null : _alerts[idx];
  }

  bool get shouldShowAutoLowOilPopup =>
      _criticalPopupsEnabled &&
      !_lowOilPopupShownThisSession &&
      unacknowledgedLowOilAlert != null;

  void markLowOilPopupShown() {
    _lowOilPopupShownThisSession = true;
  }

  // Alert Actions
  void acknowledgeAlert(String alertId) {
    final idx = _alerts.indexWhere((a) => a.id == alertId);
    if (idx == -1) return;
    _alerts[idx] = _alerts[idx].copyWith(
      status: AlertStatus.acknowledged,
      acknowledgedAt: DateTime.now(),
    );
    _persistence.saveAlerts(_alerts);
    notifyListeners();
  }

  // Maintenance Actions
  MaintenanceTask createMaintenanceTask({
    required String transformerId,
    required String issue,
    required MaintenancePriority priority,
    required String assignedEngineer,
    String remarks = '',
    bool isOilReplenishment = false,
  }) {
    final transformer = getById(transformerId);
    final id = 'MNT-${_taskCounter.toString().padLeft(3, '0')}';
    _taskCounter++;

    final task = MaintenanceTask(
      id: id,
      transformerId: transformerId,
      transformerName: transformer?.name ?? transformerId,
      issue: issue,
      priority: priority,
      assignedEngineer: assignedEngineer,
      createdDate: DateTime.now(),
      status: MaintenanceStatus.pending,
      remarks: remarks,
      isOilReplenishment: isOilReplenishment,
    );

    _tasks.insert(0, task);
    _persistence.saveTasks(_tasks);
    notifyListeners();
    return task;
  }

  void startInspection(String taskId) {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    _tasks[idx] = _tasks[idx].copyWith(status: MaintenanceStatus.inProgress);
    _persistence.saveTasks(_tasks);
    notifyListeners();
  }

  void addTaskRemarks(String taskId, String remarks) {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    _tasks[idx] = _tasks[idx].copyWith(remarks: remarks);
    _persistence.saveTasks(_tasks);
    notifyListeners();
  }

  void completeMaintenanceTask(String taskId, {String? remarks}) {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final task = _tasks[idx];
    final now = DateTime.now();

    _tasks[idx] = task.copyWith(
      status: MaintenanceStatus.completed,
      completedDate: now,
      remarks: (remarks != null && remarks.trim().isNotEmpty)
          ? remarks.trim()
          : task.remarks,
    );

    if (task.isOilReplenishment) {
      _dataSource.completeOilMaintenance(task.transformerId);
    } else if (task.transformerId == 'TR-003') {
      // Completing high-voltage inspection restores TR-003 if desired or resolves alert
      _dataSource.restoreHealthyCondition(task.transformerId);
    }

    _persistence.saveTasks(_tasks);
    notifyListeners();
  }

  // Simulation Controls
  void pauseSimulation() {
    _isNetworkDisconnected = true;
    _dataSource.pause();
    notifyListeners();
  }

  void resumeSimulation() {
    _isNetworkDisconnected = false;
    _dataSource.resume();
    notifyListeners();
  }

  void triggerHighVoltageScenario([String transformerId = 'TR-003']) {
    _isNetworkDisconnected = false;
    if (!_dataSource.isRunning) _dataSource.resume();
    _dataSource.triggerHighVoltageScenario(transformerId);
  }

  void triggerLowOilScenario([String transformerId = 'TR-004']) {
    _isNetworkDisconnected = false;
    _lowOilPopupShownThisSession = false;
    if (!_dataSource.isRunning) _dataSource.resume();
    _dataSource.triggerLowOilScenario(transformerId);
  }

  void restoreHealthyCondition([String transformerId = 'TR-004']) {
    _isNetworkDisconnected = false;
    if (!_dataSource.isRunning) _dataSource.resume();
    _dataSource.restoreHealthyCondition(transformerId);
  }

  Future<void> resetDemo() async {
    await _persistence.clearDemoData();
    _isNetworkDisconnected = false;
    _lowOilPopupShownThisSession = false;
    _taskCounter = 3;
    _dataSource.reset();
    _transformers = _dataSource.currentTransformers;
    _alerts = _faultService.reconcileAlerts(
      transformers: _transformers,
      existingAlerts: [],
    );
    _tasks = _seedInitialTasks();
    if (!_dataSource.isRunning) {
      _dataSource.start();
    }
    notifyListeners();
  }

  // Preferences
  void setNotificationsEnabled(bool value) {
    _notificationsEnabled = value;
    _savePrefs();
    notifyListeners();
  }

  void setCriticalPopupsEnabled(bool value) {
    _criticalPopupsEnabled = value;
    _savePrefs();
    notifyListeners();
  }

  void setDarkMode(bool value) {
    _isDarkMode = value;
    _savePrefs();
    notifyListeners();
  }

  void _savePrefs() {
    _persistence.savePreferences(
      notifications: _notificationsEnabled,
      criticalPopups: _criticalPopupsEnabled,
      darkMode: _isDarkMode,
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _dataSource.dispose();
    super.dispose();
  }
}
