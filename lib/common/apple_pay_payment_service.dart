import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:pay/pay.dart';

/// PassKit Apple Pay（`pay` 插件）：仅负责拉起支付 sheet 并返回 Apple 的付款结果 Map，
/// 由后端结合 `payPalOrderId` 调用 PayPal confirm/capture。
class ApplePayPaymentService {
  ApplePayPaymentService._();

  /// 与 `ios/Runner/Runner.entitlements` 中 `com.apple.developer.in-app-payments` 保持一致。
  static const String merchantId = 'merchant.com.youone.eclife';

  static String _configurationJson({required String countryCode}) {
    return jsonEncode({
      'provider': 'apple_pay',
      'data': {
        'merchantIdentifier': merchantId,
        'displayName': 'EClife',
        'merchantCapabilities': ['3DS', 'debit', 'credit'],
        // 须覆盖用户钱包里的卡组织；仅 VISA 等不含银联时，国内银联卡会导致 userCanPay == false。
        'supportedNetworks': [
          'visa',
          'masterCard',
          'amex',
          'discover',
          'chinaUnionPay',
        ],
        'countryCode': countryCode,
        'currencyCode': 'USD',
        'requiredBillingContactFields': <String>[],
        'requiredShippingContactFields': <String>[],
      },
    });
  }

  /// 将收货国家尽量规范为 ISO 3166-1 alpha-2；无法识别时用 `US`。
  static String countryCodeFromAddress(String? country) {
    final raw = country?.trim() ?? '';
    if (raw.length == 2) return raw.toUpperCase();
    return 'US';
  }

  /// 展示 Apple Pay sheet；成功返回 `showPaymentSelector` 的 Map（含 token 等），取消或失败返回 `null`。
  static Future<Map<String, dynamic>?> presentCheckoutSheet({
    required String lineItemLabel,
    required double totalAmount,
    required String countryCode,
  }) async {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      Fluttertoast.showToast(msg: 'Apple Pay is only available on iPhone');
      return null;
    }
    final config = PaymentConfiguration.fromJsonString(
      _configurationJson(countryCode: countryCode),
    );
    final payClient = Pay({PayProvider.apple_pay: config});
    try {
      final canPay = await payClient.userCanPay(PayProvider.apple_pay);
      if (!canPay) {
        Fluttertoast.showToast(
          msg: 'Apple Pay unavailable: use a real iPhone (not Simulator), '
              'add a supported card in Wallet, or try UnionPay if you only have 银联.',
        );
        return null;
      }
      final amountStr = totalAmount.toStringAsFixed(2);
      final items = <PaymentItem>[
        PaymentItem(
          label: lineItemLabel,
          amount: amountStr,
          type: PaymentItemType.item,
          status: PaymentItemStatus.final_price,
        ),
        PaymentItem(
          label: 'Total',
          amount: amountStr,
          type: PaymentItemType.total,
          status: PaymentItemStatus.final_price,
        ),
      ];
      return await payClient.showPaymentSelector(PayProvider.apple_pay, items);
    } on PlatformException catch (e) {
      if (e.code == 'paymentCanceled') return null;
      Fluttertoast.showToast(msg: e.message ?? 'Apple Pay failed');
      return null;
    } catch (_) {
      Fluttertoast.showToast(msg: 'Apple Pay error');
      return null;
    }
  }
}
