import 'package:equatable/equatable.dart';

class CheckoutEntity extends Equatable {
  final String success;
  final String message;
  final CheckoutDataEntity data;

  const CheckoutEntity({
    required this.success,
    required this.message,
    required this.data,
  });

  @override
  List<Object?> get props => [success, message, data];
}

class CheckoutDataEntity extends Equatable {
  final int attendanceId;
  final String storeName;
  final String checkinTime;
  final String checkoutTime;
  final int workDurationMinutes;
  final String workDurationLabel;
  final String checkoutPhotoUrl;
  final CheckoutAttendanceStatus attendanceStatus;

  const CheckoutDataEntity({
    required this.attendanceId,
    required this.storeName,
    required this.checkinTime,
    required this.checkoutTime,
    required this.workDurationMinutes,
    required this.workDurationLabel,
    required this.checkoutPhotoUrl,
    required this.attendanceStatus,
  });

  @override
  List<Object?> get props => [
    attendanceId,
    storeName,
    checkinTime,
    checkoutTime,
    workDurationMinutes,
    workDurationLabel,
    checkoutPhotoUrl,
    attendanceStatus,
  ];
}

class CheckoutAttendanceStatus extends Equatable {
  final bool canCheckin;
  final bool canCheckout;

  const CheckoutAttendanceStatus({
    required this.canCheckin,
    required this.canCheckout,
  });

  @override
  List<Object?> get props => [canCheckin, canCheckout];
}
