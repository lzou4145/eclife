import 'package:eclife/network/response/BaseResp.dart';

import 'package:json_annotation/json_annotation.dart';
part 'ProductReviewDetailResp.g.dart';

@JsonSerializable()
class ProductReviewDetailResp extends BaseResp {
  PageShopSkuReviewItemVO? result;
  ProductReviewDetailResp();
  factory ProductReviewDetailResp.fromJson(Map<String, dynamic> json) =>
      _$ProductReviewDetailRespFromJson(json);
  @override
  ProductReviewDetailResp parseFromMap(Map<String, dynamic> map) {
    return ProductReviewDetailResp.fromJson(map);
  }
}

@JsonSerializable()
class PageShopSkuReviewItemVO {
  List<ShopSkuReviewItemVO>? records;
  PageShopSkuReviewItemVO();
  factory PageShopSkuReviewItemVO.fromJson(Map<String, dynamic> json) =>
      _$PageShopSkuReviewItemVOFromJson(json);
  @override
  PageShopSkuReviewItemVO parseFromMap(Map<String, dynamic> map) {
    return PageShopSkuReviewItemVO.fromJson(map);
  }
}

@JsonSerializable()
class ShopSkuReviewItemVO {
  /// 用户名称
  String? userName = "e";

  /// 评分（1-5分）
  int? score = 0;

  /// 评价内容
  String? content = "";

  /// 评价图片列表
  List<String>? images;

  /// 评价时间
  String? reviewTime = "";

  ShopSkuReviewItemVO();
  factory ShopSkuReviewItemVO.fromJson(Map<String, dynamic> json) =>
      _$ShopSkuReviewItemVOFromJson(json);
  @override
  ShopSkuReviewItemVO parseFromMap(Map<String, dynamic> map) {
    return ShopSkuReviewItemVO.fromJson(map);
  }
}
