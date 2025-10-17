// lib/services/api_service.dart
import 'dart:convert';
import 'package:attend_ease/models/user1.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_response.dart' hide AuthResponse;
import '../models/register_admin_dto.dart';
import '../models/login_dto.dart';

class ApiService {
  static const String baseUrl = 'http://in-mark.onrender.com'; // e.g., 'https://api.example.com'
  static const String apiVersion = '/v1/api';
  
  // Token keys
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  // Get stored tokens
  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  // Save tokens
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
  }

  // Clear tokens
  Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
  }

  // Get headers with authorization
  Future<Map<String, String>> _getHeaders({bool includeAuth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth) {
      final token = await getAccessToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // Handle API response
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      final error = json.decode(response.body);
      throw ApiException(
        message: error['message'] ?? 'An error occurred',
        statusCode: response.statusCode,
        errors: error['errors'],
      );
    }
  }

  // Auth APIs
  Future<AuthResponse> registerAdmin(RegisterAdminDto dto) async {
    final url = Uri.parse('$baseUrl$apiVersion/auth/admin/register');
    final response = await http.post(
      url,
      headers: await _getHeaders(),
      body: json.encode(dto.toJson()),
    );

    final data = _handleResponse(response);
    return AuthResponse.fromJson(data);
  }

  Future<AuthResponse> login(LoginDto dto) async {
    final url = Uri.parse('$baseUrl$apiVersion/auth/login');
    final response = await http.post(
      url,
      headers: await _getHeaders(),
      body: json.encode(dto.toJson()),
    );

    final data = _handleResponse(response);
    final authResponse = AuthResponse.fromJson(data);
    await saveTokens(authResponse.accessToken, authResponse.refreshToken);
    return authResponse;
  }

  Future<AuthResponse> superAdminLogin(LoginDto dto) async {
    final url = Uri.parse('$baseUrl$apiVersion/auth/super-admin/login');
    final response = await http.post(
      url,
      headers: await _getHeaders(),
      body: json.encode(dto.toJson()),
    );

    final data = _handleResponse(response);
    final authResponse = AuthResponse.fromJson(data);
    await saveTokens(authResponse.accessToken, authResponse.refreshToken);
    return authResponse;
  }

  Future<void> logout() async {
    try {
      final url = Uri.parse('$baseUrl$apiVersion/auth/logout');
      await http.post(
        url,
        headers: await _getHeaders(includeAuth: true),
      );
    } finally {
      await clearTokens();
    }
  }

  Future<AuthResponse> refreshToken() async {
    final refreshToken = await getRefreshToken();
    if (refreshToken == null) {
      throw ApiException(message: 'No refresh token available', statusCode: 401);
    }

    final url = Uri.parse('$baseUrl$apiVersion/auth/refresh');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $refreshToken',
      },
    );

    final data = _handleResponse(response);
    final authResponse = AuthResponse.fromJson(data);
    await saveTokens(authResponse.accessToken, authResponse.refreshToken);
    return authResponse;
  }

  Future<void> requestPasswordReset(String email) async {
    final url = Uri.parse('$baseUrl$apiVersion/auth/password-reset/request');
    final response = await http.post(
      url,
      headers: await _getHeaders(),
      body: json.encode({'email': email}),
    );

    _handleResponse(response);
  }

  Future<void> confirmPasswordReset(String token, String password) async {
    final url = Uri.parse('$baseUrl$apiVersion/auth/password-reset/confirm');
    final response = await http.post(
      url,
      headers: await _getHeaders(),
      body: json.encode({'token': token, 'password': password}),
    );

    _handleResponse(response);
  }

  // Get current user profile
  Future<UserModel> getMe() async {
    final url = Uri.parse('$baseUrl$apiVersion/employees/me');
    final response = await http.get(
      url,
      headers: await _getHeaders(includeAuth: true),
    );

    final data = _handleResponse(response);
    return UserModel.fromJson(data['data'] ?? data);
  }
}

// Custom exception class
class ApiException implements Exception {
  final String message;
  final int statusCode;
  final dynamic errors;

  ApiException({
    required this.message,
    required this.statusCode,
    this.errors,
  });

  @override
  String toString() => message;
}