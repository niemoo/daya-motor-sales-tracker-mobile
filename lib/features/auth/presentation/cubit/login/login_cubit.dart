import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/auth/domain/use_cases/login_use_case.dart';
import 'package:mobile/features/auth/presentation/cubit/login/login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final LoginUseCase _useCase;

  LoginCubit(this._useCase) : super(const LoginInitial());

  Future<void> login({required String email, required String password}) async {
    emit(const LoginLoading());

    final result = await _useCase(
      LoginParams(email: email, password: password),
    );

    result.fold(
      (failure) => emit(LoginFailure(failure.message)),
      (user) => emit(LoginSuccess(user)),
    );
  }

  void reset() => emit(const LoginInitial());
}
