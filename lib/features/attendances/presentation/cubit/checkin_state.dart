import 'package:equatable/equatable.dart';
import 'package:mobile/features/attendances/domain/entities/checkin_entity.dart';

sealed class CheckinState extends Equatable {
  const CheckinState();

  @override
  List<Object?> get props => [];
}

class CheckinInitial extends CheckinState {
  const CheckinInitial();
}

class CheckinLoading extends CheckinState {
  const CheckinLoading();
}

class CheckinSuccess extends CheckinState {
  final CheckinDataEntity message;

  const CheckinSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class CheckinFailure extends CheckinState {
  final String message;

  const CheckinFailure(this.message);

  @override
  List<Object?> get props => [message];
}
