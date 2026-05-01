// lib/services/exercise_service.dart
import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../core/constants/api_constants.dart';

class ExerciseService {
  final DioClient _dioClient = DioClient();

  Future<Map<String, dynamic>> createExercise({
    required String name,
    required int reps,
    required int sets,
    required String difficulty,
    String? description,
    int? durationMinutes,
    int? caloriesBurned,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.exercises,
        data: {
          'name': name,
          'reps': reps,
          'sets': sets,
          'difficulty': difficulty,
          'description': description,
          'duration_minutes': durationMinutes,
          'calories_burned': caloriesBurned,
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

  Future<Map<String, dynamic>> getExercises({
    int skip = 0,
    int limit = 100,
    String? difficulty,
  }) async {
    try {
      final queryParams = {
        'skip': skip,
        'limit': limit,
        if (difficulty != null) 'difficulty': difficulty,
      };

      final response = await _dioClient.get(
        ApiConstants.exercises,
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

  Future<Map<String, dynamic>> updateExercise({
    required String id,
    String? name,
    int? reps,
    int? sets,
    String? difficulty,
  }) async {
    try {
      final response = await _dioClient.put(
        '${ApiConstants.exercises}/$id',
        data: {
          if (name != null) 'name': name,
          if (reps != null) 'reps': reps,
          if (sets != null) 'sets': sets,
          if (difficulty != null) 'difficulty': difficulty,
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

  Future<Map<String, dynamic>> deleteExercise(String id) async {
    try {
      final response = await _dioClient.delete('${ApiConstants.exercises}/$id');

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
      }
      return error.message;
    }
    return 'An unexpected error occurred';
  }
}
