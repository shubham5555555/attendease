import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform, kIsWeb;

class ApiConstants {
  //Base URL (without trailing slash)
 static const String baseUrl = 'https://parenterally-autopsical-leoma.ngrok-free.dev/v1/api';
  //static const String baseUrl = 'https://localhost:3000/v1/api';
//Note: Use HTTP for local dev. Android emulator cannot reach "localhost" of your Mac;
  //it must use 10.0.2.2. Web/iOS/macOS can use localhost.
  // static String get baseUrl {
  //   if (kIsWeb) return 'http://parenterally-autopsical-leoma.ngrok-free.dev/v1/api';
  //   if (defaultTargetPlatform == TargetPlatform.android) {
  //     return 
  //     //'parenterally-autopsical-leoma.ngrok-free.dev/v1/api';
  //    'http://192.168.1.230:3000/v1/api';
  //   }
  //   // iOS Simulator, macOS, Windows, Linux
  //   return 'http://localhost:3000/v1/api';
  // }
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

  // Leave Endpoints
  static const String applyLeave = '/leaves/apply';
  static const String myLeaves = '/leaves/me';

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

  // Admin Endpoints
  static const String addEmployeee = 'admin/add-user';
  static const String adminGetEmployeeBy = 'employees/'; // append {employeeId}
  static const String EmployeeebyId = 'employees/{employeeId}';
  static const String EditEmployee = 'employees/edit/{employeeId}';
  static const String adminUpdateEmployee = 'employees/{employeeId}';
  static const String DeleteEmployee = 'employees/delete/{employeeId}';
  static const String analyticsWeekly = 'analytics/weekly';
  static const String analyticsYearly = 'analytics/yearly?year={year}';
  static const String analyticsMonthly = 'analytics/monthly?month={month}';

  static const String analytics = 'analytics';
}
