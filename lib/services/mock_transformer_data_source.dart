import 'dart:async';
import 'dart:math';

import '../constants/app_constants.dart';
import '../models/transformer_model.dart';
import 'fault_detection_service.dart';
import 'transformer_data_source.dart';

/// Local deterministic-banded simulation engine for the four demo transformers.
class MockTransformerDataSource implements TransformerDataSource {
  final FaultDetectionService _faultService;
  final StreamController<List<TransformerModel>> _controller =
      StreamController<List<TransformerModel>>.broadcast();
  final Random _random = Random(42);

  Timer? _timer;
  bool _isRunning = false;
  bool _disposed = false;

  late List<TransformerModel> _transformers;
  List<TransformerModel>? _pausedSnapshot;
  // Tracks whether a transformer has been restored/repaired in the current session.
  final Map<String, bool> _highVoltageFaultActive = {};
  final Map<String, bool> _lowOilFaultActive = {};

  MockTransformerDataSource(this._faultService) {
    _initDemoState();
  }

  @override
  Stream<List<TransformerModel>> get transformerStream => _controller.stream;

  @override
  List<TransformerModel> get currentTransformers =>
      List.unmodifiable(_transformers);

  @override
  bool get isRunning => _isRunning;

  void _initDemoState() {
    final now = DateTime.now();

    _highVoltageFaultActive.clear();
    _lowOilFaultActive.clear();
    _highVoltageFaultActive['TR-003'] = true;
    _lowOilFaultActive['TR-004'] = true;

    _transformers = [
      _buildTransformer(
        id: 'TR-001',
        name: 'Main Block Transformer',
        location: 'Main Electrical Room',
        ratingKva: 250,
        temperature: 32.5,
        voltage: 230.0,
        oilLevel: 85.0,
        lastMaintenance: now.subtract(const Duration(days: 45)),
        nextScheduledMaintenance: now.add(const Duration(days: 45)),
        now: now,
      ),
      _buildTransformer(
        id: 'TR-002',
        name: 'Laboratory Transformer',
        location: 'Laboratory Block',
        ratingKva: 160,
        temperature: 34.2,
        voltage: 228.0,
        oilLevel: 78.0,
        lastMaintenance: now.subtract(const Duration(days: 30)),
        nextScheduledMaintenance: now.add(const Duration(days: 60)),
        now: now,
      ),
      _buildTransformer(
        id: 'TR-003',
        name: 'Workshop Transformer',
        location: 'Workshop Electrical Room',
        ratingKva: 315,
        temperature: 39.1,
        voltage: 265.0,
        oilLevel: 72.0,
        lastMaintenance: now.subtract(const Duration(days: 75)),
        nextScheduledMaintenance: now.add(const Duration(days: 15)),
        now: now,
      ),
      _buildTransformer(
        id: 'TR-004',
        name: 'Administrative Block Transformer',
        location: 'Administrative Electrical Room',
        ratingKva: 200,
        temperature: 36.8,
        voltage: 231.0,
        oilLevel: 18.0,
        lastMaintenance: now.subtract(const Duration(days: 92)),
        nextScheduledMaintenance: now.add(const Duration(days: 1)),
        now: now,
      ),
    ];
  }

  TransformerModel _buildTransformer({
    required String id,
    required String name,
    required String location,
    required int ratingKva,
    required double temperature,
    required double voltage,
    required double oilLevel,
    required DateTime lastMaintenance,
    required DateTime nextScheduledMaintenance,
    required DateTime now,
  }) {
    final history = _seedHistory(
      id: id,
      baseTemp: temperature,
      baseVoltage: voltage,
      baseOil: oilLevel,
      now: now,
    );
    final health = _faultService.evaluateOverallHealth(
      temperature: temperature,
      voltage: voltage,
      oilLevel: oilLevel,
    );
    return TransformerModel(
      id: id,
      name: name,
      location: location,
      ratingKva: ratingKva,
      temperature: temperature,
      voltage: voltage,
      oilLevel: oilLevel,
      health: health,
      connectivity: ConnectivityStatus.connected,
      lastUpdated: now,
      lastMaintenance: lastMaintenance,
      nextScheduledMaintenance: nextScheduledMaintenance,
      history: history,
    );
  }

