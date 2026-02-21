class Client {
  int? id;
  String name;
  String phone;
  String email;
  String address;
  DateTime createdAt;

  Client({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static Client fromMap(Map<String, dynamic> map) {
    return Client(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String,
      address: map['address'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
