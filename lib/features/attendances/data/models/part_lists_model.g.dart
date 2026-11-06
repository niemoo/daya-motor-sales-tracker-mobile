// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'part_lists_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PartListsModel _$PartListsModelFromJson(Map<String, dynamic> json) =>
    PartListsModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      totalData: (json['total_data'] as num).toInt(),
      data: (json['data'] as List<dynamic>)
          .map((e) => PartListsDataModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$PartListsModelToJson(PartListsModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'total_data': instance.totalData,
      'data': instance.data,
    };

PartListsDataModel _$PartListsDataModelFromJson(Map<String, dynamic> json) =>
    PartListsDataModel(
      kodePart: json['kode_part'] as String,
      deskripsiPart: json['deskripsi_part'] as String,
    );

Map<String, dynamic> _$PartListsDataModelToJson(PartListsDataModel instance) =>
    <String, dynamic>{
      'kode_part': instance.kodePart,
      'deskripsi_part': instance.deskripsiPart,
    };
