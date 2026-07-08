
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/attendance.dart';
import '../network/api_service.dart';
import '../constants/api_constants.dart';

class AttendanceProvider extends ChangeNotifier {
  // State
  Attendance? todayAttendance;
  List<Attendance> _attendanceList = [];
  List<Attendance> history = [];
  bool _isLoading = false;

  // Getters expected by UI
  List<Attendance> get attendanceList => _attendanceList;
  bool get isLoading => _isLoading;

  // Internal helpers
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Load today's attendance for an employee
  Future<void> loadTodayAttendance(String employeeId) async {
    _setLoading(true);
    try {
      final res = await ApiService.get(
        '${ApiConstants.baseUrl}${ApiConstants.todayAttendance}',
        params: {'employeeId': employeeId},
      );

      if (res['success'] == true && res['data'] != null) {
        final data = res['data'];
        if (data is Map<String, dynamic>) {
          todayAttendance = Attendance.fromMap(data);
        } else if (data is Map) {
          todayAttendance = Attendance.fromMap(Map<String, dynamic>.from(data));
        } else {
          todayAttendance = null;
        }
      } else {
        todayAttendance = null;
      }
    } catch (e) {
      debugPrint('loadTodayAttendance error: $e');
      todayAttendance = null;
    } finally {
      _setLoading(false);
    }
  }

  // Backward-compatible convenience (if some callers use fetchToday)
  Future<void> fetchToday({String? employeeId}) async {
    if (employeeId != null) {
      return loadTodayAttendance(employeeId);
    }
        _setLoading(true);
    try {
      final res = await ApiService.get('${ApiConstants.baseUrl}${ApiConstants.todayAttendance}');
      if (res['success'] == true && res['data'] != null) {
        final data = res['data'];
        if (data is Map<String, dynamic>) {
          todayAttendance = Attendance.fromMap(data);
        } else if (data is Map) {
          todayAttendance = Attendance.fromMap(Map<String, dynamic>.from(data));
        }
      }
    } catch (e) {
      debugPrint('fetchToday error: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load history for a specific employee
  Future<void> loadAttendanceHistory(String employeeId) async {
    _setLoading(true);
    try {
      final res = await ApiService.get(
        '${ApiConstants.baseUrl}${ApiConstants.attendanceHistory}',
        params: {'employeeId': employeeId},
      );

      if (res['success'] == true && res['data'] != null) {
        final data = res['data'];
        List list;
        if (data is Map && data['records'] is List) {
          list = data['records'] as List;
        } else if (data is List) {
          list = data;
        } else {
          list = [];
        }
        _attendanceList = list
            .map((e) => Attendance.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        history = _attendanceList; // keep both in sync for now
      } else {
        _attendanceList = [];
        history = [];
      }
    } catch (e) {
      debugPrint('loadAttendanceHistory error: $e');
      _attendanceList = [];
      history = [];
    } finally {
      _setLoading(false);
    }
  }

  // Load all attendance records (manager)
  Future<void> loadAllAttendance() async {
    _setLoading(true);
    try {
      final res = await ApiService.get('${ApiConstants.baseUrl}${ApiConstants.allAttendanceRecords}');

      if (res['success'] == true && res['data'] != null) {
        final data = res['data'];
        List list;
        if (data is Map && data['records'] is List) {
          list = data['records'] as List;
        } else if (data is List) {
          list = data;
        } else {
          list = [];
        }
        _attendanceList = list
            .map((e) => Attendance.fromMap(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        _attendanceList = [];
      }
    } catch (e) {
      debugPrint('loadAllAttendance error: $e');
      _attendanceList = [];
    } finally {
      _setLoading(false);
    }
  }

  // Punch In (with photo + location) - returns true on success
  Future<bool> punchIn(
      File photo, double lat, double lon, String address) async {
    try {
      final res = await ApiService.uploadMultipart(
        '${ApiConstants.baseUrl}${ApiConstants.punchIn}',
        photo: photo,
        fields: {
          'latitude': lat.toString(),
          'longitude': lon.toString(),
          'address': address,
        },
      );
      final ok = res['success'] == true;
      if (ok) {
        // Reload today after punching in
        await fetchToday();
      }
      return ok;
    } catch (e) {
      debugPrint('punchIn error: $e');
      return false;
    }
  }

  // Punch Out (with photo + location) - returns true on success
  Future<bool> punchOut(
      File photo, double lat, double lon, String address) async {
    try {
      final res = await ApiService.uploadMultipart(
        '${ApiConstants.baseUrl}${ApiConstants.punchOut}',
        photo: photo,
        fields: {
          'latitude': lat.toString(),
          'longitude': lon.toString(),
          'address': address,
        },
      );
      final ok = res['success'] == true;
      if (ok) {
        // Reload today after punching out
        await fetchToday();
      }
      return ok;
    } catch (e) {
      debugPrint('punchOut error: $e');
      return false;
    }
  }

  // Existing method retained (optional filters/pagination)
  Future<void> fetchHistory({
    String? startDate,
    String? endDate,
    int page = 1,
    int limit = 20,
  }) async {
    _setLoading(true);
    try {
      final res = await ApiService.get('${ApiConstants.baseUrl}${ApiConstants.attendanceHistory}', params: {
        'startDate': startDate ?? '',
        'endDate': endDate ?? '',
        'page': page.toString(),
        'limit': limit.toString(),
      });
      if (res['success'] == true && res['data'] != null) {
        final data = res['data'];
        final list = (data is Map && data['records'] is List)
            ? data['records'] as List
            : (data is List)
                ? data
                : <dynamic>[];
        history = list
            .map((e) => Attendance.fromMap(Map<String, dynamic>.from(e)))
            .toList();
        _attendanceList = history; // keep in sync
        notifyListeners();
      }
    } catch (e) {
      debugPrint('fetchHistory error: $e');
    } finally {
      _setLoading(false);
    }
  }
}
