// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_items_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceItemsModel _$AttendanceItemsModelFromJson(
  Map<String, dynamic> json,
) => AttendanceItemsModel(
  success: json['success'] as bool,
  data: AttendanceItemsDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AttendanceItemsModelToJson(
  AttendanceItemsModel instance,
) => <String, dynamic>{'success': instance.success, 'data': instance.data};

AttendanceItemsDataModel _$AttendanceItemsDataModelFromJson(
  Map<String, dynamic> json,
) => AttendanceItemsDataModel(
  attendanceId: (json['attendance_id'] as num).toInt(),
  storeName: json['store_name'] as String,
  totalItems: (json['total_items'] as num).toInt(),
  totalQty: (json['total_qty'] as num).toInt(),
  items: (json['items'] as List<dynamic>)
      .map(
        (e) => AttendanceItemsDetailsModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$AttendanceItemsDataModelToJson(
  AttendanceItemsDataModel instance,
) => <String, dynamic>{
  'attendance_id': instance.attendanceId,
  'store_name': instance.storeName,
  'total_items': instance.totalItems,
  'total_qty': instance.totalQty,
  'items': instance.items,
};

AttendanceItemsDetailsModel _$AttendanceItemsDetailsModelFromJson(
  Map<String, dynamic> json,
) => AttendanceItemsDetailsModel(
  id: (json['id'] as num).toInt(),
  kodePart: json['kode_part'] as String,
  quantity: (json['quantity'] as num).toInt(),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$AttendanceItemsDetailsModelToJson(
  AttendanceItemsDetailsModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'kode_part': instance.kodePart,
  'quantity': instance.quantity,
  'notes': instance.notes,
};
