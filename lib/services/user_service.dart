// lib/services/user_service.dart
import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../core/constants/api_constants.dart';

class UserService {
  final DioClient _dioClient = DioClient();

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dioClient.get(ApiConstants.profile);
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

  Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    int? age,
    double? weight,
    double? height,
  }) async {
    try {
      final response = await _dioClient.put(
        ApiConstants.updateProfile,
        data: {
          if (fullName != null) 'full_name': fullName,
          if (age != null) 'age': age,
          if (weight != null) 'weight': weight,
          if (height != null) 'height': height,
        },
      );

      return {
        'success': true,
        'message': response.data['message'],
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
