import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/pages/product/model/FeaturedListResp.dart';
import 'package:eclife/pages/product/product_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TrendingListItem extends StatelessWidget {
  final ShopSkuCardVO? model;

  const TrendingListItem({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    final priceText = (model?.price ?? 0).toStringAsFixed(2);
    final listPriceText = (model?.listPrice ?? 0).toStringAsFixed(2);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Get.to(ProductDetailPage(skuCode: model?.sku ?? '')),
      child: Container(
        width: double.infinity,
        height: 88,
        child: Row(mainAxisSize: MainAxisSize.max, children: [
        ClipRRect(borderRadius: BorderRadius.all(Radius.circular(8)), child: 
          CachedNetworkImage(imageUrl: model?.mainImage ?? '', width: 88, height: 88, fit: BoxFit.cover,
        )),
        W(15),
        Expanded(child: 
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          H(14),
          Text(model?.enRemark ?? '', style: TextStyle(fontSize: 16, fontWeight: FontWeight.normal, color: AppColor.homeTextBlack), maxLines: 1, overflow: TextOverflow.ellipsis),
          H(6),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Column(children: [
              H(6),
              Text(priceText, style: TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: AppColor.mainColor),),
              H(2),
              Text(listPriceText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.normal, color: AppColor.specTextHint, decoration: TextDecoration.lineThrough),),
            ],),
            Spacer(),
            SmartButton(text: 'view', width: 69, height: 29, radius: 17, borderColor: AppColor.primary, borderWidth: 1),
          ])
        ]))
      ]),
      ),
    );
  }
}
