import 'package:equatable/equatable.dart';

class CheckoutEntity extends Equatable {
  final bool success;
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

  const CheckoutDataEntity({
    required this.attendanceId,
    required this.storeName,
    required this.checkinTime,
    required this.checkoutTime,
    required this.workDurationMinutes,
    required this.workDurationLabel,
    required this.checkoutPhotoUrl,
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
  ];
}
