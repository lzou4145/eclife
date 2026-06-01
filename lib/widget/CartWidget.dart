import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/controller/cart_controller.dart';
import 'package:eclife/pages/cart/cart_home_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartWidget extends StatelessWidget {
  final CartController _cartController = Get.find<CartController>();

  CartWidget({super.key}) {
    _cartController.getCartSummary();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // color: Colors.blue,
      child: GestureDetector(
        onTap: () => Get.to(() => CartHomePage()),
        child: Stack(
          children: [
            Positioned(
              child: Padding(
                padding: EdgeInsets.only(right: 12),
                child: VImage('market_cart', width: 27, height: 27),
              ),
            ),
            Positioned(
              right: 3,
              top: 1,
              child: Padding(
                padding: EdgeInsets.only(right: 3),
                child: Container(
                  width: 21,
                  height: 13,
                  decoration: BoxDecoration(
                    color: AppColor.surface,
                    borderRadius: BorderRadius.circular(6.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColor.shadow,
                        spreadRadius: 0,
                        blurRadius: 2,
                        offset: Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Obx(
                    () => Center(
                      child: Text(
                        '${_cartController.cartPageVO.value.checkedQuantity ?? 0}',
                        style: TextStyle(
                          color: AppColor.mainColor,
                          fontSize: 10,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
