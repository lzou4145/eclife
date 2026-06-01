import 'package:eclife/controller/home_controller.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/product/model/FeaturedListResp.dart';
import 'package:eclife/pages/product/model/TrendingListResp.dart';
import 'package:eclife/pages/product/product_list_item.dart';
import 'package:eclife/widget/CustomAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class TrendingListPage extends StatefulWidget {
  const TrendingListPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _TrendingListPageState();
  }
}

class _TrendingListPageState extends State<TrendingListPage> {
  late HomeController _homeController;

  @override
  void initState() {
    super.initState();
    _homeController = HomeController(callback: (data, path) {
      if (data is TrendingListResp) {
        print('mode: ${_homeController.refresher?.mode}');
        final list = (data.result ?? []).whereType<ShopSkuCardVO>().toList();
        _homeController.refresher?.load(list);
        setState(() {});
      }
    });
    _homeController.getTrendingList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      appBar: CustomAppBar(centerTitle: 'Trending', showBottomDivider: true),
      body: buildChild() ?? SizedBox.shrink(),
    );
  }

  List<ShopSkuCardVO> get _trendingItems {
    final raw = _homeController.refresher?.data;
    if (raw == null) return [];
    return raw.whereType<ShopSkuCardVO>().toList();
  }

  Widget? buildChild() {
    final items = _trendingItems;
    debugPrint('buildChild: ${items.length}');
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No result found',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColor.textPrimary,
          ),
        ),
      );
    }
    return MasonryGridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 11,
      crossAxisSpacing: 11,
      padding: EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 12),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return ProductListItem(model: items[index]);
      },
    );
  }
}
