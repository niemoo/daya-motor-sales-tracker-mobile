import 'package:equatable/equatable.dart';

class AttendanceHistoryEntity extends Equatable {
  final bool success;
  final AttendanceHistoryDataEntity data;

  const AttendanceHistoryEntity({required this.success, required this.data});

  @override
  List<Object?> get props => [success, data];
}

class AttendanceHistoryDataEntity extends Equatable {
  final bool canCheckin;
  final AttendanceHistoryOnGoingEntity? ongoing;
  final String date;
  final String dateLabel;
  final int totalVisits;
  final int completedVisits;
  final int ongoingVisits;
  final List<AttendanceItemEntity> attendances;

  const AttendanceHistoryDataEntity({
    required this.canCheckin,
    this.ongoing,
    required this.date,
    required this.dateLabel,
    required this.totalVisits,
    required this.completedVisits,
    required this.ongoingVisits,
    required this.attendances,
  });

  @override
  List<Object?> get props => [
    canCheckin,
    ongoing,
    date,
    dateLabel,
    totalVisits,
    completedVisits,
    ongoingVisits,
    attendances,
  ];
}

class AttendanceHistoryOnGoingEntity extends Equatable {
  final int attendanceId;
  final String storeName;
  final String checkinTimeFull;

  const AttendanceHistoryOnGoingEntity({
    required this.attendanceId,
    required this.storeName,
    required this.checkinTimeFull,
  });

  @override
  List<Object?> get props => [attendanceId, storeName, checkinTimeFull];
}

class AttendanceItemEntity extends Equatable {
  final int attendanceId;
  final String storeName;
  final String personInChargeName;
  final String personInChargePhone;
  final String checkinTime;
  final String checkinTimeFull;
  final String? checkoutTime;
  final String? checkoutTimeFull;
  final int? workDurationMinutes;
  final String? workDurationLabel;
  final String status;
  final String checkinPhotoUrl;
  final String? checkoutPhotoUrl;
  final String checkinLatitude;
  final String checkinLongitude;
  final String? checkoutLatitude;
  final String? checkoutLongitude;
  final bool isAutoCheckout;

  const AttendanceItemEntity({
    required this.attendanceId,
    required this.storeName,
    required this.personInChargeName,
    required this.personInChargePhone,
    required this.checkinTime,
    required this.checkinTimeFull,
    this.checkoutTime,
    this.checkoutTimeFull,
    this.workDurationMinutes,
    this.workDurationLabel,
    required this.status,
    required this.checkinPhotoUrl,
    this.checkoutPhotoUrl,
    required this.checkinLatitude,
    required this.checkinLongitude,
    this.checkoutLatitude,
    this.checkoutLongitude,
    required this.isAutoCheckout,
  });

  @override
  List<Object?> get props => [
    attendanceId,
    storeName,
    personInChargeName,
    personInChargePhone,
    checkinTime,
    checkinTimeFull,
    checkoutTime,
    checkoutTimeFull,
    workDurationMinutes,
    workDurationLabel,
    status,
    checkinPhotoUrl,
    checkoutPhotoUrl,
    checkinLatitude,
    checkinLongitude,
    checkoutLatitude,
    checkoutLongitude,
    isAutoCheckout,
  ];
}
