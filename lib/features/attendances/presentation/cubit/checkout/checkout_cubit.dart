import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/attendances/domain/use_cases/checkout_use_case.dart';
import 'package:mobile/features/attendances/presentation/cubit/checkout/checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  final CheckoutUseCase _useCase;

  CheckoutCubit(this._useCase) : super(const CheckoutInitial());

  Future<void> checkout({
    required String checkoutLatitude,
    required String checkoutLongitude,
    required String checkoutTime,
    required File checkoutPhoto,
    String? paymentMethod,
  }) async {
    emit(const CheckoutLoading());

    final result = await _useCase(
      CheckoutParams(
        checkoutLatitude: checkoutLatitude,
        checkoutLongitude: checkoutLongitude,
        checkoutTime: checkoutTime,
        checkoutPhoto: checkoutPhoto,
        paymentMethod: paymentMethod,
      ),
    );

    result.fold(
      (failure) => emit(CheckoutFailure(failure.message)),
      (data) => emit(CheckoutSuccess(data)),
    );
  }
}
