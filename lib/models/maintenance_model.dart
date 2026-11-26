enum MaintenancePriority {
  normal,
  high,
  urgent;

  String get label {
    switch (this) {
      case MaintenancePriority.normal:
        return 'Normal';
      case MaintenancePriority.high:
        return 'High';
      case MaintenancePriority.urgent:
        return 'Urgent';
    }
  }
}

enum MaintenanceStatus {
  pending,
  inProgress,
  completed;

  String get label {
    switch (this) {
      case MaintenanceStatus.pending:
        return 'Pending';
      case MaintenanceStatus.inProgress:
        return 'In Progress';
      case MaintenanceStatus.completed:
        return 'Completed';
    }
  }
}

class MaintenanceTask {
  final String id;
  final String transformerId;
  final String transformerName;
  final String issue;
  final MaintenancePriority priority;
  final String assignedEngineer;
  final DateTime createdDate;
  final DateTime? completedDate;
  final MaintenanceStatus status;
  final String remarks;
  final bool isOilReplenishment;

  const MaintenanceTask({
    required this.id,
    required this.transformerId,
    required this.transformerName,
    required this.issue,
    required this.priority,
    required this.assignedEngineer,
    required this.createdDate,
    this.completedDate,
    required this.status,
    this.remarks = '',
    this.isOilReplenishment = false,
  });

  MaintenanceTask copyWith({
    String? issue,
    MaintenancePriority? priority,
    String? assignedEngineer,
    DateTime? completedDate,
    MaintenanceStatus? status,
    String? remarks,
    bool? isOilReplenishment,
  }) {
    return MaintenanceTask(
      id: id,
      transformerId: transformerId,
      transformerName: transformerName,
      issue: issue ?? this.issue,
      priority: priority ?? this.priority,
      assignedEngineer: assignedEngineer ?? this.assignedEngineer,
      createdDate: createdDate,
      completedDate: completedDate ?? this.completedDate,
      status: status ?? this.status,
      remarks: remarks ?? this.remarks,
      isOilReplenishment: isOilReplenishment ?? this.isOilReplenishment,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'transformerId': transformerId,
        'transformerName': transformerName,
        'issue': issue,
        'priority': priority.name,
        'assignedEngineer': assignedEngineer,
        'createdDate': createdDate.toIso8601String(),
        'completedDate': completedDate?.toIso8601String(),
        'status': status.name,
        'remarks': remarks,
        'isOilReplenishment': isOilReplenishment,
      };

  factory MaintenanceTask.fromJson(Map<String, dynamic> json) {
    return MaintenanceTask(
      id: json['id'] as String,
      transformerId: json['transformerId'] as String,
      transformerName: json['transformerName'] as String,
      issue: json['issue'] as String,
      priority: MaintenancePriority.values.byName(json['priority'] as String),
      assignedEngineer: json['assignedEngineer'] as String,
      createdDate: DateTime.parse(json['createdDate'] as String),
      completedDate: json['completedDate'] != null
          ? DateTime.parse(json['completedDate'] as String)
          : null,
      status: MaintenanceStatus.values.byName(json['status'] as String),
      remarks: (json['remarks'] as String?) ?? '',
      isOilReplenishment: (json['isOilReplenishment'] as bool?) ?? false,
    );
  }
}
