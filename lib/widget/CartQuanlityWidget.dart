import 'package:eclife/common/VImage.dart';
import 'package:eclife/controller/cart_controller.dart';
import 'package:eclife/common/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:eclife/pages/cart/model/CartItemsResp.dart';

class CartQuanlityWidget extends StatelessWidget {
  final CbEclifeSkuCart? cartItem;
  final CartController cartController = Get.find<CartController>();

  CartQuanlityWidget({this.cartItem});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 28,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              cartController.updateCartItemQuantity(cartItem?.id ?? '', -1);
            },
            child:  VImage((cartItem?.quantity ?? 0) > 0 ? 'cart_ic_substract_enable' : 'cart_ic_substract', width: 28, height: 28),
          ),

          Expanded(
            child: Center(
              child: Text(
                '${cartItem?.quantity ?? 0}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColor.textPrimary,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              cartController.updateCartItemQuantity(cartItem?.id ?? '', 1);
            },
            child: VImage('cart_ic_add', width: 28, height: 28),
          ),
        ],
      ),
    );
  }
}
