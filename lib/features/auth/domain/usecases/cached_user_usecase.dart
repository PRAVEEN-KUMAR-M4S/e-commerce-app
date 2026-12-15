import 'package:grocery_app/features/auth/domain/entities/auth_user.dart';
import 'package:grocery_app/features/auth/domain/repository/auth_repository.dart';

/// Reads the user from the device. No API call is made.
class CachedUserUsecase {
  CachedUserUsecase(this._repository);

  final AuthRepository _repository;

  AuthUser? call() => _repository.readCachedUser();
}
