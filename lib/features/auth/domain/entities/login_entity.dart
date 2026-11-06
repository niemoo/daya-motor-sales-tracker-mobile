import 'package:equatable/equatable.dart';

class LoginEntity extends Equatable {
  final bool success;
  final String message;
  final LoginDataEntity data;

  const LoginEntity({
    required this.success,
    required this.message,
    required this.data,
  });

  @override
  List<Object?> get props => [success, message, data];
}

class LoginDataEntity extends Equatable {
  final LoginUserEntity user;
  final String token;

  const LoginDataEntity({required this.user, required this.token});

  @override
  List<Object?> get props => [user, token];
}

class LoginUserEntity extends Equatable {
  final int id;
  final String name;
  final String email;
  final String role;

  const LoginUserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  @override
  List<Object?> get props => [id, name, email, role];
}
