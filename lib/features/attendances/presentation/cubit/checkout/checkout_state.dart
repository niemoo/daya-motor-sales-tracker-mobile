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
  final CheckoutEntity data;

  const CheckoutSuccess(this.data);

  @override
  List<Object?> get props => [data];
}

class CheckoutFailure extends CheckoutState {
  final String message;

  const CheckoutFailure(this.message);

  @override
  List<Object?> get props => [message];
}
