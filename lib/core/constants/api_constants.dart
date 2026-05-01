// lib/core/constants/api_constants.dart
class ApiConstants {
  // Base URL - Change this for production
  static const String baseUrl = 'http://20.20.20.101:8000';
  // static const String baseUrl = 'https://your-app.onrender.com'; // Production

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String verifyEmail = '/auth/verify-email';
  static const String forgotPassword =
      '/auth/forgot-password'; // ✅ صححنا الإملاء
  static const String resetPassword = '/auth/reset-password'; // ✅ صححنا الإملاء

  // User endpoints
  static const String profile = '/users/profile';
  static const String updateProfile = '/users/profile';

  // Exercise endpoints
  static const String exercises = '/exercises';

  // Admin endpoints
  static const String adminUsers = '/admin/users';
  static const String adminStats = '/admin/stats';

  // Medication endpoints
  static const String medications = '/medications';
  static const String todayMedications = '/medications/today';

  // Appointment endpoints
  static const String appointments = '/appointments';
  static const String upcomingAppointments = '/appointments/upcoming';

  // Symptoms endpoints
  static const String symptoms = '/symptoms';

  // Vitals endpoints
  static const String vitals = '/vitals';

  // Physio endpoints
  static const String physioExercises = '/physio/exercises';
  static const String physioPrograms = '/physio/programs';
  static const String physioProgress = '/physio/progress';

  // Medical Records endpoints
  static const String medicalRecords = '/medical-records';
  static const String medicalRecordTypes = '/medical-records/types';

  // Headers
  static const String authorization = 'Authorization';
  static const String bearer = 'Bearer ';
  static const String contentType = 'Content-Type';
  static const String applicationJson = 'application/json';
}

// lib/core/constants/app_constants.dart
class AppConstants {
  static const String appName = 'Health App';
  static const String appVersion = '1.0.0';

  // Storage keys
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userEmail = 'user_email';
  static const String userId = 'user_id';
  static const String userRole = 'user_role';
  static const String isLoggedIn = 'is_logged_in';
}
