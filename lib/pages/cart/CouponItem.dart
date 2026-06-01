import 'package:eclife/controller/cart_controller.dart';
import 'package:eclife/pages/cart/model/CouponModel.dart';
import 'package:flutter/material.dart';
import 'package:eclife/common/VImage.dart';
import 'package:get/get.dart';
import 'package:eclife/common/app_color.dart';

class CouponItem extends StatelessWidget {
  final CartCouponValidationResult? coupon;
  final CartController cartController = Get.find<CartController>();

  CouponItem({this.coupon});

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width - 14 * 2;
    double hwRatio = 114.0 / 351.0;
    double height = width * hwRatio;
    double ratio = width / 351.0;
    String imageName = "";
    if (coupon?.isUsable == true) {
      if (coupon?.couponId == cartController.selectedCoupon.value.couponId) {
        imageName = 'coupon_bg0_selected';
      } else {
        imageName = 'coupon_bg0';
      }
    } else {
      imageName = 'coupon_bg1';
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14),
      width: double.infinity,
      height: height,
      child: GestureDetector(
        onTap: () {
          if (coupon?.isUsable == true) {
            cartController.selectCoupon(coupon);
            Get.back();
          }
        },
        child: Stack(
          children: [
            VImage(
              imageName,
              width: double.infinity,
              height: double.infinity,
            ),
            Positioned(
              top: 20 * ratio,
              left: 22 * ratio,
              child: SizedBox(
                width: 5 * ratio,
                height: 5 * ratio,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2.5 * ratio),
                  child: ColoredBox(color: AppColor.textPrimary),
                ),
              ),
            ),
            Positioned(
              top: 15 * ratio,
              left: 31 * ratio,
              child: SizedBox(
                width: 212 * ratio,
                height: 14 * ratio,
                child: Text(
                  '${coupon?.templateName ?? ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12 * ratio,
                    color: AppColor.textPrimary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
            if (coupon?.discountType == 'PERCENT')
              Positioned(
                //up to point
                top: 42 * ratio,
                left: 22 * ratio,
                child: SizedBox(
                  width: 5 * ratio,
                  height: 5 * ratio,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2.5 * ratio),
                    child: ColoredBox(color: AppColor.textPrimary),
                  ),
                ),
              ),
            if (coupon?.discountType == 'PERCENT')
              Positioned(
                //up to value
                top: 37 * ratio,
                left: 31 * ratio,
                child: SizedBox(
                  width: 212 * ratio,
                  height: 14 * ratio,
                  child: Text(
                    'Up to \$50 credit',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12 * ratio,
                      color: AppColor.textPrimary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: coupon?.discountType == 'PERCENT' ? 58 * ratio : 38 * ratio,
              left: 22 * ratio,
              child: Text(
                'Valid until: ${coupon?.validTo ?? ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12 * ratio,
                  color: AppColor.textPrimary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            if (coupon?.discountType == 'PERCENT') //off
              Positioned(
                top: 24 * ratio,
                right: 8 * ratio,
                child: Text(
                  'off',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16 * ratio,
                    color: AppColor.textPrimary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            if (coupon?.discountType == 'PERCENT') //off percent
              Positioned(
                top: 24 * ratio,
                right: 30 * ratio,
                child: Text(
                  '50%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 48 * ratio,
                    color: AppColor.textPrimary,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'TheNightWatch',
                  ),
                ),
              ),
            if (coupon?.discountType != 'PERCENT')
              Positioned(
                top: 27 * ratio,
                right: 26 * ratio,
                child: Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 8 * ratio),
                      child: Text(
                        '\$',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16 * ratio,
                          color: AppColor.textPrimary,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    Text(
                      '50',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 48 * ratio,
                        color: AppColor.textPrimary,
                        fontWeight: FontWeight.w400,
                        fontFamily: 'TheNightWatch',
                      ),
                    ),
                  ],
                ),
              ),
            Positioned(
              bottom: 6 * ratio,
              left: 22 * ratio,
              child: Text(
                'Code: ${coupon?.couponCode ?? ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11 * ratio,
                  color: AppColor.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            if (coupon?.isUsable == false)
              Positioned(
                bottom: 3 * ratio,
                right: 22 * ratio,
                child: Text(
                  'Unavailable',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14 * ratio,
                    color: AppColor.textSecondary,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'TheNightWatch',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
