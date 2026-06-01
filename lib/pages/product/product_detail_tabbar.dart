import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/pages/cart/cart_home_page.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class ProductDetailTabbar extends StatelessWidget {
  ProductDetailTabbar({super.key, this.onShare});
  VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 92,
      padding: EdgeInsets.only(top: 50),
      child: Row(
        children: [
          W(9),
          GestureDetector(onTap: () { Get.back(); }, child: const AppBackIcon()),
          Spacer(),
          GestureDetector(onTap: () { Get.to(CartHomePage()); }, child: VImage("product_detail_cart")),
          W(16),
          GestureDetector(onTap: () { onShare?.call(); }, child: VImage("product_detail_share")),
          W(9)
        ],
      ),
    );
  }
}