  /// Generates 7 days of realistic historical points plus recent 5-min points
  /// ending at the exact initial reading so 1H, 6H, 24H, and 7D filters work.
  List<SensorReadingPoint> _seedHistory({
    required String id,
    required double baseTemp,
    required double baseVoltage,
    required double baseOil,
    required DateTime now,
  }) {
    final points = <SensorReadingPoint>[];
    // 7 days at 2-hour intervals = 84 points, then last hour at 5-min intervals = 12 points
    for (int i = 84; i >= 1; i--) {
      final ts = now.subtract(Duration(hours: i * 2));
      final wave = sin(i * 0.35);
      final noise = (_random.nextDouble() - 0.5) * 0.8;
      // For TR-004, simulate gradual oil drop over the last 24 hours
      double oilAtPoint = baseOil + (_random.nextDouble() - 0.5) * 1.4;
      if (id == 'TR-004') {
        if (i > 12) {
          oilAtPoint = 62.0 - ((84 - i) / 72.0) * 20.0 + noise;
        } else {
          oilAtPoint = 42.0 - ((12 - i) / 12.0) * 24.0 + noise * 0.5;
        }
      }
      double voltAtPoint = baseVoltage + wave * 2.2 + noise;
      if (id == 'TR-003' && i > 6) {
        voltAtPoint = 236.0 + wave * 3.0 + noise;
      }

      points.add(
        SensorReadingPoint(
          timestamp: ts,
          temperature: (baseTemp + wave * 1.1 + noise).clamp(25.0, 55.0),
          voltage: voltAtPoint.clamp(190.0, 280.0),
          oilLevel: oilAtPoint.clamp(10.0, 98.0),
        ),
      );
    }

    for (int i = 11; i >= 1; i--) {
      final ts = now.subtract(Duration(minutes: i * 5));
      final noise = (_random.nextDouble() - 0.5) * 0.6;
      points.add(
        SensorReadingPoint(
          timestamp: ts,
          temperature: (baseTemp + noise).clamp(25.0, 55.0),
          voltage: (baseVoltage + (_random.nextDouble() - 0.5) * 1.8)
              .clamp(190.0, 280.0),
          oilLevel: (baseOil + (_random.nextDouble() - 0.5) * 0.8)
              .clamp(10.0, 98.0),
        ),
      );
    }

    points.add(
      SensorReadingPoint(
        timestamp: now,
        temperature: baseTemp,
        voltage: baseVoltage,
        oilLevel: baseOil,
      ),
    );
    return points;
  }

  @override
  void start() {
    if (_disposed || _isRunning) return;
    _isRunning = true;
    _timer = Timer.periodic(AppConstants.simulationInterval, (_) => _tick());
    _emit();
  }

  @override
  void pause() {
    _timer?.cancel();
    _timer = null;
    _isRunning = false;
    _pausedSnapshot ??= List<TransformerModel>.from(_transformers);
    final now = DateTime.now();
    _transformers = _transformers
        .map(
          (t) => t.copyWith(
            temperature: 0.0,
            voltage: 0.0,
            oilLevel: 0.0,
            connectivity: ConnectivityStatus.disconnected,
            lastUpdated: now,
          ),
        )
        .toList();
    _emit();
  }

  @override
  void resume() {
    if (_pausedSnapshot != null) {
      final now = DateTime.now();
      _transformers = _pausedSnapshot!
          .map(
            (t) => t.copyWith(
              connectivity: ConnectivityStatus.connected,
              lastUpdated: now,
            ),
          )
          .toList();
      _pausedSnapshot = null;
    }
    start();
  }

  @override
  void reset() {
    _pausedSnapshot = null;
    _initDemoState();
    _emit();
  }

  @override
  void triggerHighVoltageScenario(String transformerId) {
    _highVoltageFaultActive[transformerId] = true;
    _transformers = _transformers.map((t) {
      if (t.id != transformerId) return t;
      const newVoltage = 265.0;
      final now = DateTime.now();
      return _appendReading(
        t,
        temperature: t.temperature,
        voltage: newVoltage,
        oilLevel: t.oilLevel,
        now: now,
      );
    }).toList();
    _emit();
  }

  @override
  void triggerLowOilScenario(String transformerId) {
    _lowOilFaultActive[transformerId] = true;
    _transformers = _transformers.map((t) {
      if (t.id != transformerId) return t;
      const newOil = 18.0;
      final now = DateTime.now();
      return _appendReading(
        t,
        temperature: t.temperature,
        voltage: t.voltage,
        oilLevel: newOil,
        now: now,
      );
    }).toList();
    _emit();
  }

  @override
  void restoreHealthyCondition(String transformerId) {
    _highVoltageFaultActive[transformerId] = false;
    _lowOilFaultActive[transformerId] = false;
    _transformers = _transformers.map((t) {
      if (t.id != transformerId) return t;
      final now = DateTime.now();
      return _appendReading(
        t,
        temperature: 33.4,
        voltage: 230.0,
        oilLevel: 85.0,
        now: now,
      );
    }).toList();
    _emit();
  }

