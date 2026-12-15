import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_app/features/auth/domain/usecases/signup_usecase.dart';
import 'package:grocery_app/features/auth/presentation/bloc/signup_event.dart';
import 'package:grocery_app/features/auth/presentation/bloc/signup_state.dart';

/// Turns a signup event into a new state. It holds no widget code.
class SignupBloc extends Bloc<SignupEvent, SignupState> {
  SignupBloc(this._signup) : super(const SignupState()) {
    on<SignupSubmitted>(_onSubmitted);
  }

  final SignupUsecase _signup;

  Future<void> _onSubmitted(
    SignupSubmitted event,
    Emitter<SignupState> emit,
  ) async {
    emit(const SignupState(status: SignupStatus.loading));

    final result = await _signup(
      SignupParams(
        email: event.email,
        password: event.password,
        fullName: event.fullName,
      ),
    );

    result.fold(
      (failure) => emit(
        SignupState(status: SignupStatus.failure, message: failure.message),
      ),
      (user) => emit(
        SignupState(status: SignupStatus.success, user: user),
      ),
    );
  }
}
