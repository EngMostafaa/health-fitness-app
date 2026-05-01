// lib/services/medical_record_service.dart
import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../core/constants/api_constants.dart';
import '../models/medical_record_model.dart';

class MedicalRecordService {
  final DioClient _dioClient = DioClient();

  /// Get all medical records
  Future<Map<String, dynamic>> getMedicalRecords({
    String? type,
    DateTime? startDate,
    DateTime? endDate,
    int skip = 0,
    int limit = 50,
  }) async {
    try {
      final queryParams = {
        'skip': skip,
        'limit': limit,
        if (type != null) 'type': type,
        if (startDate != null) 'start_date': startDate.toIso8601String(),
        if (endDate != null) 'end_date': endDate.toIso8601String(),
      };

      final response = await _dioClient.get(
        ApiConstants.medicalRecords,
        queryParams: queryParams,
      );

      final List data = response.data['data'] ?? [];
      final records =
          data.map((json) => MedicalRecordModel.fromJson(json)).toList();

      return {
        'success': true,
        'data': records,
        'total': response.data['total'] ?? records.length,
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Get medical record by ID
  Future<Map<String, dynamic>> getMedicalRecordById(String id) async {
    try {
      final response =
          await _dioClient.get('${ApiConstants.medicalRecords}/$id');

      final record = MedicalRecordModel.fromJson(response.data['data']);

      return {
        'success': true,
        'data': record,
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Create new medical record
  Future<Map<String, dynamic>> createMedicalRecord({
    required String title,
    required String description,
    required String type,
    required DateTime date,
    String? doctorName,
    String? hospitalName,
    String? prescription,
    Map<String, dynamic>? details,
    List<String>? attachments,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.medicalRecords,
        data: {
          'title': title,
          'description': description,
          'type': type,
          'date': date.toIso8601String(),
          'doctor_name': doctorName,
          'hospital_name': hospitalName,
          'prescription': prescription,
          'details': details,
          'attachments': attachments ?? [],
        },
      );

      return {
        'success': true,
        'message':
            response.data['message'] ?? 'Medical record created successfully',
        'data': response.data['data'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Update medical record
  Future<Map<String, dynamic>> updateMedicalRecord({
    required String id,
    String? title,
    String? description,
    String? doctorName,
    String? hospitalName,
    String? prescription,
  }) async {
    try {
      final response = await _dioClient.put(
        '${ApiConstants.medicalRecords}/$id',
        data: {
          if (title != null) 'title': title,
          if (description != null) 'description': description,
          if (doctorName != null) 'doctor_name': doctorName,
          if (hospitalName != null) 'hospital_name': hospitalName,
          if (prescription != null) 'prescription': prescription,
        },
      );

      return {
        'success': true,
        'message':
            response.data['message'] ?? 'Medical record updated successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Delete medical record
  Future<Map<String, dynamic>> deleteMedicalRecord(String id) async {
    try {
      final response =
          await _dioClient.delete('${ApiConstants.medicalRecords}/$id');

      return {
        'success': true,
        'message':
            response.data['message'] ?? 'Medical record deleted successfully',
      };
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  /// Get record types
  Future<Map<String, dynamic>> getRecordTypes() async {
    try {
      final response = await _dioClient.get(ApiConstants.medicalRecordTypes);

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
