// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'OrderModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateOrderReq _$CreateOrderReqFromJson(Map<String, dynamic> json) =>
    CreateOrderReq(
      checkoutToken: json['checkoutToken'] as String?,
      payMode: json['payMode'] as String?,
      addressInfo: json['addressInfo'] == null
          ? null
          : OrderAddressInfo.fromJson(
              json['addressInfo'] as Map<String, dynamic>,
            ),
      idempotencyKey: json['idempotencyKey'] as String?,
    );

Map<String, dynamic> _$CreateOrderReqToJson(CreateOrderReq instance) =>
    <String, dynamic>{
      'checkoutToken': instance.checkoutToken,
      'payMode': instance.payMode,
      'addressInfo': instance.addressInfo?.toJson(),
      'idempotencyKey': instance.idempotencyKey,
    };

OrderAddressInfo _$OrderAddressInfoFromJson(Map<String, dynamic> json) =>
    OrderAddressInfo()
      ..shippingUserName = json['shippingUserName'] as String?
      ..shippingCountryCode = json['shippingCountryCode'] as String?
      ..shippingCountry = json['shippingCountry'] as String?
      ..shippingState = json['shippingState'] as String?
      ..shippingCity = json['shippingCity'] as String?
      ..shippingDetail = json['shippingDetail'] as String?
      ..shippingDetail2 = json['shippingDetail2'] as String?
      ..shippingTel = json['shippingTel'] as String?
      ..shippingZipCode = json['shippingZipCode'] as String?
      ..billingUserName = json['billingUserName'] as String?
      ..billingCountry = json['billingCountry'] as String?
      ..billingState = json['billingState'] as String?
      ..billingCity = json['billingCity'] as String?
      ..billingDetail = json['billingDetail'] as String?
      ..billingDetail2 = json['billingDetail2'] as String?
      ..billingTel = json['billingTel'] as String?
      ..billingZipCode = json['billingZipCode'] as String?
      ..billingSameAsShipping = json['billingSameAsShipping'] as bool?
      ..mail = json['mail'] as String?;

Map<String, dynamic> _$OrderAddressInfoToJson(OrderAddressInfo instance) =>
    <String, dynamic>{
      'shippingUserName': instance.shippingUserName,
      'shippingCountryCode': instance.shippingCountryCode,
      'shippingCountry': instance.shippingCountry,
      'shippingState': instance.shippingState,
      'shippingCity': instance.shippingCity,
      'shippingDetail': instance.shippingDetail,
      'shippingDetail2': instance.shippingDetail2,
      'shippingTel': instance.shippingTel,
      'shippingZipCode': instance.shippingZipCode,
      'billingUserName': instance.billingUserName,
      'billingCountry': instance.billingCountry,
      'billingState': instance.billingState,
      'billingCity': instance.billingCity,
      'billingDetail': instance.billingDetail,
      'billingDetail2': instance.billingDetail2,
      'billingTel': instance.billingTel,
      'billingZipCode': instance.billingZipCode,
      'billingSameAsShipping': instance.billingSameAsShipping,
      'mail': instance.mail,
    };

CreateOrderResp _$CreateOrderRespFromJson(Map<String, dynamic> json) =>
    CreateOrderResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = json['result'] == null
          ? null
          : OrderCreateResponseV2.fromJson(
              json['result'] as Map<String, dynamic>,
            );

Map<String, dynamic> _$CreateOrderRespToJson(CreateOrderResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

OrderCreateResponseV2 _$OrderCreateResponseV2FromJson(
  Map<String, dynamic> json,
) => OrderCreateResponseV2()
  ..errorCode = json['errorCode'] as String?
  ..errorMessage = json['errorMessage'] as String?
  ..orderNumber = json['orderNumber'] as String?
  ..baseAmount = (json['baseAmount'] as num?)?.toDouble()
  ..couponDiscountTotal = (json['couponDiscountTotal'] as num?)?.toDouble()
  ..payableAmount = (json['payableAmount'] as num?)?.toDouble()
  ..payMode = json['payMode'] as String?
  ..appliedCoupons = (json['appliedCoupons'] as List<dynamic>?)
      ?.map((e) => AppliedCoupon.fromJson(e as Map<String, dynamic>))
      .toList();

Map<String, dynamic> _$OrderCreateResponseV2ToJson(
  OrderCreateResponseV2 instance,
) => <String, dynamic>{
  'errorCode': instance.errorCode,
  'errorMessage': instance.errorMessage,
  'orderNumber': instance.orderNumber,
  'baseAmount': instance.baseAmount,
  'couponDiscountTotal': instance.couponDiscountTotal,
  'payableAmount': instance.payableAmount,
  'payMode': instance.payMode,
  'appliedCoupons': instance.appliedCoupons,
};

PaymentCreateV2Req _$PaymentCreateV2ReqFromJson(Map<String, dynamic> json) =>
    PaymentCreateV2Req()
      ..bizId = json['bizId'] as String?
      ..bizType = json['bizType'] as String?;

Map<String, dynamic> _$PaymentCreateV2ReqToJson(PaymentCreateV2Req instance) =>
    <String, dynamic>{'bizId': instance.bizId, 'bizType': instance.bizType};

CreatePayResp _$CreatePayRespFromJson(Map<String, dynamic> json) =>
    CreatePayResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = json['result'] == null
          ? null
          : PaymentCreateV2Resp.fromJson(
              json['result'] as Map<String, dynamic>,
            );

Map<String, dynamic> _$CreatePayRespToJson(CreatePayResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

PaymentCreateV2Resp _$PaymentCreateV2RespFromJson(Map<String, dynamic> json) =>
    PaymentCreateV2Resp()
      ..bizId = json['bizId'] as String?
      ..bizType = json['bizType'] as String?
      ..mode = json['mode'] as String?
      ..payPalOrderId = json['payPalOrderId'] as String?
      ..approveUrl = json['approveUrl'] as String?
      ..expireTime = json['expireTime'] as String?
      ..applePayUrl = json['applePayUrl'] as String?;

Map<String, dynamic> _$PaymentCreateV2RespToJson(
  PaymentCreateV2Resp instance,
) => <String, dynamic>{
  'bizId': instance.bizId,
  'bizType': instance.bizType,
  'mode': instance.mode,
  'payPalOrderId': instance.payPalOrderId,
  'approveUrl': instance.approveUrl,
  'expireTime': instance.expireTime,
  'applePayUrl': instance.applePayUrl,
};
