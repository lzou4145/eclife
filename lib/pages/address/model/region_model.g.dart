// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'region_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegionResp _$RegionRespFromJson(Map<String, dynamic> json) => RegionResp()
  ..code = (json['code'] as num?)?.toInt()
  ..message = json['message'] as String?
  ..result = (json['result'] as List<dynamic>?)
      ?.map((e) => RegionOptionVO.fromJson(e as Map<String, dynamic>))
      .toList();

Map<String, dynamic> _$RegionRespToJson(RegionResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

RegionOptionVO _$RegionOptionVOFromJson(Map<String, dynamic> json) =>
    RegionOptionVO()
      ..value = (json['value'] as num?)?.toInt()
      ..label = json['label'] as String?
      ..leaf = json['leaf'] as bool?
      ..code = json['code'] as String?;

Map<String, dynamic> _$RegionOptionVOToJson(RegionOptionVO instance) =>
    <String, dynamic>{
      'value': instance.value,
      'label': instance.label,
      'leaf': instance.leaf,
      'code': instance.code,
    };
