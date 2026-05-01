// lib/services/storage_service.dart
import 'package:medical_app/core/constants/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _preferences;

  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  Future<void> setAccessToken(String token) async {
    await _preferences.setString(AppConstants.accessToken, token);
  }

  String? getAccessToken() {
    return _preferences.getString(AppConstants.accessToken);
  }

  Future<void> setRefreshToken(String token) async {
    await _preferences.setString(AppConstants.refreshToken, token);
  }

  String? getRefreshToken() {
    return _preferences.getString(AppConstants.refreshToken);
  }

  Future<void> setUserEmail(String email) async {
    await _preferences.setString(AppConstants.userEmail, email);
  }

  String? getUserEmail() {
    return _preferences.getString(AppConstants.userEmail);
  }

  Future<void> setUserId(String id) async {
    await _preferences.setString(AppConstants.userId, id);
  }

  String? getUserId() {
    return _preferences.getString(AppConstants.userId);
  }

  Future<void> setUserRole(String role) async {
    await _preferences.setString(AppConstants.userRole, role);
  }

  String? getUserRole() {
    return _preferences.getString(AppConstants.userRole);
  }

  Future<void> setIsLoggedIn(bool value) async {
    await _preferences.setBool(AppConstants.isLoggedIn, value);
  }

  bool isLoggedIn() {
    return _preferences.getBool(AppConstants.isLoggedIn) ?? false;
  }

  Future<void> clearAll() async {
    await _preferences.clear();
  }
}
