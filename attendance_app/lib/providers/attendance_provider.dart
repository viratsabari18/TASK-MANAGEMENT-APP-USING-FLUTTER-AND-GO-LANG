import 'package:flutter/material.dart';

import 'package:attendance_app/models/attendance.dart';
import 'package:attendance_app/services/api_service.dart';
import 'package:attendance_app/providers/auth_provider.dart';
import 'package:provider/provider.dart';

class AttendanceProvider with ChangeNotifier {
  List<Attendance> _attendanceHistory = [];
  Attendance? _todayAttendance;
  bool _isLoading = false;
  String _error = '';
  int _historyLimit = 30;

  List<Attendance> get attendanceHistory => _attendanceHistory;
  Attendance? get todayAttendance => _todayAttendance;
  bool get isLoading => _isLoading;
  String get error => _error;
  int get historyLimit => _historyLimit;

  Future<void> checkIn() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    final authProvider = Provider.of<AuthProvider>(
      navigatorKey.currentContext!,
      listen: false,
    );
    
    if (authProvider.user == null) {
      _error = 'User not logged in';
      _isLoading = false;
      notifyListeners();
      return;
    }

    final response = await ApiService().checkIn(authProvider.user!.id);

    if (response.success && response.data != null) {
      _todayAttendance = response.data;
      await loadAttendanceHistory();
    } else {
      _error = response.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> checkOut() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    final authProvider = Provider.of<AuthProvider>(
      navigatorKey.currentContext!,
      listen: false,
    );
    
    if (authProvider.user == null) {
      _error = 'User not logged in';
      _isLoading = false;
      notifyListeners();
      return;
    }

    final response = await ApiService().checkOut(authProvider.user!.id);

    if (response.success && response.data != null) {
      _todayAttendance = response.data;
      await loadAttendanceHistory();
    } else {
      _error = response.message;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadTodayAttendance() async {
    _isLoading = true;
    notifyListeners();

    final authProvider = Provider.of<AuthProvider>(
      navigatorKey.currentContext!,
      listen: false,
    );
    
    if (authProvider.user == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    final response = await ApiService().getTodayAttendance(authProvider.user!.id);
    
    if (response.success) {
      _todayAttendance = response.data;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAttendanceHistory() async {
    _isLoading = true;
    notifyListeners();

    final authProvider = Provider.of<AuthProvider>(
      navigatorKey.currentContext!,
      listen: false,
    );
    
    if (authProvider.user == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    final response = await ApiService().getAttendanceHistory(
      authProvider.user!.id,
      _historyLimit,
    );
    
    if (response.success && response.data != null) {
      _attendanceHistory = response.data!;
    }

    _isLoading = false;
    notifyListeners();
  }

  void setHistoryLimit(int limit) {
    _historyLimit = limit;
    notifyListeners();
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();