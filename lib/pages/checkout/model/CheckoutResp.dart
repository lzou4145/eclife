import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'CheckoutResp.g.dart';

@JsonSerializable()
class CheckoutPreviewResp extends BaseResp {
  CartCouponPreviewResponse? result;
  CheckoutPreviewResp();
  factory CheckoutPreviewResp.fromJson(Map<String, dynamic> json) =>
      _$CheckoutPreviewRespFromJson(json);
  @override
  CheckoutPreviewResp parseFromMap(Map<String, dynamic> map) {
    return CheckoutPreviewResp.fromJson(map);
  }
}

@JsonSerializable()
class CartCouponPreviewResponse {
  String? checkoutToken;
  CartCouponPreviewResponse();

  factory CartCouponPreviewResponse.fromJson(Map<String, dynamic> json) =>
      _$CartCouponPreviewResponseFromJson(json);
}

@JsonSerializable()
class CheckoutSummaryResp extends BaseResp {
  CheckoutSummaryResponse? result;

  CheckoutSummaryResp();

  factory CheckoutSummaryResp.fromJson(Map<String, dynamic> json) =>
      _$CheckoutSummaryRespFromJson(json);

  @override
  CheckoutSummaryResp parseFromMap(Map<String, dynamic> map) {
    return CheckoutSummaryResp.fromJson(map);
  }
}

/// 结算汇总：价格汇总与商品列表（对应 OpenAPI `CheckoutSummaryResponse`）
@JsonSerializable()
class CheckoutSummaryResponse {
  /// 总划线价
  double? totalLinedPrice;

  /// 折扣金额
  double? discount;

  /// 优惠券折扣金额
  double? couponDiscount;

  /// 优惠券 code（多张券以逗号拼接）
  String? couponCode;

  /// 运费
  double? shipping;

  /// 税费
  double? tax;

  /// 小计金额（优惠后的最终金额）
  double? subtotal;

  /// 合计金额（小计 + 税费）
  double? alltotal;

  /// 商品列表
  List<CheckoutSummaryProductItem>? items;

  CheckoutSummaryResponse();

  factory CheckoutSummaryResponse.fromJson(Map<String, dynamic> json) =>
      _$CheckoutSummaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CheckoutSummaryResponseToJson(this);

  @override
  CheckoutSummaryResponse parseFromMap(Map<String, dynamic> map) {
    return CheckoutSummaryResponse.fromJson(map);
  }
}

@JsonSerializable()
class CheckoutSummaryProductItem {
  String? coverImage;
  String? productName;
  double? linedPrice;
  double? salePrice;
  String? size;
  String? color;
  String? colorUrl;
  int? quantity;

  CheckoutSummaryProductItem();

  factory CheckoutSummaryProductItem.fromJson(Map<String, dynamic> json) =>
      _$CheckoutSummaryProductItemFromJson(json);

  Map<String, dynamic> toJson() => _$CheckoutSummaryProductItemToJson(this);

  @override
  CheckoutSummaryProductItem parseFromMap(Map<String, dynamic> map) {
    return CheckoutSummaryProductItem.fromJson(map);
  }
}
