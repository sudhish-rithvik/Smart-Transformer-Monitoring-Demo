# TransformerGuard – Smart Transformer Monitoring System

**TransformerGuard** is an offline-capable Flutter industrial IoT demonstration app for monitoring electrical transformers with simulated live telemetry, automatic fault detection, interactive alert acknowledgement, maintenance workflows, and historical analytics.

> **Demo Mode Notice:** All sensor readings, alerts, and maintenance actions in this version are generated locally by `MockTransformerDataSource`. No physical ESP32 hardware or cloud backend is connected.

## Architecture

- `lib/constants/` – App constants and illustrative demonstration thresholds (`SensorThresholds`)
- `lib/models/` – `TransformerModel`, `AlertModel`, `MaintenanceTask`
- `lib/services/` – `TransformerDataSource` abstraction, `MockTransformerDataSource` (2.5s simulation engine), `FaultDetectionService`, `PersistenceService` (`SharedPreferences`)
- `lib/providers/` – `TransformerProvider` (`ChangeNotifier`)
- `lib/screens/` – `MainShell`, `HomeScreen`, `TransformerDetailScreen`, `AnalyticsScreen`, `AlertsScreen`, `MaintenanceScreen`, `ProfileScreen`
- `lib/widgets/` – Reusable industrial cards, `LowOilAlertDialog`, `SensorHistoryChart` (`fl_chart`), `MaintenanceWorkflowSheet`
- `lib/theme/` – Material 3 dark industrial theme (`AppColors`, `AppTheme`)

## Running the App

```bash
flutter pub get
flutter test
flutter run
```
