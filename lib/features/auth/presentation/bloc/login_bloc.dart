import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:grocery_app/features/auth/presentation/bloc/login_event.dart';
import 'package:grocery_app/features/auth/presentation/bloc/login_state.dart';

/// Turns a login event into a new state. It holds no widget code.
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc(this._login) : super(const LoginState()) {
    on<LoginSubmitted>(_onSubmitted);
  }

  final LoginUsecase _login;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(const LoginState(status: LoginStatus.loading));

    final result = await _login(
      LoginParams(email: event.email, password: event.password),
    );

    result.fold(
      (failure) => emit(
        LoginState(status: LoginStatus.failure, message: failure.message),
      ),
      (user) => emit(
        LoginState(status: LoginStatus.success, user: user),
      ),
    );
  }
}
