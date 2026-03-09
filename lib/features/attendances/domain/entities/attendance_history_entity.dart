import 'package:equatable/equatable.dart';

class AttendanceHistoryEntity extends Equatable {
  final bool success;
  final AttendanceHistoryDataEntity data;

  const AttendanceHistoryEntity({required this.success, required this.data});

  @override
  List<Object?> get props => [success, data];
}

class AttendanceHistoryDataEntity extends Equatable {
  final String date;
  final String dateLabel;
  final int totalVisits;
  final int completedVisits;
  final int ongoingVisits;
  final List<AttendanceItemEntity> attendances;

  const AttendanceHistoryDataEntity({
    required this.date,
    required this.dateLabel,
    required this.totalVisits,
    required this.completedVisits,
    required this.ongoingVisits,
    required this.attendances,
  });

  @override
  List<Object?> get props => [
    date,
    dateLabel,
    totalVisits,
    completedVisits,
    ongoingVisits,
    attendances,
  ];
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
  final int workDurationMinutes;
  final String workDurationLabel;
  final String status;
  final String checkinPhotoUrl;
  final String? checkoutPhotoUrl;
  final String checkinLatitude;
  final String checkinLongitude;
  final String? checkoutLatitude;
  final String? checkoutLongitude;

  const AttendanceItemEntity({
    required this.attendanceId,
    required this.storeName,
    required this.personInChargeName,
    required this.personInChargePhone,
    required this.checkinTime,
    required this.checkinTimeFull,
    this.checkoutTime,
    this.checkoutTimeFull,
    required this.workDurationMinutes,
    required this.workDurationLabel,
    required this.status,
    required this.checkinPhotoUrl,
    this.checkoutPhotoUrl,
    required this.checkinLatitude,
    required this.checkinLongitude,
    this.checkoutLatitude,
    this.checkoutLongitude,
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
  ];
}
