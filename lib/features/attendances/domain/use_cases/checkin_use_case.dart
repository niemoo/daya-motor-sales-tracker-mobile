import 'dart:io';

import 'package:mobile/core/utils/typedefs.dart';
import 'package:mobile/features/attendances/domain/entities/checkin_entity.dart';
import 'package:mobile/features/attendances/domain/repositories/attendance_repository.dart';

class CheckinParams {
  final String checkinLatitude;
  final String checkinLongitude;
  final String checkinTime;
  final File checkinPhoto;
  int? generalStoreId;
  String? storeName;
  final String personInChargeName;
  final String personInChargePhone;

  CheckinParams({
    required this.checkinLatitude,
    required this.checkinLongitude,
    required this.checkinTime,
    required this.checkinPhoto,
    this.generalStoreId,
    this.storeName,
    required this.personInChargeName,
    required this.personInChargePhone,
  });
}

class CheckinUseCase {
  final AttendanceRepository _repository;

  const CheckinUseCase(AttendanceRepository repository)
    : _repository = repository;

  ResultFuture<CheckinEntity> call(CheckinParams params) => _repository.checkin(
    checkinLatitude: params.checkinLatitude,
    checkinLongitude: params.checkinLongitude,
    checkinTime: params.checkinTime,
    checkinPhoto: params.checkinPhoto,
    generalStoreId: params.generalStoreId,
    storeName: params.storeName,
    personInChargeName: params.personInChargeName,
    personInChargePhone: params.personInChargePhone,
  );
}
