import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ProductReviceSummaryResp.g.dart';

@JsonSerializable()
class ProductReviceSummaryResp extends BaseResp {
  ShopSkuReviewSummaryVO? result;
  ProductReviceSummaryResp();
  factory ProductReviceSummaryResp.fromJson(Map<String, dynamic> json) =>
      _$ProductReviceSummaryRespFromJson(json);
  @override
  ProductReviceSummaryResp parseFromMap(Map<String, dynamic> map) {
    return ProductReviceSummaryResp.fromJson(map);
  }
}

@JsonSerializable()
class ShopSkuReviewSummaryVO {
  String? sku;
  int? reviewCount;
  double? averageScore;
  ShopSkuReviewSummaryVO();
  factory ShopSkuReviewSummaryVO.fromJson(Map<String, dynamic> json) =>
      _$ShopSkuReviewSummaryVOFromJson(json);
  @override
  ShopSkuReviewSummaryVO parseFromMap(Map<String, dynamic> map) {
    return ShopSkuReviewSummaryVO.fromJson(map);
  }
}
