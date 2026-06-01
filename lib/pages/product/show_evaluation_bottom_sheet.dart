import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/product_controller.dart';
import 'package:eclife/pages/product/model/ProductDetailResp.dart';
import 'package:eclife/pages/product/model/ProductReviewDetailResp.dart';
import 'package:eclife/pages/product/product_evaluation_item.dart';
import 'package:eclife/widget/StarRatingWidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ShowEvaluationBottomSheet extends StatefulWidget {
  final ProductDetailData? productDetail;
  final ProductController productController;

  ShowEvaluationBottomSheet({
    super.key,
    this.productDetail,
    required this.productController,
  });

  @override
  State<StatefulWidget> createState() {
    return _ShowEvaluationBottomSheetState();
  }
}

class _ShowEvaluationBottomSheetState extends State<ShowEvaluationBottomSheet> {
  late final ProductController _productController = widget.productController;

  @override
  void initState() {
    super.initState();
    _productController.getReviewSummary(widget.productDetail?.sku ?? '');
    _productController.getReviews(widget.productDetail?.sku ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      var reviewSummary = _productController.reviewSummary.value.result;
      var reviews = _productController.reviews.value.result?.records;

      return Container(
        height: 546,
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
                    'Reviews(${_productController.reviewSummary.value.result?.reviewCount ?? 0})',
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
            H(25),
            Container(
              height: 68,
              margin: EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColor.pageBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  W(16),
                  Text(
                    '${reviewSummary?.averageScore ?? 0.0}',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight(700),
                      color: AppColor.textPrimary,
                    ),
                  ),
                  W(16),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StarRatingWidget(
                        rating: reviewSummary?.averageScore ?? 0.0,
                        activeStarUrl: 'star_yellow_active_13_13',
                        inactiveStarUrl: 'star_yellow_inactive_13_13',
                      ),
                      H(4),
                      Text(
                        'Based on ${reviewSummary?.reviewCount ?? 0} reviews',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight(400),
                          color: AppColor.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            H(25),
            Expanded(
              child: ListView.separated(
                separatorBuilder: (context, index) =>
                    D(color: AppColor.divider),
                padding: EdgeInsets.symmetric(horizontal: 16),
                itemBuilder: (context, index) {
                  return ProductEvaluationItem(
                    model: reviews?[index] ?? ShopSkuReviewItemVO(),
                  );
                },
                itemCount: reviews?.length ?? 0,
              ),
            ),
          ],
        ),
      );
    });
  }
}
