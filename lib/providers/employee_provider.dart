import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/employee.dart';
import '../models/add_employee_dto.dart';
import '../models/employee_response.dart';
import '../models/employee_list_response.dart';
import '../services/employee_service.dart';

class EmployeeProvider with ChangeNotifier {
  List<User> _employees = [];
  List<Employee> _apiEmployees = [];
  List<ApiEmployee> _employeeList = [];
  Pagination? _pagination;
  bool _isLoading = false;
  String? _error;

  List<User> get employees => _employees;
  List<Employee> get apiEmployees => _apiEmployees;
  List<ApiEmployee> get employeeList => _employeeList;
  Pagination? get pagination => _pagination;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Fetch all employees from API
  /// 
  /// Fetches the list of employees from the backend API with pagination support.
  /// 
  /// [page] - Page number for pagination (default: 1)
  /// [limit] - Number of items per page (default: 20)
  /// [search] - Search query to filter employees by name, email, or employee ID
  /// [department] - Department filter to get employees from a specific department
  Future<void> fetchEmployeesFromApi({
    int page = 1, 
    int limit = 20,
    String? search,
    String? department,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await EmployeeService.getAllEmployees(
        page: page,
        limit: limit,
        search: search,
        department: department,
      );
      
      _employeeList = response.employees;
      _pagination = response.pagination;
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add employee via API
  /// 
  /// This method sends employee details to the backend API.
  /// The backend will generate credentials and send them to the employee's email.
  Future<EmployeeResponse?> addEmployeeViaApi({
    required String name,
    required String email,
    required String departmentId,
    required String employeeId,
    required String phone,
    String? profileImageUrl,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final dto = AddEmployeeDto(
        name: name,
        email: email,
        departmentId: departmentId,
        employeeId: employeeId,
        phone: phone,
        profileImageUrl: profileImageUrl,
      );

      final response = await EmployeeService.addEmployee(dto);
      
      // Add the new employee to the local list
      _apiEmployees.add(response.data);
      
      _isLoading = false;
      notifyListeners();
      
      return response;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Get employee by ID via API
  Future<Employee?> getEmployeeById(String employeeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await EmployeeService.getEmployeeById(employeeId);
      _isLoading = false;
      notifyListeners();
      return response.data;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Update employee via API
  Future<Employee?> updateEmployeeViaApi(String employeeId, Map<String, dynamic> updates) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await EmployeeService.updateEmployee(employeeId, updates);
      
      // Update in _apiEmployees list (legacy)
      final index = _apiEmployees.indexWhere((emp) => emp.id == employeeId);
      if (index != -1) {
        _apiEmployees[index] = response.data;
      }
      
      // Update in _employeeList by converting Employee to ApiEmployee
      final listIndex = _employeeList.indexWhere((emp) => emp.id == employeeId);
      if (listIndex != -1) {
        final updatedApiEmployee = ApiEmployee(
          id: response.data.id,
          email: response.data.email,
          name: response.data.name,
          employeeId: response.data.employeeId,
          department: response.data.department,
          position: response.data.position,
          phone: response.data.phone,
          joinDate: response.data.joinDate,
          profileImageUrl: response.data.profileImageUrl,
          status: updates['status'] ?? _employeeList[listIndex].status,
        );
        _employeeList[listIndex] = updatedApiEmployee;
      }
      
      _isLoading = false;
      notifyListeners();
      return response.data;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Delete employee via API
  Future<bool> deleteEmployeeViaApi(String employeeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await EmployeeService.deleteEmployee(employeeId);
      
      // Remove from both local lists
      _apiEmployees.removeWhere((emp) => emp.id == employeeId);
      _employeeList.removeWhere((emp) => emp.id == employeeId);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
