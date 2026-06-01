// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'FeaturedListResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FeaturedListResp _$FeaturedListRespFromJson(Map<String, dynamic> json) =>
    FeaturedListResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = json['result'] == null
          ? null
          : FeaturedListResult.fromJson(json['result'] as Map<String, dynamic>);

Map<String, dynamic> _$FeaturedListRespToJson(FeaturedListResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

FeaturedListResult _$FeaturedListResultFromJson(Map<String, dynamic> json) =>
    FeaturedListResult()
      ..records = (json['records'] as List<dynamic>?)
          ?.map((e) => ShopSkuCardVO.fromJson(e as Map<String, dynamic>))
          .toList();

Map<String, dynamic> _$FeaturedListResultToJson(FeaturedListResult instance) =>
    <String, dynamic>{'records': instance.records};

ShopSkuCardVO _$ShopSkuCardVOFromJson(Map<String, dynamic> json) =>
    ShopSkuCardVO()
      ..id = json['id'] as String?
      ..sku = json['sku'] as String?
      ..skuType = (json['skuType'] as num?)?.toInt()
      ..enRemark = json['enRemark'] as String?
      ..price = (json['price'] as num?)?.toDouble()
      ..listPrice = (json['listPrice'] as num?)?.toDouble()
      ..firstCategoryName = json['firstCategoryName'] as String?
      ..secondCategoryName = json['secondCategoryName'] as String?
      ..mainImage = json['mainImage'] as String?;

Map<String, dynamic> _$ShopSkuCardVOToJson(ShopSkuCardVO instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sku': instance.sku,
      'skuType': instance.skuType,
      'enRemark': instance.enRemark,
      'price': instance.price,
      'listPrice': instance.listPrice,
      'firstCategoryName': instance.firstCategoryName,
      'secondCategoryName': instance.secondCategoryName,
      'mainImage': instance.mainImage,
    };
