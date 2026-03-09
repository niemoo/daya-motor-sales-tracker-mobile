import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/attendances/domain/entities/checkout_entity.dart';

part 'checkout_model.g.dart';

@JsonSerializable()
class CheckoutModel {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'data')
  final CheckoutDataModel data;

  const CheckoutModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory CheckoutModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutModelFromJson(json);

  Map<String, dynamic> toJson() => _$CheckoutModelToJson(this);

  CheckoutEntity toEntity() {
    return CheckoutEntity(
      success: success.toString(),
      message: message,
      data: data.toEntity(),
    );
  }
}

@JsonSerializable()
class CheckoutDataModel {
  @JsonKey(name: 'attendance_id')
  final int attendanceId;

  @JsonKey(name: 'store_name')
  final String storeName;

  @JsonKey(name: 'checkin_time')
  final String checkinTime;

  @JsonKey(name: 'checkout_time')
  final String checkoutTime;

  @JsonKey(name: 'work_duration_minutes')
  final int workDurationMinutes;

  @JsonKey(name: 'work_duration_label')
  final String workDurationLabel;

  @JsonKey(name: 'checkout_photo_url')
  final String checkoutPhotoUrl;

  @JsonKey(name: 'attendance_status')
  final CheckoutAttendanceStatusModel attendanceStatus;

  const CheckoutDataModel({
    required this.attendanceId,
    required this.storeName,
    required this.checkinTime,
    required this.checkoutTime,
    required this.workDurationMinutes,
    required this.workDurationLabel,
    required this.checkoutPhotoUrl,
    required this.attendanceStatus,
  });

  factory CheckoutDataModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$CheckoutDataModelToJson(this);

  CheckoutDataEntity toEntity() {
    return CheckoutDataEntity(
      attendanceId: attendanceId,
      storeName: storeName,
      checkinTime: checkinTime,
      checkoutTime: checkoutTime,
      workDurationMinutes: workDurationMinutes,
      workDurationLabel: workDurationLabel,
      checkoutPhotoUrl: checkoutPhotoUrl,
      attendanceStatus: attendanceStatus.toEntity(),
    );
  }
}

@JsonSerializable()
class CheckoutAttendanceStatusModel {
  @JsonKey(name: 'can_checkin')
  final bool canCheckin;

  @JsonKey(name: 'can_checkout')
  final bool canCheckout;

  const CheckoutAttendanceStatusModel({
    required this.canCheckin,
    required this.canCheckout,
  });

  factory CheckoutAttendanceStatusModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutAttendanceStatusModelFromJson(json);

  Map<String, dynamic> toJson() => _$CheckoutAttendanceStatusModelToJson(this);

  CheckoutAttendanceStatus toEntity() {
    return CheckoutAttendanceStatus(
      canCheckin: canCheckin,
      canCheckout: canCheckout,
    );
  }
}
