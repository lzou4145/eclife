import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'FeaturedListResp.g.dart';

@JsonSerializable()
class FeaturedListResp extends BaseResp {
  FeaturedListResult? result;
  FeaturedListResp();
  factory FeaturedListResp.fromJson(Map<String, dynamic> json) =>
      _$FeaturedListRespFromJson(json);
  @override
  FeaturedListResp parseFromMap(Map<String, dynamic> map) {
    return FeaturedListResp.fromJson(map);
  }
}

@JsonSerializable()
class FeaturedListResult {
  List<ShopSkuCardVO>? records;

  FeaturedListResult();
  factory FeaturedListResult.fromJson(Map<String, dynamic> json) =>
      _$FeaturedListResultFromJson(json);
  @override
  FeaturedListResult parseFromMap(Map<String, dynamic> map) {
    return FeaturedListResult.fromJson(map);
  }
}

@JsonSerializable()
class ShopSkuCardVO {
  String? id; // SKU 主键
  String? sku; // SKU 编码
  int? skuType; // SKU 类型（0样品/1商品/3推荐品）
  String? enRemark; // 英文描述/名称
  double? price; // 当前价格
  double? listPrice; // 划线价
  String? firstCategoryName; // 商品大类名称
  String? secondCategoryName; // 商品小类名称（来源 tagCode=second_category 的 labelEn）
  String? mainImage; // 主图 URL

  ShopSkuCardVO();
  factory ShopSkuCardVO.fromJson(Map<String, dynamic> json) =>
      _$ShopSkuCardVOFromJson(json);
  @override
  ShopSkuCardVO parseFromMap(Map<String, dynamic> map) {
    return ShopSkuCardVO.fromJson(map);
  }
}
