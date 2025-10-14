import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/database_service.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isAuthenticated = false;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId');
    
    if (userId != null) {
      // Load user from database
      final db = DatabaseService.instance;
      final dbInstance = await db.database;
      final maps = await dbInstance.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );
      
      if (maps.isNotEmpty) {
        _currentUser = User.fromMap(maps.first);
        _isAuthenticated = true;
        notifyListeners();
      }
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final user = await DatabaseService.instance.getUserByEmail(email, password);
      
      if (user != null) {
        _currentUser = user;
        _isAuthenticated = true;
        
        // Save to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userId', user.id);
        
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _isAuthenticated = false;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    
    notifyListeners();
  }
}
