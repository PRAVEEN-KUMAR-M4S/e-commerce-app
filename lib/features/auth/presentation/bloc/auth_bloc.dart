import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_app/core/storage/session_storage.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/auth/domain/usecases/cached_user_usecase.dart';
import 'package:grocery_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_state.dart';

/// Holds the session for the whole app. Login and signup write the session
/// through the repository. This BLoC reads it and signs the user out.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required CachedUserUsecase cachedUser,
    required LogoutUsecase logout,
    required SessionStorage storage,
  })  : _cachedUser = cachedUser,
        _logout = logout,
        _storage = storage,
        super(_readState(cachedUser, storage)) {
    on<AuthSessionRefreshed>(_onSessionRefreshed);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final CachedUserUsecase _cachedUser;
  final LogoutUsecase _logout;
  final SessionStorage _storage;

  /// The saved session, read before the first screen is built.
  static AuthState _readState(
    CachedUserUsecase cachedUser,
    SessionStorage storage,
  ) {
    final user = cachedUser();
    return AuthState(
      status: user == null
          ? AuthStatus.unauthenticated
          : AuthStatus.authenticated,
      user: user,
      accessToken: storage.accessToken,
    );
  }

  void _onSessionRefreshed(
    AuthSessionRefreshed event,
    Emitter<AuthState> emit,
  ) {
    emit(_readState(_cachedUser, _storage));
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_storage.isLoggedIn) {
      // The repository clears the local session even if the server is offline.
      await _logout(const NoParams());
    } else {
      await _storage.clear();
    }
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
