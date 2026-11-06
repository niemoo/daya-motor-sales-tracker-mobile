import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/local/token_storage.dart';
import 'package:mobile/core/local/user_storage.dart';
import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/auth/data/data_sources/auth_data_source.dart';
import 'package:mobile/features/auth/domain/entities/login_entity.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource _dataSource;
  final TokenStorage _tokenStorage;
  final UserStorage _userStorage;

  AuthRepositoryImpl({
    required AuthDataSource dataSource,
    required TokenStorage tokenStorage,
    required UserStorage userStorage,
  }) : _dataSource = dataSource,
       _tokenStorage = tokenStorage,
       _userStorage = userStorage;

  @override
  ResultFuture<LoginEntity> login({
    required String email,
    required String password,
  }) async {
    final result = await _dataSource.login(email: email, password: password);

    return result.fold((failure) => left(failure), (loginModel) async {
      await Future.wait([
        _tokenStorage.saveToken(loginModel.data.token),
        _userStorage.saveUser(loginModel.data.user.toEntity()),
      ]);
      return right(loginModel.toEntity());
    });
  }
}
