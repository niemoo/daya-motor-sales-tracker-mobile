// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkin_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckinModel _$CheckinModelFromJson(Map<String, dynamic> json) => CheckinModel(
  success: json['success'] as bool,
  message: json['message'] as String,
  data: CheckinDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CheckinModelToJson(CheckinModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

CheckinDataModel _$CheckinDataModelFromJson(Map<String, dynamic> json) =>
    CheckinDataModel(
      attendanceId: (json['attendance_id'] as num).toInt(),
      storeName: json['store_name'] as String,
      checkinTime: json['checkin_time'] as String,
      checkinPhotoUrl: json['checkin_photo_url'] as String,
      attendanceStatus: CheckinAttendanceStatusModel.fromJson(
        json['attendance_status'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$CheckinDataModelToJson(CheckinDataModel instance) =>
    <String, dynamic>{
      'attendance_id': instance.attendanceId,
      'store_name': instance.storeName,
      'checkin_time': instance.checkinTime,
      'checkin_photo_url': instance.checkinPhotoUrl,
      'attendance_status': instance.attendanceStatus,
    };

CheckinAttendanceStatusModel _$CheckinAttendanceStatusModelFromJson(
  Map<String, dynamic> json,
) => CheckinAttendanceStatusModel(
  canCheckin: json['can_checkin'] as bool,
  canCheckout: json['can_checkout'] as bool,
);

Map<String, dynamic> _$CheckinAttendanceStatusModelToJson(
  CheckinAttendanceStatusModel instance,
) => <String, dynamic>{
  'can_checkin': instance.canCheckin,
  'can_checkout': instance.canCheckout,
};
