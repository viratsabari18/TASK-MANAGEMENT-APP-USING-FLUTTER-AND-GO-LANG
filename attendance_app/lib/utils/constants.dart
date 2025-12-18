import 'dart:ui';

class AppColors {
  static const Color primary = Color(0xFF4361EE);
  static const Color secondary = Color(0xFF3A0CA3);
  static const Color accent = Color(0xFF4CC9F0);
  static const Color success = Color(0xFF4ADE80);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color background = Color(0xFFF8FAFC);
  static const Color card = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color grey = Color(0xFF94A3B8);
  static const Color lightGrey = Color(0xFFE2E8F0);
  static const Color darkGrey = Color(0xFF475569);
}

class AppStrings {
  static const String appName = 'Task Attendance';
  static const String welcome = 'Welcome Back!';
  static const String loginDesc = 'Sign in to continue to your account';
  static const String registerDesc = 'Create an account to get started';
  static const String email = 'Email Address';
  static const String password = 'Password';
  static const String name = 'Full Name';
  static const String confirmPassword = 'Confirm Password';
  static const String login = 'Sign In';
  static const String register = 'Sign Up';
  static const String noAccount = "Don't have an account? ";
  static const String haveAccount = 'Already have an account? ';
  static const String forgotPassword = 'Forgot Password?';
  static const String dashboard = 'Dashboard';
  static const String attendance = 'Attendance';
  static const String profile = 'Profile';
  static const String checkIn = 'Check In';
  static const String checkOut = 'Check Out';
  static const String alreadyCheckedIn = 'Already Checked In';
  static const String alreadyCheckedOut = 'Already Checked Out';
  static const String todayAttendance = "Today's Attendance";
  static const String totalHours = 'Total Hours';
  static const String attendanceHistory = 'Attendance History';
  static const String workingHours = 'Working Hours';
  static const String checkInTime = 'Check-in Time';
  static const String checkOutTime = 'Check-out Time';
  static const String status = 'Status';
  static const String date = 'Date';
  static const String logout = 'Logout';
  static const String editProfile = 'Edit Profile';
}

class ApiEndpoints {
  // IMPORTANT: Use your PC's IP address from ipconfig (192.168.2.129)
  // For Android emulator: 10.0.2.2
  // For iOS simulator: localhost
  // For physical device on same network: Your PC IP (192.168.2.129)
  
  // Try these one by one:
  // static const String baseUrl = 'http://10.0.2.2:8082'; // Android emulator
  // static const String baseUrl = 'http://localhost:8082'; // iOS simulator
  static const String baseUrl = 'http://192.168.2.129:8082'; // Your PC IP

  static const String register = '$baseUrl/register';
  static const String login = '$baseUrl/login';
  static const String checkIn = '$baseUrl/attendance/check-in';
  static const String checkOut = '$baseUrl/attendance/check-out';
  static const String todayAttendance = '$baseUrl/attendance/today';
  static const String attendanceHistory = '$baseUrl/attendance/history';
  static const String health = '$baseUrl/health';
}