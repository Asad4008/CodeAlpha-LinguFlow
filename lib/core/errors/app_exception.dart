/// Custom exception types for LinguaFlow data layer.
class AppException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const AppException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'AppException($statusCode): $message';
}

class NetworkException extends AppException {
  const NetworkException({required super.message, super.statusCode});
}

class AuthException extends AppException {
  const AuthException({required super.message, super.statusCode});
}

class TranslationException extends AppException {
  const TranslationException({required super.message, super.statusCode});
}

class DatabaseException extends AppException {
  const DatabaseException({required super.message});
}

class NoInternetException extends AppException {
  const NoInternetException()
      : super(message: 'No internet connection. Please check your network.');
}

class TimeoutException extends AppException {
  const TimeoutException()
      : super(message: 'Request timed out. Please try again.');
}
