enum AlertSeverity {
  warning,
  critical;

  String get label => this == AlertSeverity.critical ? 'Critical' : 'Warning';
}

enum AlertType {
  highVoltage,
  lowVoltage,
  highTemperature,
  lowOilLevel;

  String get label {
    switch (this) {
      case AlertType.highVoltage:
        return 'High Voltage';
      case AlertType.lowVoltage:
        return 'Low Voltage';
      case AlertType.highTemperature:
        return 'High Temperature';
      case AlertType.lowOilLevel:
        return 'Low Oil Level';
    }
  }
}

enum AlertStatus {
  active,
  acknowledged,
  resolved;

  String get label {
    switch (this) {
      case AlertStatus.active:
        return 'Active';
      case AlertStatus.acknowledged:
        return 'Acknowledged';
      case AlertStatus.resolved:
        return 'Resolved';
    }
  }
}

class AlertModel {
  final String id;
  final String transformerId;
  final String transformerName;
  final AlertType type;
  final AlertSeverity severity;
  final String title;
  final String description;
  final String recommendedAction;
  final String readingValue;
  final DateTime timestamp;
  final AlertStatus status;
  final DateTime? acknowledgedAt;
  final DateTime? resolvedAt;

  const AlertModel({
    required this.id,
    required this.transformerId,
    required this.transformerName,
    required this.type,
    required this.severity,
    required this.title,
    required this.description,
    required this.recommendedAction,
    required this.readingValue,
    required this.timestamp,
    required this.status,
    this.acknowledgedAt,
    this.resolvedAt,
  });

  AlertModel copyWith({
    AlertSeverity? severity,
    String? title,
    String? description,
    String? readingValue,
    DateTime? timestamp,
    AlertStatus? status,
    DateTime? acknowledgedAt,
    DateTime? resolvedAt,
  }) {
    return AlertModel(
      id: id,
      transformerId: transformerId,
      transformerName: transformerName,
      type: type,
      severity: severity ?? this.severity,
      title: title ?? this.title,
      description: description ?? this.description,
      recommendedAction: recommendedAction,
      readingValue: readingValue ?? this.readingValue,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'transformerId': transformerId,
        'transformerName': transformerName,
        'type': type.name,
        'severity': severity.name,
        'title': title,
        'description': description,
        'recommendedAction': recommendedAction,
        'readingValue': readingValue,
        'timestamp': timestamp.toIso8601String(),
        'status': status.name,
        'acknowledgedAt': acknowledgedAt?.toIso8601String(),
        'resolvedAt': resolvedAt?.toIso8601String(),
      };

  factory AlertModel.fromJson(Map<String, dynamic> json) {
    return AlertModel(
      id: json['id'] as String,
      transformerId: json['transformerId'] as String,
      transformerName: json['transformerName'] as String,
      type: AlertType.values.byName(json['type'] as String),
      severity: AlertSeverity.values.byName(json['severity'] as String),
      title: json['title'] as String,
      description: json['description'] as String,
      recommendedAction: json['recommendedAction'] as String,
      readingValue: json['readingValue'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: AlertStatus.values.byName(json['status'] as String),
      acknowledgedAt: json['acknowledgedAt'] != null
          ? DateTime.parse(json['acknowledgedAt'] as String)
          : null,
      resolvedAt: json['resolvedAt'] != null
          ? DateTime.parse(json['resolvedAt'] as String)
          : null,
    );
  }
}
