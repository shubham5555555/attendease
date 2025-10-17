// lib/providers/auth_provider.dart
import 'package:attend_ease/models/user1.dart';
import 'package:attend_ease/network/api_service1.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/register_admin_dto.dart';
import '../models/login_dto.dart';
import 'dart:convert';

enum AuthStatus {
  uninitialized,
  authenticated,
  unauthenticated,
  authenticating,
}

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  AuthStatus _status = AuthStatus.uninitialized;
  UserModel? _user;
  String? _errorMessage;
  bool _isLoading = false;

  // Getters
  AuthStatus get status => _status;
  UserModel? get user => _user;
  UserModel? get currentUser => _user; // Alternative getter name
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isAdmin => _user?.role == 'admin';
  bool get isSuperAdmin => _user?.role == 'super_admin';
  bool get isEmployee => _user?.role == 'employee';
  bool get isManager => _user?.role == 'manager';

  // Initialize auth state
  Future<void> initialize() async {
    try {
      final token = await _apiService.getAccessToken();
      
      if (token != null) {
        // Try to get user profile
        final user = await _loadUserFromPrefs();
        if (user != null) {
          _user = user;
          _status = AuthStatus.authenticated;
        } else {
          // Try to fetch from API
          await _fetchUserProfile();
        }
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      await _apiService.clearTokens();
    }
    notifyListeners();
  }

  // Load user from SharedPreferences
  Future<UserModel?> _loadUserFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user_data');
    if (userJson != null) {
      return UserModel.fromJson(json.decode(userJson));
    }
    return null;
  }

  // Save user to SharedPreferences
  Future<void> _saveUserToPrefs(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', json.encode(user.toJson()));
  }

  // Fetch user profile from API
  Future<void> _fetchUserProfile() async {
    try {
      _user = await _apiService.getMe();
      await _saveUserToPrefs(_user!);
      _status = AuthStatus.authenticated;
    } catch (e) {
      throw e;
    }
  }

  // Register Admin
  Future<bool> registerAdmin(RegisterAdminDto dto) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.registerAdmin(dto);
      
      // Admin registration might be pending approval
      // So we don't automatically log them in
      _setLoading(false);
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Registration failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  // Login (Admin or Employee)
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final loginDto = LoginDto(email: email, password: password);
      final response = await _apiService.login(loginDto);
      
      _user = response.user;
      await _saveUserToPrefs(_user!);
      _status = AuthStatus.authenticated;
      
      _setLoading(false);
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Login failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  // Super Admin Login
  Future<bool> superAdminLogin(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final loginDto = LoginDto(email: email, password: password);
      final response = await _apiService.superAdminLogin(loginDto);
      
      _user = response.user;
      await _saveUserToPrefs(_user!);
      _status = AuthStatus.authenticated;
      
      _setLoading(false);
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Super admin login failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    _setLoading(true);
    
    try {
      await _apiService.logout();
    } catch (e) {
      // Continue with logout even if API call fails
    }

    _user = null;
    _status = AuthStatus.unauthenticated;
    
    // Clear stored user data
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
    
    _setLoading(false);
    notifyListeners();
  }

  // Request Password Reset
  Future<bool> requestPasswordReset(String email) async {
    _setLoading(true);
    _clearError();

    try {
      await _apiService.requestPasswordReset(email);
      _setLoading(false);
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Password reset request failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  // Confirm Password Reset
  Future<bool> confirmPasswordReset(String token, String password) async {
    _setLoading(true);
    _clearError();

    try {
      await _apiService.confirmPasswordReset(token, password);
      _setLoading(false);
      return true;
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('Password reset failed. Please try again.');
      _setLoading(false);
      return false;
    }
  }

  // Refresh token
  Future<bool> refreshToken() async {
    try {
      final response = await _apiService.refreshToken();
      _user = response.user;
      await _saveUserToPrefs(_user!);
      return true;
    } catch (e) {
      await logout();
      return false;
    }
  }

  // Update user data
  void updateUser(UserModel user) {
    _user = user;
    _saveUserToPrefs(user);
    notifyListeners();
  }

  // Helper methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}