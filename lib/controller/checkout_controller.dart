import 'dart:async';


import 'package:eclife/common/apple_pay_payment_service.dart';

import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/controller/address_controller.dart';
import 'package:eclife/controller/cart_controller.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/pages/WebPage.dart';

import 'package:eclife/pages/cart/model/CouponModel.dart';
import 'package:eclife/pages/checkout/CheckoutCouponSelectBottomSheet.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/utils/bottom_sheet_util.dart';
import 'package:eclife/network/response/BaseResp.dart';

import 'package:eclife/pages/checkout/PayTypeSelectBottomSheet.dart';
import 'package:eclife/pages/checkout/paypal_checkout_web_page.dart';
import 'package:eclife/pages/checkout/model/CheckoutResp.dart';

import 'package:eclife/pages/checkout/model/apple_pay_confirm_resp.dart';

import 'package:eclife/pages/checkout/model/CheckoutResultResp.dart';

import 'package:eclife/pages/checkout/model/OrderModel.dart';
import 'package:flutter/foundation.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:eclife/common/paypal_service.dart';

class CheckoutController extends BaseController {
  var checkoutSummary = Rxn<CheckoutSummaryResponse>();
  var couponList = <CartCouponValidationResult>[].obs;
  var selectedCoupon = CartCouponValidationResult().obs;
  var couponLoading = false.obs;
  static const String PAY_TYPE_PAYPAL = 'paypal';
  static const String PAY_TYPE_APPLE = 'apple';
  var payType = "".obs;
  var checkoutToken = "";
  String? directSku;
  var order = Rxn<OrderCreateResponseV2>();
  var isPayPalReady = false;

  /// WebView 流程：与最近一次 `CreatePayResp` 对齐，供 `app/payment/confirm` 使用。
  String? _paypalWebPendingPayPalOrderId;
  String? _paypalWebPendingBizId;
  String? _paypalWebPendingBizType;

  void _clearPayPalWebPending() {
    _paypalWebPendingPayPalOrderId = null;
    _paypalWebPendingBizId = null;
    _paypalWebPendingBizType = null;
  }

  String? _bizIdForPayment(PaymentCreateV2Resp? r) {
    final fromResp = r?.bizId?.trim();
    if (fromResp != null && fromResp.isNotEmpty) return fromResp;
    final fromOrder = order.value?.orderNumber?.trim();
    if (fromOrder != null && fromOrder.isNotEmpty) return fromOrder;
    return null;
  }

  CheckoutController() {
    payType.value = PAY_TYPE_PAYPAL;
    checkoutToken = "";
    order.value = null;
  }

  void configure({String? sku}) {
    directSku = sku;
    selectedCoupon.value = CartCouponValidationResult();
    couponList.clear();
  }

  Future<void> _initPayPal() async {
    await PayPalService.init();
    isPayPalReady = true;
  }

