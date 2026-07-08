import 'package:flutter/material.dart';
import '../models/weekly_analytics_response.dart';
import '../models/monthly_analytics_response.dart';
import '../models/yearly_analytics_response.dart';
import '../services/analytics_service.dart';

class AnalyticsProvider with ChangeNotifier {
  WeeklyAnalyticsData? _weeklyData;
  MonthlyAnalyticsData? _monthlyData;
  YearlyAnalyticsData? _yearlyData;
  
  bool _isLoading = false;
  String? _error;

  WeeklyAnalyticsData? get weeklyData => _weeklyData;
  MonthlyAnalyticsData? get monthlyData => _monthlyData;
  YearlyAnalyticsData? get yearlyData => _yearlyData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Fetch weekly analytics
  Future<void> fetchWeeklyAnalytics({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await AnalyticsService.getWeeklyAnalytics(
        startDate: startDate,
        endDate: endDate,
      );
      
      _weeklyData = response.data;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch monthly analytics
  Future<void> fetchMonthlyAnalytics({required String month}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await AnalyticsService.getMonthlyAnalytics(month: month);
      
      _monthlyData = response.data;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch yearly analytics
  Future<void> fetchYearlyAnalytics({required int year}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await AnalyticsService.getYearlyAnalytics(year: year);
      
      _yearlyData = response.data;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Calculate summary stats from current data
  Map<String, dynamic> getSummaryStats(String period) {
    if (period == 'This Week' && _weeklyData != null) {
      return _calculateWeeklyStats();
    } else if (period == 'This Month' && _monthlyData != null) {
      return _calculateMonthlyStats();
    } else if (period == 'This Year' && _yearlyData != null) {
      return _calculateYearlyStats();
    }
    
    return {
      'totalPresent': 0,
      'totalLate': 0,
      'totalAbsent': 0,
      'averageRate': 0.0,
      'totalRecords': 0,
    };
  }

  Map<String, dynamic> _calculateWeeklyStats() {
    final stats = _weeklyData!.dailyStats;
    final totalPresent = stats.fold<int>(0, (sum, stat) => sum + stat.present);
    final totalLate = stats.fold<int>(0, (sum, stat) => sum + stat.late);
    final totalAbsent = stats.fold<int>(0, (sum, stat) => sum + stat.absent);
    
    return {
      'totalPresent': totalPresent,
      'totalLate': totalLate,
      'totalAbsent': totalAbsent,
      'averageRate': _weeklyData!.weeklyAverage.averageRate,
      'totalRecords': totalPresent + totalLate + totalAbsent,
    };
  }

  Map<String, dynamic> _calculateMonthlyStats() {
    final stats = _monthlyData!.dailyStats;
    final totalPresent = stats.fold<int>(0, (sum, stat) => sum + stat.present);
    final totalLate = stats.fold<int>(0, (sum, stat) => sum + stat.late);
    final totalAbsent = stats.fold<int>(0, (sum, stat) => sum + stat.absent);
    
    return {
      'totalPresent': totalPresent,
      'totalLate': totalLate,
      'totalAbsent': totalAbsent,
      'averageRate': _monthlyData!.monthlyAverage.averageRate,
      'totalRecords': totalPresent + totalLate + totalAbsent,
    };
  }

  Map<String, dynamic> _calculateYearlyStats() {
    final stats = _yearlyData!.monthlyStats;
    final totalPresent = stats.fold<int>(0, (sum, stat) => sum + stat.present);
    final totalLate = stats.fold<int>(0, (sum, stat) => sum + stat.late);
    final totalAbsent = stats.fold<int>(0, (sum, stat) => sum + stat.absent);
    final avgRate = stats.isNotEmpty
        ? stats.fold<double>(0, (sum, stat) => sum + stat.rate) / stats.length
        : 0.0;
    
    return {
      'totalPresent': totalPresent,
      'totalLate': totalLate,
      'totalAbsent': totalAbsent,
      'averageRate': avgRate,
      'totalRecords': totalPresent + totalLate + totalAbsent,
    };
  }

  /// Clear all data
  void clearData() {
    _weeklyData = null;
    _monthlyData = null;
    _yearlyData = null;
    _error = null;
    notifyListeners();
  }
}
