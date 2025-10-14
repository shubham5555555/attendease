class User {
  final String id;
  final String email;
  final String name;
  final String role; // 'employee' or 'manager'
  final String? department;
  final String? position;
  final String? phone;
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.department,
    this.position,
    this.phone,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role,
      'department': department,
      'position': position,
      'phone': phone,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      email: map['email'],
      name: map['name'],
      role: map['role'],
      department: map['department'],
      position: map['position'],
      phone: map['phone'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