  @override
  void onReqSuccess<T>(T t, int code, String message, String path) {
    super.onReqSuccess(t, code, message, path);
    if (t is CheckoutPreviewResp) {
      print('getCheckoutPreview onReqSuccess: ${t.result?.toString()}');
      checkoutToken = t.result?.checkoutToken ?? '';
      getCheckoutSummary(checkoutToken);
    } else if (t is CheckoutSummaryResp) {
      checkoutSummary.value = t.result;
      checkoutSummary.refresh();
    } else if (t is CouponUsableResp) {
      t.result?.usableCoupons?.forEach((element) => element.isUsable = true);
      t.result?.unusableCoupons?.forEach((element) => element.isUsable = false);
      couponList.value =
          (t.result?.usableCoupons ?? []) + (t.result?.unusableCoupons ?? []);
      couponLoading.value = false;
    } else if (t is CreateOrderResp) {
      print('createOrder onReqSuccess: ${t.result?.toString()}');
      order.value = t.result;
      createPayment();
    } else if (t is CreatePayResp) {
      print('createPayment onReqSuccess: ${t.result?.toString()}');
      if (payType.value == PAY_TYPE_APPLE) {
        _payApplePay(t.result?.applePayUrl ?? '');
        return;
      } else {
        final r = t.result;
        final payPalOrderId = (r?.payPalOrderId ?? '').trim();
        final approve = r?.approveUrl?.trim() ?? '';
        final bizTypeRaw = (r?.bizType ?? 'ORDER').trim();
        final bizType = bizTypeRaw.isEmpty ? 'ORDER' : bizTypeRaw;
        print(
          'checkout/paypal: bizId=${r?.bizId} payPalOrderId='
          '${payPalOrderId.isEmpty ? "(empty)" : "${payPalOrderId.length}chars"} '
          'approveUrl=${approve.isEmpty ? "(empty)" : "len=${approve.length}"}',
        );
        if (approve.isNotEmpty &&
            PayPalCheckoutWebPage.isTrustedApproveUrl(approve)) {
          _paypalWebPendingPayPalOrderId =
              payPalOrderId.isNotEmpty ? payPalOrderId : null;
          _paypalWebPendingBizId = _bizIdForPayment(r);
          _paypalWebPendingBizType = bizType;
          debugPrint(
            'checkout/paypal: pending WebView confirm context '
            'bizId=${_paypalWebPendingBizId ?? "(null)"} '
            'bizType=$_paypalWebPendingBizType '
            'payPalOrderIdLen=${_paypalWebPendingPayPalOrderId?.length ?? 0}',
          );
          print('checkout/paypal: open WebView (trusted approveUrl host)');
          final nav = Get.to(() => PayPalCheckoutWebPage(initialUrl: approve));
          if (nav != null) {
            unawaited(nav.then(_onPayPalWebCheckoutResult));
          } else {
            _onPayPalWebCheckoutResult(null);
          }
        } else if (approve.isNotEmpty) {
          print(
            'checkout/paypal: approveUrl present but NOT trusted (https+paypal only), '
            'fallback native if payPalOrderId set',
          );
          if (payPalOrderId.isNotEmpty) {
            unawaited(_startPayPalNativeCheckout(payPalOrderId));
          } else {
            print('checkout/paypal: no payPalOrderId, cannot pay');
            Fluttertoast.showToast(
              msg: 'Payment is temporarily unavailable.',
            );
          }
        } else if (payPalOrderId.isNotEmpty) {
          print('checkout/paypal: no approveUrl, fallback native SDK');
          unawaited(_startPayPalNativeCheckout(payPalOrderId));
        } else {
          print('checkout/paypal: no approveUrl and no payPalOrderId');
          Fluttertoast.showToast(
            msg: 'Payment is temporarily unavailable.',
          );
        }
      }
    }
    // else if (t is CheckoutResultResp) {
    //   final paid = t.result?.paid == true;
    //   final review = t.result?.needsManualReview == true;
    //   debugPrint(
    //     'checkout/payment/confirm onReqSuccess: '
    //     'apiSuccess=${t.success} paid=$paid needsManualReview=$review '
    //     'paymentStatus=${t.result?.paymentStatus} bizStatus=${t.result?.bizStatus} '
    //     'path=$path',
    //   );
    //   if (path.contains('app/payment/confirm')) {
    //     _clearPayPalWebPending();
    //   }
    //   if (paid) {
    //     Fluttertoast.showToast(msg: 'Payment successful');
    //   } else if (review) {
    //     Fluttertoast.showToast(
    //       msg:
    //           'Payment is being verified. You will be notified when it completes.',
    //     );
    //   } else {
    //     final msg = (t.result?.paymentStatusFormatted ??
    //             t.result?.paymentStatus ??
    //             message)
    //         .trim();
    //     Fluttertoast.showToast(
    //       msg: msg.isNotEmpty ? msg : 'Payment status updated.',
    //     );
    //   }
    // }
    else if (t is BaseResp) {
      if (path.contains('app/payment/confirm')) {
        _clearPayPalWebPending();
        Fluttertoast.showToast(msg: "Payment successful");
        Get.back(result: true);
      }
    }
  }

