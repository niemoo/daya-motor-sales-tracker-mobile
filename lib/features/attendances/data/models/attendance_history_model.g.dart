// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_history_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceHistoryModel _$AttendanceHistoryModelFromJson(
  Map<String, dynamic> json,
) => AttendanceHistoryModel(
  success: json['success'] as bool,
  data: AttendanceHistoryDataModel.fromJson(
    json['data'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$AttendanceHistoryModelToJson(
  AttendanceHistoryModel instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};

AttendanceHistoryDataModel _$AttendanceHistoryDataModelFromJson(
  Map<String, dynamic> json,
) => AttendanceHistoryDataModel(
  canCheckin: json['can_checkin'] as bool,
  ongoing: json['ongoing'] == null
      ? null
      : AttendanceHistoryOnGoingModel.fromJson(
          json['ongoing'] as Map<String, dynamic>,
        ),
  date: json['date'] as String,
  dateLabel: json['date_label'] as String,
  totalVisits: (json['total_visits'] as num).toInt(),
  completedVisits: (json['completed_visits'] as num).toInt(),
  ongoingVisits: (json['ongoing_visits'] as num).toInt(),
  attendances: (json['attendances'] as List<dynamic>)
      .map((e) => AttendanceItemModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$AttendanceHistoryDataModelToJson(
  AttendanceHistoryDataModel instance,
) => <String, dynamic>{
  'can_checkin': instance.canCheckin,
  'ongoing': instance.ongoing,
  'date': instance.date,
  'date_label': instance.dateLabel,
  'total_visits': instance.totalVisits,
  'completed_visits': instance.completedVisits,
  'ongoing_visits': instance.ongoingVisits,
  'attendances': instance.attendances,
};

AttendanceHistoryOnGoingModel _$AttendanceHistoryOnGoingModelFromJson(
  Map<String, dynamic> json,
) => AttendanceHistoryOnGoingModel(
  attendanceId: (json['attendance_id'] as num).toInt(),
  storeName: json['store_name'] as String,
  checkinTimeFull: json['checkin_time_full'] as String,
);

Map<String, dynamic> _$AttendanceHistoryOnGoingModelToJson(
  AttendanceHistoryOnGoingModel instance,
) => <String, dynamic>{
  'attendance_id': instance.attendanceId,
  'store_name': instance.storeName,
  'checkin_time_full': instance.checkinTimeFull,
};

AttendanceItemModel _$AttendanceItemModelFromJson(Map<String, dynamic> json) =>
    AttendanceItemModel(
      attendanceId: (json['attendance_id'] as num).toInt(),
      storeName: json['store_name'] as String,
      personInChargeName: json['person_in_charge_name'] as String,
      personInChargePhone: json['person_in_charge_phone'] as String,
      checkinTime: json['checkin_time'] as String,
      checkinTimeFull: json['checkin_time_full'] as String,
      checkoutTime: json['checkout_time'] as String?,
      checkoutTimeFull: json['checkout_time_full'] as String?,
      workDurationMinutes: (json['work_duration_minutes'] as num?)?.toInt(),
      workDurationLabel: json['work_duration_label'] as String?,
      status: json['status'] as String,
      checkinPhotoUrl: json['checkin_photo_url'] as String,
      checkoutPhotoUrl: json['checkout_photo_url'] as String?,
      checkinLatitude: json['checkin_latitude'] as String,
      checkinLongitude: json['checkin_longitude'] as String,
      checkoutLatitude: json['checkout_latitude'] as String?,
      checkoutLongitude: json['checkout_longitude'] as String?,
      isAutoCheckout: json['is_auto_checkout'] as bool,
    );

Map<String, dynamic> _$AttendanceItemModelToJson(
  AttendanceItemModel instance,
) => <String, dynamic>{
  'attendance_id': instance.attendanceId,
  'store_name': instance.storeName,
  'person_in_charge_name': instance.personInChargeName,
  'person_in_charge_phone': instance.personInChargePhone,
  'checkin_time': instance.checkinTime,
  'checkin_time_full': instance.checkinTimeFull,
  'checkout_time': instance.checkoutTime,
  'checkout_time_full': instance.checkoutTimeFull,
  'work_duration_minutes': instance.workDurationMinutes,
  'work_duration_label': instance.workDurationLabel,
  'status': instance.status,
  'checkin_photo_url': instance.checkinPhotoUrl,
  'checkout_photo_url': instance.checkoutPhotoUrl,
  'checkin_latitude': instance.checkinLatitude,
  'checkin_longitude': instance.checkinLongitude,
  'checkout_latitude': instance.checkoutLatitude,
  'checkout_longitude': instance.checkoutLongitude,
  'is_auto_checkout': instance.isAutoCheckout,
};
