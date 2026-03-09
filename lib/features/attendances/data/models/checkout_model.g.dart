// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckoutModel _$CheckoutModelFromJson(Map<String, dynamic> json) =>
    CheckoutModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: CheckoutDataModel.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CheckoutModelToJson(CheckoutModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

CheckoutDataModel _$CheckoutDataModelFromJson(Map<String, dynamic> json) =>
    CheckoutDataModel(
      attendanceId: (json['attendance_id'] as num).toInt(),
      storeName: json['store_name'] as String,
      checkinTime: json['checkin_time'] as String,
      checkoutTime: json['checkout_time'] as String,
      workDurationMinutes: (json['work_duration_minutes'] as num).toInt(),
      workDurationLabel: json['work_duration_label'] as String,
      checkoutPhotoUrl: json['checkout_photo_url'] as String,
      attendanceStatus: CheckoutAttendanceStatusModel.fromJson(
        json['attendance_status'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$CheckoutDataModelToJson(CheckoutDataModel instance) =>
    <String, dynamic>{
      'attendance_id': instance.attendanceId,
      'store_name': instance.storeName,
      'checkin_time': instance.checkinTime,
      'checkout_time': instance.checkoutTime,
      'work_duration_minutes': instance.workDurationMinutes,
      'work_duration_label': instance.workDurationLabel,
      'checkout_photo_url': instance.checkoutPhotoUrl,
      'attendance_status': instance.attendanceStatus,
    };

CheckoutAttendanceStatusModel _$CheckoutAttendanceStatusModelFromJson(
  Map<String, dynamic> json,
) => CheckoutAttendanceStatusModel(
  canCheckin: json['can_checkin'] as bool,
  canCheckout: json['can_checkout'] as bool,
);

Map<String, dynamic> _$CheckoutAttendanceStatusModelToJson(
  CheckoutAttendanceStatusModel instance,
) => <String, dynamic>{
  'can_checkin': instance.canCheckin,
  'can_checkout': instance.canCheckout,
};
