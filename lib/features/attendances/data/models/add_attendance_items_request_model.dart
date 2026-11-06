import 'package:json_annotation/json_annotation.dart';

part 'add_attendance_items_request_model.g.dart';

@JsonSerializable()
class AddAttendanceItemsRequestModel {
  final List<AddAttendanceItemRequestModel> items;

  AddAttendanceItemsRequestModel({required this.items});

  factory AddAttendanceItemsRequestModel.fromJson(Map<String, dynamic> json) =>
      _$AddAttendanceItemsRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$AddAttendanceItemsRequestModelToJson(this);
}

@JsonSerializable()
class AddAttendanceItemRequestModel {
  @JsonKey(name: 'kode_part')
  final String kodePart;

  @JsonKey(name: 'quantity')
  final int quantity;

  @JsonKey(name: 'notes')
  final String? notes;

  AddAttendanceItemRequestModel({
    required this.kodePart,
    required this.quantity,
    this.notes,
  });

  factory AddAttendanceItemRequestModel.fromJson(Map<String, dynamic> json) =>
      _$AddAttendanceItemRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$AddAttendanceItemRequestModelToJson(this);
}
