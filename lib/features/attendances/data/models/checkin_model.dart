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

  CheckinModel({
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

  @JsonKey(name: 'general_store_id')
  final int generalStoreId;

  @JsonKey(name: 'is_new_store')
  final bool isNewStore;

  @JsonKey(name: 'checkin_time')
  final String checkinTime;

  @JsonKey(name: 'checkin_photo_url')
  final String checkinPhotoUrl;

  CheckinDataModel({
    required this.attendanceId,
    required this.storeName,
    required this.generalStoreId,
    required this.isNewStore,
    required this.checkinTime,
    required this.checkinPhotoUrl,
  });

  factory CheckinDataModel.fromJson(Map<String, dynamic> json) =>
      _$CheckinDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$CheckinDataModelToJson(this);

  CheckinDataEntity toEntity() {
    return CheckinDataEntity(
      attendanceId: attendanceId,
      storeName: storeName,
      generalStoreId: generalStoreId,
      isNewStore: isNewStore,
      checkinTime: checkinTime,
      checkinPhotoUrl: checkinPhotoUrl,
    );
  }
}
