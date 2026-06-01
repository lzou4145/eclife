import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/cart_controller.dart';
import 'package:eclife/controller/coupon_controller.dart';
import 'package:eclife/pages/cart/CouponItem.dart';
import 'package:eclife/widget/SimpleTextField.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CouponSelectBottomSheet extends StatelessWidget {
  final TextEditingController editingController = TextEditingController();
  final cartController = Get.find<CartController>();
  final couponController = CouponController();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 562,
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          H(13),
          Row(
            children: [
              W(16),
              Text(
                'Select Coupon',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColor.textPrimary,
                ),
              ),
              Spacer(),
              GestureDetector(
                onTap: () {
                  Get.back();
                },
                child: VImage('close_gray_34_34', width: 34, height: 34),
              ),
              W(10),
            ],
          ),
          H(13),
          D(),
          Expanded(child: Obx(() => _buildCouponList())),
          _buildBottom(),
        ],
      ),
    );
  }

  Widget _buildCouponList() {
    return ListView.separated(
      padding: EdgeInsets.symmetric(vertical: 8),
      itemBuilder: (context, index) {
        return CouponItem(coupon: cartController.couponList[index]);
      },
      separatorBuilder: (context, index) {
        return H(8);
      },
      itemCount: cartController.couponList.length,
    );
  }

  Widget _buildBottom() {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.surface,
        boxShadow: [
          BoxShadow(
            color: AppColor.border,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      width: double.infinity,
      height: 88,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColor.border, width: 1),
                color: AppColor.pageBackground,
              ),
              child: SimpleTextField(
                hint: 'Enter coupon code',
                editingController: editingController,
              ),
            ),
          ),
          W(10),
          SmartButton(
            text: 'Redeem',
            width: 84,
            height: 42,
            radius: 12,
            onPressed: () {
              couponController.redeemCoupon(editingController.text);
              editingController.clear();
            },
          ),
        ],
      ),
    );
  }
}
