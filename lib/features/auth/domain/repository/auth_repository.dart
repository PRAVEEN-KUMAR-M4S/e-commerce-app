import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/features/auth/domain/entities/auth_user.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, AuthUser>> login(
      {required String email, required String password});

  Future<Either<Failure, AuthUser>> signup({
    required String email,
    required String password,
    String? fullName,
  });

  Future<Either<Failure, Unit>> logout();

  /// The user saved at login. Returns null when no user is saved.
  AuthUser? readCachedUser();
}
