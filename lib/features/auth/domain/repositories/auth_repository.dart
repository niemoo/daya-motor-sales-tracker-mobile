import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/auth/domain/entities/login_entity.dart';

abstract class AuthRepository {
  ResultFuture<LoginEntity> login({
    required String email,
    required String password,
  });
}
