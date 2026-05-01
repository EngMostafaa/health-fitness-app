// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService();

  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _user;

  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get user => _user;
  bool get isLoggedIn => _storageService.isLoggedIn();
  String? get userRole => _storageService.getUserRole();
  String? get userId => _storageService.getUserId();
  String? get userEmail => _storageService.getUserEmail();

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    int? age,
    double? weight,
    double? height,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.register(
      email: email,
      password: password,
      fullName: fullName,
      age: age,
      weight: weight,
      height: height,
    );

    _isLoading = false;

    if (result['success']) {
      _user = result['data'];
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.login(
      email: email,
      password: password,
    );

    _isLoading = false;

    if (result['success']) {
      _user = result['data'];
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authService.logout();
    _user = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadUser() async {
    if (!isLoggedIn) return;

    _isLoading = true;
    notifyListeners();

    final result = await _authService.getCurrentUser();
    if (result['success']) {
      _user = result['data'];
    }

    _isLoading = false;
    notifyListeners();
  }

  bool isAdmin() {
    return userRole == 'admin';
  }

  bool isModerator() {
    return userRole == 'moderator';
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> forgotPassword({required String email}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.forgotPassword(email: email);

    _isLoading = false;

    if (result['success']) {
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _authService.resetPassword(
      token: token,
      newPassword: newPassword,
    );

    _isLoading = false;

    if (result['success']) {
      notifyListeners();
      return true;
    } else {
      _error = result['message'];
      notifyListeners();
      return false;
    }
  }
}
