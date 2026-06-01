// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'CategoryFirstResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryFirstResp _$CategoryFirstRespFromJson(Map<String, dynamic> json) =>
    CategoryFirstResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = (json['result'] as List<dynamic>?)
          ?.map((e) => ShopCategoryFirstVO.fromJson(e as Map<String, dynamic>))
          .toList();

Map<String, dynamic> _$CategoryFirstRespToJson(CategoryFirstResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

ShopCategoryFirstVO _$ShopCategoryFirstVOFromJson(Map<String, dynamic> json) =>
    ShopCategoryFirstVO()
      ..id = json['id'] as String?
      ..name = json['name'] as String?
      ..image = json['image'] as String?
      ..goodsCount = (json['goodsCount'] as num?)?.toInt()
      ..sortNo = (json['sortNo'] as num?)?.toInt()
      ..clickCount = (json['clickCount'] as num?)?.toInt();

Map<String, dynamic> _$ShopCategoryFirstVOToJson(
  ShopCategoryFirstVO instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'image': instance.image,
  'goodsCount': instance.goodsCount,
  'sortNo': instance.sortNo,
  'clickCount': instance.clickCount,
};
