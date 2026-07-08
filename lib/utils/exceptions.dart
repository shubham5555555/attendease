// Custom exception classes for the app

class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalException;

  AppException(this.message, {this.code, this.originalException});

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException(String message, {String? code, dynamic originalException})
      : super(message, code: code, originalException: originalException);
}

class AuthException extends AppException {
  AuthException(String message, {String? code, dynamic originalException})
      : super(message, code: code, originalException: originalException);
}

class ValidationException extends AppException {
  ValidationException(String message, {String? code, dynamic originalException})
      : super(message, code: code, originalException: originalException);
}

class ServerException extends AppException {
  ServerException(String message, {String? code, dynamic originalException})
      : super(message, code: code, originalException: originalException);
}
