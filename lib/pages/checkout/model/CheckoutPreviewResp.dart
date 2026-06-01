import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'CheckoutPreviewResp.g.dart';

@JsonSerializable()
class CheckoutPreviewResp extends BaseResp {
  String? checkoutToken;
  CheckoutPreviewResp();

  factory CheckoutPreviewResp.fromJson(Map<String, dynamic> json) =>
      _$CheckoutPreviewRespFromJson(json);

  @override
  CheckoutPreviewResp parseFromMap(Map<String, dynamic> map) {
    return CheckoutPreviewResp.fromJson(map);
  }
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

@JsonSerializable()
class CheckoutSummaryResponse {
  num? totalLinedPrice;
  num? discount;
  num? couponDiscount;

  /// 多张券以逗号拼接
  String? couponCode;
  num? shipping;
  num? tax;

  /// 小计（优惠后）
  num? subtotal;

  /// 合计（小计 + 税费）
  num? alltotal;
  List<CheckoutSummaryProductItem>? items;

  CheckoutSummaryResponse();

  factory CheckoutSummaryResponse.fromJson(Map<String, dynamic> json) =>
      _$CheckoutSummaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CheckoutSummaryResponseToJson(this);

  CheckoutSummaryResponse parseFromMap(Map<String, dynamic> map) {
    return CheckoutSummaryResponse.fromJson(map);
  }
}

@JsonSerializable()
class CheckoutSummaryProductItem {
  String? coverImage;
  String? productName;
  num? linedPrice;
  num? salePrice;
  String? size;
  String? color;
  String? colorUrl;
  int? quantity;

  CheckoutSummaryProductItem();

  factory CheckoutSummaryProductItem.fromJson(Map<String, dynamic> json) =>
      _$CheckoutSummaryProductItemFromJson(json);

  Map<String, dynamic> toJson() => _$CheckoutSummaryProductItemToJson(this);

  CheckoutSummaryProductItem parseFromMap(Map<String, dynamic> map) {
    return CheckoutSummaryProductItem.fromJson(map);
  }
}
