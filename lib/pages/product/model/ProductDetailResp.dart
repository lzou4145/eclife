import 'package:eclife/network/response/BaseResp.dart';
import 'package:get/get.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ProductDetailResp.g.dart';

@JsonSerializable()
class ProductDetailResp extends BaseResp {
  ProductDetailData? result;
  ProductDetailResp();

  static ShopSkuColorOptionVO? getDefaultColor(
    List<ShopSkuColorOptionVO>? colorOptions,
  ) {
    return colorOptions?.firstWhereOrNull((element) => element.isDefault == 1);
  }

  factory ProductDetailResp.fromJson(Map<String, dynamic> json) =>
      _$ProductDetailRespFromJson(json);
  @override
  ProductDetailResp parseFromMap(Map<String, dynamic> map) {
    return ProductDetailResp.fromJson(map);
  }
}

@JsonSerializable()
class ProductDetailData {
  String? id;
  String? sku;
  int? skuType;
  String? enRemark;
  String? size;
  String? description;
  double? price;
  double? listPrice;
  String? colorName;
  String? firstCategoryName;
  String? secondCategoryName;
  List<String>? images;
  String? at;
  int? availableQty;
  String? stockStatus;
  List<ShopSkuColorOptionVO>? colorOptions;
  String? currentColorName;
  String? material;
  String? dimensions;
  double? weight;
  String? weightText;
  String? assembly;
  String? packaging;
  String? sourcePlatformName;
  String? sourceLink;

  ProductDetailData();
  factory ProductDetailData.fromJson(Map<String, dynamic> json) =>
      _$ProductDetailDataFromJson(json);
  @override
  ProductDetailData parseFromMap(Map<String, dynamic> map) {
    return ProductDetailData.fromJson(map);
  }
}

@JsonSerializable()
class ShopSkuColorOptionVO {
  String? skuId;
  String? skuCode;
  String? colorName;
  int? sortNo;
  int? isDefault;
  ShopSkuColorOptionVO();
  factory ShopSkuColorOptionVO.fromJson(Map<String, dynamic> json) =>
      _$ShopSkuColorOptionVOFromJson(json);
  @override
  ShopSkuColorOptionVO parseFromMap(Map<String, dynamic> map) {
    return ShopSkuColorOptionVO.fromJson(map);
  }
}
