import 'package:equatable/equatable.dart';
import 'package:mobile/features/attendances/domain/entities/checkout_entity.dart';

sealed class CheckoutState extends Equatable {
  const CheckoutState();

  @override
  List<Object?> get props => [];
}

class CheckoutInitial extends CheckoutState {
  const CheckoutInitial();
}

class CheckoutLoading extends CheckoutState {
  const CheckoutLoading();
}

class CheckoutSuccess extends CheckoutState {
  final CheckoutDataEntity message;

  const CheckoutSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class CheckoutFailure extends CheckoutState {
  final String message;

  const CheckoutFailure(this.message);

  @override
  List<Object?> get props => [message];
}
