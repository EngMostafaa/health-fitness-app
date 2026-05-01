// lib/core/network/dio_client.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';
import '../../services/storage_service.dart';

class DioClient {
  late Dio _dio;
  final StorageService _storageService = StorageService();

  DioClient() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        ApiConstants.contentType: ApiConstants.applicationJson,
      },
    ));

    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Add access token to headers
        final token = await _storageService.getAccessToken();
        if (token != null) {
          options.headers[ApiConstants.authorization] =
              '${ApiConstants.bearer}$token';
        }
        if (kDebugMode) {
          print('🚀 Request: ${options.method} ${options.path}');
          print('📦 Headers: ${options.headers}');
          print('📦 Body: ${options.data}');
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        if (kDebugMode) {
          print(
              '✅ Response: ${response.statusCode} ${response.requestOptions.path}');
          print('📦 Data: ${response.data}');
        }
        return handler.next(response);
      },
      onError: (DioError error, handler) async {
        if (kDebugMode) {
          print(
              '❌ Error: ${error.response?.statusCode} ${error.requestOptions.path}');
          print('📦 Error: ${error.message}');
        }

        // Handle token refresh on 401
        if (error.response?.statusCode == 401) {
          final refreshToken = await _storageService.getRefreshToken();
          if (refreshToken != null) {
            try {
              final newToken = await _refreshToken(refreshToken);
              if (newToken != null) {
                // Retry original request with new token
                error.requestOptions.headers[ApiConstants.authorization] =
                    '${ApiConstants.bearer}$newToken';
                final response = await _dio.fetch(error.requestOptions);
                return handler.resolve(response);
              }
            } catch (e) {
              // Refresh failed, logout user
              await _storageService.clearAll();
            }
          }
        }

        return handler.next(error);
      },
    ));
  }

  Future<String?> _refreshToken(String refreshToken) async {
    try {
      final response = await _dio.post(
        ApiConstants.refreshToken,
        data: {'refresh_token': refreshToken},
      );
      final newAccessToken = response.data['data']['access_token'];
      await _storageService.setAccessToken(newAccessToken);
      return newAccessToken;
    } catch (e) {
      return null;
    }
  }

  // GET request
  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    return await _dio.get(path, queryParameters: queryParams);
  }

  // POST request
  Future<Response> post(String path, {Map<String, dynamic>? data}) async {
    return await _dio.post(path, data: data);
  }

  // PUT request
  Future<Response> put(String path, {Map<String, dynamic>? data}) async {
    return await _dio.put(path, data: data);
  }

  // DELETE request
  Future<Response> delete(String path) async {
    return await _dio.delete(path);
  }

  Dio get dio => _dio;
}
