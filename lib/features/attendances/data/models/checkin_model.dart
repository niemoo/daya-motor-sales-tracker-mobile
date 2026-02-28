import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/attendances/domain/entities/checkin_entity.dart';

part 'checkin_model.g.dart';

@JsonSerializable()
class CheckinModel {
  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'data')
  final CheckinDataModel data;

  const CheckinModel({required this.message, required this.data});

  factory CheckinModel.fromJson(Map<String, dynamic> json) =>
      _$CheckinModelFromJson(json);

  Map<String, dynamic> toJson() => _$CheckinModelToJson(this);

  CheckinEntity toEntity() {
    return CheckinEntity(message: message, data: data.toEntity());
  }
}

@JsonSerializable()
class CheckinDataModel {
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

  @JsonKey(name: 'created_at')
  final String createdAt;

  @JsonKey(name: 'updated_at')
  final String updatedAt;

  const CheckinDataModel({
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
    required this.createdAt,
    required this.updatedAt,
  });

  factory CheckinDataModel.fromJson(Map<String, dynamic> json) =>
      _$CheckinDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$CheckinDataModelToJson(this);

  CheckinDataEntity toEntity() {
    return CheckinDataEntity(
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
      createdAt: DateTime.parse(createdAt),
      updatedAt: DateTime.parse(updatedAt),
    );
  }
}
