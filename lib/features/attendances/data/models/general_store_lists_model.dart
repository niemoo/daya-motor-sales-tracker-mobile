import 'package:json_annotation/json_annotation.dart';
import 'package:mobile/features/attendances/domain/entities/general_store_lists_entity.dart';

part 'general_store_lists_model.g.dart';

@JsonSerializable()
class GeneralStoreListsModel {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'message')
  final String message;

  @JsonKey(name: 'total_data')
  final int totalData;

  @JsonKey(name: 'data')
  final List<GeneralStoreListsDataModel> data;

  GeneralStoreListsModel({
    required this.success,
    required this.message,
    required this.totalData,
    required this.data,
  });

  factory GeneralStoreListsModel.fromJson(Map<String, dynamic> json) =>
      _$GeneralStoreListsModelFromJson(json);

  Map<String, dynamic> toJson() => _$GeneralStoreListsModelToJson(this);

  GeneralStoreListsEntity toEntity() {
    return GeneralStoreListsEntity(
      success: success,
      message: message,
      totalData: totalData,
      data: data.map((item) => item.toEntity()).toList(),
    );
  }
}

@JsonSerializable()
class GeneralStoreListsDataModel {
  @JsonKey(name: 'id')
  final int id;

  @JsonKey(name: 'name')
  final String name;

  GeneralStoreListsDataModel({required this.id, required this.name});

  factory GeneralStoreListsDataModel.fromJson(Map<String, dynamic> json) =>
      _$GeneralStoreListsDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$GeneralStoreListsDataModelToJson(this);

  GeneralStoreListsDataEntity toEntity() {
    return GeneralStoreListsDataEntity(id: id, name: name);
  }
}
