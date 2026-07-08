class ApiEmployee {
  final String id;
  final String email;
  final String name;
  final String employeeId;
  final String department;
  final String position;
  final String phone;
  final DateTime joinDate;
  final String? profileImageUrl;
  final String status;

  ApiEmployee({
    required this.id,
    required this.email,
    required this.name,
    required this.employeeId,
    required this.department,
    required this.position,
    required this.phone,
    required this.joinDate,
    this.profileImageUrl,
    required this.status,
  });

  factory ApiEmployee.fromJson(Map<String, dynamic> json) {
    return ApiEmployee(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      employeeId: json['employeeId'] ?? '',
      department: json['department'] ?? '',
      position: json['position'] ?? '',
      phone: json['phone'] ?? '',
      joinDate: json['joinDate'] != null
          ? DateTime.parse(json['joinDate'])
          : DateTime.now(),
      profileImageUrl: json['profileImageUrl'],
      status: json['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'employeeId': employeeId,
      'department': department,
      'position': position,
      'phone': phone,
      'joinDate': joinDate.toIso8601String(),
      'profileImageUrl': profileImageUrl,
      'status': status,
    };
  }
}

class Pagination {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;

  Pagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['currentPage'] ?? 1,
      totalPages: json['totalPages'] ?? 1,
      totalItems: json['totalItems'] ?? 0,
      itemsPerPage: json['itemsPerPage'] ?? 20,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentPage': currentPage,
      'totalPages': totalPages,
      'totalItems': totalItems,
      'itemsPerPage': itemsPerPage,
    };
  }
}

class EmployeeListResponse {
  final bool success;
  final List<ApiEmployee> employees;
  final Pagination pagination;

  EmployeeListResponse({
    required this.success,
    required this.employees,
    required this.pagination,
  });

  factory EmployeeListResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final employeesList = data['employees'] as List<dynamic>;
    
    return EmployeeListResponse(
      success: json['success'] ?? false,
      employees: employeesList
          .map((emp) => ApiEmployee.fromJson(emp as Map<String, dynamic>))
          .toList(),
      pagination: Pagination.fromJson(data['pagination'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': {
        'employees': employees.map((emp) => emp.toJson()).toList(),
        'pagination': pagination.toJson(),
      },
    };
  }
}
