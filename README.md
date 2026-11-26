# TransformerGuard – Smart Transformer Monitoring System

**TransformerGuard** is an offline-capable Flutter industrial IoT demonstration app for monitoring electrical transformers with simulated live telemetry, automatic fault detection, interactive alert acknowledgement, maintenance workflows, and historical analytics.

> **Demo Mode Notice:** All sensor readings, alerts, and maintenance actions in this version are generated locally by `MockTransformerDataSource`. No physical ESP32 hardware or cloud backend is connected.

## Features

- **4 Simulated Transformers (`TR-001`–`TR-004`)**: Healthy, High-Voltage Warning (`265 V` on `TR-003`), and Critical Low-Oil (`18%` on `TR-004`).
- **Minimalist Light-First Industrial UI** (with optional Dark Control-Room theme toggle in Profile):
  - Home dashboard with unit filter tabs, health overview bar, live transformer cards, and recent alerts.
  - Transformer detail view with custom tick-mark radial dial gauge (`Temperature`, `Voltage`, `Oil Level`) and `Statistics` tab.
  - Interactive `fl_chart` fleet comparison bar charts and `1H` / `6H` / `24H` / `7D` history line charts.
  - Non-dismissible `TRANSFORMER OIL LEVEL LOW` modal alert and full maintenance inspection workflow.
  - Simulation controls in Profile: **Pause** (simulates LoRA/network disconnection with `0` readings and error state), **Resume** (returns to Demo Mode), scenario triggers, and **Reset Demo Data**.

## Project Structure

- `lib/constants/` – App constants and illustrative demonstration thresholds (`SensorThresholds`)
- `lib/models/` – `TransformerModel`, `AlertModel`, `MaintenanceTask`
- `lib/services/` – `TransformerDataSource` abstraction, `MockTransformerDataSource` (2.5s simulation engine), `FaultDetectionService`, `PersistenceService` (`SharedPreferences`)
- `lib/providers/` – `TransformerProvider` (`ChangeNotifier`)
- `lib/screens/` – `MainShell`, `HomeScreen`, `TransformerDetailScreen`, `AnalyticsScreen`, `AlertsScreen`, `MaintenanceScreen`, `ProfileScreen`
- `lib/widgets/` – Reusable cards, `RadialGaugeDial`, `LoraErrorBanner`, `LowOilAlertDialog`, `SensorHistoryChart`, `MaintenanceWorkflowSheet`
- `lib/theme/` – Material 3 minimalist light & dark industrial themes (`AppColors`, `AppTheme`)
- `test/` – Unit and widget tests (`fault_detection_test.dart`, `widget_test.dart`)

## Running the App

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
