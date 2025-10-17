class RegisterAdminDto {
  final String companyName;
  final String name;
  final String email;
  final String password;
  final String? department;
  final String? phone;
  final String? position;
  final String? profileImageUrl;

  RegisterAdminDto({
    required this.companyName,
    required this.name,
    required this.email,
    required this.password,
    this.department,
    this.phone,
    this.position,
    this.profileImageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'companyName': companyName,
      'name': name,
      'email': email,
      'password': password,
      if (department != null) 'department': department,
      if (phone != null) 'phone': phone,
      if (position != null) 'position': position,
      if (profileImageUrl != null) 'profileImageUrl': profileImageUrl,
    };
  }
}
