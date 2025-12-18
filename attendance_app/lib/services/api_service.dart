import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:attendance_app/models/user.dart';
import 'package:attendance_app/models/attendance.dart';
import 'package:attendance_app/models/api_response.dart';
import 'package:attendance_app/utils/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Test connection to backend
  Future<ApiResponse<dynamic>> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse(ApiEndpoints.health),
        headers: _headers,
      );

      print('Health check - Status: ${response.statusCode}');
      print('Health check - Body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          return ApiResponse(
            success: true,
            message: data['status'] ?? 'Backend is healthy',
            data: data,
          );
        } catch (e) {
          // If response is not JSON, but status is 200
          return ApiResponse(
            success: true,
            message: 'Backend responded with status 200',
            data: {'raw_response': response.body},
          );
        }
      } else {
        return ApiResponse(
          success: false,
          message: 'Backend returned status ${response.statusCode}',
          data: {'statusCode': response.statusCode},
        );
      }
    } catch (e) {
      print('Connection test error: $e');
      return ApiResponse(
        success: false,
        message: 'Cannot connect to backend: $e',
      );
    }
  }

  // Register a new user
  Future<ApiResponse<User>> register({
    required String name,
    required String email,
    required String password,
    String role = 'employee',
  }) async {
    try {
      print('Registering user: $email');
      print('URL: ${ApiEndpoints.register}');
      
      final response = await http.post(
        Uri.parse(ApiEndpoints.register),
        headers: _headers,
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'role': role,
        }),
      );

      print('Register - Status: ${response.statusCode}');
      print('Register - Body: ${response.body}');

      // Handle HTML responses
      if (response.body.trim().startsWith('<!DOCTYPE') || 
          response.body.trim().startsWith('<html>')) {
        return ApiResponse(
          success: false,
          message: 'Server returned HTML instead of JSON. Check backend routes.',
        );
      }

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        if (data['success'] == true || data['message'] != null) {
          return ApiResponse(
            success: true,
            message: data['message'] ?? 'Registration successful',
            data: User.fromJson(data),
          );
        } else {
          return ApiResponse(
            success: false,
            message: data['error'] ?? 'Registration failed',
          );
        }
      } else {
        return ApiResponse(
          success: false,
          message: data['error'] ?? data['message'] ?? 'Registration failed with status ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Register error: $e');
      return ApiResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Login user
  Future<ApiResponse<User>> login({
    required String email,
    required String password,
  }) async {
    try {
      print('Logging in: $email');
      print('URL: ${ApiEndpoints.login}');
      
      final response = await http.post(
        Uri.parse(ApiEndpoints.login),
        headers: _headers,
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      print('Login - Status: ${response.statusCode}');
      print('Login - Body: ${response.body}');

      // Handle HTML responses
      if (response.body.trim().startsWith('<!DOCTYPE') || 
          response.body.trim().startsWith('<html>')) {
        return ApiResponse(
          success: false,
          message: 'Server returned HTML instead of JSON. Check backend routes.',
        );
      }

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        if (data['success'] == true || data['user_id'] != null) {
          return ApiResponse(
            success: true,
            message: data['message'] ?? 'Login successful',
            data: User.fromJson(data),
          );
        } else {
          return ApiResponse(
            success: false,
            message: data['error'] ?? 'Login failed',
          );
        }
      } else {
        return ApiResponse(
          success: false,
          message: data['error'] ?? data['message'] ?? 'Login failed with status ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Login error: $e');
      return ApiResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Check-in attendance
  Future<ApiResponse<Attendance>> checkIn(String userId) async {
    try {
      print('Checking in user: $userId');
      print('URL: ${ApiEndpoints.checkIn}');
      
      final response = await http.post(
        Uri.parse(ApiEndpoints.checkIn),
        headers: _headers,
        body: jsonEncode({'user_id': userId}),
      );

      print('Check-in - Status: ${response.statusCode}');
      print('Check-in - Body: ${response.body}');

      // Handle HTML responses
      if (response.body.trim().startsWith('<!DOCTYPE') || 
          response.body.trim().startsWith('<html>')) {
        return ApiResponse(
          success: false,
          message: 'Server returned HTML instead of JSON.',
        );
      }

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        if (data['success'] == true || data['message'] != null) {
          return ApiResponse(
            success: true,
            message: data['message'] ?? 'Check-in successful',
            data: data['data'] != null ? Attendance.fromJson(data['data']) : null,
          );
        } else {
          return ApiResponse(
            success: false,
            message: data['error'] ?? 'Check-in failed',
          );
        }
      } else {
        return ApiResponse(
          success: false,
          message: data['error'] ?? data['message'] ?? 'Check-in failed with status ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Check-in error: $e');
      return ApiResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Check-out attendance
  Future<ApiResponse<Attendance>> checkOut(String userId) async {
    try {
      print('Checking out user: $userId');
      print('URL: ${ApiEndpoints.checkOut}');
      
      final response = await http.post(
        Uri.parse(ApiEndpoints.checkOut),
        headers: _headers,
        body: jsonEncode({'user_id': userId}),
      );

      print('Check-out - Status: ${response.statusCode}');
      print('Check-out - Body: ${response.body}');

      // Handle HTML responses
      if (response.body.trim().startsWith('<!DOCTYPE') || 
          response.body.trim().startsWith('<html>')) {
        return ApiResponse(
          success: false,
          message: 'Server returned HTML instead of JSON.',
        );
      }

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        if (data['success'] == true || data['message'] != null) {
          return ApiResponse(
            success: true,
            message: data['message'] ?? 'Check-out successful',
            data: data['data'] != null ? Attendance.fromJson(data['data']) : null,
          );
        } else {
          return ApiResponse(
            success: false,
            message: data['error'] ?? 'Check-out failed',
          );
        }
      } else {
        return ApiResponse(
          success: false,
          message: data['error'] ?? data['message'] ?? 'Check-out failed with status ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Check-out error: $e');
      return ApiResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Get today's attendance
  Future<ApiResponse<Attendance?>> getTodayAttendance(String userId) async {
    try {
      print('Getting today attendance for: $userId');
      print('URL: ${ApiEndpoints.todayAttendance}');
      
      final response = await http.post(
        Uri.parse(ApiEndpoints.todayAttendance),
        headers: _headers,
        body: jsonEncode({'user_id': userId}),
      );

      print('Today attendance - Status: ${response.statusCode}');
      print('Today attendance - Body: ${response.body}');

      // Handle HTML responses
      if (response.body.trim().startsWith('<!DOCTYPE') || 
          response.body.trim().startsWith('<html>')) {
        return ApiResponse(
          success: false,
          message: 'Server returned HTML instead of JSON.',
        );
      }

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        if (data['success'] == true || data['message'] != null) {
          return ApiResponse(
            success: true,
            message: data['message'] ?? 'Attendance retrieved',
            data: data['data'] != null ? Attendance.fromJson(data['data']) : null,
          );
        } else {
          return ApiResponse(
            success: false,
            message: data['error'] ?? 'Failed to get attendance',
          );
        }
      } else {
        return ApiResponse(
          success: false,
          message: data['error'] ?? data['message'] ?? 'Failed with status ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Today attendance error: $e');
      return ApiResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // Get attendance history
  Future<ApiResponse<List<Attendance>>> getAttendanceHistory(
    String userId, 
    int limit,
  ) async {
    try {
      print('Getting attendance history for: $userId, limit: $limit');
      print('URL: ${ApiEndpoints.attendanceHistory}');
      
      final response = await http.post(
        Uri.parse(ApiEndpoints.attendanceHistory),
        headers: _headers,
        body: jsonEncode({
          'user_id': userId,
          'limit': limit,
        }),
      );

      print('History - Status: ${response.statusCode}');
      print('History - Body: ${response.body}');

      // Handle HTML responses
      if (response.body.trim().startsWith('<!DOCTYPE') || 
          response.body.trim().startsWith('<html>')) {
        return ApiResponse(
          success: false,
          message: 'Server returned HTML instead of JSON.',
        );
      }

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        if (data['success'] == true || data['message'] != null) {
          List<Attendance> attendances = [];
          
          if (data['data'] != null && data['data'] is List) {
            attendances = (data['data'] as List)
                .map((item) => Attendance.fromJson(item))
                .toList();
          }
          
          return ApiResponse(
            success: true,
            message: data['message'] ?? 'Attendance history retrieved',
            data: attendances,
          );
        } else {
          return ApiResponse(
            success: false,
            message: data['error'] ?? 'Failed to get history',
            data: [],
          );
        }
      } else {
        return ApiResponse(
          success: false,
          message: data['error'] ?? data['message'] ?? 'Failed with status ${response.statusCode}',
          data: [],
        );
      }
    } catch (e) {
      print('History error: $e');
      return ApiResponse(
        success: false,
        message: 'Error: ${e.toString()}',
        data: [],
      );
    }
  }

  // Get all users (admin function)
  Future<ApiResponse<List<User>>> getAllUsers() async {
    try {
      print('Getting all users');
      print('URL: ${ApiEndpoints.baseUrl}/users');
      
      final response = await http.get(
        Uri.parse('${ApiEndpoints.baseUrl}/users'),
        headers: _headers,
      );

      print('Get users - Status: ${response.statusCode}');
      print('Get users - Body: ${response.body}');

      // Handle HTML responses
      if (response.body.trim().startsWith('<!DOCTYPE') || 
          response.body.trim().startsWith('<html>')) {
        return ApiResponse(
          success: false,
          message: 'Server returned HTML instead of JSON.',
          data: [],
        );
      }

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        if (data['success'] == true || data['data'] != null) {
          List<User> users = [];
          
          if (data['data'] != null && data['data'] is List) {
            users = (data['data'] as List)
                .map((item) => User.fromJson(item))
                .toList();
          }
          
          return ApiResponse(
            success: true,
            message: data['message'] ?? 'Users retrieved',
            data: users,
          );
        } else {
          return ApiResponse(
            success: false,
            message: data['error'] ?? 'Failed to get users',
            data: [],
          );
        }
      } else {
        return ApiResponse(
          success: false,
          message: data['error'] ?? data['message'] ?? 'Failed with status ${response.statusCode}',
          data: [],
        );
      }
    } catch (e) {
      print('Get users error: $e');
      return ApiResponse(
        success: false,
        message: 'Error: ${e.toString()}',
        data: [],
      );
    }
  }
}