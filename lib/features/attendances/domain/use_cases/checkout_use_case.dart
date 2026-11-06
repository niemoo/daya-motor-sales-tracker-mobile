import 'dart:io';

import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/domain/entities/checkout_entity.dart';
import 'package:mobile/features/attendances/domain/repositories/attendance_repository.dart';

class CheckoutParams {
  final String checkoutLatitude;
  final String checkoutLongitude;
  final String checkoutTime;
  final File checkoutPhoto;
  String? paymentMethod;

  CheckoutParams({
    required this.checkoutLatitude,
    required this.checkoutLongitude,
    required this.checkoutTime,
    required this.checkoutPhoto,
    this.paymentMethod,
  });
}

class CheckoutUseCase {
  final AttendanceRepository _repository;

  const CheckoutUseCase(AttendanceRepository repository)
    : _repository = repository;

  ResultFuture<CheckoutEntity> call(CheckoutParams params) =>
      _repository.checkout(
        checkoutLatitude: params.checkoutLatitude,
        checkoutLongitude: params.checkoutLongitude,
        checkoutTime: params.checkoutTime,
        checkoutPhoto: params.checkoutPhoto,
        paymentMethod: params.paymentMethod,
      );
}
