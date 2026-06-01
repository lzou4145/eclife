// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'TrendingListResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TrendingListResp _$TrendingListRespFromJson(Map<String, dynamic> json) =>
    TrendingListResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = (json['result'] as List<dynamic>?)
          ?.map((e) => ShopSkuCardVO.fromJson(e as Map<String, dynamic>))
          .toList();

Map<String, dynamic> _$TrendingListRespToJson(TrendingListResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };
