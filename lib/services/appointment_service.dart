// lib/services/appointment_service.dart
import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../core/constants/api_constants.dart';

class AppointmentService {
  final DioClient _dioClient = DioClient();

  /// Get all appointments
  Future<Map<String, dynamic>> getAppointments({
    int skip = 0,
    int limit = 100,
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = {
        'skip': skip,
        'limit': limit,
        if (status != null) 'status': status,
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
      };

      final response = await _dioClient.get(
        ApiConstants.appointments,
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

  /// Get upcoming appointments
  Future<Map<String, dynamic>> getUpcomingAppointments({int limit = 10}) async {
    try {
      final response = await _dioClient.get(
        ApiConstants.upcomingAppointments,
        queryParams: {'limit': limit},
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

  /// Get appointment by ID
  Future<Map<String, dynamic>> getAppointmentById(String id) async {
    try {
      final response = await _dioClient.get('${ApiConstants.appointments}/$id');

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

  /// Create new appointment
  Future<Map<String, dynamic>> createAppointment({
    required String doctorName,
    required String doctorSpecialty,
    required DateTime date,
    required String time,
    required String location,
    String? notes,
    String? doctorPhone,
  }) async {
    try {
      final response = await _dioClient.post(
        ApiConstants.appointments,
        data: {
          'doctor_name': doctorName,
          'doctor_specialty': doctorSpecialty,
          'date': date.toIso8601String(),
          'time': time,
          'location': location,
          'notes': notes,
          'doctor_phone': doctorPhone,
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

  /// Update appointment
  Future<Map<String, dynamic>> updateAppointment({
    required String id,
    String? doctorName,
    String? doctorSpecialty,
    DateTime? date,
    String? time,
    String? location,
    String? notes,
    String? status,
  }) async {
    try {
      final response = await _dioClient.put(
        '${ApiConstants.appointments}/$id',
        data: {
          if (doctorName != null) 'doctor_name': doctorName,
          if (doctorSpecialty != null) 'doctor_specialty': doctorSpecialty,
          if (date != null) 'date': date.toIso8601String(),
          if (time != null) 'time': time,
          if (location != null) 'location': location,
          if (notes != null) 'notes': notes,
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

  /// Delete appointment
  Future<Map<String, dynamic>> deleteAppointment(String id) async {
    try {
      final response =
          await _dioClient.delete('${ApiConstants.appointments}/$id');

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

  /// Cancel appointment
  Future<Map<String, dynamic>> cancelAppointment(String id) async {
    try {
      final response = await _dioClient.post(
        '${ApiConstants.appointments}/$id/cancel',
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

  /// Reschedule appointment
  Future<Map<String, dynamic>> rescheduleAppointment({
    required String id,
    required DateTime newDate,
    required String newTime,
  }) async {
    try {
      final response = await _dioClient.post(
        '${ApiConstants.appointments}/$id/reschedule',
        data: {
          'new_date': newDate.toIso8601String(),
          'new_time': newTime,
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
