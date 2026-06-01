import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/pages/product/model/FeaturedListResp.dart';
import 'package:eclife/utils/decimal_util.dart';
import 'package:flutter/material.dart';
import 'package:eclife/controller/product_controller.dart';

class ProductListItem extends StatelessWidget {
  final ShopSkuCardVO model;

  ProductListItem({required this.model}) : super(key: Key(model.id ?? ""));

  @override
  Widget build(BuildContext context) {
    final listPriceText = (model.listPrice ?? 0).toStringAsFixed(2);
    return Container(
      width: 100,
      height: 234,
      decoration: BoxDecoration(
        color: AppColor.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: GestureDetector(
        onTap: () => ProductController.openSkuDetail(model, context: context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
              child: CachedNetworkImage(
                imageUrl: model.mainImage ?? '',
                height: 166,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Container(height: 166, color: AppColor.placeholder),
                errorWidget: (context, url, error) =>
                    Container(height: 166, color: AppColor.placeholder),
              ),
            ),
            H(6),
            Padding(
              padding: EdgeInsets.only(left: 10, right: 10),
              child: Text(
                model.enRemark ?? "",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight(400),
                  color: AppColor.color333333,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            H(3),
            Padding(
              padding: EdgeInsets.only(left: 10, right: 10),
              child: Text(
                model.secondCategoryName ?? "",
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight(400),
                  color: AppColor.textMuted,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            H(6),
            Row(
              children: [
                W(10),
                Text(
                  "\$",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight(400),
                    color: AppColor.color333333,
                  ),
                ),
                Text(
                  model.price?.toInt().toString() ?? "0",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight(500),
                    color: AppColor.color333333,
                  ),
                ),
                Text(
                  ".${DecimalUtil.getDecimalPart(model.price ?? 0)}",
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight(400),
                    color: AppColor.color333333,
                  ),
                ),
                W(4),
                Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Text(
                    listPriceText,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.normal,
                      color: AppColor.textMuted,
                      decoration: TextDecoration.lineThrough,
                    ),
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
