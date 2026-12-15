import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/exceptions.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/storage/session_storage.dart';
import 'package:grocery_app/features/auth/data/datasource/auth_remote_data_source.dart';
import 'package:grocery_app/features/auth/data/model/session_model.dart';
import 'package:grocery_app/features/auth/data/model/user_model.dart';
import 'package:grocery_app/features/auth/domain/entities/auth_user.dart';
import 'package:grocery_app/features/auth/domain/repository/auth_repository.dart';

/// Joins the API calls and the device storage. It turns exceptions into
/// Failures, so the domain and the UI never see `ServerException`.
class AuthRepositoryImp implements AuthRepository {
  AuthRepositoryImp({
    required AuthRemoteDataSource remote,
    required SessionStorage storage,
  })  : _remote = remote,
        _storage = storage;

  final AuthRemoteDataSource _remote;
  final SessionStorage _storage;

  @override
  Future<Either<Failure, AuthUser>> login({
    required String email,
    required String password,
  }) {
    return _run(() => _remote.login(email: email, password: password));
  }

  @override
  Future<Either<Failure, AuthUser>> signup({
    required String email,
    required String password,
    String? fullName,
  }) {
    return _run(
      () => _remote.signUp(
        email: email,
        password: password,
        fullName: fullName,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      return await _guard(() async {
        await _remote.logout();
        return unit;
      });
    } finally {
      // Clear the device even when the server call fails.
      await _storage.clear();
    }
  }

  @override
  AuthUser? readCachedUser() {
    final cached = _storage.readUser();
    if (cached == null) return null;
    try {
      return UserModel.fromJson(cached).toEntity();
    } catch (_) {
      return null;
    }
  }

  /// Calls the API, saves the new session, and maps errors to Failures.
  Future<Either<Failure, AuthUser>> _run(
    Future<SessionModel> Function() call,
  ) {
    return _guard(() async {
      final session = await call();
      await _storage.save(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
        user: session.user.toJson(),
      );
      return session.user.toEntity();
    });
  }

  /// Runs one call and turns exceptions into Failures.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on ServerException catch (error) {
      return Left(ServerFailure(error.message, statusCode: error.statusCode));
    } on NetworkException catch (error) {
      return Left(NetworkFailure(error.message));
    } catch (_) {
      return const Left(
        ServerFailure('Something went wrong. Please try again.'),
      );
    }
  }
}
