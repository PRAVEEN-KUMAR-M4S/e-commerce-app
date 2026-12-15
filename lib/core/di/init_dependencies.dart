import 'package:get_it/get_it.dart';
import 'package:get_storage/get_storage.dart';
import 'package:grocery_app/core/storage/session_storage.dart';
import 'package:grocery_app/features/auth/data/datasource/auth_remote_data_source.dart';
import 'package:grocery_app/features/auth/data/repositories/auth_repository_imp.dart';
import 'package:grocery_app/features/auth/domain/repository/auth_repository.dart';
import 'package:grocery_app/features/auth/domain/usecases/cached_user_usecase.dart';
import 'package:grocery_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:grocery_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:grocery_app/features/auth/domain/usecases/signup_usecase.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grocery_app/features/auth/presentation/bloc/login_bloc.dart';
import 'package:grocery_app/features/auth/presentation/bloc/signup_bloc.dart';

/// The one box that holds every object the app shares.
final serviceLocator = GetIt.instance;

/// Builds the app objects. Call it in main() after GetStorage.init().
void initDependencies() {
  _initCore();
  _initAuth();
}

/// Objects that every feature can use.
void _initCore() {
  serviceLocator
    ..registerLazySingleton<GetStorage>(() => GetStorage())
    ..registerLazySingleton<SessionStorage>(
      () => SessionStorage(storage: serviceLocator()),
    );
}

void _initAuth() {
  serviceLocator
    // Data source
    ..registerFactory<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(),
    )
    // Repository
    ..registerFactory<AuthRepository>(
      () => AuthRepositoryImp(
        remote: serviceLocator(),
        storage: serviceLocator(),
      ),
    )
    // Use cases
    ..registerFactory(() => LoginUsecase(serviceLocator()))
    ..registerFactory(() => SignupUsecase(serviceLocator()))
    ..registerFactory(() => LogoutUsecase(serviceLocator()))
    ..registerFactory(() => CachedUserUsecase(serviceLocator()))
    // The app session. One object for all screens.
    ..registerLazySingleton<AuthBloc>(
      () => AuthBloc(
        cachedUser: serviceLocator(),
        logout: serviceLocator(),
        storage: serviceLocator(),
      ),
    )
    // Screen BLoCs (one for each screen)
    ..registerFactory(() => LoginBloc(serviceLocator()))
    ..registerFactory(() => SignupBloc(serviceLocator()));
}
