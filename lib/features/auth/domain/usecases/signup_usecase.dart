import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/auth/domain/entities/auth_user.dart';
import 'package:grocery_app/features/auth/domain/repository/auth_repository.dart';

class SignupUsecase implements UseCase<AuthUser, SignupParams> {
  final AuthRepository authRepository;

  SignupUsecase(this.authRepository);

  @override
  Future<Either<Failure, AuthUser>> call(SignupParams params) async {
    final email = params.email.trim().toLowerCase();
    final fullName = params.fullName?.trim();

    if (email.isEmpty) {
      return const Left(ValidationFailure('Enter your email'));
    }
    if (!email.contains('@') || !email.contains('.')) {
      return const Left(ValidationFailure('Enter a valid email'));
    }
    if (params.password.isEmpty) {
      return const Left(ValidationFailure('Enter a password'));
    }
    if (params.password.length < 6) {
      return const Left(ValidationFailure('Password is at least 6 characters'));
    }

    return authRepository.signup(
      email: email,
      password: params.password,
      fullName: (fullName == null || fullName.isEmpty) ? null : fullName,
    );
  }
}

class SignupParams {
  final String email;
  final String password;
  final String? fullName;

  const SignupParams({
    required this.email,
    required this.password,
    this.fullName,
  });
}