  @override
  void onReqError(int code, String message) {
    debugPrint('checkout onReqError: code=$code message=$message');
    super.onReqError(code, message);
    couponLoading.value = false;
    Fluttertoast.showToast(msg: message);
  }

  void getCheckoutSummary(String checkoutToken) {
    var data = {'checkoutToken': checkoutToken};
    sendReq(Api.getCheckoutSummary(), CheckoutSummaryResp(), data: data);
  }

  void getCheckoutPreviewCart() {
    var cartController = Get.find<CartController>();
    final cartSelectedCoupon = cartController.selectedCoupon.value;
    if ((selectedCoupon.value.couponId ?? '').isEmpty &&
        (cartSelectedCoupon.couponId ?? '').isNotEmpty) {
      selectedCoupon.value = cartSelectedCoupon;
    }
    List<String> cartItemIds = _checkedCartItemIds();
    List<String>? couponIds = _selectedCouponIds();
    var data = {'cartItemIds': cartItemIds, 'couponIds': couponIds};

    sendReq(Api.getCouponPreview(), CheckoutPreviewResp(), data: data);
  }

  void getCheckoutPreviewDirect(String sku) {
    directSku = sku;
    List<String>? couponIds = _selectedCouponIds();
    var data = {
      'items': [
        {'sku': sku, 'quantity': 1},
      ],
      'couponIds': couponIds,
    };
    sendReq(Api.getCheckoutPreviewDirect(), CheckoutPreviewResp(), data: data);
  }

  void selectCoupon() {
    getCoupons();
    AppBottomSheet.showGet(
      CheckoutCouponSelectBottomSheet(),
      isScrollControlled: true,
      ignoreSafeArea: true,
    );
  }

  void getCoupons() {
    couponLoading.value = true;
    Map<String, dynamic> data;
    if (directSku?.isNotEmpty == true) {
      data = {
        'items': [
          {'sku': directSku, 'quantity': 1},
        ],
      };
    } else {
      data = {'cartItemIds': _checkedCartItemIds()};
    }
    sendReq(Api.getUsableCoupons(), CouponUsableResp(), data: data);
  }

  void applyCoupon(CartCouponValidationResult coupon) {
    if (coupon.isUsable != true) return;
    selectedCoupon.value = coupon;
    if (Get.isRegistered<CartController>()) {
      Get.find<CartController>().selectedCoupon.value = coupon;
    }
    Get.back();
    if (directSku?.isNotEmpty == true) {
      getCheckoutPreviewDirect(directSku!);
    } else {
      getCheckoutPreviewCart();
    }
  }

  List<String> _checkedCartItemIds() {
    if (!Get.isRegistered<CartController>()) return [];
    final cartController = Get.find<CartController>();
    return cartController.cartPageVO.value.items
            ?.where((item) => item.isChecked == 1)
            .map((item) => item.id ?? '')
            .where((id) => id.isNotEmpty)
            .toList() ??
        [];
  }

  List<String>? _selectedCouponIds() {
    final couponId = selectedCoupon.value.couponId;
    return couponId?.isNotEmpty == true ? [couponId!] : null;
  }

