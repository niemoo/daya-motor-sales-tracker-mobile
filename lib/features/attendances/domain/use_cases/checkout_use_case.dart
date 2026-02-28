import 'dart:io';

import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/domain/entities/checkout_entity.dart';
import 'package:mobile/features/attendances/domain/repositories/attendance_repository.dart';

class CheckoutParams {
  final String checkoutLatitude;
  final String checkoutLongitude;
  final DateTime checkoutTime;
  final File checkoutPhoto;

  CheckoutParams({
    required this.checkoutLatitude,
    required this.checkoutLongitude,
    required this.checkoutTime,
    required this.checkoutPhoto,
  });
}

class CheckoutUseCase {
  final AttendanceRepository _repository;

  const CheckoutUseCase(AttendanceRepository repository)
    : _repository = repository;

  ResultFuture<CheckoutDataEntity> call(CheckoutParams params) =>
      _repository.checkout(
        checkoutLatitude: params.checkoutLatitude,
        checkoutLongitude: params.checkoutLongitude,
        checkoutTime: params.checkoutTime.toIso8601String(),
        checkoutPhoto: params.checkoutPhoto,
      );
}
