// lib/models/user_model.dart
class UserModel {
  final String id;
  final String name;
  final String email;
  final String? employeeId;
  final String? department;
  final String? phone;
  final String? position;
  final String? profileImageUrl;
  final String role; // 'admin', 'employee', 'super_admin'
  final String? companyId;
  final String? companyName;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.employeeId,
    this.department,
    this.phone,
    this.position,
    this.profileImageUrl,
    required this.role,
    this.companyId,
    this.companyName,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      employeeId: json['employeeId'],
      department: json['department'],
      phone: json['phone'],
      position: json['position'],
      profileImageUrl: json['profileImageUrl'] ?? json['avatar'],
      role: json['role'] ?? 'employee',
      companyId: json['companyId'],
      companyName: json['companyName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'employeeId': employeeId,
      'department': department,
      'phone': phone,
      'position': position,
      'profileImageUrl': profileImageUrl,
      'role': role,
      'companyId': companyId,
      'companyName': companyName,
    };
  }
}

// lib/models/auth_response.dart
class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final UserModel user;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'] ?? json['access_token'] ?? '',
      refreshToken: json['refreshToken'] ?? json['refresh_token'] ?? '',
      user: UserModel.fromJson(json['user'] ?? json['data'] ?? {}),
    );
  }
}



// lib/models/login_dto.dart
// class LoginDto {
//   final String email;
//   final String password;

//   LoginDto({
//     required this.email,
//     required this.password,
//   });

//   Map<String, dynamic> toJson() {
//     return {
//       'email': email,
//       'password': password,
//     };
//   }
// }