  @override
  void completeOilMaintenance(String transformerId) {
    _lowOilFaultActive[transformerId] = false;
    _transformers = _transformers.map((t) {
      if (t.id != transformerId) return t;
      final now = DateTime.now();
      return _appendReading(
        t,
        temperature: t.temperature,
        voltage: t.voltage,
        oilLevel: 85.0,
        now: now,
        lastMaintenance: now,
        nextScheduledMaintenance: now.add(const Duration(days: 90)),
      );
    }).toList();
    _emit();
  }

  void _tick() {
    if (_disposed || !_isRunning) return;
    final now = DateTime.now();

    _transformers = _transformers.map((t) {
      final (tempRange, voltRange, oilRange) = _bandsFor(t.id);

      final nextTemp = _stepValue(
        current: t.temperature,
        min: tempRange.$1,
        max: tempRange.$2,
        maxDelta: 0.35,
      );
      final nextVolt = _stepValue(
        current: t.voltage,
        min: voltRange.$1,
        max: voltRange.$2,
        maxDelta: 1.4,
      );
      final nextOil = _stepValue(
        current: t.oilLevel,
        min: oilRange.$1,
        max: oilRange.$2,
        maxDelta: 0.45,
      );

      return _appendReading(
        t,
        temperature: double.parse(nextTemp.toStringAsFixed(1)),
        voltage: double.parse(nextVolt.toStringAsFixed(1)),
        oilLevel: double.parse(nextOil.toStringAsFixed(1)),
        now: now,
      );
    }).toList();

    _emit();
  }

  ((double, double), (double, double), (double, double)) _bandsFor(
    String id,
  ) {
    final hvActive = _highVoltageFaultActive[id] ?? false;
    final lowOilActive = _lowOilFaultActive[id] ?? false;

    switch (id) {
      case 'TR-001':
        return (
          (32.0, 34.0),
          hvActive ? (258.0, 268.0) : (228.0, 232.0),
          lowOilActive ? (16.0, 20.0) : (84.0, 86.0),
        );
      case 'TR-002':
        return (
          (33.0, 35.0),
          hvActive ? (258.0, 268.0) : (226.0, 230.0),
          lowOilActive ? (16.0, 20.0) : (77.0, 79.0),
        );
      case 'TR-003':
        return (
          (38.0, 41.0),
          hvActive ? (258.0, 268.0) : (227.0, 233.0),
          lowOilActive ? (16.0, 20.0) : (71.0, 73.0),
        );
      case 'TR-004':
        return (
          (35.0, 38.0),
          hvActive ? (258.0, 268.0) : (229.0, 233.0),
          lowOilActive ? (16.0, 20.0) : (83.0, 86.0),
        );
      default:
        return ((32.0, 35.0), (226.0, 234.0), (80.0, 86.0));
    }
  }

  double _stepValue({
    required double current,
    required double min,
    required double max,
    required double maxDelta,
  }) {
    final delta = (_random.nextDouble() * 2 - 1) * maxDelta;
    final candidate = current + delta;
    if (candidate < min) return min + _random.nextDouble() * (maxDelta * 0.5);
    if (candidate > max) return max - _random.nextDouble() * (maxDelta * 0.5);
    return candidate;
  }

  TransformerModel _appendReading(
    TransformerModel t, {
    required double temperature,
    required double voltage,
    required double oilLevel,
    required DateTime now,
    DateTime? lastMaintenance,
    DateTime? nextScheduledMaintenance,
  }) {
    final health = _faultService.evaluateOverallHealth(
      temperature: temperature,
      voltage: voltage,
      oilLevel: oilLevel,
    );
    final updatedHistory = List<SensorReadingPoint>.from(t.history)
      ..add(
        SensorReadingPoint(
          timestamp: now,
          temperature: temperature,
          voltage: voltage,
          oilLevel: oilLevel,
        ),
      );
    // Keep rolling buffer bounded
    if (updatedHistory.length > 360) {
      updatedHistory.removeRange(0, updatedHistory.length - 360);
    }
    return t.copyWith(
      temperature: temperature,
      voltage: voltage,
      oilLevel: oilLevel,
      health: health,
      lastUpdated: now,
      lastMaintenance: lastMaintenance,
      nextScheduledMaintenance: nextScheduledMaintenance,
      history: updatedHistory,
    );
  }

  void _emit() {
    if (!_disposed && !_controller.isClosed) {
      _controller.add(currentTransformers);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    _controller.close();
  }
}
