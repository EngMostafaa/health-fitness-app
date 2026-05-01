// lib/services/physio_service.dart
import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../core/constants/api_constants.dart';
import '../models/physio_exercise_model.dart';

class PhysioService {
  final DioClient _dioClient = DioClient();

  /// Get all physio exercises
  Future<Map<String, dynamic>> getPhysioExercises({
    String? bodyPart,
    String? difficulty,
    int skip = 0,
    int limit = 50,
  }) async {
    try {
      final queryParams = {
        'skip': skip,
        'limit': limit,
        if (bodyPart != null) 'body_part': bodyPart,
        if (difficulty != null) 'difficulty': difficulty,
      };

      final response = await _dioClient.get(
        ApiConstants.physioExercises,
        queryParams: queryParams,
      );

      final List data = response.data['data'] ?? [];
      final exercises =
          data.map((json) => PhysioExerciseModel.fromJson(json)).toList();

      return {
        'success': true,
        'data': exercises,
        'total': response.data['total'] ?? exercises.length,
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Get physio exercise by ID
  Future<Map<String, dynamic>> getPhysioExerciseById(String id) async {
    try {
      final response =
          await _dioClient.get('${ApiConstants.physioExercises}/$id');

      final exercise = PhysioExerciseModel.fromJson(response.data['data']);

      return {
        'success': true,
        'data': exercise,
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Mark exercise as completed
  Future<Map<String, dynamic>> markExerciseCompleted(String id) async {
    try {
      final response = await _dioClient.post(
        '${ApiConstants.physioExercises}/$id/complete',
      );

      return {
        'success': true,
        'message': response.data['message'] ?? 'Exercise marked as completed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Get physio progress stats
  Future<Map<String, dynamic>> getPhysioProgress() async {
    try {
      final response = await _dioClient.get(ApiConstants.physioProgress);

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
