import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/pages/product/model/ProductDetailResp.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/VImage.dart';

class ShowParametersBottomSheet extends StatelessWidget {
  final ProductDetailData? productDetail;

  const ShowParametersBottomSheet({super.key, this.productDetail});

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
                  'Product Parameters',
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
          ..._buildParameterRows(),
          H(17),
        ],
      ),
    );
  }

  List<Widget> _buildParameterRows() {
    final rows = <Widget>[];
    void addRow(String label, String? value) {
      final text = value?.trim();
      if (text == null || text.isEmpty) return;
      if (rows.isNotEmpty) {
        rows.add(PD(16, 16, color: AppColor.divider));
      }
      rows.add(
        Container(
          height: 53,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColor.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColor.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    addRow('Color', productDetail?.colorName);
    addRow('Material', productDetail?.material);
    addRow('Dimensions', productDetail?.dimensions);
    final weightText = productDetail?.weightText?.toString().trim();
    addRow('Weight', weightText);
    addRow('Assembly', productDetail?.assembly);
    addRow('Packaging', productDetail?.packaging);
    return rows;
  }
}
