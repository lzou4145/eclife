import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/pages/category/category_page.dart';
import 'package:flutter/material.dart';
import 'package:eclife/pages/category/model/CategoryFirstResp.dart';
import 'package:get/get.dart';

class CategoryListItem extends StatelessWidget {
  final ShopCategoryFirstVO category;

  const CategoryListItem({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 135,
      height: 244,
      child: GestureDetector(
        onTap: () {
          Get.to(CategoryPage(category: category));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(8)),
              child: CachedNetworkImage(
                imageUrl: category.image ?? '',
                width: 135,
                height: 190,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 135,
                  height: 190,
                  color: AppColor.placeholder,
                ),
                errorWidget: (context, url, error) => Container(
                  width: 135,
                  height: 190,
                  color: AppColor.placeholder,
                ),
              ),
            ),
            H(12),
            Text(
              category.name ?? '',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.normal,
                color: AppColor.color333333,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            H(2),
            Text(
              '${category.goodsCount ?? 0} items',
              style: TextStyle(fontSize: 13, color: AppColor.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
