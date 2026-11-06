import 'package:mobile/features/auth/domain/entities/login_entity.dart';

abstract interface class UserStorage {
  Future<void> saveUser(LoginUserEntity user);
  Future<LoginUserEntity?> getUser();
  Future<void> clearUser();
}
