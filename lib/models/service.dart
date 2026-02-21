class ServiceType {
  int? id;
  String name;
  String description;
  double price;
  int estimatedMinutes;
  DateTime createdAt;

  ServiceType({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.estimatedMinutes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'estimatedMinutes': estimatedMinutes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static ServiceType fromMap(Map<String, dynamic> map) {
    return ServiceType(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      price: (map['price'] as num).toDouble(),
      estimatedMinutes: map['estimatedMinutes'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
