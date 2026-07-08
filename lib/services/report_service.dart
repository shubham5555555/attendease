import 'package:flutter/foundation.dart';
import '../network/api_service.dart';
import '../constants/api_constants.dart';
import '../models/report_response.dart';

class ReportService {
  /// Generate a report using GET method with query parameters (Alternative)
  /// 
  /// Note: The primary API method is POST (see generateReportPost).
  /// Use this only if your API supports GET with query parameters.
  /// 
  /// [startDate] - Start date in ISO format (YYYY-MM-DD)
  /// [endDate] - End date in ISO format (YYYY-MM-DD)
  /// [employeeId] - Optional employee ID to filter specific employee
  /// [department] - Optional department filter
  /// [status] - Optional status filter (present, absent, late)
  static Future<ReportResponse> generateReport({
    required String startDate,
    required String endDate,
    String? employeeId,
    String? department,
    String? status,
  }) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.generateReport}';
      
      // Build query parameters
      final Map<String, String> params = {
        'startDate': startDate,
        'endDate': endDate,
      };
      
      if (employeeId != null && employeeId.isNotEmpty) {
        params['employeeId'] = employeeId;
      }
      
      if (department != null && department.isNotEmpty) {
        params['department'] = department;
      }
      
      if (status != null && status.isNotEmpty) {
        params['status'] = status;
      }
      
      debugPrint('🔍 Generating report with params: $params');
      
      final response = await ApiService.get(url, params: params);
      
      debugPrint('✅ Report generated successfully');
      return ReportResponse.fromJson(response);
    } catch (e) {
      debugPrint('❌ Error generating report: $e');
      rethrow;
    }
  }

  /// Generate a report using POST method with JSON body (PRIMARY METHOD)
  /// 
  /// This is the main method used by the app to generate reports.
  /// Sends a POST request with JSON body containing date range and optional filters.
  /// 
  /// Request body format:
  /// ```json
  /// {
  ///   "startDate": "2025-10-17",
  ///   "endDate": "2025-10-17",
  ///   "employeeId": "optional",
  ///   "department": "optional",
  ///   "status": "optional"
  /// }
  /// ```
  /// 
  /// [startDate] - Start date in ISO format (YYYY-MM-DD)
  /// [endDate] - End date in ISO format (YYYY-MM-DD)
  /// [employeeId] - Optional employee ID to filter specific employee
  /// [department] - Optional department filter
  /// [status] - Optional status filter (present, absent, late)
  static Future<ReportResponse> generateReportPost({
    required String startDate,
    required String endDate,
    String? employeeId,
    String? department,
    String? status,
  }) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.generateReport}';
      
      // Build request body
      final Map<String, dynamic> body = {
        'startDate': startDate,
        'endDate': endDate,
      };
      
      if (employeeId != null && employeeId.isNotEmpty) {
        body['employeeId'] = employeeId;
      }
      
      if (department != null && department.isNotEmpty) {
        body['department'] = department;
      }
      
      if (status != null && status.isNotEmpty) {
        body['status'] = status;
      }
      
      debugPrint('🔍 Generating report (POST) with body: $body');
      
      final response = await ApiService.post(url, body);
      
      debugPrint('✅ Report generated successfully');
      return ReportResponse.fromJson(response);
    } catch (e) {
      debugPrint('❌ Error generating report: $e');
      rethrow;
    }
  }

  /// Download a previously generated report
  static Future<Map<String, dynamic>> downloadReport(String reportId) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.downloadReport}$reportId';
      
      debugPrint('📥 Downloading report: $reportId');
      
      final response = await ApiService.get(url);
      
      debugPrint('✅ Report downloaded successfully');
      return response;
    } catch (e) {
      debugPrint('❌ Error downloading report: $e');
      rethrow;
    }
  }
}
