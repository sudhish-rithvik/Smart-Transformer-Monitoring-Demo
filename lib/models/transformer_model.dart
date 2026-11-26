enum HealthStatus {
  healthy,
  warning,
  critical;

  String get label {
    switch (this) {
      case HealthStatus.healthy:
        return 'Healthy';
      case HealthStatus.warning:
        return 'Warning';
      case HealthStatus.critical:
        return 'Critical';
    }
  }

  int get severityRank {
    switch (this) {
      case HealthStatus.healthy:
        return 0;
      case HealthStatus.warning:
        return 1;
      case HealthStatus.critical:
        return 2;
    }
  }
}

enum ConnectivityStatus {
  connected,
  disconnected;

  String get label =>
      this == ConnectivityStatus.connected ? 'Connected' : 'Offline';
}

enum TimeRangeFilter {
  oneHour('1 Hour', Duration(hours: 1)),
  sixHours('6 Hours', Duration(hours: 6)),
  twentyFourHours('24 Hours', Duration(hours: 24)),
  sevenDays('7 Days', Duration(days: 7));

  const TimeRangeFilter(this.label, this.duration);
  final String label;
  final Duration duration;
}

class SensorReadingPoint {
  final DateTime timestamp;
  final double temperature;
  final double voltage;
  final double oilLevel;

  const SensorReadingPoint({
    required this.timestamp,
    required this.temperature,
    required this.voltage,
    required this.oilLevel,
  });
}

class TransformerModel {
  final String id;
  final String name;
  final String location;
  final int ratingKva;
  final double temperature;
  final double voltage;
  final double oilLevel;
  final HealthStatus health;
  final ConnectivityStatus connectivity;
  final DateTime lastUpdated;
  final DateTime lastMaintenance;
  final DateTime nextScheduledMaintenance;
  final List<SensorReadingPoint> history;

  const TransformerModel({
    required this.id,
    required this.name,
    required this.location,
    required this.ratingKva,
    required this.temperature,
    required this.voltage,
    required this.oilLevel,
    required this.health,
    required this.connectivity,
    required this.lastUpdated,
    required this.lastMaintenance,
    required this.nextScheduledMaintenance,
    required this.history,
  });

  TransformerModel copyWith({
    double? temperature,
    double? voltage,
    double? oilLevel,
    HealthStatus? health,
    ConnectivityStatus? connectivity,
    DateTime? lastUpdated,
    DateTime? lastMaintenance,
    DateTime? nextScheduledMaintenance,
    List<SensorReadingPoint>? history,
  }) {
    return TransformerModel(
      id: id,
      name: name,
      location: location,
      ratingKva: ratingKva,
      temperature: temperature ?? this.temperature,
      voltage: voltage ?? this.voltage,
      oilLevel: oilLevel ?? this.oilLevel,
      health: health ?? this.health,
      connectivity: connectivity ?? this.connectivity,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      lastMaintenance: lastMaintenance ?? this.lastMaintenance,
      nextScheduledMaintenance:
          nextScheduledMaintenance ?? this.nextScheduledMaintenance,
      history: history ?? this.history,
    );
  }
}
