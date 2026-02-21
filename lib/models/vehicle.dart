class Vehicle {
  int? id;
  int clientId;
  String brand;
  String model;
  String licensePlate;
  String vin;
  int year;
  String fuelType;
  DateTime createdAt;

  Vehicle({
    this.id,
    required this.clientId,
    required this.brand,
    required this.model,
    required this.licensePlate,
    required this.vin,
    required this.year,
    required this.fuelType,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'brand': brand,
      'model': model,
      'licensePlate': licensePlate,
      'vin': vin,
      'year': year,
      'fuelType': fuelType,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static Vehicle fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id'] as int?,
      clientId: map['clientId'] as int,
      brand: map['brand'] as String,
      model: map['model'] as String,
      licensePlate: map['licensePlate'] as String,
      vin: map['vin'] as String,
      year: map['year'] as int,
      fuelType: map['fuelType'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
