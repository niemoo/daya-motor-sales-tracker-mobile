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
  final int generalStoreId;
  final bool isNewStore;
  final String checkinTime;
  final String checkinPhotoUrl;

  const CheckinDataEntity({
    required this.attendanceId,
    required this.storeName,
    required this.generalStoreId,
    required this.isNewStore,
    required this.checkinTime,
    required this.checkinPhotoUrl,
  });

  @override
  List<Object?> get props => [
    attendanceId,
    storeName,
    generalStoreId,
    isNewStore,
    checkinTime,
    checkinPhotoUrl,
  ];
}
