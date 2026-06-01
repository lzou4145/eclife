import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/product/model/FeaturedListResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ProductSearchResultResp.g.dart';

/// 商品搜索分页列表 `/app/shop/skus/search`
@JsonSerializable()
class ProductSearchResultResp extends BaseResp {
  PageShopSkuCardVO? result;

  ProductSearchResultResp();

  factory ProductSearchResultResp.fromJson(Map<String, dynamic> json) =>
      _$ProductSearchResultRespFromJson(json);

  @override
  ProductSearchResultResp parseFromMap(Map<String, dynamic> map) {
    return ProductSearchResultResp.fromJson(map);
  }
}

/// ResultPageShopSkuCardVO
@JsonSerializable()
class PageShopSkuCardVO {
  List<ShopSkuCardVO>? records;
  int? total;
  int? size;
  int? current;
  List<MpOrderItem>? orders;
  bool? optimizeCountSql;
  bool? searchCount;
  bool? optimizeJoinOfCountSql;
  String? countId;
  int? maxLimit;

  PageShopSkuCardVO();

  factory PageShopSkuCardVO.fromJson(Map<String, dynamic> json) =>
      _$PageShopSkuCardVOFromJson(json);

  Map<String, dynamic> toJson() => _$PageShopSkuCardVOToJson(this);
}

@JsonSerializable()
class MpOrderItem {
  String? column;
  bool? asc;

  MpOrderItem();

  factory MpOrderItem.fromJson(Map<String, dynamic> json) =>
      _$MpOrderItemFromJson(json);

  Map<String, dynamic> toJson() => _$MpOrderItemToJson(this);
}
