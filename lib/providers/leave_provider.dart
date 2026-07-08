import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';
import '../models/leave_request.dart';
import '../network/api_service.dart';
import '../services/error_logger.dart';

class LeaveProvider with ChangeNotifier {
  bool _isLoading = false;
  String _error = '';
  final List<LeaveRequest> _myLeaves = [];

  bool get isLoading => _isLoading;
  String get error => _error;
  List<LeaveRequest> get myLeaves => List.unmodifiable(_myLeaves);

  Future<bool> applyLeave({
    required String employeeId,
    required LeaveType type,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    try {
      _isLoading = true;
      _error = '';
      notifyListeners();

      final body = {
        'employeeId': employeeId,
        'type': type.apiValue,
        'startDate': startDate.toIso8601String().split('T').first,
        'endDate': endDate.toIso8601String().split('T').first,
        'reason': reason,
      };

      final url = ApiConstants.baseUrl + ApiConstants.applyLeave;
      ErrorLogger.logInfo('Applying leave', extras: body);
      final res = await ApiService.post(url, body);

      if (res['success'] == true) {
        final data = res['data'] ?? res['leave'] ?? res;
        final leave = LeaveRequest.fromJson(Map<String, dynamic>.from(data));
        _myLeaves.insert(0, leave);
        ErrorLogger.logInfo('Leave applied successfully', extras: {'id': leave.id});
        return true;
      } else {
        _error = res['message']?.toString() ?? 'Failed to apply leave';
        ErrorLogger.logWarning(_error);
        return false;
      }
    } catch (e, stack) {
      _error = ErrorLogger.getUserFriendlyMessage(e);
      ErrorLogger.logError(e, stackTrace: stack, context: 'LeaveProvider.applyLeave');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyLeaves() async {
    try {
      _isLoading = true;
      _error = '';
      notifyListeners();

      final url = ApiConstants.baseUrl + ApiConstants.myLeaves;
      final res = await ApiService.get(url);
      if (res['success'] == true) {
        final list = (res['data'] ?? res['leaves'] ?? []) as List;
        _myLeaves
          ..clear()
          ..addAll(list.map((e) => LeaveRequest.fromJson(Map<String, dynamic>.from(e))));
      } else {
        _error = res['message']?.toString() ?? 'Failed to load leaves';
      }
    } catch (e, stack) {
      _error = ErrorLogger.getUserFriendlyMessage(e);
      ErrorLogger.logError(e, stackTrace: stack, context: 'LeaveProvider.fetchMyLeaves');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
