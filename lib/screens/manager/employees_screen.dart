import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/employee_provider.dart';
import '../../widgets/employee_list_item.dart';
import '../../widgets/add_employee_dialog.dart';
import '../../theme/app_theme.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedDepartment;
  
  // List of common departments (you can customize this)
  final List<String> _departments = [
    'All Departments',
    'Engineering',
    'Marketing',
    'Sales',
    'HR',
    'Finance',
    'Operations',
    'Customer Support',
  ];

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEmployees() async {
    // Load employees from API with search and department filters
    await Provider.of<EmployeeProvider>(context, listen: false).fetchEmployeesFromApi(
      search: _searchQuery.isNotEmpty ? _searchQuery : null,
      department: _selectedDepartment != null && _selectedDepartment != 'All Departments' 
          ? _selectedDepartment 
          : null,
    );
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    // Debounce the search to avoid too many API calls
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_searchQuery == value) {
        _loadEmployees();
      }
    });
  }

  void _onDepartmentChanged(String? department) {
    setState(() {
      _selectedDepartment = department;
    });
    _loadEmployees();
  }

  void _showAddEmployeeDialog() {
    showDialog(
      context: context,
      builder: (context) => const AddEmployeeDialog(),
    ).then((result) {
      if (result == true) {
        _loadEmployees();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final employeeProvider = Provider.of<EmployeeProvider>(context);
    
    // Use API employees list directly (no local filtering needed)
    final apiEmployees = employeeProvider.employeeList;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employees'),
        backgroundColor: AppTheme.backgroundColor,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search employees...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                          _loadEmployees();
                        },
                      )
                    : null,
              ),
              onChanged: _onSearchChanged,
            ),
          ),

          // Department Filter Dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedDepartment ?? 'All Departments',
                    decoration: const InputDecoration(
                      labelText: 'Filter by Department',
                      prefixIcon: Icon(Icons.business),
                    ),
                    items: _departments.map((dept) {
                      return DropdownMenuItem(
                        value: dept,
                        child: Text(dept),
                      );
                    }).toList(),
                    onChanged: _onDepartmentChanged,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Employee Count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${apiEmployees.length} ${apiEmployees.length == 1 ? 'Employee' : 'Employees'}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                TextButton.icon(
                  onPressed: _showAddEmployeeDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Employee'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Employee List
          Expanded(
            child: employeeProvider.isLoading && apiEmployees.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : apiEmployees.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 64,
                              color: AppTheme.textSecondary.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isEmpty
                                  ? 'No employees yet'
                                  : 'No employees found',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                            ),
                            if (_searchQuery.isEmpty) ...[
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: _showAddEmployeeDialog,
                                icon: const Icon(Icons.add),
                                label: const Text('Add First Employee'),
                              ),
                            ],
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadEmployees,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: apiEmployees.length,
                          itemBuilder: (context, index) {
                            return EmployeeListItem(
                              apiEmployee: apiEmployees[index],
                              onRefresh: _loadEmployees,
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddEmployeeDialog,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.backgroundColor,
        child: const Icon(Icons.add),
      ),
    );
  }
}
