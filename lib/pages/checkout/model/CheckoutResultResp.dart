import 'package:eclife/network/response/BaseResp.dart';
import 'package:json_annotation/json_annotation.dart';

part 'CheckoutResultResp.g.dart';

/// 对应 OpenAPI `ResultPaymentStatusResp`（如 `POST /app/payment/confirm/apple-pay` 响应）。
@JsonSerializable()
class CheckoutResultResp extends BaseResp {
  bool? success;

  PaymentStatusResult? result;

  int? timestamp;

  CheckoutResultResp();

  factory CheckoutResultResp.fromJson(Map<String, dynamic> json) =>
      _$CheckoutResultRespFromJson(json);

  Map<String, dynamic> toJson() => _$CheckoutResultRespToJson(this);

  @override
  CheckoutResultResp parseFromMap(Map<String, dynamic> map) {
    return CheckoutResultResp.fromJson(map);
  }
}

/// 对应 OpenAPI `PaymentStatusResp`（`result` 字段）。
@JsonSerializable()
class PaymentStatusResult {
  /// 业务单号：订单号(order_number) 或兑换单 ID
  String? bizId;

  /// 业务类型：`ORDER` / `REDEEM`
  String? bizType;

  /// 支付状态：来源于 `cb_eclife_payment_log.status`（可能为空）
  String? paymentStatus;

  String? paymentStatusFormatted;

  /// 业务单状态：订单为 order_status 数值字符串；兑换为 RedeemStatus 枚举名
  String? bizStatus;

  String? bizStatusFormatted;

  /// 是否已支付成功（以业务单最终态为准）
  bool? paid;

  /// 支付日志处于 MISMATCH 系列状态时为 true
  bool? needsManualReview;

  PaymentStatusResult();

  factory PaymentStatusResult.fromJson(Map<String, dynamic> json) =>
      _$PaymentStatusResultFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentStatusResultToJson(this);
}
