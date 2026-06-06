import 'package:equatable/equatable.dart';

/// Represents a domain-level failure.
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// Network/API failures.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Authentication failures.
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Translation API failures.
class TranslationFailure extends Failure {
  const TranslationFailure(super.message);
}

/// Firestore / database failures.
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

/// Input validation failures.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Unknown / unexpected failures.
class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}

/// Server-side failures (4xx, 5xx).
class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure(super.message, {this.statusCode});

  @override
  List<Object> get props => [message, statusCode ?? 0];
}

/// No internet connection.
class NoInternetFailure extends Failure {
  const NoInternetFailure() : super('No internet connection. Please check your network.');
}
