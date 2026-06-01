// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ProductDetailResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductDetailResp _$ProductDetailRespFromJson(Map<String, dynamic> json) =>
    ProductDetailResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = json['result'] == null
          ? null
          : ProductDetailData.fromJson(json['result'] as Map<String, dynamic>);

Map<String, dynamic> _$ProductDetailRespToJson(ProductDetailResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

ProductDetailData _$ProductDetailDataFromJson(Map<String, dynamic> json) =>
    ProductDetailData()
      ..id = json['id'] as String?
      ..sku = json['sku'] as String?
      ..skuType = (json['skuType'] as num?)?.toInt()
      ..enRemark = json['enRemark'] as String?
      ..size = json['size'] as String?
      ..description = json['description'] as String?
      ..price = (json['price'] as num?)?.toDouble()
      ..listPrice = (json['listPrice'] as num?)?.toDouble()
      ..colorName = json['colorName'] as String?
      ..firstCategoryName = json['firstCategoryName'] as String?
      ..secondCategoryName = json['secondCategoryName'] as String?
      ..images = (json['images'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList()
      ..at = json['at'] as String?
      ..availableQty = (json['availableQty'] as num?)?.toInt()
      ..stockStatus = json['stockStatus'] as String?
      ..colorOptions = (json['colorOptions'] as List<dynamic>?)
          ?.map((e) => ShopSkuColorOptionVO.fromJson(e as Map<String, dynamic>))
          .toList()
      ..currentColorName = json['currentColorName'] as String?
      ..material = json['material'] as String?
      ..dimensions = json['dimensions'] as String?
      ..weight = (json['weight'] as num?)?.toDouble()
      ..weightText = json['weightText'] as String?
      ..assembly = json['assembly'] as String?
      ..packaging = json['packaging'] as String?
      ..sourcePlatformName = json['sourcePlatformName'] as String?
      ..sourceLink = json['sourceLink'] as String?;

Map<String, dynamic> _$ProductDetailDataToJson(ProductDetailData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sku': instance.sku,
      'skuType': instance.skuType,
      'enRemark': instance.enRemark,
      'size': instance.size,
      'description': instance.description,
      'price': instance.price,
      'listPrice': instance.listPrice,
      'colorName': instance.colorName,
      'firstCategoryName': instance.firstCategoryName,
      'secondCategoryName': instance.secondCategoryName,
      'images': instance.images,
      'at': instance.at,
      'availableQty': instance.availableQty,
      'stockStatus': instance.stockStatus,
      'colorOptions': instance.colorOptions,
      'currentColorName': instance.currentColorName,
      'material': instance.material,
      'dimensions': instance.dimensions,
      'weight': instance.weight,
      'weightText': instance.weightText,
      'assembly': instance.assembly,
      'packaging': instance.packaging,
      'sourcePlatformName': instance.sourcePlatformName,
      'sourceLink': instance.sourceLink,
    };

ShopSkuColorOptionVO _$ShopSkuColorOptionVOFromJson(
  Map<String, dynamic> json,
) => ShopSkuColorOptionVO()
  ..skuId = json['skuId'] as String?
  ..skuCode = json['skuCode'] as String?
  ..colorName = json['colorName'] as String?
  ..sortNo = (json['sortNo'] as num?)?.toInt()
  ..isDefault = (json['isDefault'] as num?)?.toInt();

Map<String, dynamic> _$ShopSkuColorOptionVOToJson(
  ShopSkuColorOptionVO instance,
) => <String, dynamic>{
  'skuId': instance.skuId,
  'skuCode': instance.skuCode,
  'colorName': instance.colorName,
  'sortNo': instance.sortNo,
  'isDefault': instance.isDefault,
};
