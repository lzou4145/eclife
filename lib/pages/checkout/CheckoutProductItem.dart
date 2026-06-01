import 'package:eclife/common/space.dart';
import 'package:eclife/pages/checkout/model/CheckoutResp.dart';
import 'package:eclife/utils/decimal_util.dart';
import 'package:eclife/widget/SimpleCachedNetworkImage.dart';
import 'package:flutter/material.dart';
import 'package:eclife/common/app_color.dart';

class CheckoutProductItem extends StatelessWidget {
  CheckoutSummaryProductItem? item;

  CheckoutProductItem({Key? key, this.item}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 66,
      child: GestureDetector(
        onTap: () {},
        child: Row(
          children: [
            SimpleCachedNetworkImage(
              width: 66,
              height: 66,
              imageUrl: item?.coverImage ?? '',
            ),
            W(6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item?.productName ?? '',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: AppColor.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  H(8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item?.size}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                          color: AppColor.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      W(5),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColor.textSecondary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: SimpleCachedNetworkImage(
                            width: 12,
                            height: 12,
                            imageUrl: item?.colorUrl ?? '',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            W(12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "\$",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    Text(
                      "${item?.salePrice?.toInt()}",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColor.textPrimary,
                      ),
                    ),
                    Text(
                      "${DecimalUtil.getDecimalPart(item?.salePrice ?? 0.00)}",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        color: AppColor.textPrimary,
                      ),
                    ),
                  ],
                ),
                H(15),
                Text(
                  "x${item?.quantity}",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: AppColor.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
