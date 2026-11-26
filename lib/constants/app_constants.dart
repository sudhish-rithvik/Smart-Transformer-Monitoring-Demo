class AppConstants {
  AppConstants._();

  static const String appName = 'TransformerGuard';
  static const String appSubtitle = 'Smart Transformer Monitoring';
  static const String demoBadgeLabel = 'DEMO MODE';
  static const String appVersion = '1.0.0 (Simulated Demo)';

  static const String defaultUserName = 'R. Sharma';
  static const String defaultUserRole = 'Head of Electrical Department';
  static const String defaultDepartment = 'Electrical Operations & Maintenance';

  static const List<String> engineers = [
    'A. Verma (Senior Maintenance Eng.)',
    'K. Nair (Protection Specialist)',
    'M. Patel (Field Technician)',
    'S. Iyer (Substation Supervisor)',
  ];

  static const List<String> lowOilRecommendedActions = [
    'Inspect the transformer for oil leakage.',
    'Verify the oil-level indication.',
    'Check for the cause of oil loss.',
    'Arrange qualified maintenance.',
    'Follow the manufacturer\'s approved procedure before replenishment.',
  ];

  static const Duration simulationInterval = Duration(milliseconds: 2500);
}
