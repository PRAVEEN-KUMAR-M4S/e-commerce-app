import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/auth/domain/repository/auth_repository.dart';

class LogoutUsecase implements UseCase<Unit, NoParams> {
  final AuthRepository authRepository;

  LogoutUsecase(this.authRepository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    return authRepository.logout();
  }
}
