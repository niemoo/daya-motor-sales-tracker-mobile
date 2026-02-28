// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'checkout_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CheckoutModel _$CheckoutModelFromJson(Map<String, dynamic> json) =>
    CheckoutModel(
      message: json['message'] as String,
      data: CheckoutDataModel.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CheckoutModelToJson(CheckoutModel instance) =>
    <String, dynamic>{'message': instance.message, 'data': instance.data};

CheckoutDataModel _$CheckoutDataModelFromJson(Map<String, dynamic> json) =>
    CheckoutDataModel(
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
      checkoutTime: json['checkout_time'] as String,
      checkoutLatitude: json['checkout_latitude'] as String,
      checkoutLongitude: json['checkout_longitude'] as String,
      checkoutPhoto: json['checkout_photo'] as String,
      workDurationMinutes: (json['work_duration_minutes'] as num).toDouble(),
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      deletedAt: json['deleted_at'] as String?,
    );

Map<String, dynamic> _$CheckoutDataModelToJson(CheckoutDataModel instance) =>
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
      'checkout_time': instance.checkoutTime,
      'checkout_latitude': instance.checkoutLatitude,
      'checkout_longitude': instance.checkoutLongitude,
      'checkout_photo': instance.checkoutPhoto,
      'work_duration_minutes': instance.workDurationMinutes,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'deleted_at': instance.deletedAt,
    };
