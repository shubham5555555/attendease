import '../models/add_employee_dto.dart';
import '../models/employee_response.dart';
import '../models/employee_list_response.dart';
import '../models/employee_detail_response.dart';
import '../constants/api_constants.dart';
import '../network/api_service.dart';

class EmployeeService {
  /// Get all employees with pagination
  /// 
  /// Fetches the list of all employees from the backend.
  /// Supports pagination, search, and department filter parameters.
  /// 
  /// [page] - Page number for pagination (default: 1)
  /// [limit] - Number of items per page (default: 20)
  /// [search] - Search query to filter employees by name, email, or employee ID
  /// [department] - Department filter to get employees from a specific department
  /// 
  /// Returns [EmployeeListResponse] containing the list of employees and pagination info.
  /// Throws [Exception] if the API call fails.
  static Future<EmployeeListResponse> getAllEmployees({
    int page = 1,
    int limit = 20,
    String? search,
    String? department,
  }) async {
    try {
      final url = '${ApiConstants.baseUrl}/${ApiConstants.adminGetEmployeeBy}';
      final params = {
        'page': page.toString(),
        'limit': limit.toString(),
      };
      
      // Add optional search parameter
      if (search != null && search.isNotEmpty) {
        params['search'] = search;
      }
      
      // Add optional department parameter
      if (department != null && department.isNotEmpty) {
        params['department'] = department;
      }
      
      final response = await ApiService.get(url, params: params);
      return EmployeeListResponse.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch employees: $e');
    }
  }
  /// Add a new employee
  /// 
  /// Sends a POST request to add a new employee to the system.
  /// The backend will generate and send credentials to the employee's email.
  /// 
  /// Returns [EmployeeResponse] containing the newly created employee details.
  /// Throws [Exception] if the API call fails.
  static Future<EmployeeResponse> addEmployee(AddEmployeeDto dto) async {
    try {
      final url = '${ApiConstants.baseUrl}/${ApiConstants.addEmployeee}';
      final response = await ApiService.post(url, dto.toJson());
      return EmployeeResponse.fromJson(response);
    } catch (e) {
      throw Exception('Failed to add employee: $e');
    }
  }

  /// Get employee details by ID
  /// 
  /// Fetches detailed information about a specific employee including stats.
  /// 
  /// Returns [EmployeeDetailResponse] containing the employee details.
  /// Throws [Exception] if the API call fails.
  static Future<EmployeeDetailResponse> getEmployeeDetails(String employeeId) async {
    try {
      final url = '${ApiConstants.baseUrl}/${ApiConstants.adminGetEmployeeBy}$employeeId';
      final response = await ApiService.get(url);
      return EmployeeDetailResponse.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get employee details: $e');
    }
  }

  /// Get employee by ID (legacy method)
  static Future<EmployeeResponse> getEmployeeById(String employeeId) async {
    try {
      final url = '${ApiConstants.baseUrl}/${ApiConstants.adminGetEmployeeBy}$employeeId';
      final response = await ApiService.get(url);
      return EmployeeResponse.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get employee: $e');
    }
  }

  /// Update employee
  /// 
  /// Sends a PUT request to update employee details.
  /// 
  /// [employeeId] - The ID of the employee to update
  /// [updates] - Map of fields to update (e.g., name, email, department, etc.)
  /// 
  /// Returns [EmployeeResponse] containing the updated employee details.
  /// Throws [Exception] if the API call fails.
  static Future<EmployeeResponse> updateEmployee(String employeeId, Map<String, dynamic> updates) async {
    try {
      final url = '${ApiConstants.baseUrl}/${ApiConstants.EditEmployee.replaceAll('{employeeId}', employeeId)}';
      final response = await ApiService.put(url, updates);
      return EmployeeResponse.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update employee: $e');
    }
  }

  /// Delete employee
  /// 
  /// Sends a DELETE request to remove an employee from the system.
  /// 
  /// [employeeId] - The ID of the employee to delete
  /// 
  /// Returns [Map] containing success status and message.
  /// Throws [Exception] if the API call fails.
  static Future<Map<String, dynamic>> deleteEmployee(String employeeId) async {
    try {
      final url = '${ApiConstants.baseUrl}/${ApiConstants.DeleteEmployee.replaceAll('{employeeId}', employeeId)}';
      final response = await ApiService.delete(url);
      return response;
    } catch (e) {
      throw Exception('Failed to delete employee: $e');
    }
  }
}
