enum AppointmentStatus {
  pending,
  confirmed,
  completed,
  cancelled,
}

class Appointment {
  int? id;
  int clientId;
  int vehicleId;
  int serviceId;
  int? employeeId;
  DateTime appointmentDate;
  DateTime? completionDate;
  AppointmentStatus status;
  double totalCost;
  String notes;
  DateTime createdAt;

  Appointment({
    this.id,
    required this.clientId,
    required this.vehicleId,
    required this.serviceId,
    this.employeeId,
    required this.appointmentDate,
    this.completionDate,
    this.status = AppointmentStatus.pending,
    required this.totalCost,
    this.notes = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'vehicleId': vehicleId,
      'serviceId': serviceId,
      'employeeId': employeeId,
      'appointmentDate': appointmentDate.toIso8601String(),
      'completionDate': completionDate?.toIso8601String(),
      'status': status.toString().split('.').last,
      'totalCost': totalCost,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static Appointment fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'] as int?,
      clientId: map['clientId'] as int,
      vehicleId: map['vehicleId'] as int,
      serviceId: map['serviceId'] as int,
      employeeId: map['employeeId'] as int?,
      appointmentDate: DateTime.parse(map['appointmentDate'] as String),
      completionDate: map['completionDate'] != null
          ? DateTime.parse(map['completionDate'] as String)
          : null,
      status: AppointmentStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => AppointmentStatus.pending,
      ),
      totalCost: (map['totalCost'] as num).toDouble(),
      notes: map['notes'] as String? ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
