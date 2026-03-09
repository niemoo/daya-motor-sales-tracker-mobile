// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'login_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoginModel _$LoginModelFromJson(Map<String, dynamic> json) => LoginModel(
  success: json['success'] as bool,
  message: json['message'] as String,
  data: LoginDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$LoginModelToJson(LoginModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

LoginDataModel _$LoginDataModelFromJson(Map<String, dynamic> json) =>
    LoginDataModel(
      user: LoginUserModel.fromJson(json['user'] as Map<String, dynamic>),
      token: json['token'] as String,
      attendanceStatus: LoginAttendanceStatusModel.fromJson(
        json['attendance_status'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$LoginDataModelToJson(LoginDataModel instance) =>
    <String, dynamic>{
      'user': instance.user,
      'token': instance.token,
      'attendance_status': instance.attendanceStatus,
    };

LoginUserModel _$LoginUserModelFromJson(Map<String, dynamic> json) =>
    LoginUserModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
    );

Map<String, dynamic> _$LoginUserModelToJson(LoginUserModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'role': instance.role,
    };

LoginAttendanceStatusModel _$LoginAttendanceStatusModelFromJson(
  Map<String, dynamic> json,
) => LoginAttendanceStatusModel(
  canCheckin: json['can_checkin'] as bool,
  canCheckout: json['can_checkout'] as bool,
  isCheckedIn: json['is_checked_in'] as bool,
  isCheckedOut: json['is_checked_out'] as bool,
  lastCheckinAt: json['last_checkin_at'] as String?,
  lastCheckoutAt: json['last_checkout_at'] as String?,
  currentStore: json['current_store'] == null
      ? null
      : LoginCurrentStoreModel.fromJson(
          json['current_store'] as Map<String, dynamic>,
        ),
  message: json['message'] as String,
);

Map<String, dynamic> _$LoginAttendanceStatusModelToJson(
  LoginAttendanceStatusModel instance,
) => <String, dynamic>{
  'can_checkin': instance.canCheckin,
  'can_checkout': instance.canCheckout,
  'is_checked_in': instance.isCheckedIn,
  'is_checked_out': instance.isCheckedOut,
  'last_checkin_at': instance.lastCheckinAt,
  'last_checkout_at': instance.lastCheckoutAt,
  'current_store': instance.currentStore,
  'message': instance.message,
};

LoginCurrentStoreModel _$LoginCurrentStoreModelFromJson(
  Map<String, dynamic> json,
) => LoginCurrentStoreModel(
  attendanceId: (json['attendance_id'] as num).toInt(),
  storeName: json['store_name'] as String,
  checkinTime: json['checkin_time'] as String,
);

Map<String, dynamic> _$LoginCurrentStoreModelToJson(
  LoginCurrentStoreModel instance,
) => <String, dynamic>{
  'attendance_id': instance.attendanceId,
  'store_name': instance.storeName,
  'checkin_time': instance.checkinTime,
};
