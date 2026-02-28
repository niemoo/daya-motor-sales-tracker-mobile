import 'package:equatable/equatable.dart';

class LoginEntity extends Equatable {
  final String message;
  final String token;
  final UserEntity user;

  const LoginEntity({
    required this.message,
    required this.token,
    required this.user,
  });

  @override
  List<Object?> get props => [message, token, user];
}

class UserEntity extends Equatable {
  final int id;
  final String email;

  const UserEntity({required this.id, required this.email});

  @override
  List<Object?> get props => [id, email];
}
