import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/attendances/domain/entities/import_attendance_items_entity.dart';

part 'import_attendance_items_model.g.dart';

@JsonSerializable()
class ImportAttendanceItemsModel {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'data')
  final ImportAttendanceItemsDataModel? data;

  @JsonKey(name: 'warnings')
  final List<String> warnings;

  ImportAttendanceItemsModel({
    required this.success,
    required this.message,
    this.data,
    required this.warnings,
  });

  factory ImportAttendanceItemsModel.fromJson(Map<String, dynamic> json) =>
      _$ImportAttendanceItemsModelFromJson(json);

  Map<String, dynamic> toJson() => _$ImportAttendanceItemsModelToJson(this);

  ImportAttendanceItemsEntity toEntity() {
    return ImportAttendanceItemsEntity(
      success: success,
      message: message,
      data: data?.toEntity(),
      warnings: warnings,
    );
  }
}

@JsonSerializable()
class ImportAttendanceItemsDataModel {
  @JsonKey(name: 'attendance_id')
  final int attendanceId;

  @JsonKey(name: 'store_name')
  final String storeName;

  @JsonKey(name: 'total_items')
  final int totalItems;

  @JsonKey(name: 'total_qty')
  final int totalQty;

  @JsonKey(name: 'items')
  final List<ImportAttendanceItemsDetailsModel> items;

  ImportAttendanceItemsDataModel({
    required this.attendanceId,
    required this.storeName,
    required this.totalItems,
    required this.totalQty,
    required this.items,
  });

  factory ImportAttendanceItemsDataModel.fromJson(Map<String, dynamic> json) =>
      _$ImportAttendanceItemsDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$ImportAttendanceItemsDataModelToJson(this);

  ImportAttendanceItemsDataEntity toEntity() {
    return ImportAttendanceItemsDataEntity(
      attendanceId: attendanceId,
      storeName: storeName,
      totalItems: totalItems,
      totalQty: totalQty,
      items: items.map((e) => e.toEntity()).toList(),
    );
  }
}

@JsonSerializable()
class ImportAttendanceItemsDetailsModel {
  @JsonKey(name: 'kode_part')
  final String kodePart;

  @JsonKey(name: 'quantity')
  final int quantity;

  @JsonKey(name: 'notes')
  final String? notes;

  ImportAttendanceItemsDetailsModel({
    required this.kodePart,
    required this.quantity,
    this.notes,
  });

  factory ImportAttendanceItemsDetailsModel.fromJson(
    Map<String, dynamic> json,
  ) => _$ImportAttendanceItemsDetailsModelFromJson(json);

  Map<String, dynamic> toJson() =>
      _$ImportAttendanceItemsDetailsModelToJson(this);

  ImportAttendanceItemsDetailsEntity toEntity() {
    return ImportAttendanceItemsDetailsEntity(
      kodePart: kodePart,
      quantity: quantity,
      notes: notes,
    );
  }
}
