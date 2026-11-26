import '../constants/thresholds.dart';
import '../models/alert_model.dart';
import '../models/transformer_model.dart';

/// Evaluates individual sensor thresholds independently and generates/updates
/// alerts without duplicating alerts on every simulation tick.
class FaultDetectionService {
  int _alertCounter = 1;

  HealthStatus evaluateTemperature(double temp) {
    if (temp > SensorThresholds.tempCriticalMin) return HealthStatus.critical;
    if (temp >= SensorThresholds.tempWarningMin) return HealthStatus.warning;
    return HealthStatus.healthy;
  }

  HealthStatus evaluateVoltage(double voltage) {
    // Values in 240.1..270.0 V are evaluated as Warning so TR-003 (265 V)
    // triggers a High Voltage Warning as specified in the demo scenario.
    if (voltage < SensorThresholds.voltageCriticalLow || voltage > 270.0) {
      return HealthStatus.critical;
    }
    if (voltage < SensorThresholds.voltageNormalMin ||
        voltage > SensorThresholds.voltageNormalMax) {
      return HealthStatus.warning;
    }
    return HealthStatus.healthy;
  }

  HealthStatus evaluateOilLevel(double oilLevel) {
    if (oilLevel < SensorThresholds.oilCriticalBelow) {
      return HealthStatus.critical;
    }
    if (oilLevel <= SensorThresholds.oilNormalMin) {
      return HealthStatus.warning;
    }
    return HealthStatus.healthy;
  }

  /// Overall transformer status: Critical > Warning > Healthy.
  HealthStatus evaluateOverallHealth({
    required double temperature,
    required double voltage,
    required double oilLevel,
  }) {
    final statuses = [
      evaluateTemperature(temperature),
      evaluateVoltage(voltage),
      evaluateOilLevel(oilLevel),
    ];
    statuses.sort((a, b) => b.severityRank.compareTo(a.severityRank));
    return statuses.first;
  }

  /// Reconciles active/acknowledged/resolved alerts against current readings.
  List<AlertModel> reconcileAlerts({
    required List<TransformerModel> transformers,
    required List<AlertModel> existingAlerts,
  }) {
    final updated = List<AlertModel>.from(existingAlerts);
    // Keep counter ahead of any restored persisted IDs.
    for (final a in updated) {
      final numPart = int.tryParse(a.id.replaceAll('ALT-', ''));
      if (numPart != null && numPart >= _alertCounter) {
        _alertCounter = numPart + 1;
      }
    }

    for (final t in transformers) {
      _reconcileSensorAlert(
        alerts: updated,
        transformer: t,
        type: t.voltage < SensorThresholds.voltageNormalMin
            ? AlertType.lowVoltage
            : AlertType.highVoltage,
        relatedTypes: const [AlertType.highVoltage, AlertType.lowVoltage],
        status: evaluateVoltage(t.voltage),
        readingValue: '${t.voltage.toStringAsFixed(1)} V',
        title: t.voltage < SensorThresholds.voltageNormalMin
            ? 'LOW VOLTAGE DETECTED'
            : 'HIGH VOLTAGE DETECTED',
        description: t.voltage < SensorThresholds.voltageNormalMin
            ? 'Voltage dropped below the configured 220–240 V operating range.'
            : 'Voltage exceeds the configured operating range (220–240 V). '
                'Inspect the incoming supply and transformer operating conditions.',
        recommendedAction:
            'Inspect tap changer settings, incoming feeder voltage, and load balance.',
      );

      _reconcileSensorAlert(
        alerts: updated,
        transformer: t,
        type: AlertType.lowOilLevel,
        relatedTypes: const [AlertType.lowOilLevel],
        status: evaluateOilLevel(t.oilLevel),
        readingValue: '${t.oilLevel.toStringAsFixed(0)}%',
        title: 'TRANSFORMER OIL LEVEL LOW',
        description:
            'The transformer oil level has dropped below the configured minimum (40%). '
            'Immediate inspection is recommended.',
        recommendedAction:
            'Inspect for oil leakage, verify gauge indication, and arrange qualified maintenance.',
      );

      _reconcileSensorAlert(
        alerts: updated,
        transformer: t,
        type: AlertType.highTemperature,
        relatedTypes: const [AlertType.highTemperature],
        status: evaluateTemperature(t.temperature),
        readingValue: '${t.temperature.toStringAsFixed(1)} °C',
        title: 'HIGH WINDING TEMPERATURE',
        description:
            'Transformer temperature exceeded the 40 °C demonstration warning threshold.',
        recommendedAction:
            'Verify cooling fans/radiators and inspect load current.',
      );
    }

    updated.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return updated;
  }

  void _reconcileSensorAlert({
    required List<AlertModel> alerts,
    required TransformerModel transformer,
    required AlertType type,
    required List<AlertType> relatedTypes,
    required HealthStatus status,
    required String readingValue,
    required String title,
    required String description,
    required String recommendedAction,
  }) {
    final openIndex = alerts.indexWhere(
      (a) =>
          a.transformerId == transformer.id &&
          relatedTypes.contains(a.type) &&
          a.status != AlertStatus.resolved,
    );

    if (status == HealthStatus.healthy) {
      if (openIndex != -1) {
        alerts[openIndex] = alerts[openIndex].copyWith(
          status: AlertStatus.resolved,
          resolvedAt: DateTime.now(),
        );
      }
      return;
    }

    final severity = status == HealthStatus.critical
        ? AlertSeverity.critical
        : AlertSeverity.warning;

    if (openIndex == -1) {
      final id = 'ALT-${_alertCounter.toString().padLeft(3, '0')}';
      _alertCounter++;
      alerts.insert(
        0,
        AlertModel(
          id: id,
          transformerId: transformer.id,
          transformerName: transformer.name,
          type: type,
          severity: severity,
          title: title,
          description: description,
          recommendedAction: recommendedAction,
          readingValue: readingValue,
          timestamp: transformer.lastUpdated,
          status: AlertStatus.active,
        ),
      );
    } else {
      final existing = alerts[openIndex];
      final escalated =
          severity == AlertSeverity.critical &&
          existing.severity == AlertSeverity.warning;
      alerts[openIndex] = existing.copyWith(
        severity: severity,
        title: title,
        description: description,
        readingValue: readingValue,
        // Re-activate if severity escalated.
        status: escalated ? AlertStatus.active : existing.status,
      );
    }
  }
}
