// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'CategorySecondResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategorySecondResp _$CategorySecondRespFromJson(Map<String, dynamic> json) =>
    CategorySecondResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = (json['result'] as List<dynamic>?)
          ?.map((e) => ShopCategorySecondVO.fromJson(e as Map<String, dynamic>))
          .toList();

Map<String, dynamic> _$CategorySecondRespToJson(CategorySecondResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

ShopCategorySecondVO _$ShopCategorySecondVOFromJson(
  Map<String, dynamic> json,
) => ShopCategorySecondVO()
  ..id = json['id'] as String?
  ..name = json['name'] as String?
  ..image = json['image'] as String?
  ..goodsCount = (json['goodsCount'] as num?)?.toInt()
  ..sortNo = (json['sortNo'] as num?)?.toInt()
  ..clickCount = (json['clickCount'] as num?)?.toInt()
  ..firstId = json['firstId'] as String?;

Map<String, dynamic> _$ShopCategorySecondVOToJson(
  ShopCategorySecondVO instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'image': instance.image,
  'goodsCount': instance.goodsCount,
  'sortNo': instance.sortNo,
  'clickCount': instance.clickCount,
  'firstId': instance.firstId,
};
