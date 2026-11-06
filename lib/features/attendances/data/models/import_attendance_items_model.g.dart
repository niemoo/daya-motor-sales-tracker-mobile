// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_attendance_items_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ImportAttendanceItemsModel _$ImportAttendanceItemsModelFromJson(
  Map<String, dynamic> json,
) => ImportAttendanceItemsModel(
  success: json['success'] as bool,
  message: json['message'] as String,
  data: json['data'] == null
      ? null
      : ImportAttendanceItemsDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
  warnings: (json['warnings'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$ImportAttendanceItemsModelToJson(
  ImportAttendanceItemsModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': instance.data,
  'warnings': instance.warnings,
};

ImportAttendanceItemsDataModel _$ImportAttendanceItemsDataModelFromJson(
  Map<String, dynamic> json,
) => ImportAttendanceItemsDataModel(
  attendanceId: (json['attendance_id'] as num).toInt(),
  storeName: json['store_name'] as String,
  totalItems: (json['total_items'] as num).toInt(),
  totalQty: (json['total_qty'] as num).toInt(),
  items: (json['items'] as List<dynamic>)
      .map(
        (e) => ImportAttendanceItemsDetailsModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
);

Map<String, dynamic> _$ImportAttendanceItemsDataModelToJson(
  ImportAttendanceItemsDataModel instance,
) => <String, dynamic>{
  'attendance_id': instance.attendanceId,
  'store_name': instance.storeName,
  'total_items': instance.totalItems,
  'total_qty': instance.totalQty,
  'items': instance.items,
};

ImportAttendanceItemsDetailsModel _$ImportAttendanceItemsDetailsModelFromJson(
  Map<String, dynamic> json,
) => ImportAttendanceItemsDetailsModel(
  kodePart: json['kode_part'] as String,
  quantity: (json['quantity'] as num).toInt(),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$ImportAttendanceItemsDetailsModelToJson(
  ImportAttendanceItemsDetailsModel instance,
) => <String, dynamic>{
  'kode_part': instance.kodePart,
  'quantity': instance.quantity,
  'notes': instance.notes,
};
