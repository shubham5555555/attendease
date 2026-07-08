import 'employee.dart';

class EmployeeResponse {
  final bool success;
  final String message;
  final Employee data;

  EmployeeResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory EmployeeResponse.fromJson(Map<String, dynamic> json) {
    return EmployeeResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: Employee.fromJson(json['data']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.toJson(),
    };
  }
}
