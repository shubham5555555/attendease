import 'package:flutter/material.dart';
import '../../widgets/bottom_navigation.dart';
import 'manager_dashboard.dart';
import 'employees_screen.dart';
import 'requests_management_screen.dart';
import 'reports_screen.dart';
// Import settings screen when created

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ManagerDashboard(),
    const EmployeesScreen(),
    const RequestsManagementScreen(),
    const ReportsScreen(),
    const Center(child: Text('Settings Screen')), // Replace with actual screen
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        isAdmin: true,
      ),
    );
  }
}
