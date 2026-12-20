import '../network/api_exception.dart';

bool isOfflineError(Object error) {
  return error is ApiException && error.type == ApiErrorType.connectionError;
}

String userFriendlyErrorMessage(Object error) {
  if (error is! ApiException) {
    return 'Something went wrong. Please try again.';
  }

  return switch (error.type) {
    ApiErrorType.connectionError =>
      'No internet connection. Please check your network and try again.',
    ApiErrorType.connectionTimeout ||
    ApiErrorType.sendTimeout ||
    ApiErrorType.receiveTimeout ||
    ApiErrorType.transformTimeout =>
      'The request took too long. Please try again.',
    ApiErrorType.badCertificate =>
      'A secure connection could not be established. Please try again.',
    ApiErrorType.cancel => 'The request was cancelled. Please try again.',
    ApiErrorType.badResponse => _badResponseMessage(error.statusCode),
    ApiErrorType.unknown => 'Something went wrong. Please try again.',
  };
}

String _badResponseMessage(int? statusCode) {
  if (statusCode == 404) {
    return 'The requested item could not be found.';
  }
  if (statusCode == 401 || statusCode == 403) {
    return 'You are not allowed to perform this action.';
  }
  if (statusCode != null && statusCode >= 500) {
    return 'The server is unavailable right now. Please try again later.';
  }
  return 'We could not complete your request. Please try again.';
}
