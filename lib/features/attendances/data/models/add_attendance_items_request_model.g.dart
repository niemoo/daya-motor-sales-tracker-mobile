// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_attendance_items_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddAttendanceItemsRequestModel _$AddAttendanceItemsRequestModelFromJson(
  Map<String, dynamic> json,
) => AddAttendanceItemsRequestModel(
  items: (json['items'] as List<dynamic>)
      .map(
        (e) =>
            AddAttendanceItemRequestModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$AddAttendanceItemsRequestModelToJson(
  AddAttendanceItemsRequestModel instance,
) => <String, dynamic>{'items': instance.items};

AddAttendanceItemRequestModel _$AddAttendanceItemRequestModelFromJson(
  Map<String, dynamic> json,
) => AddAttendanceItemRequestModel(
  kodePart: json['kode_part'] as String,
  quantity: (json['quantity'] as num).toInt(),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$AddAttendanceItemRequestModelToJson(
  AddAttendanceItemRequestModel instance,
) => <String, dynamic>{
  'kode_part': instance.kodePart,
  'quantity': instance.quantity,
  'notes': instance.notes,
};
