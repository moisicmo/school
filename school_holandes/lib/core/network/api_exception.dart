import 'package:dio/dio.dart';
import 'package:school_holandes/core/constants/api_constants.dart';

enum ApiErrorType {
  network,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  rateLimited,
  server,
  unknown,
}

class ApiException implements Exception {
  const ApiException({
    required this.type,
    this.statusCode,
    this.code,
    this.details,
  });

  factory ApiException.fromDio(DioException error) {
    if (_isConnectionFailure(error.type)) {
      return const ApiException(type: ApiErrorType.network);
    }
    if (error.type == DioExceptionType.badResponse) {
      final response = error.response;
      return ApiException(
        type: _typeFor(response?.statusCode),
        statusCode: response?.statusCode,
        code: _readCode(response?.data),
        details: _readDetails(response?.data),
      );
    }
    return const ApiException(type: ApiErrorType.unknown);
  }

  final ApiErrorType type;
  final int? statusCode;
  final String? code;
  final Map<String, dynamic>? details;

  static bool _isConnectionFailure(DioExceptionType type) {
    return type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.connectionError;
  }

  static ApiErrorType _typeFor(int? statusCode) {
    switch (statusCode) {
      case ApiConstants.unauthorizedStatus:
        return ApiErrorType.unauthorized;
      case ApiConstants.forbiddenStatus:
        return ApiErrorType.forbidden;
      case ApiConstants.notFoundStatus:
        return ApiErrorType.notFound;
      case ApiConstants.conflictStatus:
        return ApiErrorType.conflict;
      case ApiConstants.tooManyRequestsStatus:
        return ApiErrorType.rateLimited;
      default:
        return ApiErrorType.server;
    }
  }

  static Map<String, dynamic>? _readDetails(Object? data) {
    return data is Map<String, dynamic> ? data : null;
  }

  static String? _readCode(Object? data) {
    if (data is Map<String, dynamic>) {
      final code = data[ApiConstants.errorCodeKey];
      if (code is String) return code;
    }
    return null;
  }
}
