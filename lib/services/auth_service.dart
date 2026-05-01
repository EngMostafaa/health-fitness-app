// lib/services/auth_service.dart
import 'dart:convert';
import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../core/constants/api_constants.dart';
import 'storage_service.dart';

class AuthService {
  final DioClient _dioClient = DioClient();
  final StorageService _storageService = StorageService();

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
    int? age,
    double? weight,
    double? height,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.register,
        data: {
          'email': email,
          'password': password,
          'full_name': fullName,
          'age': age,
          'weight': weight,
          'height': height,
        },
      );

      final data = response.data['data'];

      // Save tokens and user info
      await _storageService.setAccessToken(data['access_token']);
      await _storageService.setRefreshToken(data['refresh_token']);
      await _storageService.setUserEmail(data['email']);
      await _storageService.setUserId(data['user_id']);
      await _storageService.setUserRole(data['role']);
      await _storageService.setIsLoggedIn(true);

      return {
        'success': true,
        'message': response.data['message'] ?? 'Registration successful',
        'data': data,
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      final data = response.data['data'];

      // Save tokens and user info
      await _storageService.setAccessToken(data['access_token']);
      await _storageService.setRefreshToken(data['refresh_token']);
      await _storageService.setUserEmail(data['email']);
      await _storageService.setUserId(data['user_id']);
      await _storageService.setUserRole(data['role']);
      await _storageService.setIsLoggedIn(true);

      return {
        'success': true,
        'message': response.data['message'] ?? 'Login successful',
        'data': data,
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final refreshToken = _storageService.getRefreshToken();
      if (refreshToken != null) {
        await _dioClient.post(
          ApiConstants.logout,
          data: {'refresh_token': refreshToken},
        );
      }
    } catch (e) {
      // Ignore error, still clear local storage
    }

    await _storageService.clearAll();

    return {
      'success': true,
      'message': 'Logged out successfully',
    };
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await _dioClient.get(ApiConstants.me);

      return {
        'success': true,
        'data': response.data['data'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.forgotPassword,
        data: {'email': email},
      );

      return {
        'success': true,
        'message': response.data['message'] ??
            'Password reset link sent to your email',
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.resetPassword,
        data: {
          'token': token,
          'new_password': newPassword,
        },
      );

      return {
        'success': true,
        'message': response.data['message'] ?? 'Password reset successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  String? _handleError(dynamic error) {
    if (error is DioError) {
      if (error.response != null) {
        final data = error.response!.data;
        if (data is Map && data.containsKey('detail')) {
          return data['detail'];
        }
        if (data is Map && data.containsKey('message')) {
          return data['message'];
        }
      }
      return error.message;
    }
    return 'An unexpected error occurred';
  }
}
