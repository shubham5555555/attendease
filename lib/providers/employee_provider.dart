import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/database_service.dart';

class EmployeeProvider with ChangeNotifier {
  List<User> _employees = [];
  bool _isLoading = false;

  List<User> get employees => _employees;
  bool get isLoading => _isLoading;

  Future<void> loadEmployees() async {
    _isLoading = true;
    notifyListeners();

    _employees = await DatabaseService.instance.getAllEmployees();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addEmployee(User user, String password) async {
    try {
      await DatabaseService.instance.insertUser(user, password);
      await loadEmployees();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateEmployee(User user) async {
    try {
      await DatabaseService.instance.updateUser(user);
      await loadEmployees();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteEmployee(String id) async {
    try {
      await DatabaseService.instance.deleteUser(id);
      await loadEmployees();
      return true;
    } catch (e) {
      return false;
    }
  }
}
