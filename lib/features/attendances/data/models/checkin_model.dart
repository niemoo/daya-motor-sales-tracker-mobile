import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/attendances/domain/entities/checkin_entity.dart';

part 'checkin_model.g.dart';

@JsonSerializable()
class CheckinModel {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'data')
  final CheckinDataModel data;

  const CheckinModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory CheckinModel.fromJson(Map<String, dynamic> json) =>
      _$CheckinModelFromJson(json);

  Map<String, dynamic> toJson() => _$CheckinModelToJson(this);

  CheckinEntity toEntity() {
    return CheckinEntity(
      success: success,
      message: message,
      data: data.toEntity(),
    );
  }
}

@JsonSerializable()
class CheckinDataModel {
  @JsonKey(name: 'attendance_id')
  final int attendanceId;

  @JsonKey(name: 'store_name')
  final String storeName;

  @JsonKey(name: 'checkin_time')
  final String checkinTime;

  @JsonKey(name: 'checkin_photo_url')
  final String checkinPhotoUrl;

  @JsonKey(name: 'attendance_status')
  final CheckinAttendanceStatusModel attendanceStatus;

  const CheckinDataModel({
    required this.attendanceId,
    required this.storeName,
    required this.checkinTime,
    required this.checkinPhotoUrl,
    required this.attendanceStatus,
  });

  factory CheckinDataModel.fromJson(Map<String, dynamic> json) =>
      _$CheckinDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$CheckinDataModelToJson(this);

  CheckinDataEntity toEntity() {
    return CheckinDataEntity(
      attendanceId: attendanceId,
      storeName: storeName,
      checkinTime: checkinTime,
      checkinPhotoUrl: checkinPhotoUrl,
      attendanceStatus: attendanceStatus.toEntity(),
    );
  }
}

@JsonSerializable()
class CheckinAttendanceStatusModel {
  @JsonKey(name: 'can_checkin')
  final bool canCheckin;

  @JsonKey(name: 'can_checkout')
  final bool canCheckout;

  const CheckinAttendanceStatusModel({
    required this.canCheckin,
    required this.canCheckout,
  });

  factory CheckinAttendanceStatusModel.fromJson(Map<String, dynamic> json) =>
      _$CheckinAttendanceStatusModelFromJson(json);

  Map<String, dynamic> toJson() => _$CheckinAttendanceStatusModelToJson(this);

  CheckinAttendanceStatus toEntity() {
    return CheckinAttendanceStatus(
      canCheckin: canCheckin,
      canCheckout: canCheckout,
    );
  }
}
