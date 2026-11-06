import 'package:equatable/equatable.dart';
import 'package:mobile/features/auth/domain/entities/login_entity.dart';

abstract class SessionState extends Equatable{
  const SessionState();

  @override
  List<Object?> get props => [];
}

class SessionInitial extends SessionState {
  const SessionInitial();
}

class SessionLoaded extends SessionState {
  final LoginUserEntity user;
  const SessionLoaded(this.user);

  @override
  List<Object?> get props => [user];
}

class SessionEmpty extends SessionState {
  const SessionEmpty();
}
