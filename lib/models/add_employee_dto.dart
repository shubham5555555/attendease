class AddEmployeeDto {
  final String name;
  final String email;
  final String departmentId;
  final String employeeId;
  final String phone;
  final String? profileImageUrl;

  AddEmployeeDto({
    required this.name,
    required this.email,
    required this.departmentId,
    required this.employeeId,
    required this.phone,
    this.profileImageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'departmentId': departmentId,
      'employeeId': employeeId,
      'phone': phone,
      'profileImageUrl': profileImageUrl,
    };
  }
}
