import 'package:dio/dio.dart';

import 'api_error.dart';

class ApiClient {
  ApiClient({
    required this.baseUrl,
    required this.jwtProvider,
    Dio? dio,
  }) : _dio = dio ?? Dio(_defaultOptions(baseUrl));

  final Dio _dio;
  final String baseUrl;
  final String? Function() jwtProvider;

  static BaseOptions _defaultOptions(String baseUrl) {
    return BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      responseType: ResponseType.json,
    );
  }

  Map<String, String> _headers() {
    final jwt = jwtProvider();
    return {
      'Content-Type': 'application/json',
      if (jwt != null) 'Authorization': 'Bearer $jwt',
    };
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: Options(headers: _headers()),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        options: Options(headers: _headers()),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioError(e);
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        options: Options(headers: _headers()),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioError(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        options: Options(headers: _headers()),
      );
    } on DioException catch (e) {
      throw ApiError.fromDioError(e);
    }
  }
}
