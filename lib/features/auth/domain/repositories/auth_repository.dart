import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/user_entity.dart';

/// Abstract auth repository contract.
abstract class AuthRepository {
  /// Returns the currently signed-in user or null.
  Future<UserEntity?> getCurrentUser();

  /// Sign in with email and password.
  Future<Either<Failure, UserEntity>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Register a new user with email and password.
  Future<Either<Failure, UserEntity>> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  /// Sign in with Google OAuth.
  Future<Either<Failure, UserEntity>> signInWithGoogle();

  /// Send a password reset email.
  Future<Either<Failure, void>> sendPasswordResetEmail(String email);

  /// Sign out the current user.
  Future<Either<Failure, void>> signOut();

  /// Stream of auth state changes.
  Stream<UserEntity?> get authStateChanges;
}
