// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'CouponModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CouponPreviewResp _$CouponPreviewRespFromJson(Map<String, dynamic> json) =>
    CouponPreviewResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = json['result'] == null
          ? null
          : CartCouponPreviewResponse.fromJson(
              json['result'] as Map<String, dynamic>,
            );

Map<String, dynamic> _$CouponPreviewRespToJson(CouponPreviewResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

CartCouponPreviewResponse _$CartCouponPreviewResponseFromJson(
  Map<String, dynamic> json,
) => CartCouponPreviewResponse()
  ..checkoutToken = json['checkoutToken'] as String?
  ..errorCode = json['errorCode'] as String?
  ..errorMessage = json['errorMessage'] as String?
  ..baseAmount = (json['baseAmount'] as num?)?.toDouble()
  ..couponDiscountTotal = (json['couponDiscountTotal'] as num?)?.toDouble()
  ..discount = (json['discount'] as num?)?.toDouble()
  ..payableAmount = (json['payableAmount'] as num?)?.toDouble()
  ..appliedCoupons = (json['appliedCoupons'] as List<dynamic>?)
      ?.map((e) => AppliedCoupon.fromJson(e as Map<String, dynamic>))
      .toList()
  ..rejectedCoupons = (json['rejectedCoupons'] as List<dynamic>?)
      ?.map((e) => RejectedCoupon.fromJson(e as Map<String, dynamic>))
      .toList()
  ..allocation = (json['allocation'] as List<dynamic>?)
      ?.map((e) => Allocation.fromJson(e as Map<String, dynamic>))
      .toList();

Map<String, dynamic> _$CartCouponPreviewResponseToJson(
  CartCouponPreviewResponse instance,
) => <String, dynamic>{
  'checkoutToken': instance.checkoutToken,
  'errorCode': instance.errorCode,
  'errorMessage': instance.errorMessage,
  'baseAmount': instance.baseAmount,
  'couponDiscountTotal': instance.couponDiscountTotal,
  'discount': instance.discount,
  'payableAmount': instance.payableAmount,
  'appliedCoupons': instance.appliedCoupons,
  'rejectedCoupons': instance.rejectedCoupons,
  'allocation': instance.allocation,
};

AppliedCoupon _$AppliedCouponFromJson(Map<String, dynamic> json) =>
    AppliedCoupon()
      ..couponId = json['couponId'] as String?
      ..couponCode = json['couponCode'] as String?
      ..discountAmount = json['discountAmount'] as num?;

Map<String, dynamic> _$AppliedCouponToJson(AppliedCoupon instance) =>
    <String, dynamic>{
      'couponId': instance.couponId,
      'couponCode': instance.couponCode,
      'discountAmount': instance.discountAmount,
    };

RejectedCoupon _$RejectedCouponFromJson(Map<String, dynamic> json) =>
    RejectedCoupon()
      ..couponId = json['couponId'] as String?
      ..reasonCode = json['reasonCode'] as String?
      ..reasonMessage = json['reasonMessage'] as String?
      ..restrictionType = json['restrictionType'] as String?
      ..restrictionDetail = json['restrictionDetail'] as String?;

Map<String, dynamic> _$RejectedCouponToJson(RejectedCoupon instance) =>
    <String, dynamic>{
      'couponId': instance.couponId,
      'reasonCode': instance.reasonCode,
      'reasonMessage': instance.reasonMessage,
      'restrictionType': instance.restrictionType,
      'restrictionDetail': instance.restrictionDetail,
    };

Allocation _$AllocationFromJson(Map<String, dynamic> json) => Allocation()
  ..sku = json['sku'] as String?
  ..orderLineKey = json['orderLineKey'] as String?
  ..discountAmount = json['discountAmount'] as num?;

Map<String, dynamic> _$AllocationToJson(Allocation instance) =>
    <String, dynamic>{
      'sku': instance.sku,
      'orderLineKey': instance.orderLineKey,
      'discountAmount': instance.discountAmount,
    };

CouponUsableResp _$CouponUsableRespFromJson(Map<String, dynamic> json) =>
    CouponUsableResp()
      ..code = (json['code'] as num?)?.toInt()
      ..message = json['message'] as String?
      ..result = json['result'] == null
          ? null
          : CartCouponUsableResponse.fromJson(
              json['result'] as Map<String, dynamic>,
            );

Map<String, dynamic> _$CouponUsableRespToJson(CouponUsableResp instance) =>
    <String, dynamic>{
      'code': instance.code,
      'message': instance.message,
      'result': instance.result,
    };

CartCouponUsableResponse _$CartCouponUsableResponseFromJson(
  Map<String, dynamic> json,
) => CartCouponUsableResponse()
  ..baseAmount = json['baseAmount'] as num?
  ..currency = json['currency'] as String?
  ..pricingContext = json['pricingContext'] == null
      ? null
      : PricingContextDTO.fromJson(
          json['pricingContext'] as Map<String, dynamic>,
        )
  ..usableCoupons = (json['usableCoupons'] as List<dynamic>?)
      ?.map(
        (e) => CartCouponValidationResult.fromJson(e as Map<String, dynamic>),
      )
      .toList()
  ..unusableCoupons = (json['unusableCoupons'] as List<dynamic>?)
      ?.map(
        (e) => CartCouponValidationResult.fromJson(e as Map<String, dynamic>),
      )
      .toList();

Map<String, dynamic> _$CartCouponUsableResponseToJson(
  CartCouponUsableResponse instance,
) => <String, dynamic>{
  'baseAmount': instance.baseAmount,
  'currency': instance.currency,
  'pricingContext': instance.pricingContext,
  'usableCoupons': instance.usableCoupons,
  'unusableCoupons': instance.unusableCoupons,
};

PricingContextDTO _$PricingContextDTOFromJson(Map<String, dynamic> json) =>
    PricingContextDTO()
      ..channel = json['channel'] as String?
      ..region = json['region'] as String?
      ..currency = json['currency'] as String?
      ..customerGroup = json['customerGroup'] as String?
      ..maxStackCount = (json['maxStackCount'] as num?)?.toInt()
      ..ruleHint = json['ruleHint'] as String?;

Map<String, dynamic> _$PricingContextDTOToJson(PricingContextDTO instance) =>
    <String, dynamic>{
      'channel': instance.channel,
      'region': instance.region,
      'currency': instance.currency,
      'customerGroup': instance.customerGroup,
      'maxStackCount': instance.maxStackCount,
      'ruleHint': instance.ruleHint,
    };

CartCouponValidationResult _$CartCouponValidationResultFromJson(
  Map<String, dynamic> json,
) => CartCouponValidationResult()
  ..couponId = json['couponId'] as String?
  ..couponCode = json['couponCode'] as String?
  ..usable = json['usable'] as bool?
  ..templateId = json['templateId'] as String?
  ..templateName = json['templateName'] as String?
  ..discountType = json['discountType'] as String?
  ..discountAmount = json['discountAmount'] as num?
  ..rejectReasonCode = json['rejectReasonCode'] as String?
  ..rejectReasonMessage = json['rejectReasonMessage'] as String?
  ..restrictionType = json['restrictionType'] as String?
  ..restrictionDetail = json['restrictionDetail'] as String?
  ..validTo = json['validTo'] as String?
  ..minimumSpendHint = json['minimumSpendHint'] as String?
  ..maxDiscountHint = json['maxDiscountHint'] as String?
  ..discountDescription = json['discountDescription'] as String?;

Map<String, dynamic> _$CartCouponValidationResultToJson(
  CartCouponValidationResult instance,
) => <String, dynamic>{
  'couponId': instance.couponId,
  'couponCode': instance.couponCode,
  'usable': instance.usable,
  'templateId': instance.templateId,
  'templateName': instance.templateName,
  'discountType': instance.discountType,
  'discountAmount': instance.discountAmount,
  'rejectReasonCode': instance.rejectReasonCode,
  'rejectReasonMessage': instance.rejectReasonMessage,
  'restrictionType': instance.restrictionType,
  'restrictionDetail': instance.restrictionDetail,
  'validTo': instance.validTo,
  'minimumSpendHint': instance.minimumSpendHint,
  'maxDiscountHint': instance.maxDiscountHint,
  'discountDescription': instance.discountDescription,
};
