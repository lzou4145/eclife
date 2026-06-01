import 'package:flutter/foundation.dart';
import 'package:flutter_paypal_native/flutter_paypal_native.dart';
import 'package:flutter_paypal_native/models/custom/environment.dart';
import 'package:flutter_paypal_native/models/custom/currency_code.dart';
import 'package:flutter_paypal_native/models/custom/purchase_unit.dart';
import 'package:flutter_paypal_native/models/custom/user_action.dart';
import 'package:flutter_paypal_native/models/custom/order_callback.dart';

class PayPalService {
  static final FlutterPaypalNative _paypal = FlutterPaypalNative.instance;

  /// 与 PayPal 开发者后台、iOS/Android URL Types、`PayPalCheckoutWebPage` 保持一致。
  static const String payPalReturnUrl = 'com.youone.eclife://paypalpay';

  static Future<void> init() async {
    FlutterPaypalNative.isDebugMode = false; // 上线前关闭调试模式

    await _paypal.init(
      returnUrl: payPalReturnUrl,
      clientID: "AfdLX9tecXXu-KqWfjqnj4DuKXSeQTeFzglDgqntVey14WS0Ox-Bh7Zotm_9pSzMuQJX1GnQDa-7t4ey",
      payPalEnvironment: FPayPalEnvironment.live, // 正式环境
      currencyCode: FPayPalCurrencyCode.usd,
      action: FPayPalUserAction.payNow,
    );

    _paypal.setPayPalOrderCallback(
      callback: FPayPalOrderCallback(
        onSuccess: (data) {
          _paypal.removeAllPurchaseItems();
          debugPrint('checkout/paypal native: onSuccess orderId=${data.orderId}');
          // 在这里更新你的订单状态
        },
        onCancel: () {
          debugPrint('checkout/paypal native: onCancel');
        },
        onError: (data) {
          debugPrint('checkout/paypal native: onError ${data.reason}');
        },
        onShippingChange: (data) {
          debugPrint('checkout/paypal native: onShippingChange');
        },
      ),
    );
  }

  static void startPayment(double amount, String productId) {
    debugPrint(
      'checkout/paypal native: startPayment amount=$amount '
      'referenceIdLen=${productId.length}',
    );
    _paypal.addPurchaseUnit(
      FPayPalPurchaseUnit(
        amount: amount,
        referenceId: productId,
      ),
    );
    _paypal.makeOrder(action: FPayPalUserAction.payNow);
  }
}