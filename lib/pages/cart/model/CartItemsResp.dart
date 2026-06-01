import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'CartItemsResp.g.dart';

@JsonSerializable()
class CartItemsResp extends BaseResp {
  CartPageVO? result;

  CartItemsResp();

  factory CartItemsResp.fromJson(Map<String, dynamic> json) =>
      _$CartItemsRespFromJson(json);

  @override
  CartItemsResp parseFromMap(Map<String, dynamic> map) {
    return CartItemsResp.fromJson(map);
  }
}

@JsonSerializable()
class CartPageVO {
  List<CbEclifeSkuCart>? items;
  int? totalQuantity;
  int? checkedQuantity;
  double? checkedTotalAmount;
  double? checkedTotalLinedAmount;
  double? checkedTotalDiscount;
  double? checkedShipping;
  bool? allChecked;

  CartPageVO();

  factory CartPageVO.fromJson(Map<String, dynamic> json) =>
      _$CartPageVOFromJson(json);

  Map<String, dynamic> toJson() => _$CartPageVOToJson(this);
}

@JsonSerializable()
class CbEclifeSkuCart {
  String? id;
  String? consumerId;
  String? sessionId;
  String? sku;
  String? skuId;
  String? fatherSkuId;
  int? skuType;
  int? quantity;
  int? isChecked;
  String? createBy;
  String? createTime;
  String? updateBy;
  String? updateTime;
  String? sysOrgCode;
  num? price;
  num? addTimePrice;
  num? linedPrice;
  num? addTimeListPrice;
  int? stock;
  int? addTimeStock;
  int? stockStatus;
  bool? priceChanged;
  String? enRemark;
  String? size;
  String? imgUrl;
  String? renderingImage;
  String? colorImageUrl;
  String? productMaterial;
  String? productSeries;
  List<String>? imgUrlList;
  bool? enoughStock;
  bool? isPriced;

  List<CbEclifeSkuCart>? alternates;
  bool? valid;
  String? invalidReason;

  CbEclifeSkuCart();

  factory CbEclifeSkuCart.fromJson(Map<String, dynamic> json) =>
      _$CbEclifeSkuCartFromJson(json);

  Map<String, dynamic> toJson() => _$CbEclifeSkuCartToJson(this);
}

@JsonSerializable()
class CartCountResp extends BaseResp {
  int? result;

  CartCountResp();

  factory CartCountResp.fromJson(Map<String, dynamic> json) =>
      _$CartCountRespFromJson(json);

  @override
  CartCountResp parseFromMap(Map<String, dynamic> map) {
    return CartCountResp.fromJson(map);
  }
}

@JsonSerializable()
class CartAddItemResp extends BaseResp {
  int? result;

  CartAddItemResp();

  factory CartAddItemResp.fromJson(Map<String, dynamic> json) =>
      _$CartAddItemRespFromJson(json);

  @override
  CartAddItemResp parseFromMap(Map<String, dynamic> map) {
    return CartAddItemResp.fromJson(map);
  }

  Map<String, dynamic> toJson() => _$CartAddItemRespToJson(this);
}
