enum EmployeeRole {
  mechanic,
  electrician,
  administrator,
  manager,
}

class Employee {
  int? id;
  String name;
  String phone;
  String email;
  String specialization;
  EmployeeRole role;
  bool isActive;
  DateTime hireDate;
  DateTime createdAt;

  Employee({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.specialization,
    required this.role,
    this.isActive = true,
    required this.hireDate,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'specialization': specialization,
      'role': role.toString().split('.').last,
      'isActive': isActive ? 1 : 0,
      'hireDate': hireDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static Employee fromMap(Map<String, dynamic> map) {
    return Employee(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String,
      specialization: map['specialization'] as String,
      role: EmployeeRole.values.firstWhere(
        (e) => e.toString().split('.').last == map['role'],
        orElse: () => EmployeeRole.mechanic,
      ),
      isActive: (map['isActive'] as int) == 1,
      hireDate: DateTime.parse(map['hireDate'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
