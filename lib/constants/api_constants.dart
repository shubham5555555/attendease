class ApiConstants {
  // Base URL (without trailing slash)
  static const String baseUrl = 'https://parenterally-autopsical-leoma.ngrok-free.dev/v1/api';

  // Authentication Endpoints
  static const String register = '/auth/admin/register';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';

  // Employee Endpoints
  static const String getProfile = '/employees/me';
  static const String updateProfile = '/employees/me';
  static const String getAllEmployees = '/employees';
  static const String getEmployeeById = '/employees/'; // append {employeeId}
  static const String createEmployee = '/employees';
  static const String updateEmployee = '/employees/'; // append {employeeId}
  static const String deleteEmployee = '/employees/'; // append {employeeId}

  // Attendance Endpoints
  static const String punchIn = '/attendance/punch-in';
  static const String punchOut = '/attendance/punch-out';
  static const String todayAttendance = '/attendance/today';
  static const String attendanceHistory = '/attendance/history';
  static const String allAttendanceRecords = '/attendance/records';

  // Analytics & Reports (Manager Only)
  static const String dashboardStats = '/analytics/dashboard';
  static const String weeklyAnalytics = '/analytics/weekly';
  static const String performance = '/analytics/performance';
  static const String generateReport = '/reports/generate';
  static const String downloadReport = '/reports/download/'; // append {reportId}

  // Roles
  static const String roleEmployee = 'employee';
  static const String roleManager = 'manager';

  // Status
  static const String statusActive = 'active';
  static const String statusInactive = 'inactive';

  // Attendance Status
  static const String attendancePresent = 'present';
  static const String attendanceLate = 'late';
  static const String attendanceAbsent = 'absent';

  // Pagination Defaults
  static const int defaultPage = 1;
  static const int defaultLimit = 20;
}
