// lib/services/symptom_service.dart
import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../core/constants/api_constants.dart';
import '../models/symptom_model.dart';

class SymptomService {
  final DioClient _dioClient = DioClient();

  Future<Map<String, dynamic>> getSymptoms({
    bool? isActive,
    DateTime? startDate,
    DateTime? endDate,
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final queryParams = {
        'skip': skip,
        'limit': limit,
        if (isActive != null) 'is_active': isActive,
        if (startDate != null) 'start_date': startDate.toIso8601String(),
        if (endDate != null) 'end_date': endDate.toIso8601String(),
      };

      final response = await _dioClient.get(
        ApiConstants.symptoms,
        queryParams: queryParams,
      );

      final List data = response.data['data'] ?? [];
      final symptoms = data.map((json) => SymptomModel.fromJson(json)).toList();

      return {
        'success': true,
        'data': symptoms,
        'total': response.data['total'] ?? symptoms.length,
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  Future<Map<String, dynamic>> getSymptomById(String id) async {
    try {
      final response = await _dioClient.get('${ApiConstants.symptoms}/$id');
      final symptom = SymptomModel.fromJson(response.data['data']);
      return {
        'success': true,
        'data': symptom,
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  Future<Map<String, dynamic>> createSymptom({
    required String name,
    required String severity,
    DateTime? date,
    String? duration,
    String? notes,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.symptoms,
        data: {
          'name': name,
          'severity': severity,
          'date': date?.toIso8601String() ?? DateTime.now().toIso8601String(),
          'duration': duration,
          'notes': notes,
        },
      );

      return {
        'success': true,
        'message': response.data['message'] ?? 'Symptom added successfully',
        'data': response.data['data'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  Future<Map<String, dynamic>> updateSymptom({
    required String id,
    String? name,
    String? severity,
    String? duration,
    String? notes,
    bool? isActive,
  }) async {
    try {
      final response = await _dioClient.put(
        '${ApiConstants.symptoms}/$id',
        data: {
          if (name != null) 'name': name,
          if (severity != null) 'severity': severity,
          if (duration != null) 'duration': duration,
          if (notes != null) 'notes': notes,
          if (isActive != null) 'is_active': isActive,
        },
      );

      return {
        'success': true,
        'message': response.data['message'] ?? 'Symptom updated successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  Future<Map<String, dynamic>> deleteSymptom(String id) async {
    try {
      final response = await _dioClient.delete('${ApiConstants.symptoms}/$id');
      return {
        'success': true,
        'message': response.data['message'] ?? 'Symptom deleted successfully',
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
