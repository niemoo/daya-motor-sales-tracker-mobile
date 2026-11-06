// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'general_store_lists_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeneralStoreListsModel _$GeneralStoreListsModelFromJson(
  Map<String, dynamic> json,
) => GeneralStoreListsModel(
  success: json['success'] as bool,
  message: json['message'] as String,
  totalData: (json['total_data'] as num).toInt(),
  data: (json['data'] as List<dynamic>)
      .map(
        (e) => GeneralStoreListsDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$GeneralStoreListsModelToJson(
  GeneralStoreListsModel instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'total_data': instance.totalData,
  'data': instance.data,
};

GeneralStoreListsDataModel _$GeneralStoreListsDataModelFromJson(
  Map<String, dynamic> json,
) => GeneralStoreListsDataModel(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
);

Map<String, dynamic> _$GeneralStoreListsDataModelToJson(
  GeneralStoreListsDataModel instance,
) => <String, dynamic>{'id': instance.id, 'name': instance.name};
