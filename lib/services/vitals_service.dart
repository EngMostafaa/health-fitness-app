// lib/services/vitals_service.dart
import 'package:dio/dio.dart';
import '../core/network/dio_client.dart';
import '../core/constants/api_constants.dart';

class VitalsService {
  final DioClient _dioClient = DioClient();

  /// Get latest vitals
  Future<Map<String, dynamic>> getLatestVitals() async {
    try {
      final response = await _dioClient.get('${ApiConstants.vitals}/latest');

      return {
        'success': true,
        'data': response.data['data'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
        'data': null,
      };
    }
  }

  /// Get vitals history
  Future<Map<String, dynamic>> getVitalsHistory({
    int limit = 30,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = {
        'limit': limit,
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      };

      final response = await _dioClient.get(
        ApiConstants.vitals,
        queryParams: queryParams,
      );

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

  /// Create new vital signs record
  Future<Map<String, dynamic>> createVitalSigns({
    required int heartRate,
    int? systolicBp,
    int? diastolicBp,
    double? temperature,
    double? weight,
    double? height,
    double? bloodSugar,
    String? notes,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.vitals,
        data: {
          'heart_rate': heartRate,
          'blood_pressure_systolic': systolicBp,
          'blood_pressure_diastolic': diastolicBp,
          'temperature': temperature,
          'weight': weight,
          'height': height,
          'blood_sugar': bloodSugar,
          'notes': notes,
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

  /// Delete vital signs record
  Future<Map<String, dynamic>> deleteVitalSigns(String id) async {
    try {
      final response = await _dioClient.delete('${ApiConstants.vitals}/$id');

      return {
        'success': true,
        'message':
            response.data['message'] ?? 'Vital sign deleted successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Update vital signs record
  Future<Map<String, dynamic>> updateVitalSigns({
    required String id,
    int? heartRate,
    int? systolicBp,
    int? diastolicBp,
    double? temperature,
    double? weight,
    double? height,
    double? bloodSugar,
    String? notes,
  }) async {
    try {
      final response = await _dioClient.put(
        '${ApiConstants.vitals}/$id',
        data: {
          if (heartRate != null) 'heart_rate': heartRate,
          if (systolicBp != null) 'blood_pressure_systolic': systolicBp,
          if (diastolicBp != null) 'blood_pressure_diastolic': diastolicBp,
          if (temperature != null) 'temperature': temperature,
          if (weight != null) 'weight': weight,
          if (height != null) 'height': height,
          if (bloodSugar != null) 'blood_sugar': bloodSugar,
          if (notes != null) 'notes': notes,
        },
      );

      return {
        'success': true,
        'message':
            response.data['message'] ?? 'Vital sign updated successfully',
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
