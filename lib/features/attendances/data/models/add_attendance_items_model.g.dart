// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_attendance_items_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddAttendanceItemsModel _$AddAttendanceItemsModelFromJson(
  Map<String, dynamic> json,
) => AddAttendanceItemsModel(
  success: json['success'] as bool,
  message: json['message'] as String,
  data: AddAttendanceItemsDataModel.fromJson(
    json['data'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$AddAttendanceItemsModelToJson(
  AddAttendanceItemsModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
};

AddAttendanceItemsDataModel _$AddAttendanceItemsDataModelFromJson(
  Map<String, dynamic> json,
) => AddAttendanceItemsDataModel(
  attendanceId: (json['attendance_id'] as num).toInt(),
  storeName: json['store_name'] as String,
  totalItems: (json['total_items'] as num).toInt(),
  totalQty: (json['total_qty'] as num).toInt(),
  items: (json['items'] as List<dynamic>)
      .map(
        (e) =>
            AddAttendanceItemsDetailsModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$AddAttendanceItemsDataModelToJson(
  AddAttendanceItemsDataModel instance,
) => <String, dynamic>{
  'attendance_id': instance.attendanceId,
  'store_name': instance.storeName,
  'total_items': instance.totalItems,
  'total_qty': instance.totalQty,
  'items': instance.items,
};

AddAttendanceItemsDetailsModel _$AddAttendanceItemsDetailsModelFromJson(
  Map<String, dynamic> json,
) => AddAttendanceItemsDetailsModel(
  kodePart: json['kode_part'] as String,
  quantity: (json['quantity'] as num).toInt(),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$AddAttendanceItemsDetailsModelToJson(
  AddAttendanceItemsDetailsModel instance,
) => <String, dynamic>{
  'kode_part': instance.kodePart,
  'quantity': instance.quantity,
  'notes': instance.notes,
};
