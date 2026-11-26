/// Illustrative demonstration thresholds for TransformerGuard.
///
/// NOTE: These are DEMONSTRATION SETTINGS ONLY, not universal transformer
/// safety limits. Actual operating thresholds must be established from
/// equipment specifications, protection schemes, and engineering standards.
class SensorThresholds {
  SensorThresholds._();

  // Temperature (°C)
  static const double tempWarningMin = 40.0;
  static const double tempCriticalMin = 45.0;

  // Voltage (V)
  static const double voltageNormalMin = 220.0;
  static const double voltageNormalMax = 240.0;
  static const double voltageCriticalLow = 200.0;
  static const double voltageCriticalHigh = 260.0;

  // Oil Level (%)
  static const double oilNormalMin = 60.0;
  static const double oilCriticalBelow = 40.0;

  static const String disclaimer =
      'These thresholds are DEMONSTRATION SETTINGS ONLY, not universal '
      'transformer safety limits. Actual operating limits must be established '
      'from equipment specifications, protection schemes, and applicable '
      'engineering standards.';
}
