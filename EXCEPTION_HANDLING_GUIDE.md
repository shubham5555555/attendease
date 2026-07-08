# Exception Handling Integration Guide

## ✅ What Was Implemented

### Files Created:
1. **`lib/utils/exceptions.dart`** - Custom exception classes
2. **`lib/services/error_logger.dart`** - Centralized error logging
3. **`lib/widgets/error_display.dart`** - Reusable error UI widget

### Files Updated:
1. **`lib/main.dart`** - Added global error handlers
2. **`lib/screens/manager/reports_screen.dart`** - Using ErrorDisplay widget

## 🎯 How to Use in Your Code

### 1. In Providers (Example: AuthProvider)

```dart
import '../services/error_logger.dart';
import '../utils/exceptions.dart';

class AuthProvider with ChangeNotifier {
  Future<bool> login(String email, String password) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();

      ErrorLogger.logInfo('Login attempt', extras: {'email': email});

      final response = await _apiService.login(email, password);

      if (response['success']) {
        // ... handle success
        ErrorLogger.logInfo('Login successful');
        return true;
      } else {
        throw AuthException(
          response['message'] ?? 'Login failed',
          code: response['code'],
        );
      }
    } on AuthException catch (e) {
      _errorMessage = e.message;
      ErrorLogger.logError(e, context: 'AuthProvider.login');
      return false;
    } catch (e, stack) {
      _errorMessage = ErrorLogger.getUserFriendlyMessage(e);
      ErrorLogger.logError(e, stackTrace: stack, context: 'AuthProvider.login');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

### 2. In API Service

```dart
import '../utils/exceptions.dart';

class ApiService {
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(/* ... */);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 401) {
        throw AuthException('Invalid email or password');
      } else if (response.statusCode >= 500) {
        throw ServerException('Server error. Please try again later.');
      } else {
        throw NetworkException('Failed to connect');
      }
    } on SocketException {
      throw NetworkException('No internet connection');
    } on TimeoutException {
      throw NetworkException('Connection timeout');
    } catch (e) {
      if (e is AppException) rethrow;
      throw NetworkException('Network error: $e');
    }
  }
}
```

### 3. In UI Screens

```dart
import '../../widgets/error_display.dart';

// Use ErrorDisplay for error states:
if (provider.error != null) {
  return ErrorDisplay(
    error: provider.error,
    onRetry: _loadData,
  );
}
```

## 📊 Exception Types Available

- **`NetworkException`** - Network/connection issues
- **`AuthException`** - Authentication failures
- **`ValidationException`** - Input validation errors
- **`ServerException`** - Backend server errors
- **`AppException`** - Generic app errors

## 🔍 Logging Methods

```dart
// Log errors
ErrorLogger.logError(error, 
  stackTrace: stack,
  context: 'MyWidget.method',
  extras: {'userId': userId}
);

// Log info
ErrorLogger.logInfo('Operation completed', extras: {'count': 5});

// Log warnings
ErrorLogger.logWarning('Deprecated API used');

// Get user-friendly message
String message = ErrorLogger.getUserFriendlyMessage(error);
```

## 🎨 Benefits

✅ All errors are caught globally (no crashes)
✅ Clean logs in debug mode
✅ Concise logs in production
✅ User-friendly error messages
✅ Easy to track errors with context
✅ Reusable error UI component

## 🚀 Next Steps

Apply the error handling pattern to:
1. All providers (auth, attendance, employee, analytics, report)
2. All API service methods
3. Any UI screens with error states

## Example: Quick Provider Update

**Before:**
```dart
Future<void> loadData() async {
  final response = await apiService.getData();
  // ... process response
}
```

**After:**
```dart
Future<void> loadData() async {
  try {
    ErrorLogger.logInfo('Loading data');
    final response = await apiService.getData();
    // ... process response
    ErrorLogger.logInfo('Data loaded successfully');
  } catch (e, stack) {
    _error = ErrorLogger.getUserFriendlyMessage(e);
    ErrorLogger.logError(e, stackTrace: stack, context: 'Provider.loadData');
    notifyListeners();
  }
}
```
