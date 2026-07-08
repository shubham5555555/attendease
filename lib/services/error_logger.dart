import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import '../utils/exceptions.dart';

/// Centralized error logging service
class ErrorLogger {
  static const String _tag = 'LogEasy';

  /// Log error with context
  static void logError(
    dynamic error, {
    StackTrace? stackTrace,
    String? context,
    Map<String, dynamic>? extras,
  }) {
    final timestamp = DateTime.now().toIso8601String();
    
    if (kDebugMode) {
      // Detailed logging in debug mode
      debugPrint('═══════════════════════════════════════');
      debugPrint('❌ ERROR LOGGED [$timestamp]');
      debugPrint('Context: ${context ?? "Unknown"}');
      debugPrint('Error: $error');
      if (stackTrace != null) {
        debugPrint('Stack Trace:\n$stackTrace');
      }
      if (extras != null && extras.isNotEmpty) {
        debugPrint('Additional Info: $extras');
      }
      debugPrint('═══════════════════════════════════════');
    } else {
      // Concise logging in release mode
      developer.log(
        'Error: $error',
        time: DateTime.now(),
        name: _tag,
        error: error,
        stackTrace: stackTrace,
        level: 1000, // Error level
      );
    }
  }

  /// Log info message
  static void logInfo(String message, {Map<String, dynamic>? extras}) {
    if (kDebugMode) {
      debugPrint('ℹ️ INFO: $message');
      if (extras != null) debugPrint('Extras: $extras');
    } else {
      developer.log(
        message,
        name: _tag,
        level: 800, // Info level
      );
    }
  }

  /// Log warning
  static void logWarning(String message, {Map<String, dynamic>? extras}) {
    if (kDebugMode) {
      debugPrint('⚠️ WARNING: $message');
      if (extras != null) debugPrint('Extras: $extras');
    } else {
      developer.log(
        message,
        name: _tag,
        level: 900, // Warning level
      );
    }
  }

  /// Get user-friendly error message
  static String getUserFriendlyMessage(dynamic error) {
    if (error is NetworkException) {
      return 'Network error. Please check your connection and try again.';
    } else if (error is AuthException) {
      return error.message;
    } else if (error is ValidationException) {
      return error.message;
    } else if (error is ServerException) {
      return 'Server error. Please try again later.';
    } else if (error is AppException) {
      return error.message;
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
}
