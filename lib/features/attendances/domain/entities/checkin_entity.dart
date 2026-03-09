import 'package:equatable/equatable.dart';

class CheckinEntity extends Equatable {
  final bool success;
  final String message;
  final CheckinDataEntity data;

  const CheckinEntity({
    required this.success,
    required this.message,
    required this.data,
  });

  @override
  List<Object?> get props => [success, message, data];
}

class CheckinDataEntity extends Equatable {
  final int attendanceId;
  final String storeName;
  final String checkinTime;
  final String checkinPhotoUrl;
  final CheckinAttendanceStatus attendanceStatus;

  const CheckinDataEntity({
    required this.attendanceId,
    required this.storeName,
    required this.checkinTime,
    required this.checkinPhotoUrl,
    required this.attendanceStatus,
  });

  @override
  List<Object?> get props => [
    attendanceId,
    storeName,
    checkinTime,
    checkinPhotoUrl,
    attendanceStatus,
  ];
}

class CheckinAttendanceStatus extends Equatable {
  final bool canCheckin;
  final bool canCheckout;

  const CheckinAttendanceStatus({
    required this.canCheckin,
    required this.canCheckout,
  });

  @override
  List<Object?> get props => [canCheckin, canCheckout];
}
