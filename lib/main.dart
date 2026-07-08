import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/employee_provider.dart';
import 'providers/analytics_provider.dart';
import 'providers/report_provider.dart';
import 'providers/leave_provider.dart';
import 'splash_screen.dart/splash_screen.dart';
import 'theme/app_theme.dart';
import 'services/error_logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Catch Flutter framework errors
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    ErrorLogger.logError(
      details.exception,
      stackTrace: details.stack,
      context: 'FlutterError',
      extras: {
        'library': details.library,
        'context': details.context?.toString(),
      },
    );
  };

  // Catch async errors outside Flutter framework
  await runZonedGuarded<Future<void>>(
    () async {
      runApp(const AttendEaseApp());
    },
    (error, stack) {
      ErrorLogger.logError(
        error,
        stackTrace: stack,
        context: 'AsyncError',
      );
    },
  );
}

class AttendEaseApp extends StatelessWidget {
  const AttendEaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
  ChangeNotifierProvider(create: (_) => AuthProvider()),
  ChangeNotifierProvider(create: (_) => AttendanceProvider()),
  ChangeNotifierProvider(create: (_) => EmployeeProvider()),
  ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
  ChangeNotifierProvider(create: (_) => ReportProvider()),
  ChangeNotifierProvider(create: (_) => LeaveProvider()),
  ChangeNotifierProvider(create: (_) => LeaveProvider()),
      ],
      child: MaterialApp(
  title: 'log easy',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