  void showPayTypeSelectBottomSheet() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      payType.value = PAY_TYPE_PAYPAL;
    }
    AppBottomSheet.showGet(
      PayTypeSelectBottomSheet(),
      bottomSafeAreaColor: AppColor.surface,
    );
  }

  Future<void> pay() async {
    print('pay');
    if (payType.value == PAY_TYPE_PAYPAL) {
      createOrder();
    } else if (payType.value == PAY_TYPE_APPLE) {
      createOrder();
    } else {
      Fluttertoast.showToast(msg: 'Invalid payment type');
    }
  }

  void _payApplePay(String? applePayUrl) {
    print('payApplePay: $applePayUrl');
    if (applePayUrl == null) {
      print('applePayUrl is empty');
      Fluttertoast.showToast(msg: 'Invalid payment session');
      return;
    }
    Get.to(() => WebPage(url: applePayUrl, title: 'Apple Pay', injectAppPaymentContext: true));
  }

  /// 在已拿到 `payPalOrderId` 后拉起 Apple Pay，并将 token 交给后端确认扣款。
  Future<void> _confirmApplePayWithBackend(String payPalOrderId) async {
    if (payPalOrderId.isEmpty) {
      print('payPalOrderId is empty');
      Fluttertoast.showToast(msg: 'Invalid payment session');
      return;
    }
    final summary = checkoutSummary.value;
    final total = summary?.alltotal ?? 0;
    final shipping = Get.find<AddressController>().selectedShippingAddress.value;
    final countryCode = ApplePayPaymentService.countryCodeFromAddress(
      shipping?.country,
    );
    print('countryCode: $countryCode shipping: ${shipping?.toString()}');
    final payment = await ApplePayPaymentService.presentCheckoutSheet(
      lineItemLabel: 'EClife Order',
      totalAmount: total,
      countryCode: countryCode,
    );
    print('payment: $payment');
    if (payment == null) return;
    sendReq(
      Api.confirmApplePayPayment(),
      ApplePayConfirmPaymentResp(),
      data: <String, dynamic>{
        'orderId': payPalOrderId,
        'applePayToken': payment,
      },
    );
  }

  void createOrder() {
    print('createOrder');
    var addressController = Get.find<AddressController>();
    final shipping = addressController.selectedShippingAddress.value;
    if (shipping == null) {
      Fluttertoast.showToast(msg: 'Please select a shipping address');
      return;
    }
    final sameAsShipping = addressController.sameAddress.value;
    final billing = sameAsShipping
        ? shipping
        : addressController.selectedBillingAddress.value;
    if (billing == null) {
      Fluttertoast.showToast(msg: 'Please select a billing address');
      return;
    }
    var orderAddressInfo = OrderAddressInfo.withAddressInfo(
      shipping,
      billing,
      sameAsShipping,
    );
    var createOrderReq = CreateOrderReq(
      checkoutToken: checkoutToken,
      payMode: payType.value,
      addressInfo: orderAddressInfo,
    );
    sendReq(
      Api.createOrder(),
      CreateOrderResp(),
      data: createOrderReq.toJson(),
    );
  }

  void createPayment() {
    print('createPaymentBizV2');
    var data = {'bizId': order.value?.orderNumber, 'bizType': 'ORDER'};
    sendReq(Api.createPaymentBizV2(), CreatePayResp(), data: data);
  }

  /// 后端未返回可信 `approveUrl` 时回退到 `flutter_paypal_native`（会客户端再建单，与 OpenAPI 理想语义可能不一致）。
  Future<void> _startPayPalNativeCheckout(String payPalOrderId) async {
    print(
      'checkout/paypal: native SDK amount=${checkoutSummary.value?.alltotal} '
      'initDone=$isPayPalReady',
    );
    if (!isPayPalReady) {
      print('checkout/paypal: calling PayPalService.init()');
      await _initPayPal();
    }
    print('checkout/paypal: PayPalService.startPayment (referenceId=server order id)');
    PayPalService.startPayment(
      checkoutSummary.value?.alltotal ?? 0,
      payPalOrderId,
    );
  }

  /// [value] 来自 [PayPalCheckoutWebPage] 的 `Get.back(result: …)`。
  void _onPayPalWebCheckoutResult(Object? value) {
    if (value is PayPalCheckoutWebResult) {
      debugPrint(
        'checkout/paypal: WebView result status=${value.status}',
      );
      if (value.isReturnedFromPayPal) {
        final returnUrl = value.returnUrl ?? '';
        final returnUri = Uri.tryParse(returnUrl);
        final keys = returnUri?.queryParameters.keys.toList();
        // PayPal Orders v2：买家同意后跳回 App 时，query 里的 `token` 就是该笔 Checkout
        // Order 的资源 id，与 create order 返回的 `id` / 本端 `payPalOrderId` 在标准流程下
        // **相同**；若后端认为二者必须不同，需对照 OpenAPI 是否混用了旧 EC 字段语义。
        final token = returnUri?.queryParameters['token']?.trim();
        final payerId = returnUri?.queryParameters['PayerID']?.trim() ??
            returnUri?.queryParameters['payerId']?.trim();
        debugPrint(
          'checkout/paypal: WebView returnedFromPayPal '
          'returnQueryKeys=$keys returnUrlLen=${returnUrl.length}',
        );
        var payPalOrderId = (_paypalWebPendingPayPalOrderId ?? '').trim();
        if (payPalOrderId.isEmpty && (token ?? '').isNotEmpty) {
          payPalOrderId = token!;
          debugPrint(
            'checkout/paypal: using query token as payPalOrderId fallback '
            '(len=${payPalOrderId.length})',
          );
        }
        final bizId = _paypalWebPendingBizId;
        final bizTypeRaw = (_paypalWebPendingBizType ?? 'ORDER').trim();
        final bizType = bizTypeRaw.isEmpty ? 'ORDER' : bizTypeRaw;
        if (bizId == null || bizId.isEmpty || payPalOrderId.isEmpty) {
          debugPrint(
            'checkout/paypal: skip confirmPayment — missing bizId or '
            'payPalOrderId (bizIdEmpty=${bizId == null || bizId.isEmpty} '
            'payPalOrderIdEmpty=${payPalOrderId.isEmpty})',
          );
          Fluttertoast.showToast(
            msg: 'Unable to confirm payment. Please try again or contact support.',
          );
          return;
        }
        final data = <String, dynamic>{
          'bizId': bizId,
          'bizType': bizType,
          'payPalOrderId': payPalOrderId,
          'token': token,
        };
        if (returnUrl.isNotEmpty) data['returnUrl'] = returnUrl;
        // 后端若为 Spring `@RequestParam("token")`，只认 query/form，不认 JSON body。
        final queryParameters = <String, dynamic>{};
        if ((token ?? '').isNotEmpty) queryParameters['token'] = token;
        if ((payerId ?? '').isNotEmpty) {
          queryParameters['PayerID'] = payerId;
          queryParameters['payerId'] = payerId;
          queryParameters['token'] = token;
        }
        final sameAsOrder =
            (token ?? '').isNotEmpty &&
                (payPalOrderId).isNotEmpty &&
                token == payPalOrderId;
        if ((token ?? '').isNotEmpty &&
            payPalOrderId.isNotEmpty &&
            token != payPalOrderId) {
          debugPrint(
            'checkout/paypal: WARN returnUrl token != server payPalOrderId '
            '(unusual for Orders v2; confirm backend expects both)',
          );
        }
        debugPrint(
          'checkout/paypal: calling confirmPayment '
          'bizId=$bizId bizType=$bizType '
          'payPalOrderIdLen=${payPalOrderId.length} '
          'returnTokenLen=${(token ?? '').length} '
          'returnTokenSameAsPayPalOrderId=$sameAsOrder '
          'queryKeys=${queryParameters.keys.toList()}',
        );
        sendReq(
          Api.confirmPayment(),
          BaseResp(),
          data: data,
          queryParameters:
              queryParameters.isEmpty ? null : queryParameters,
        );
      } else if (value.isUserCancelled) {
        debugPrint('checkout/paypal: WebView userCancelled');
        _clearPayPalWebPending();
        Fluttertoast.showToast(msg: 'Payment cancelled');
      }
      return;
    }
    debugPrint('checkout/paypal: WebView closed without typed result: $value');
  }
}
