import 'package:eclife/network/response/BaseResp.dart';
import 'package:eclife/pages/address/model/address_model.dart';
import 'package:eclife/pages/cart/model/CouponModel.dart';
import 'package:json_annotation/json_annotation.dart';

part 'OrderModel.g.dart';

/// 订单创建入参（对应 OpenAPI `OrderCreateRequestV2`）
@JsonSerializable(explicitToJson: true)
class CreateOrderReq {
  /// 结算令牌
  String? checkoutToken;

  /// 支付方式（如 `paypal`）
  String? payMode;

  /// 订单地址信息
  OrderAddressInfo? addressInfo;

  /// 幂等键（可选）
  String? idempotencyKey;

  CreateOrderReq({
    this.checkoutToken,
    this.payMode,
    this.addressInfo,
    this.idempotencyKey,
  });

  factory CreateOrderReq.fromJson(Map<String, dynamic> json) =>
      _$CreateOrderReqFromJson(json);

  Map<String, dynamic> toJson() => _$CreateOrderReqToJson(this);
}

/// 订单地址信息（对应 OpenAPI `OrderAddressInfoDTO`）
@JsonSerializable()
class OrderAddressInfo {
  String? shippingUserName;
  String? shippingCountryCode;
  String? shippingCountry;
  String? shippingState;
  String? shippingCity;
  String? shippingDetail;
  String? shippingDetail2;
  String? shippingTel;
  String? shippingZipCode;

  String? billingUserName;
  String? billingCountry;
  String? billingState;
  String? billingCity;
  String? billingDetail;
  String? billingDetail2;
  String? billingTel;
  String? billingZipCode;

  /// `true`：账单地址从收货地址复制；`false`：账单地址需单独填写
  bool? billingSameAsShipping;
  String? mail;

  OrderAddressInfo();

  OrderAddressInfo.withAddressInfo(
    AddressDTO? shippingAddress,
    AddressDTO? billingAddress,
    bool this.billingSameAsShipping,
  ) {
    shippingUserName = shippingAddress?.recipientName;
    shippingCountryCode = shippingAddress?.country;
    shippingCountry = shippingAddress?.country;
    shippingState = shippingAddress?.state;
    shippingCity = shippingAddress?.city;
    shippingDetail = shippingAddress?.detail;
    shippingDetail2 = shippingAddress?.detail1;
    shippingTel = shippingAddress?.phone;
    shippingZipCode = shippingAddress?.postcode;
    mail = shippingAddress?.mail;
    billingUserName = billingAddress?.recipientName;
    billingCountry = billingAddress?.country;
    billingState = billingAddress?.state;
    billingCity = billingAddress?.city;
    billingDetail = billingAddress?.detail;
    billingDetail2 = billingAddress?.detail1;
    billingTel = billingAddress?.phone;
    billingZipCode = billingAddress?.postcode;
  }

  factory OrderAddressInfo.fromJson(Map<String, dynamic> json) =>
      _$OrderAddressInfoFromJson(json);

  Map<String, dynamic> toJson() => _$OrderAddressInfoToJson(this);
}

/// 创建订单响应（对应 OpenAPI `ResultOrderCreateResponseV2` 的 `code`/`message`/`result`）
@JsonSerializable()
class CreateOrderResp extends BaseResp {
  OrderCreateResponseV2? result;

  CreateOrderResp();

  factory CreateOrderResp.fromJson(Map<String, dynamic> json) =>
      _$CreateOrderRespFromJson(json);

  @override
  CreateOrderResp parseFromMap(Map<String, dynamic> map) {
    return CreateOrderResp.fromJson(map);
  }
}

/// 订单创建结果（对应 OpenAPI `OrderCreateResponseV2`）
@JsonSerializable()
class OrderCreateResponseV2 {
  String? errorCode;
  String? errorMessage;
  String? orderNumber;
  double? baseAmount;
  double? couponDiscountTotal;
  double? payableAmount;
  String? payMode;
  List<AppliedCoupon>? appliedCoupons;

  OrderCreateResponseV2();

  factory OrderCreateResponseV2.fromJson(Map<String, dynamic> json) =>
      _$OrderCreateResponseV2FromJson(json);

  Map<String, dynamic> toJson() => _$OrderCreateResponseV2ToJson(this);
}

/// 业务支付创建请求（对应 OpenAPI `PaymentCreateV2Req`）
@JsonSerializable()
class PaymentCreateV2Req {
  /// 订单支付：订单号 order_number；兑换支付：兑换单 ID
  String? bizId;

  /// `ORDER` = 订单支付；`REDEEM` = 兑换支付
  String? bizType;

  PaymentCreateV2Req();

  factory PaymentCreateV2Req.fromJson(Map<String, dynamic> json) =>
      _$PaymentCreateV2ReqFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentCreateV2ReqToJson(this);
}

/// 创建支付订单响应（对应 OpenAPI `ResultPaymentCreateV2Resp` 的 `code`/`message`/`result`）
@JsonSerializable()
class CreatePayResp extends BaseResp {
  PaymentCreateV2Resp? result;

  CreatePayResp();

  factory CreatePayResp.fromJson(Map<String, dynamic> json) =>
      _$CreatePayRespFromJson(json);

  @override
  CreatePayResp parseFromMap(Map<String, dynamic> map) {
    return CreatePayResp.fromJson(map);
  }
}

/// v2 支付创建结果（对应 OpenAPI `PaymentCreateV2Resp`）
@JsonSerializable()
class PaymentCreateV2Resp {
  String? bizId;
  String? bizType;

  /// 当前 v2 用于 PayPal SDK，一般为 `PAYPAL`
  String? mode;

  /// PayPal `orderId`，供移动端 SDK 授权与支付
  String? payPalOrderId;

  /// 可选，调试或降级 Web 跳转
  String? approveUrl;

  /// 过期时间（America/Los_Angeles）
  String? expireTime;

  String? applePayUrl;

  PaymentCreateV2Resp();

  factory PaymentCreateV2Resp.fromJson(Map<String, dynamic> json) =>
      _$PaymentCreateV2RespFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentCreateV2RespToJson(this);

  @override
  PaymentCreateV2Resp parseFromMap(Map<String, dynamic> map) {
    return PaymentCreateV2Resp.fromJson(map);
  }
}
