import 'employee.dart';

class EmployeeDetailResponse {
  final bool success;
  final EmployeeDetail data;

  EmployeeDetailResponse({
    required this.success,
    required this.data,
  });

  factory EmployeeDetailResponse.fromJson(Map<String, dynamic> json) {
    return EmployeeDetailResponse(
      success: json['success'] ?? false,
      data: EmployeeDetail.fromJson(json['data']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data.toJson(),
    };
  }
}

class EmployeeDetail {
  final String id;
  final String email;
  final String name;
  final String employeeId;
  final String department;
  final String position;
  final String phone;
  final DateTime joinDate;
  final String? profileImageUrl;
  final String status;
  final EmployeeStats stats;

  EmployeeDetail({
    required this.id,
    required this.email,
    required this.name,
    required this.employeeId,
    required this.department,
    required this.position,
    required this.phone,
    required this.joinDate,
    this.profileImageUrl,
    required this.status,
    required this.stats,
  });

  factory EmployeeDetail.fromJson(Map<String, dynamic> json) {
    return EmployeeDetail(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      employeeId: json['employeeId'] ?? '',
      department: json['department'] ?? '',
      position: json['position'] ?? '',
      phone: json['phone'] ?? '',
      joinDate: json['joinDate'] != null
          ? DateTime.parse(json['joinDate'])
          : DateTime.now(),
      profileImageUrl: json['profileImageUrl'],
      status: json['status'] ?? 'active',
      stats: json['stats'] != null
          ? EmployeeStats.fromJson(json['stats'])
          : EmployeeStats(
              totalDays: 0,
              presentDays: 0,
              lateDays: 0,
              absentDays: 0,
              attendanceRate: 0,
            ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'employeeId': employeeId,
      'department': department,
      'position': position,
      'phone': phone,
      'joinDate': joinDate.toIso8601String(),
      'profileImageUrl': profileImageUrl,
      'status': status,
      'stats': stats.toJson(),
    };
  }
}
