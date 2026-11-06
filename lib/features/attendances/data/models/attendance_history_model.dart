import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/attendances/domain/entities/attendance_history_entity.dart';

part 'attendance_history_model.g.dart';

@JsonSerializable()
class AttendanceHistoryModel {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'data')
  final AttendanceHistoryDataModel data;

  AttendanceHistoryModel({required this.success, required this.data});

  factory AttendanceHistoryModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceHistoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceHistoryModelToJson(this);

  AttendanceHistoryEntity toEntity() {
    return AttendanceHistoryEntity(success: success, data: data.toEntity());
  }
}

@JsonSerializable()
class AttendanceHistoryDataModel {
  @JsonKey(name: 'can_checkin')
  final bool canCheckin;

  @JsonKey(name: 'ongoing')
  final AttendanceHistoryOnGoingModel? ongoing;

  @JsonKey(name: 'date')
  final String date;

  @JsonKey(name: 'date_label')
  final String dateLabel;

  @JsonKey(name: 'total_visits')
  final int totalVisits;

  @JsonKey(name: 'completed_visits')
  final int completedVisits;

  @JsonKey(name: 'ongoing_visits')
  final int ongoingVisits;

  @JsonKey(name: 'attendances')
  final List<AttendanceItemModel> attendances;

  AttendanceHistoryDataModel({
    required this.canCheckin,
    this.ongoing,
    required this.date,
    required this.dateLabel,
    required this.totalVisits,
    required this.completedVisits,
    required this.ongoingVisits,
    required this.attendances,
  });

  factory AttendanceHistoryDataModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceHistoryDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceHistoryDataModelToJson(this);

  AttendanceHistoryDataEntity toEntity() {
    return AttendanceHistoryDataEntity(
      canCheckin: canCheckin,
      ongoing: ongoing?.toEntity(),
      date: date,
      dateLabel: dateLabel,
      totalVisits: totalVisits,
      completedVisits: completedVisits,
      ongoingVisits: ongoingVisits,
      attendances: attendances.map((e) => e.toEntity()).toList(),
    );
  }
}

@JsonSerializable()
class AttendanceHistoryOnGoingModel {
  @JsonKey(name: 'attendance_id')
  final int attendanceId;

  @JsonKey(name: 'store_name')
  final String storeName;

  @JsonKey(name: 'checkin_time_full')
  final String checkinTimeFull;

  AttendanceHistoryOnGoingModel({
    required this.attendanceId,
    required this.storeName,
    required this.checkinTimeFull,
  });

  factory AttendanceHistoryOnGoingModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceHistoryOnGoingModelFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceHistoryOnGoingModelToJson(this);

  AttendanceHistoryOnGoingEntity toEntity() {
    return AttendanceHistoryOnGoingEntity(
      attendanceId: attendanceId,
      storeName: storeName,
      checkinTimeFull: checkinTimeFull,
    );
  }
}

@JsonSerializable()
class AttendanceItemModel {
  @JsonKey(name: 'attendance_id')
  final int attendanceId;

  @JsonKey(name: 'store_name')
  final String storeName;

  @JsonKey(name: 'person_in_charge_name')
  final String personInChargeName;

  @JsonKey(name: 'person_in_charge_phone')
  final String personInChargePhone;

  @JsonKey(name: 'checkin_time')
  final String checkinTime;

  @JsonKey(name: 'checkin_time_full')
  final String checkinTimeFull;

  @JsonKey(name: 'checkout_time')
  final String? checkoutTime;

  @JsonKey(name: 'checkout_time_full')
  final String? checkoutTimeFull;

  @JsonKey(name: 'work_duration_minutes')
  final int? workDurationMinutes;

  @JsonKey(name: 'work_duration_label')
  final String? workDurationLabel;

  @JsonKey(name: 'status')
  final String status;

  @JsonKey(name: 'checkin_photo_url')
  final String checkinPhotoUrl;

  @JsonKey(name: 'checkout_photo_url')
  final String? checkoutPhotoUrl;

  @JsonKey(name: 'checkin_latitude')
  final String checkinLatitude;

  @JsonKey(name: 'checkin_longitude')
  final String checkinLongitude;

  @JsonKey(name: 'checkout_latitude')
  final String? checkoutLatitude;

  @JsonKey(name: 'checkout_longitude')
  final String? checkoutLongitude;

  @JsonKey(name: 'is_auto_checkout')
  final bool isAutoCheckout;

  AttendanceItemModel({
    required this.attendanceId,
    required this.storeName,
    required this.personInChargeName,
    required this.personInChargePhone,
    required this.checkinTime,
    required this.checkinTimeFull,
    this.checkoutTime,
    this.checkoutTimeFull,
    this.workDurationMinutes,
    this.workDurationLabel,
    required this.status,
    required this.checkinPhotoUrl,
    this.checkoutPhotoUrl,
    required this.checkinLatitude,
    required this.checkinLongitude,
    this.checkoutLatitude,
    this.checkoutLongitude,
    required this.isAutoCheckout,
  });

  factory AttendanceItemModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceItemModelToJson(this);

  AttendanceItemEntity toEntity() {
    return AttendanceItemEntity(
      attendanceId: attendanceId,
      storeName: storeName,
      personInChargeName: personInChargeName,
      personInChargePhone: personInChargePhone,
      checkinTime: checkinTime,
      checkinTimeFull: checkinTimeFull,
      checkoutTime: checkoutTime,
      checkoutTimeFull: checkoutTimeFull,
      workDurationMinutes: workDurationMinutes,
      workDurationLabel: workDurationLabel,
      status: status,
      checkinPhotoUrl: checkinPhotoUrl,
      checkoutPhotoUrl: checkoutPhotoUrl,
      checkinLatitude: checkinLatitude,
      checkinLongitude: checkinLongitude,
      checkoutLatitude: checkoutLatitude,
      checkoutLongitude: checkoutLongitude,
      isAutoCheckout: isAutoCheckout,
    );
  }
}
