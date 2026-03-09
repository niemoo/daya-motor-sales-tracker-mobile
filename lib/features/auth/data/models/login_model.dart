import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/auth/domain/entities/login_entity.dart';

part 'login_model.g.dart';

@JsonSerializable()
class LoginModel {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'data')
  final LoginDataModel data;

  LoginModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LoginModel.fromJson(Map<String, dynamic> json) =>
      _$LoginModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginModelToJson(this);

  LoginEntity toEntity() {
    return LoginEntity(
      success: success,
      message: message,
      data: data.toEntity(),
    );
  }
}

@JsonSerializable()
class LoginDataModel {
  @JsonKey(name: 'user')
  final LoginUserModel user;

  @JsonKey(name: 'token')
  final String token;

  @JsonKey(name: 'attendance_status')
  final LoginAttendanceStatusModel attendanceStatus;

  LoginDataModel({
    required this.user,
    required this.token,
    required this.attendanceStatus,
  });

  factory LoginDataModel.fromJson(Map<String, dynamic> json) =>
      _$LoginDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginDataModelToJson(this);

  LoginDataEntity toEntity() {
    return LoginDataEntity(
      user: user.toEntity(),
      token: token,
      attendanceStatus: attendanceStatus.toEntity(),
    );
  }
}

@JsonSerializable()
class LoginUserModel {
  @JsonKey(name: 'id')
  final int id;

  @JsonKey(name: 'name')
  final String name;

  @JsonKey(name: 'email')
  final String email;

  @JsonKey(name: 'role')
  final String role;

  LoginUserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory LoginUserModel.fromJson(Map<String, dynamic> json) =>
      _$LoginUserModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginUserModelToJson(this);

  LoginUserEntity toEntity() {
    return LoginUserEntity(id: id, name: name, email: email, role: role);
  }
}

@JsonSerializable()
class LoginAttendanceStatusModel {
  @JsonKey(name: 'can_checkin')
  final bool canCheckin;

  @JsonKey(name: 'can_checkout')
  final bool canCheckout;

  @JsonKey(name: 'is_checked_in')
  final bool isCheckedIn;

  @JsonKey(name: 'is_checked_out')
  final bool isCheckedOut;

  @JsonKey(name: 'last_checkin_at')
  final String? lastCheckinAt;

  @JsonKey(name: 'last_checkout_at')
  final String? lastCheckoutAt;

  @JsonKey(name: 'current_store')
  final LoginCurrentStoreModel? currentStore;

  @JsonKey(name: 'message')
  final String message;

  LoginAttendanceStatusModel({
    required this.canCheckin,
    required this.canCheckout,
    required this.isCheckedIn,
    required this.isCheckedOut,
    this.lastCheckinAt,
    this.lastCheckoutAt,
    this.currentStore,
    required this.message,
  });

  factory LoginAttendanceStatusModel.fromJson(Map<String, dynamic> json) =>
      _$LoginAttendanceStatusModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginAttendanceStatusModelToJson(this);

  LoginAttendanceStatusEntity toEntity() {
    return LoginAttendanceStatusEntity(
      canCheckin: canCheckin,
      canCheckout: canCheckout,
      isCheckedIn: isCheckedIn,
      isCheckedOut: isCheckedOut,
      lastCheckinAt: lastCheckinAt,
      lastCheckoutAt: lastCheckoutAt,
      currentStore: currentStore?.toEntity(),
      message: message,
    );
  }
}

@JsonSerializable()
class LoginCurrentStoreModel {
  @JsonKey(name: 'attendance_id')
  final int attendanceId;

  @JsonKey(name: 'store_name')
  final String storeName;

  @JsonKey(name: 'checkin_time')
  final String checkinTime;

  LoginCurrentStoreModel({
    required this.attendanceId,
    required this.storeName,
    required this.checkinTime,
  });

  factory LoginCurrentStoreModel.fromJson(Map<String, dynamic> json) =>
      _$LoginCurrentStoreModelFromJson(json);

  Map<String, dynamic> toJson() => _$LoginCurrentStoreModelToJson(this);

  LoginCurrentStoreEntity toEntity() {
    return LoginCurrentStoreEntity(
      attendanceId: attendanceId,
      storeName: storeName,
      checkinTime: checkinTime,
    );
  }
}
