import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/auth/domain/entities/auth_user.dart';
import 'package:grocery_app/features/auth/domain/repository/auth_repository.dart';

class LoginUsecase implements UseCase<AuthUser, LoginParams> {
  final AuthRepository authRepository;

  LoginUsecase(this.authRepository);

  @override
  Future<Either<Failure, AuthUser>> call(LoginParams params) async {
    final email = params.email.trim().toLowerCase();

    if (email.isEmpty) {
      return const Left(ValidationFailure('Enter your email'));
    }
    if (!email.contains('@') || !email.contains('.')) {
      return const Left(ValidationFailure('Enter a valid email'));
    }
    if (params.password.isEmpty) {
      return const Left(ValidationFailure('Enter your password'));
    }
    if (params.password.length < 6) {
      return const Left(ValidationFailure('Password is at least 6 characters'));
    }

    return authRepository.login(email: email, password: params.password);
  }
}

class LoginParams {
  final String email;
  final String password;

  const LoginParams({required this.email, required this.password});
}
