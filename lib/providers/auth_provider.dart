import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../network/api_service.dart';
import '../constants/api_constants.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isAuthenticated = false;
  String? _accessToken;
  String? _refreshToken;
  String _errorMessage = '';

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;
  String get errorMessage => _errorMessage;

  AuthProvider() {
    _loadUser();
    // Set callback for when token refresh fails (logout user)
    ApiService.setTokenRefreshFailedCallback(() {
      logout();
    });
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');
    final userId = prefs.getString('userId');
    final userName = prefs.getString('userName');
    final userEmail = prefs.getString('userEmail');
    final userRole = prefs.getString('userRole');
    final userDepartment = prefs.getString('userDepartment');
    final userPosition = prefs.getString('userPosition');
    final userPhone = prefs.getString('userPhone');

    if (token != null && userId != null) {
      _accessToken = token;
      _refreshToken = prefs.getString('refreshToken');
      ApiService.setAccessToken(token);
      ApiService.setRefreshToken(_refreshToken ?? '');

      _currentUser = User(
        id: userId,
        email: userEmail ?? '',
        name: userName ?? '',
        role: userRole ?? 'employee',
        department: userDepartment,
        position: userPosition,
        phone: userPhone,
        createdAt: DateTime.now(),
        password: '',
        companyName: prefs.getString('companyName') ?? '',
        profileImageUrl: prefs.getString('profileImageUrl') ?? '',
      );
      _isAuthenticated = true;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      _errorMessage = '';
      final response = await ApiService.post(
        '${ApiConstants.baseUrl}${ApiConstants.login}',
        {
          'email': email,
          'password': password,
        },
      );

      if (response['success'] == true && response['data'] != null) {
        final authData = response['data'];
        _accessToken = authData['accessToken'];
        _refreshToken = authData['refreshToken'];

        // Set tokens in ApiService
        ApiService.setAccessToken(_accessToken!);
        ApiService.setRefreshToken(_refreshToken ?? '');

        // Parse user data
        final userData = authData['user'];
        _currentUser = User(
          id: userData['id'] ?? userData['_id'] ?? '',
          email: userData['email'] ?? '',
          name: userData['name'] ?? '',
          role: userData['role'] ?? 'employee',
          department: userData['department'],
          position: userData['position'],
          phone: userData['phone'],
          createdAt: userData['createdAt'] != null
              ? DateTime.parse(userData['createdAt'])
              : DateTime.now(),
          password: '',
          companyName: userData['companyName'] ?? '',
          profileImageUrl: userData['profileImageUrl'] ?? '',
        );
        _isAuthenticated = true;

        // Save to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('accessToken', _accessToken!);
        await prefs.setString('refreshToken', _refreshToken ?? '');
        await prefs.setString('userId', _currentUser!.id);
        await prefs.setString('userName', _currentUser!.name);
        await prefs.setString('userEmail', _currentUser!.email);
        await prefs.setString('userRole', _currentUser!.role);
        if (_currentUser!.department != null) {
          await prefs.setString('userDepartment', _currentUser!.department!);
        }
        if (_currentUser!.position != null) {
          await prefs.setString('userPosition', _currentUser!.position!);
        }
        if (_currentUser!.phone != null) {
          await prefs.setString('userPhone', _currentUser!.phone!);
        }
        await prefs.setString('companyName', _currentUser!.companyName);
        await prefs.setString('profileImageUrl', _currentUser!.profileImageUrl);

        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Login failed';
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Login error: $e');
      return false;
    }
  }

  Future<bool> registerAdmin({
    required String companyName,
    required String name,
    required String email,
    required String password,
    String? department,
    String? phone,
    String? position,
    String? profileImageUrl,
  }) async {
    try {
      _errorMessage = '';
      final response = await ApiService.post(
        '${ApiConstants.baseUrl}${ApiConstants.register}',
        {
          'companyName': companyName,
          'name': name,
          'email': email,
          'password': password,
          if (department != null) 'department': department,
          if (phone != null) 'phone': phone,
          if (position != null) 'position': position,
          if (profileImageUrl != null) 'profileImageUrl': profileImageUrl,
        },
      );

      if (response['success'] == true) {
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Registration failed';
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Registration error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    try {
      // Call logout API
      await ApiService.post(
        '${ApiConstants.baseUrl}${ApiConstants.logout}',
        {},
      );
    } catch (e) {
      debugPrint('Logout API error: $e');
    }

    _currentUser = null;
    _isAuthenticated = false;
    _accessToken = null;
    _refreshToken = null;

    // Clear token from ApiService
    ApiService.clearToken();

    // Clear shared preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    notifyListeners();
  }

  Future<bool> refreshAccessToken() async {
    try {
      if (_refreshToken == null) return false;

      final response = await ApiService.post(
        '${ApiConstants.baseUrl}${ApiConstants.refreshToken}',
        {},
      );

      if (response['success'] == true && response['data'] != null) {
        _accessToken = response['data']['accessToken'];
        ApiService.setAccessToken(_accessToken!);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('accessToken', _accessToken!);

        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Token refresh error: $e');
      return false;
    }
  }
}
