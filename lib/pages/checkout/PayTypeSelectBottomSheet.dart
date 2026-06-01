import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/checkout_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:eclife/common/app_color.dart';

class PayTypeSelectBottomSheet extends StatelessWidget {
  CheckoutController controller = Get.find<CheckoutController>();

  static bool get _showApplePay =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _showApplePay ? 290 : 220,
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Obx(
        () => Column(
          children: [
            H(13),
            Row(
              children: [
                W(16),
                Text(
                  'Choose Payment Method',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColor.textPrimary,
                  ),
                ),
                Spacer(),
                VImage(
                  'close_gray_34_34',
                  width: 24,
                  height: 24,
                  onTap: () => Get.back(),
                ),
                W(10),
              ],
            ),
            H(13),
            D(),
            H(16),
            Row(
              children: [
                W(20),
                _PaymentMethodRow(
                  leading: VImage('pay_paypal', width: 32, height: 22),
                  label: 'PayPal',
                ),
                Spacer(),
                VImage(
                  controller.payType.value == CheckoutController.PAY_TYPE_PAYPAL
                      ? 'pay_checkbox_selected'
                      : 'checkbox_unchecked_20_20',
                  width: 20,
                  height: 20,
                  onTap: () => controller.payType.value =
                      CheckoutController.PAY_TYPE_PAYPAL,
                ),
                W(20),
              ],
            ),
            if (_showApplePay) ...[
              H(16),
              PD(12, 12),
              H(16),
              Row(
                children: [
                  W(20),
                  const _PaymentMethodRow(
                    leading: VImage('pay_apple', width: 32, height: 22),
                    label: 'Apple Pay',
                  ),
                  Spacer(),
                  VImage(
                    controller.payType.value ==
                            CheckoutController.PAY_TYPE_APPLE
                        ? 'pay_checkbox_selected'
                        : 'checkbox_unchecked_20_20',
                    width: 20,
                    height: 20,
                    onTap: () => controller.payType.value =
                        CheckoutController.PAY_TYPE_APPLE,
                  ),
                  W(20),
                ],
              ),
              H(16),
            ],
            H(35),
            SmartButton(
              onPressed: () {
                Get.back();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  print('post frame callback');
                  controller.pay();
                });
              },
              text: 'Continue',
              textColor: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              margin: EdgeInsets.symmetric(horizontal: 12),
              height: 42,
              radius: 21,
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodRow extends StatelessWidget {
  const _PaymentMethodRow({required this.leading, required this.label});

  final Widget leading;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        leading,
        W(12),
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColor.textPrimary,
          ),
        ),
      ],
    );
  }
}
