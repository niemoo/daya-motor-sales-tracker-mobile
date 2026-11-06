import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/attendances/domain/entities/add_attendance_items_entity.dart';

part 'add_attendance_items_model.g.dart';

@JsonSerializable()
class AddAttendanceItemsModel {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'data')
  final AddAttendanceItemsDataModel data;

  AddAttendanceItemsModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory AddAttendanceItemsModel.fromJson(Map<String, dynamic> json) =>
      _$AddAttendanceItemsModelFromJson(json);

  Map<String, dynamic> toJson() => _$AddAttendanceItemsModelToJson(this);

  AddAttendanceItemsEntity toEntity() {
    return AddAttendanceItemsEntity(
      success: success,
      message: message,
      data: data.toEntity(),
    );
  }
}

@JsonSerializable()
class AddAttendanceItemsDataModel {
  @JsonKey(name: 'attendance_id')
  final int attendanceId;

  @JsonKey(name: 'store_name')
  final String storeName;

  @JsonKey(name: 'total_items')
  final int totalItems;

  @JsonKey(name: 'total_qty')
  final int totalQty;

  @JsonKey(name: 'items')
  final List<AddAttendanceItemsDetailsModel> items;

  AddAttendanceItemsDataModel({
    required this.attendanceId,
    required this.storeName,
    required this.totalItems,
    required this.totalQty,
    required this.items,
  });

  factory AddAttendanceItemsDataModel.fromJson(Map<String, dynamic> json) =>
      _$AddAttendanceItemsDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$AddAttendanceItemsDataModelToJson(this);

  AddAttendanceItemsDataEntity toEntity() {
    return AddAttendanceItemsDataEntity(
      attendanceId: attendanceId,
      storeName: storeName,
      totalItems: totalItems,
      totalQty: totalQty,
      items: items.map((e) => e.toEntity()).toList(),
    );
  }
}

@JsonSerializable()
class AddAttendanceItemsDetailsModel {
  @JsonKey(name: 'kode_part')
  final String kodePart;

  @JsonKey(name: 'quantity')
  final int quantity;

  @JsonKey(name: 'notes')
  final String? notes;

  AddAttendanceItemsDetailsModel({
    required this.kodePart,
    required this.quantity,
    this.notes,
  });

  factory AddAttendanceItemsDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$AddAttendanceItemsDetailsModelFromJson(json);

  Map<String, dynamic> toJson() => _$AddAttendanceItemsDetailsModelToJson(this);

  AddAttendanceItemsDetailsEntity toEntity() {
    return AddAttendanceItemsDetailsEntity(
      kodePart: kodePart,
      quantity: quantity,
      notes: notes,
    );
  }
}
