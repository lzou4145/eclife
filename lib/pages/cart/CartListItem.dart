import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/cart_controller.dart';
import 'package:eclife/pages/cart/model/CartItemsResp.dart';
import 'package:eclife/widget/CartQuanlityWidget.dart';
import 'package:eclife/widget/CustomCheckbox.dart';
import 'package:eclife/widget/SimpleCachedNetworkImage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartListItem extends StatelessWidget {
  final CbEclifeSkuCart? cartItem;
  final CartController cartController = Get.find<CartController>();

  CartListItem({this.cartItem});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 112,
      padding: EdgeInsets.symmetric(horizontal: 16),
      color: AppColor.surface,
      child: Row(
        children: [
          CustomCheckbox(
            value: cartItem?.isChecked == 1,
            width: 20,
            height: 20,
            uncheckedImage: 'checkbox_unchecked_20_20',
            checkedImage: 'checkbox_checked_20_20',
            onChanged: (value) {
              cartController.updateCheckStatus(
                cartItem?.id ?? '',
                value == true ? 1 : 0,
              );
            },
          ),
          W(8),
          SimpleCachedNetworkImage(
            width: 68,
            height: 68,
            imageUrl: cartItem?.imgUrl ?? '',
            radius: 10,
          ),
          W(8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                H(16),
                Text(
                  cartItem?.enRemark ?? '',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                H(4),
                Text(
                  cartItem?.colorImageUrl?.toString() ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                H(16),
                Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Text(
                      '\$${(cartItem?.price ?? 0).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    W(4),
                    Text(
                      '\$${(cartItem?.linedPrice ?? 0).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColor.textMuted,
                      ),
                    ),
                    Spacer(),
                    CartQuanlityWidget(cartItem: cartItem),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
