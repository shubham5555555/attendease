import 'package:intl/intl.dart';
import '../models/weekly_analytics_response.dart';
import '../models/monthly_analytics_response.dart';
import '../models/yearly_analytics_response.dart';
import '../constants/api_constants.dart';
import '../network/api_service.dart';

class AnalyticsService {
  /// Get weekly analytics
  /// 
  /// Fetches analytics data for a specific week.
  /// 
  /// [startDate] - Start date of the week (YYYY-MM-DD)
  /// [endDate] - End date of the week (YYYY-MM-DD)
  /// 
  /// Returns [WeeklyAnalyticsResponse] containing daily stats and averages.
  /// Throws [Exception] if the API call fails.
  static Future<WeeklyAnalyticsResponse> getWeeklyAnalytics({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final startDateStr = DateFormat('yyyy-MM-dd').format(startDate);
      final endDateStr = DateFormat('yyyy-MM-dd').format(endDate);
      
      final url = '${ApiConstants.baseUrl}/${ApiConstants.analyticsWeekly}';
      final response = await ApiService.get(url, params: {
        'startDate': startDateStr,
        'endDate': endDateStr,
      });
      
      return WeeklyAnalyticsResponse.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch weekly analytics: $e');
    }
  }

  /// Get monthly analytics
  /// 
  /// Fetches analytics data for a specific month.
  /// 
  /// [month] - Month in YYYY-MM format (e.g., "2025-10")
  /// 
  /// Returns [MonthlyAnalyticsResponse] containing daily stats and averages.
  /// Throws [Exception] if the API call fails.
  static Future<MonthlyAnalyticsResponse> getMonthlyAnalytics({
    required String month,
  }) async {
    try {
      final endpoint = ApiConstants.analyticsMonthly.replaceAll('{month}', month);
      final url = '${ApiConstants.baseUrl}/$endpoint';
      final response = await ApiService.get(url);
      
      return MonthlyAnalyticsResponse.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch monthly analytics: $e');
    }
  }

  /// Get yearly analytics
  /// 
  /// Fetches analytics data for a specific year.
  /// 
  /// [year] - Year (e.g., 2025)
  /// 
  /// Returns [YearlyAnalyticsResponse] containing monthly stats.
  /// Throws [Exception] if the API call fails.
  static Future<YearlyAnalyticsResponse> getYearlyAnalytics({
    required int year,
  }) async {
    try {
      final endpoint = ApiConstants.analyticsYearly.replaceAll('{year}', year.toString());
      final url = '${ApiConstants.baseUrl}/$endpoint';
      final response = await ApiService.get(url);
      
      return YearlyAnalyticsResponse.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch yearly analytics: $e');
    }
  }

  /// Helper: Get current week start and end dates
  static Map<String, DateTime> getCurrentWeek() {
    final now = DateTime.now();
    final weekday = now.weekday;
    final startOfWeek = now.subtract(Duration(days: weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    
    return {
      'start': DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day),
      'end': DateTime(endOfWeek.year, endOfWeek.month, endOfWeek.day),
    };
  }

  /// Helper: Get current month in YYYY-MM format
  static String getCurrentMonth() {
    final now = DateTime.now();
    return DateFormat('yyyy-MM').format(now);
  }

  /// Helper: Get current year
  static int getCurrentYear() {
    return DateTime.now().year;
  }
}
