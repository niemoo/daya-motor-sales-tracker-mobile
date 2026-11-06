import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/attendances/domain/entities/attendance_items_entity.dart';

part 'attendance_items_model.g.dart';

@JsonSerializable()
class AttendanceItemsModel {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'data')
  final AttendanceItemsDataModel data;

  AttendanceItemsModel({required this.success, required this.data});

  factory AttendanceItemsModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceItemsModelFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceItemsModelToJson(this);

  AttendanceItemsEntity toEntity() {
    return AttendanceItemsEntity(success: success, data: data.toEntity());
  }
}

@JsonSerializable()
class AttendanceItemsDataModel {
  @JsonKey(name: 'attendance_id')
  final int attendanceId;

  @JsonKey(name: 'store_name')
  final String storeName;

  @JsonKey(name: 'total_items')
  final int totalItems;

  @JsonKey(name: 'total_qty')
  final int totalQty;

  @JsonKey(name: 'items')
  final List<AttendanceItemsDetailsModel> items;

  AttendanceItemsDataModel({
    required this.attendanceId,
    required this.storeName,
    required this.totalItems,
    required this.totalQty,
    required this.items,
  });

  factory AttendanceItemsDataModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceItemsDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceItemsDataModelToJson(this);

  AttendanceItemsDataEntity toEntity() {
    return AttendanceItemsDataEntity(
      attendanceId: attendanceId,
      storeName: storeName,
      totalItems: totalItems,
      totalQty: totalQty,
      items: items.map((e) => e.toEntity()).toList(),
    );
  }
}

@JsonSerializable()
class AttendanceItemsDetailsModel {
  @JsonKey(name: 'id')
  final int id;

  @JsonKey(name: 'kode_part')
  final String kodePart;

  @JsonKey(name: 'quantity')
  final int quantity;

  @JsonKey(name: 'notes')
  final String? notes;

  AttendanceItemsDetailsModel({
    required this.id,
    required this.kodePart,
    required this.quantity,
    this.notes,
  });

  factory AttendanceItemsDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceItemsDetailsModelFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceItemsDetailsModelToJson(this);

  AttendanceItemsDetailsEntity toEntity() {
    return AttendanceItemsDetailsEntity(
      id: id,
      kodePart: kodePart,
      quantity: quantity,
      notes: notes,
    );
  }
}
