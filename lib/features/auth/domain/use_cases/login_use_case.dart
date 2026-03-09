import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/auth/domain/entities/login_entity.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';

class LoginParams {
  final String email;
  final String password;

  const LoginParams({required this.email, required this.password});
}

class LoginUseCase {
  final AuthRepository _repository;

  const LoginUseCase(AuthRepository repository) : _repository = repository;

  ResultFuture<LoginEntity> call(LoginParams params) =>
      _repository.login(email: params.email, password: params.password);
}
