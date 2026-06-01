// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ProductReviceSummaryResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductReviceSummaryResp _$ProductReviceSummaryRespFromJson(
  Map<String, dynamic> json,
) => ProductReviceSummaryResp()
  ..code = (json['code'] as num?)?.toInt()
  ..message = json['message'] as String?
  ..result = json['result'] == null
      ? null
      : ShopSkuReviewSummaryVO.fromJson(json['result'] as Map<String, dynamic>);

Map<String, dynamic> _$ProductReviceSummaryRespToJson(
  ProductReviceSummaryResp instance,
) => <String, dynamic>{
  'code': instance.code,
  'message': instance.message,
  'result': instance.result,
};

ShopSkuReviewSummaryVO _$ShopSkuReviewSummaryVOFromJson(
  Map<String, dynamic> json,
) => ShopSkuReviewSummaryVO()
  ..sku = json['sku'] as String?
  ..reviewCount = (json['reviewCount'] as num?)?.toInt()
  ..averageScore = (json['averageScore'] as num?)?.toDouble();

Map<String, dynamic> _$ShopSkuReviewSummaryVOToJson(
  ShopSkuReviewSummaryVO instance,
) => <String, dynamic>{
  'sku': instance.sku,
  'reviewCount': instance.reviewCount,
  'averageScore': instance.averageScore,
};
