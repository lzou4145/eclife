// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ProductReviewDetailResp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductReviewDetailResp _$ProductReviewDetailRespFromJson(
  Map<String, dynamic> json,
) => ProductReviewDetailResp()
  ..code = (json['code'] as num?)?.toInt()
  ..message = json['message'] as String?
  ..result = json['result'] == null
      ? null
      : PageShopSkuReviewItemVO.fromJson(
          json['result'] as Map<String, dynamic>,
        );

Map<String, dynamic> _$ProductReviewDetailRespToJson(
  ProductReviewDetailResp instance,
) => <String, dynamic>{
  'code': instance.code,
  'message': instance.message,
  'result': instance.result,
};

PageShopSkuReviewItemVO _$PageShopSkuReviewItemVOFromJson(
  Map<String, dynamic> json,
) => PageShopSkuReviewItemVO()
  ..records = (json['records'] as List<dynamic>?)
      ?.map((e) => ShopSkuReviewItemVO.fromJson(e as Map<String, dynamic>))
      .toList();

Map<String, dynamic> _$PageShopSkuReviewItemVOToJson(
  PageShopSkuReviewItemVO instance,
) => <String, dynamic>{'records': instance.records};

ShopSkuReviewItemVO _$ShopSkuReviewItemVOFromJson(Map<String, dynamic> json) =>
    ShopSkuReviewItemVO()
      ..userName = json['userName'] as String?
      ..score = (json['score'] as num?)?.toInt()
      ..content = json['content'] as String?
      ..images = (json['images'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList()
      ..reviewTime = json['reviewTime'] as String?;

Map<String, dynamic> _$ShopSkuReviewItemVOToJson(
  ShopSkuReviewItemVO instance,
) => <String, dynamic>{
  'userName': instance.userName,
  'score': instance.score,
  'content': instance.content,
  'images': instance.images,
  'reviewTime': instance.reviewTime,
};
