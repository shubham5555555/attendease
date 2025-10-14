import 'package:flutter/material.dart';
import '../models/attendance.dart';
import '../services/database_service.dart';

class AttendanceProvider with ChangeNotifier {
  List<Attendance> _attendanceList = [];
  Attendance? _todayAttendance;
  bool _isLoading = false;

  List<Attendance> get attendanceList => _attendanceList;
  Attendance? get todayAttendance => _todayAttendance;
  bool get isLoading => _isLoading;

  Future<void> loadTodayAttendance(String employeeId) async {
    _isLoading = true;
    notifyListeners();

    _todayAttendance = await DatabaseService.instance.getTodayAttendance(employeeId);
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAttendanceHistory(String employeeId) async {
    _isLoading = true;
    notifyListeners();

    _attendanceList = await DatabaseService.instance.getAttendanceByEmployee(employeeId);
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAllAttendance() async {
    _isLoading = true;
    notifyListeners();

    _attendanceList = await DatabaseService.instance.getAllAttendance();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> punchIn(Attendance attendance) async {
    try {
      await DatabaseService.instance.insertAttendance(attendance);
      _todayAttendance = attendance;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> punchOut(Attendance updatedAttendance) async {
    try {
      await DatabaseService.instance.updateAttendance(updatedAttendance);
      _todayAttendance = updatedAttendance;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
