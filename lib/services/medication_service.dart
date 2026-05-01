// lib/services/medication_service.dart
import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../core/constants/api_constants.dart';

class MedicationService {
  final DioClient _dioClient = DioClient();

  /// Get all medications
  Future<Map<String, dynamic>> getMedications({
    int skip = 0,
    int limit = 100,
    String? status,
  }) async {
    try {
      final queryParams = {
        'skip': skip,
        'limit': limit,
        if (status != null) 'status': status,
      };

      final response = await _dioClient.get(
        ApiConstants.medications,
        queryParams: queryParams,
      );

      return {
        'success': true,
        'data': response.data['data'],
        'total': response.data['total'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Get today's medications
  Future<Map<String, dynamic>> getTodayMedications() async {
    try {
      final response = await _dioClient.get(ApiConstants.todayMedications);

      return {
        'success': true,
        'data': response.data['data'],
        'total': response.data['total'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Get medication by ID
  Future<Map<String, dynamic>> getMedicationById(String id) async {
    try {
      final response = await _dioClient.get('${ApiConstants.medications}/$id');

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

  /// Create new medication
  Future<Map<String, dynamic>> createMedication({
    required String name,
    required String dosage,
    required String frequency,
    required String time,
    required int durationDays,
    String? instructions,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.medications,
        data: {
          'name': name,
          'dosage': dosage,
          'frequency': frequency,
          'time': time,
          'duration_days': durationDays,
          'instructions': instructions,
          'start_date': startDate,
          'end_date': endDate,
        },
      );

      return {
        'success': true,
        'message': response.data['message'],
        'data': response.data['data'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Update medication
  Future<Map<String, dynamic>> updateMedication({
    required String id,
    String? name,
    String? dosage,
    String? frequency,
    String? time,
    int? durationDays,
    String? instructions,
    String? status,
  }) async {
    try {
      final response = await _dioClient.put(
        '${ApiConstants.medications}/$id',
        data: {
          if (name != null) 'name': name,
          if (dosage != null) 'dosage': dosage,
          if (frequency != null) 'frequency': frequency,
          if (time != null) 'time': time,
          if (durationDays != null) 'duration_days': durationDays,
          if (instructions != null) 'instructions': instructions,
          if (status != null) 'status': status,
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

  /// Delete medication
  Future<Map<String, dynamic>> deleteMedication(String id) async {
    try {
      final response =
          await _dioClient.delete('${ApiConstants.medications}/$id');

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

  /// Mark medication as taken
  Future<Map<String, dynamic>> markAsTaken(String id) async {
    try {
      final response = await _dioClient.post(
        '${ApiConstants.medications}/$id/taken',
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
