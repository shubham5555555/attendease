import 'package:flutter/material.dart';
import '../../widgets/bottom_navigation.dart';
import 'employee_dashboard.dart';
import 'my_leave_screen.dart';
import 'request_screen.dart';
import 'employee_profile_screen.dart';
// Import other employee screens as needed

class EmployeeMainScreen extends StatefulWidget {
  const EmployeeMainScreen({super.key});

  @override
  State<EmployeeMainScreen> createState() => _EmployeeMainScreenState();
}

class _EmployeeMainScreenState extends State<EmployeeMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const EmployeeDashboard(),
    const Center(child: Text('Attendance Screen')), // Replace with actual screen
    const MyLeaveScreen(),
    const RequestScreen(),
    const EmployeeProfileScreen(),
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
        isAdmin: false,
      ),
    );
  }
}
