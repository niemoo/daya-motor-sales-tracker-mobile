import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/attendances/domain/entities/checkout_entity.dart';

part 'checkout_model.g.dart';

@JsonSerializable()
class CheckoutModel {
  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'data')
  final CheckoutDataModel data;

  const CheckoutModel({required this.message, required this.data});

  factory CheckoutModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutModelFromJson(json);

  Map<String, dynamic> toJson() => _$CheckoutModelToJson(this);

  CheckoutEntity toEntity() {
    return CheckoutEntity(message: message, data: data.toEntity());
  }
}

@JsonSerializable()
class CheckoutDataModel {
  @JsonKey(name: 'id')
  final int id;

  @JsonKey(name: 'user_id')
  final int userId;

  @JsonKey(name: 'attendance_date')
  final String attendanceDate;

  @JsonKey(name: 'checkin_time')
  final String checkinTime;

  @JsonKey(name: 'checkin_latitude')
  final String checkinLatitude;

  @JsonKey(name: 'checkin_longitude')
  final String checkinLongitude;

  @JsonKey(name: 'checkin_photo')
  final String checkinPhoto;

  @JsonKey(name: 'store_name')
  final String storeName;

  @JsonKey(name: 'person_in_charge_name')
  final String personInChargeName;

  @JsonKey(name: 'person_in_charge_phone')
  final String personInChargePhone;

  @JsonKey(name: 'checkout_time')
  final String checkoutTime;

  @JsonKey(name: 'checkout_latitude')
  final String checkoutLatitude;

  @JsonKey(name: 'checkout_longitude')
  final String checkoutLongitude;

  @JsonKey(name: 'checkout_photo')
  final String checkoutPhoto;

  @JsonKey(name: 'work_duration_minutes')
  final double workDurationMinutes;

  @JsonKey(name: 'created_at')
  final String createdAt;

  @JsonKey(name: 'updated_at')
  final String updatedAt;

  @JsonKey(name: 'deleted_at')
  final String? deletedAt;

  const CheckoutDataModel({
    required this.id,
    required this.userId,
    required this.attendanceDate,
    required this.checkinTime,
    required this.checkinLatitude,
    required this.checkinLongitude,
    required this.checkinPhoto,
    required this.storeName,
    required this.personInChargeName,
    required this.personInChargePhone,
    required this.checkoutTime,
    required this.checkoutLatitude,
    required this.checkoutLongitude,
    required this.checkoutPhoto,
    required this.workDurationMinutes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory CheckoutDataModel.fromJson(Map<String, dynamic> json) =>
      _$CheckoutDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$CheckoutDataModelToJson(this);

  CheckoutDataEntity toEntity() {
    return CheckoutDataEntity(
      id: id,
      userId: userId,
      attendanceDate: DateTime.parse(attendanceDate),
      checkinTime: DateTime.parse(checkinTime),
      checkinLatitude: checkinLatitude,
      checkinLongitude: checkinLongitude,
      checkinPhoto: checkinPhoto,
      storeName: storeName,
      personInChargeName: personInChargeName,
      personInChargePhone: personInChargePhone,
      checkoutTime: DateTime.parse(checkoutTime),
      checkoutLatitude: checkoutLatitude,
      checkoutLongitude: checkoutLongitude,
      checkoutPhoto: checkoutPhoto,
      workDurationMinutes: workDurationMinutes,
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
      deletedAt: deletedAt != null ? DateTime.parse(deletedAt!) : null,
    );
  }
}
