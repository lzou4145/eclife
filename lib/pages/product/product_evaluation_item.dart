import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/widget/StarRatingWidget.dart';
import 'package:flutter/material.dart';
import 'package:eclife/pages/product/model/ProductReviewDetailResp.dart';

class ProductEvaluationItem extends StatefulWidget {
  final ShopSkuReviewItemVO model;

  ProductEvaluationItem({super.key, required this.model});

  @override
  State<ProductEvaluationItem> createState() => _ProductEvaluationItemState();
}

class _ProductEvaluationItemState extends State<ProductEvaluationItem> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  widget.model.userName ?? '',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight(500),
                    color: AppColor.textPrimary,
                  ),
                ),
                Spacer(),
                Text(
                  widget.model.reviewTime ?? '',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight(400),
                    color: AppColor.textMuted,
                  ),
                ),
              ],
            ),
            H(8),
            StarRatingWidget(
              rating: widget.model.score?.toDouble() ?? 0.0,
              activeStarUrl: 'star_yellow_active_13_13',
              inactiveStarUrl: 'star_yellow_inactive_13_13',
              size: 12,
            ),
            H(8),
            Text(
              widget.model.content ?? '',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight(400),
                color: AppColor.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
