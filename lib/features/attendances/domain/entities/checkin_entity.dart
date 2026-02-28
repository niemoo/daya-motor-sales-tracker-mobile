import 'package:equatable/equatable.dart';

class CheckinEntity extends Equatable {
  final String message;
  final CheckinDataEntity data;

  const CheckinEntity({required this.message, required this.data});

  @override
  List<Object?> get props => [message, data];
}

class CheckinDataEntity extends Equatable {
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
  final DateTime createdAt;
  final DateTime updatedAt;

  const CheckinDataEntity({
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
    required this.createdAt,
    required this.updatedAt,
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
    createdAt,
    updatedAt,
  ];
}
