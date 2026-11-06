import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/attendances/domain/entities/part_lists_entity.dart';

part 'part_lists_model.g.dart';

@JsonSerializable()
class PartListsModel {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'total_data')
  final int totalData;

  @JsonKey(name: 'data')
  final List<PartListsDataModel> data;

  PartListsModel({
    required this.success,
    required this.message,
    required this.totalData,
    required this.data,
  });

  factory PartListsModel.fromJson(Map<String, dynamic> json) =>
      _$PartListsModelFromJson(json);

  Map<String, dynamic> toJson() => _$PartListsModelToJson(this);

  PartListsEntity toEntity() {
    return PartListsEntity(
      success: success,
      message: message,
      totalData: totalData,
      data: data.map((item) => item.toEntity()).toList(),
    );
  }
}

@JsonSerializable()
class PartListsDataModel {
  @JsonKey(name: 'kode_part')
  final String kodePart;

  @JsonKey(name: 'deskripsi_part')
  final String deskripsiPart;

  PartListsDataModel({required this.kodePart, required this.deskripsiPart});

  factory PartListsDataModel.fromJson(Map<String, dynamic> json) =>
      _$PartListsDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$PartListsDataModelToJson(this);

  PartListsDataEntity toEntity() {
    return PartListsDataEntity(
      kodePart: kodePart,
      deskripsiPart: deskripsiPart,
    );
  }
}
