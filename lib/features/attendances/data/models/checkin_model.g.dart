// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkin_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckinModel _$CheckinModelFromJson(Map<String, dynamic> json) => CheckinModel(
  message: json['message'] as String,
  data: CheckinDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CheckinModelToJson(CheckinModel instance) =>
    <String, dynamic>{'message': instance.message, 'data': instance.data};

CheckinDataModel _$CheckinDataModelFromJson(Map<String, dynamic> json) =>
    CheckinDataModel(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      attendanceDate: json['attendance_date'] as String,
      checkinTime: json['checkin_time'] as String,
      checkinLatitude: json['checkin_latitude'] as String,
      checkinLongitude: json['checkin_longitude'] as String,
      checkinPhoto: json['checkin_photo'] as String,
      storeName: json['store_name'] as String,
      personInChargeName: json['person_in_charge_name'] as String,
      personInChargePhone: json['person_in_charge_phone'] as String,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );

Map<String, dynamic> _$CheckinDataModelToJson(CheckinDataModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'attendance_date': instance.attendanceDate,
      'checkin_time': instance.checkinTime,
      'checkin_latitude': instance.checkinLatitude,
      'checkin_longitude': instance.checkinLongitude,
      'checkin_photo': instance.checkinPhoto,
      'store_name': instance.storeName,
      'person_in_charge_name': instance.personInChargeName,
      'person_in_charge_phone': instance.personInChargePhone,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
