import 'package:attend_ease/screens/employee/employee_dashboard.dart';
import 'package:attend_ease/screens/login_screen.dart';
import 'package:attend_ease/screens/manager/manager_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';


class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (!auth.isAuthenticated) {
          return const LoginScreen();
        }

        if (auth.currentUser?.role == 'manager') {
          return const ManagerDashboard();
        }

        return const EmployeeDashboard();
      },
    );
  }
}
