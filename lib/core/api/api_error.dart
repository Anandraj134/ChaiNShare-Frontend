import 'package:dio/dio.dart';

class ApiError implements Exception {
  final String message;
  final int? statusCode;
  final String? code;

  const ApiError({
    required this.message,
    this.statusCode,
    this.code,
  });

  factory ApiError.fromDioError(DioException error) {
    final response = error.response;
    final status = response?.statusCode;

    String message;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'Connection timed out. Please check your network and try again.';
        break;
      case DioExceptionType.badCertificate:
      case DioExceptionType.connectionError:
        message = 'Network error. Please check your internet connection.';
        break;
      case DioExceptionType.badResponse:
        message = _messageFromBadResponse(response) ??
            'Server error (${status ?? 'unknown'}). Please try again.';
        break;
      case DioExceptionType.cancel:
        message = 'Request was cancelled.';
        break;
      case DioExceptionType.unknown:
      default:
        message = 'Something went wrong. Please try again.';
        break;
    }

    return ApiError(
      message: message,
      statusCode: status,
      code: response?.data is Map<String, dynamic>
          ? (response!.data as Map<String, dynamic>)['code'] as String?
          : null,
    );
  }

  static String? _messageFromBadResponse(Response<dynamic>? response) {
    if (response == null) return null;
    final data = response.data;
    if (data is Map<String, dynamic>) {
      if (data['message'] is String) return data['message'] as String;
      if (data['error'] is String) return data['error'] as String;
    }
    return null;
  }

  @override
  String toString() => message;
}
