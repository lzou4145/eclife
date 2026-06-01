import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'CouponModel.g.dart';

@JsonSerializable()
class CouponPreviewResp extends BaseResp {
  CartCouponPreviewResponse? result;

  CouponPreviewResp();

  factory CouponPreviewResp.fromJson(Map<String, dynamic> json) =>
      _$CouponPreviewRespFromJson(json);

  @override
  CouponPreviewResp parseFromMap(Map<String, dynamic> map) {
    return CouponPreviewResp.fromJson(map);
  }
}

@JsonSerializable()
class CartCouponPreviewResponse {
  String? checkoutToken;
  String? errorCode;
  String? errorMessage;
  double? baseAmount;
  double? couponDiscountTotal;
  double? discount;
  double? payableAmount;
  List<AppliedCoupon>? appliedCoupons;
  List<RejectedCoupon>? rejectedCoupons;
  List<Allocation>? allocation;

  CartCouponPreviewResponse();

  factory CartCouponPreviewResponse.fromJson(Map<String, dynamic> json) =>
      _$CartCouponPreviewResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CartCouponPreviewResponseToJson(this);
}

@JsonSerializable()
class AppliedCoupon {
  /// 用户券 ID
  String? couponId;

  /// 用户券编码
  String? couponCode;

  /// 折扣金额
  num? discountAmount;

  AppliedCoupon();

  factory AppliedCoupon.fromJson(Map<String, dynamic> json) =>
      _$AppliedCouponFromJson(json);

  Map<String, dynamic> toJson() => _$AppliedCouponToJson(this);
}

@JsonSerializable()
class RejectedCoupon {
  /// 用户券 ID
  String? couponId;

  /// 不可用原因码
  String? reasonCode;

  /// 不可用原因信息
  String? reasonMessage;

  /// CATEGORY / CONSUMER_TYPE / SOLUTION / FORUM_LEVEL / BASIC_VALIDATION / MAX_STACK_EXCEEDED / EXCLUSIVE_GROUP_CONFLICT / OTHER
  String? restrictionType;

  /// 限制详情（JSON 字符串）
  String? restrictionDetail;

  RejectedCoupon();

  factory RejectedCoupon.fromJson(Map<String, dynamic> json) =>
      _$RejectedCouponFromJson(json);

  Map<String, dynamic> toJson() => _$RejectedCouponToJson(this);
}

@JsonSerializable()
class Allocation {
  String? sku;
  String? orderLineKey;
  num? discountAmount;

  Allocation();

  factory Allocation.fromJson(Map<String, dynamic> json) =>
      _$AllocationFromJson(json);

  Map<String, dynamic> toJson() => _$AllocationToJson(this);
}

@JsonSerializable()
class CouponUsableResp extends BaseResp {
  CartCouponUsableResponse? result;

  CouponUsableResp();

  factory CouponUsableResp.fromJson(Map<String, dynamic> json) =>
      _$CouponUsableRespFromJson(json);

  @override
  CouponUsableResp parseFromMap(Map<String, dynamic> map) {
    return CouponUsableResp.fromJson(map);
  }
}

@JsonSerializable()
class CartCouponUsableResponse {
  /// 基础金额（已选购物车项金额小计）
  num? baseAmount;

  /// 货币代码
  String? currency;

  PricingContextDTO? pricingContext;

  /// 可用优惠券列表（含每张券可优惠金额）
  List<CartCouponValidationResult>? usableCoupons;

  List<CartCouponValidationResult>? unusableCoupons;

  CartCouponUsableResponse();

  factory CartCouponUsableResponse.fromJson(Map<String, dynamic> json) =>
      _$CartCouponUsableResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CartCouponUsableResponseToJson(this);
}

@JsonSerializable()
class PricingContextDTO {
  /// 销售渠道
  String? channel;

  /// 地区编码
  String? region;

  /// 货币代码
  String? currency;

  /// 客户分组
  String? customerGroup;

  /// 最大可叠加张数
  int? maxStackCount;

  /// 叠加规则提示
  String? ruleHint;

  PricingContextDTO();

  factory PricingContextDTO.fromJson(Map<String, dynamic> json) =>
      _$PricingContextDTOFromJson(json);

  Map<String, dynamic> toJson() => _$PricingContextDTOToJson(this);
}

@JsonSerializable()
class CartCouponValidationResult {
  String? couponId;

  String? couponCode;

  bool? usable;

  String? templateId;

  String? templateName;

  /// PERCENT / FIXED
  String? discountType;

  /// 计算出的折扣金额
  num? discountAmount;

  String? rejectReasonCode;

  String? rejectReasonMessage;

  /// NONE / CATEGORY / CONSUMER_TYPE / SOLUTION / FORUM_LEVEL / BASIC_VALIDATION /
  /// MAX_STACK_EXCEEDED / EXCLUSIVE_GROUP_CONFLICT / OTHER
  String? restrictionType;

  /// 限制详情（JSON 字符串）
  String? restrictionDetail;

  String? validTo;

  String? minimumSpendHint;

  String? maxDiscountHint;

  String? discountDescription;

  @JsonKey(includeFromJson: false, includeToJson: false)
  bool? isUsable;

  CartCouponValidationResult();

  factory CartCouponValidationResult.fromJson(Map<String, dynamic> json) =>
      _$CartCouponValidationResultFromJson(json);

  Map<String, dynamic> toJson() => _$CartCouponValidationResultToJson(this);
}
