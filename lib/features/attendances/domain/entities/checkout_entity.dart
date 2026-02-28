import 'package:equatable/equatable.dart';

class CheckoutEntity extends Equatable {
  final String message;
  final CheckoutDataEntity data;

  const CheckoutEntity({required this.message, required this.data});

  @override
  List<Object?> get props => [message, data];
}

class CheckoutDataEntity extends Equatable {
  final int id;
  final int userId;
  final DateTime attendanceDate;
  final DateTime checkinTime;
  final String checkinLatitude;
  final String checkinLongitude;
  final String checkinPhoto;
  final String storeName;
  final String personInChargeName;
  final String personInChargePhone;

  final DateTime checkoutTime;
  final String checkoutLatitude;
  final String checkoutLongitude;
  final String checkoutPhoto;
  final double workDurationMinutes;

  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const CheckoutDataEntity({
    required this.id,
    required this.userId,
    required this.attendanceDate,
    required this.checkinTime,
    required this.checkinLatitude,
    required this.checkinLongitude,
    required this.checkinPhoto,
    required this.storeName,
    required this.personInChargeName,
    required this.personInChargePhone,
    required this.checkoutTime,
    required this.checkoutLatitude,
    required this.checkoutLongitude,
    required this.checkoutPhoto,
    required this.workDurationMinutes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  List<Object?> get props => [
    id,
    userId,
    attendanceDate,
    checkinTime,
    checkinLatitude,
    checkinLongitude,
    checkinPhoto,
    storeName,
    personInChargeName,
    personInChargePhone,
    checkoutTime,
    checkoutLatitude,
    checkoutLongitude,
    checkoutPhoto,
    workDurationMinutes,
    createdAt,
    updatedAt,
    deletedAt,
  ];
}
