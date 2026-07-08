import 'package:attend_ease/providers/auth_provider.dart';
import 'package:attend_ease/screens/auth/login_screen.dart';
import 'package:attend_ease/screens/employee/employee_main_screen.dart';
import 'package:attend_ease/screens/manager/admin_main_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';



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
          return const AdminMainScreen();
        }

        return const EmployeeMainScreen();
      },
    );
  }
}
