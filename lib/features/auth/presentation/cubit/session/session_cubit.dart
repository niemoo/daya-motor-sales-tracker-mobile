import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/local/token_storage.dart';
import 'package:mobile/core/local/user_storage.dart';
import 'package:mobile/features/auth/presentation/cubit/session/session_state.dart';

class SessionCubit extends Cubit<SessionState> {
  final UserStorage _userStorage;
  final TokenStorage _tokenStorage;

  SessionCubit(this._userStorage, this._tokenStorage)
    : super(const SessionInitial());

  Future<void> loadSession() async {
    final user = await _userStorage.getUser();
    if (user != null) {
      emit(SessionLoaded(user));
    } else {
      emit(const SessionEmpty());
    }
  }

  Future<void> clearSession() async {
    await clearStorageOnly();
    emit(const SessionEmpty());
  }

  Future<void> clearStorageOnly() async {
    await Future.wait([_userStorage.clearUser(), _tokenStorage.clearToken()]);
  }
}
