class User {
  final String id;
  final String email;
  final String name;
  final String role; // 'employee' or 'manager' or 'admin'
  final String? department;
  final String? position;
  final String? phone;
  final DateTime createdAt;
  final String password;
  final String companyName;
  final String profileImageUrl;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.department,
    this.position,
    this.phone,
    required this.createdAt,
    required this.password,
    required this.companyName,
    required this.profileImageUrl,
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
      'password': password,
      'companyName': companyName,
      'profileImageUrl': profileImageUrl,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] ?? 'employee',
      department: map['department'],
      position: map['position'],
      phone: map['phone'],
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt']) 
          : DateTime.now(),
      password: map['password'] ?? '',
      companyName: map['companyName'] ?? '',
      profileImageUrl: map['profileImageUrl'] ?? '',
    );
  }
}
