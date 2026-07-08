class EmployeeStats {
  final int totalDays;
  final int presentDays;
  final int lateDays;
  final int absentDays;
  final double attendanceRate;

  EmployeeStats({
    required this.totalDays,
    required this.presentDays,
    required this.lateDays,
    required this.absentDays,
    required this.attendanceRate,
  });

  factory EmployeeStats.fromJson(Map<String, dynamic> json) {
    return EmployeeStats(
      totalDays: json['totalDays'] ?? 0,
      presentDays: json['presentDays'] ?? 0,
      lateDays: json['lateDays'] ?? 0,
      absentDays: json['absentDays'] ?? 0,
      attendanceRate: (json['attendanceRate'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalDays': totalDays,
      'presentDays': presentDays,
      'lateDays': lateDays,
      'absentDays': absentDays,
      'attendanceRate': attendanceRate,
    };
  }
}

class Employee {
  final String id;
  final String email;
  final String name;
  final String employeeId;
  final String department;
  final String position;
  final String phone;
  final DateTime joinDate;
  final String? profileImageUrl;
  final EmployeeStats stats;

  Employee({
    required this.id,
    required this.email,
    required this.name,
    required this.employeeId,
    required this.department,
    required this.position,
    required this.phone,
    required this.joinDate,
    this.profileImageUrl,
    required this.stats,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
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
      'stats': stats.toJson(),
    };
  }
}
