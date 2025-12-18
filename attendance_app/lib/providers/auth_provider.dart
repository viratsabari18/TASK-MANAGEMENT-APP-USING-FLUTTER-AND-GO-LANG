import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:attendance_app/services/api_service.dart';
import 'package:attendance_app/models/user.dart'; // Import from models

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String _error = '';

  User? get user => _user;
  bool get isLoading => _isLoading;
  String get error => _error;
  bool get isLoggedIn => _user != null;

  Future<void> register(String name, String email, String password, String role) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    final response = await ApiService().register(
      name: name,
      email: email,
      password: password,
      role: role,
    );

    if (response.success && response.data != null) {
      _user = response.data;
      await _saveUserData();
    } else {
      _error = response.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    final response = await ApiService().login(
      email: email,
      password: password,
    );

    if (response.success && response.data != null) {
      _user = response.data;
      await _saveUserData();
    } else {
      _error = response.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _user = null;
    notifyListeners();
  }

  Future<void> loadUserData() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    final userName = prefs.getString('user_name');
    final userEmail = prefs.getString('user_email');
    final userRole = prefs.getString('user_role');

    if (userId != null && userName != null && userEmail != null) {
      _user = User(
        id: userId,
        name: userName,
        email: userEmail,
        role: userRole ?? 'employee',
        createdAt: DateTime.now(),
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveUserData() async {
    if (_user == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', _user!.id);
    await prefs.setString('user_name', _user!.name);
    await prefs.setString('user_email', _user!.email);
    await prefs.setString('user_role', _user!.role);
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }
}