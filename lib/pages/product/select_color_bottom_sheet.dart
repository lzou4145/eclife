import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/product_controller.dart';
import 'package:eclife/pages/product/model/ProductDetailResp.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/VImage.dart';

class SelectColorBottomSheet extends StatefulWidget {
  final List<ShopSkuColorOptionVO>? colorOptions;
  ShopSkuColorOptionVO? currentColor;
  final ProductController productController;

  SelectColorBottomSheet({
    this.colorOptions,
    this.currentColor,
    required this.productController,
  });

  @override
  _SelectColorBottomSheetState createState() => _SelectColorBottomSheetState();
}

class _SelectColorBottomSheetState extends State<SelectColorBottomSheet> {
  late final ProductController _productController = widget.productController;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 60,
            child: Row(
              children: [
                W(16),
                Text(
                  'Select Color',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColor.textPrimary,
                  ),
                ),
                Spacer(),
                VImage(
                  'ic_close_gray_18_18',
                  width: 22,
                  height: 22,
                  onTap: () => Get.back(),
                ),
                W(18),
              ],
            ),
          ),
          D(color: AppColor.divider),
          H(30),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Color',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight(500),
                color: AppColor.textPrimary,
              ),
            ),
          ),
          H(12),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 4, // 水平间距
              runSpacing: 12, // 垂直间距（换行后的行间距）
              children: [
                ...widget.colorOptions?.map((color) {
                      bool isSelected =
                          color.skuId == widget.currentColor?.skuId;
                      return IntrinsicWidth(
                        child: GestureDetector(
                          onTap: () {
                            onColorSelected(color);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColor.textPrimary
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? Colors.transparent
                                    : AppColor.divider,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(19),
                            ),
                            height: 38,
                            alignment: Alignment.center,
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              color.colorName ?? '',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight(500),
                                color: isSelected
                                    ? Colors.white
                                    : AppColor.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }) ??
                    [],
              ],
            ),
          ),
          H(42),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SmartButton(
              text: 'Confirm Selection',
              onPressed: () =>
                  _productController.confirmColor(widget.currentColor),
              backgroundColor: AppColor.textPrimary,
              height: 48,
              radius: 24,
              textColor: Colors.white,
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
          H(42),
        ],
      ),
    );
  }

  void onColorSelected(ShopSkuColorOptionVO color) {
    setState(() {
      widget.currentColor = color;
    });
  }
}
