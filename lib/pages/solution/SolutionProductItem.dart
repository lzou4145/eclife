import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/pages/solution/model/SolutionDetailResp.dart';
import 'package:eclife/widget/SimpleCachedNetworkImage.dart';
import 'package:flutter/material.dart';
import 'package:eclife/common/app_color.dart';

class SolutionProductItem extends StatelessWidget {
  SolutionProduct? product;

  SolutionProductItem({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.border, width: 1),
      ),
      child: Row(
        children: [
          SimpleCachedNetworkImage(
            imageUrl: product?.imgUrl ?? '',
            width: 80,
            height: 80,
          ),
          W(6),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.enRemark ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColor.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                H(8),
                Text(
                  product?.series ?? '',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textPrimary,
                  ),
                ),
                H(6),
                Text(
                  product?.size ?? '',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
