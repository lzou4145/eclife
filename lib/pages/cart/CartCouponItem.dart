import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/controller/cart_controller.dart';
import 'package:eclife/common/space.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartCouponItem extends StatelessWidget {
  final CartController _cartController = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 165,
      padding: EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 0),

      child: Container(
        width: double.infinity,
        height: double.infinity,
        padding: EdgeInsets.only(left: 25, right: 25, top: 18, bottom: 0),
        decoration: BoxDecoration(
          color: AppColor.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColor.surfaceSoft, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColor.border,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Subtotal:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    color: AppColor.textSecondary,
                  ),
                ),
                Spacer(),
                Text(
                  '\$${_cartController.subtotal.value.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    color: AppColor.textSecondary,
                  ),
                ),
              ],
            ),
            H(12),
            Row(
              children: [
                Text(
                  'Discount:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    color: AppColor.textSecondary,
                  ),
                ),
                Spacer(),
                Text(
                  '\$${_cartController.discount.value.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    color: AppColor.textSecondary,
                  ),
                ),
              ],
            ),
            H(12),
            Row(
              children: [
                Text(
                  'Shipping:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    color: AppColor.textSecondary,
                  ),
                ),
                Spacer(),
                Text(
                  '\$${_cartController.shipping.value.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                    color: AppColor.textSecondary,
                  ),
                ),
              ],
            ),

            H(12),
            D(),
            H(12),
            Obx(
              () => Row(
                children: [
                  SmartButton(
                    text:
                        _cartController.selectedCoupon.value.couponCode ??
                        'Choose coupon',
                    onPressed: () {
                      _cartController.showCouponSelectBottomSheet();
                    },
                    height: 20,
                    fontSize: 14,
                    textColor: AppColor.primary,
                    fontWeight: FontWeight.normal,
                    backgroundColor: AppColor.colorTransparent,
                  ),
                  Spacer(),
                  if (_cartController.selectedCoupon.value.couponCode != null)
                    Text(
                      '-\$${(_cartController.selectedCoupon.value.discountAmount ?? 0).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        color: AppColor.primary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
