import 'package:flutter_test/flutter_test.dart';
import 'package:transformer_guard/models/alert_model.dart';
import 'package:transformer_guard/models/transformer_model.dart';
import 'package:transformer_guard/services/fault_detection_service.dart';
import 'package:transformer_guard/services/mock_transformer_data_source.dart';

void main() {
  group('FaultDetectionService', () {
    late FaultDetectionService service;

    setUp(() {
      service = FaultDetectionService();
    });

    test('evaluates initial four transformers accurately', () {
      final dataSource = MockTransformerDataSource(service);
      final transformers = dataSource.currentTransformers;

      expect(transformers.length, 4);
      expect(transformers[0].id, 'TR-001');
      expect(transformers[0].health, HealthStatus.healthy);

      expect(transformers[1].id, 'TR-002');
      expect(transformers[1].health, HealthStatus.healthy);

      expect(transformers[2].id, 'TR-003');
      expect(transformers[2].health, HealthStatus.warning);

      expect(transformers[3].id, 'TR-004');
      expect(transformers[3].health, HealthStatus.critical);

      dataSource.dispose();
    });

    test('does not duplicate alerts across consecutive updates', () {
      final dataSource = MockTransformerDataSource(service);
      final transformers = dataSource.currentTransformers;

      final firstPass = service.reconcileAlerts(
        transformers: transformers,
        existingAlerts: [],
      );
      expect(firstPass.length, 2);

      final secondPass = service.reconcileAlerts(
        transformers: transformers,
        existingAlerts: firstPass,
      );
      expect(secondPass.length, 2);
      expect(
        secondPass.any(
          (a) =>
              a.transformerId == 'TR-003' &&
              a.type == AlertType.highVoltage &&
              a.severity == AlertSeverity.warning,
        ),
        isTrue,
      );
      expect(
        secondPass.any(
          (a) =>
              a.transformerId == 'TR-004' &&
              a.type == AlertType.lowOilLevel &&
              a.severity == AlertSeverity.critical,
        ),
        isTrue,
      );

      dataSource.dispose();
    });

    test('resolves alert when oil maintenance completes', () {
      final dataSource = MockTransformerDataSource(service);
      final initialAlerts = service.reconcileAlerts(
        transformers: dataSource.currentTransformers,
        existingAlerts: [],
      );

      dataSource.completeOilMaintenance('TR-004');
      final afterMaintenance = service.reconcileAlerts(
        transformers: dataSource.currentTransformers,
        existingAlerts: initialAlerts,
      );

      final tr004 = dataSource.currentTransformers
          .firstWhere((t) => t.id == 'TR-004');
      expect(tr004.oilLevel, 85.0);
      expect(tr004.health, HealthStatus.healthy);

      final oilAlert = afterMaintenance.firstWhere(
        (a) => a.transformerId == 'TR-004' && a.type == AlertType.lowOilLevel,
      );
      expect(oilAlert.status, AlertStatus.resolved);

      dataSource.dispose();
    });

    test('pause zeroes readings & marks offline, resume restores demo mode',
        () {
      final dataSource = MockTransformerDataSource(service);
      dataSource.start();
      expect(dataSource.isRunning, isTrue);

      dataSource.pause();
      expect(dataSource.isRunning, isFalse);
      for (final t in dataSource.currentTransformers) {
        expect(t.temperature, 0.0);
        expect(t.voltage, 0.0);
        expect(t.oilLevel, 0.0);
        expect(t.connectivity, ConnectivityStatus.disconnected);
      }

      dataSource.resume();
      expect(dataSource.isRunning, isTrue);
      final tr001 = dataSource.currentTransformers
          .firstWhere((t) => t.id == 'TR-001');
      final tr004 = dataSource.currentTransformers
          .firstWhere((t) => t.id == 'TR-004');
      expect(tr001.connectivity, ConnectivityStatus.connected);
      expect(tr001.voltage, greaterThan(200));
      expect(tr004.oilLevel, greaterThan(0));

      dataSource.dispose();
    });
  });
}
