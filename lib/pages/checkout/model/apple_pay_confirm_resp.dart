import 'package:eclife/network/response/BaseResp.dart';

/// 对应 `app/payment/apple-pay/confirm`：成功时一般仅返回 code/message。
class ApplePayConfirmPaymentResp extends BaseResp {
  ApplePayConfirmPaymentResp();

  factory ApplePayConfirmPaymentResp.fromJson(Map<String, dynamic> json) =>
      ApplePayConfirmPaymentResp()
        ..code = (json['code'] as num?)?.toInt()
        ..message = json['message'] as String?;

  @override
  ApplePayConfirmPaymentResp parseFromMap(Map<String, dynamic> map) {
    return ApplePayConfirmPaymentResp.fromJson(map);
  }
}
