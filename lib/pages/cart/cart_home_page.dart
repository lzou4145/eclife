import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/cart_controller.dart';
import 'package:eclife/pages/cart/CartCouponItem.dart';
import 'package:eclife/pages/cart/CartListItem.dart';
import 'package:eclife/pages/checkout/checkout_page.dart';
import 'package:eclife/widget/CustomAppBar.dart';
import 'package:eclife/widget/CustomCheckbox.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';

class CartHomePage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _CartHomePageState();
  }
}

class _CartHomePageState extends State<CartHomePage> {
  final CartController _cartController = Get.find<CartController>();
  List<String> items = List.generate(20, (index) => 'Item ${index + 1}');
  @override
  void initState() {
    super.initState();
    _cartController.clearSelectedCoupon();
    _cartController.getCartItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.surface,
      appBar: CustomAppBar(centerTitle: 'Cart'),
      body: Obx(
        () => Column(
          children: [
            H(10),
            _buildSelectAllWidget(),
            Expanded(child: _buildCartList()),
            H(10),
            _buildBottom(),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectAllWidget() {
    return Container(
      height: 28,
      child: Row(
        children: [
          W(16),
          CustomCheckbox(
            value: _cartController.cbAllChecked.value,
            width: 20,
            height: 20,
            uncheckedImage: 'checkbox_unchecked_20_20',
            checkedImage: 'checkbox_checked_20_20',
            onChanged: (value) {
              _cartController.updateAllCheckStatus(value == true ? 1 : 0);
            },
          ),
          W(12),
          Text(
            'Select All ${_cartController.cartPageVO.value.totalQuantity ?? 0} items',
          ),
        ],
      ),
    );
  }

  Widget _buildBottom() {
    return Container(
      height: 121,
      padding: EdgeInsets.only(left: 16, right: 16, top: 10, bottom: 0),
      decoration: BoxDecoration(
        color: AppColor.surface,
        boxShadow: [
          BoxShadow(
            color: AppColor.shadow,
            blurRadius: 6,
            offset: Offset(0, -4),
            spreadRadius: -1,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColor.textSecondary,
                ),
              ),
              Spacer(),
              Text(
                '\$${_cartController.totalAmount.value.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColor.textPrimary,
                ),
              ),
            ],
          ),
          H(12),
          SmartButton(
            text: 'Select Items to Checkout',
            radius: 14,
            onPressed: () async {
              if ((_cartController.cartPageVO.value.checkedQuantity ?? 0) > 0) {
                final result = await Get.to(() => CheckoutPage());
                if (result == true) {
                  print('result: $result');
                  _cartController.getCartItems();
                }
              }
            },
            width: double.infinity,
            height: 48,
            fontSize: 16,
            textColor: Colors.white,
            fontWeight: FontWeight.w400,
            backgroundColor:
                _cartController.cartPageVO.value.checkedQuantity == 0
                ? AppColor.textMuted
                : AppColor.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildCartList() {
    return ListView.separated(
      itemCount: (_cartController.cartPageVO.value.items?.length ?? 0) + 1,
      itemBuilder: (context, index) {
        if (index == (_cartController.cartPageVO.value.items?.length ?? 0)) {
          return CartCouponItem();
        }
        return Slidable(
          key: ValueKey(items[index]),
          endActionPane: ActionPane(
            motion: ScrollMotion(),
            extentRatio: 0.25,
            children: [
              // SlidableAction.icon 只能是 IconData；用 CustomSlidableAction 的 child 放图片
              CustomSlidableAction(
                onPressed: (context) {
                  // print('delete');
                  _cartController.deleteCartItem(
                    _cartController.cartPageVO.value.items?[index],
                  );
                },
                backgroundColor: const Color(0xFFFF3B30),
                foregroundColor: Colors.white,
                child: VImage('cart_delete', width: 44, height: 43),
              ),
            ],
          ),
          child: CartListItem(
            cartItem: _cartController.cartPageVO.value.items?[index],
          ),
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return D();
      },
    );
  }
}
