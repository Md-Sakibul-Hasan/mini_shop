import 'package:dio/dio.dart';

enum ApiErrorType {
  connectionTimeout,
  sendTimeout,
  receiveTimeout,
  transformTimeout,
  connectionError,
  badCertificate,
  badResponse,
  cancel,
  unknown,
}

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.type = ApiErrorType.unknown,
    this.statusCode,
  });

  final String message;
  final ApiErrorType type;
  final int? statusCode;

  factory ApiException.fromDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException(
          'Connection timeout.',
          type: ApiErrorType.connectionTimeout,
        );
      case DioExceptionType.sendTimeout:
        return const ApiException(
          'Send timeout.',
          type: ApiErrorType.sendTimeout,
        );
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          'Receive timeout.',
          type: ApiErrorType.receiveTimeout,
        );
      case DioExceptionType.transformTimeout:
        return const ApiException(
          'Response processing timeout.',
          type: ApiErrorType.transformTimeout,
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          'No internet connection.',
          type: ApiErrorType.connectionError,
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          'Invalid security certificate.',
          type: ApiErrorType.badCertificate,
        );
      case DioExceptionType.badResponse:
        final statusCode = exception.response?.statusCode;
        final statusMessage = exception.response?.statusMessage;
        return ApiException(
          statusMessage?.isNotEmpty == true
              ? statusMessage!
              : 'Request failed with status $statusCode.',
          type: ApiErrorType.badResponse,
          statusCode: statusCode,
        );
      case DioExceptionType.cancel:
        return const ApiException(
          'Request was cancelled.',
          type: ApiErrorType.cancel,
        );
      case DioExceptionType.unknown:
        return ApiException(
          exception.message ?? 'Unexpected error occurred.',
          type: ApiErrorType.unknown,
        );
    }
  }

  @override
  String toString() => 'ApiException($type, $statusCode): $message';
}
