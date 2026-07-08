import 'package:flutter/foundation.dart';
import '../models/report_response.dart';
import '../services/report_service.dart';

class ReportProvider with ChangeNotifier {
  ReportResponse? _reportData;
  bool _isLoading = false;
  String? _error;

  ReportResponse? get reportData => _reportData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Generate report for a specific date range
  Future<void> generateReport({
    required String startDate,
    required String endDate,
    String? employeeId,
    String? department,
    String? status,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _reportData = await ReportService.generateReport(
        startDate: startDate,
        endDate: endDate,
        employeeId: employeeId,
        department: department,
        status: status,
      );
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('❌ ReportProvider Error: $_error');
    }
  }

  /// Generate report using POST method
  Future<void> generateReportPost({
    required String startDate,
    required String endDate,
    String? employeeId,
    String? department,
    String? status,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _reportData = await ReportService.generateReportPost(
        startDate: startDate,
        endDate: endDate,
        employeeId: employeeId,
        department: department,
        status: status,
      );
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('❌ ReportProvider Error: $_error');
    }
  }

  /// Clear current report data
  void clearReport() {
    _reportData = null;
    _error = null;
    notifyListeners();
  }

  /// Get summary data
  ReportSummary? get summary => _reportData?.data.summary;

  /// Get report records
  List<ReportRecord> get records => _reportData?.data.records ?? [];

  /// Get report metadata
  ReportMetadata? get metadata => _reportData?.data.metadata;

  /// Check if report has data
  bool get hasData => _reportData != null && records.isNotEmpty;
}
