

import 'package:eclife/common/Refresher.dart';
import 'package:eclife/controller/BaseController.dart';
import 'package:eclife/base/NetworkManager.dart';
import 'package:eclife/common/Refresher.dart';
import 'package:eclife/network/Api.dart';
import 'package:eclife/pages/home/model/BannerResp.dart';
import 'package:eclife/pages/category/model/CategoryFirstResp.dart';
import 'package:eclife/pages/home/model/FollowingListResp.dart';
import 'package:eclife/pages/home/trending_list_page.dart';
import 'package:eclife/pages/product/model/FeaturedListResp.dart';
import 'package:eclife/pages/product/model/TrendingListResp.dart';
import 'package:eclife/pages/product/product_search_page.dart';
import 'package:get/get.dart';


class HomeController extends BaseController with NetworkCallback {

  Function(dynamic, String)? callback;

  HomeController({this.callback, Function()? load}) :super(load: load) {
    load?.call();
    resetMarketHeaderHeight();
  }

  /// Following 页直连 [SmartRefresher] 时由页面赋值，替代 [Refresher.mode]。
  Mode? followingLoadMode;

  void getFollowingList() {
    sendReq(
      Api.getFollowingList(),
      FollowingListResp(),
      data: {
        'pageNo': page,
        'pageSize': 10,
        'refresh': (followingLoadMode ?? refresher?.mode) == Mode.refresh,
      },
    );
  }

  void getExploreList() {
    sendReq(
      Api.getExploreList(),
      FollowingListResp(),
      data: {
        'pageNo': page,
        'pageSize': 10,
        'refresh': refresher?.mode == Mode.refresh,
      },
    );
  }

  void getBanner() {
    sendReq(Api.getBanner(), BannerResp(), data: {});
  }

  void getCategoryFirst() {
    sendReq(Api.getCategoryFirst(), CategoryFirstResp(), data: {});
  }

  void getTrendingList() {
    sendReq(Api.getTrendingList(), TrendingListResp(), data: {});
  }

  void getFeaturedList() {
    sendReq(Api.getFeaturedList(), FeaturedListResp(), data: {'pageNo': page, 'pageSize': 20});
  }

  void marketSearch(String keyword) {
    Get.to(ProductSearchPage(keyword: keyword));
  }

  void showAllTrendingList() {
    Get.to(TrendingListPage());
  }

  var categoryFirstList = <ShopCategoryFirstVO>[].obs;
  var trendingList = <ShopSkuCardVO>[].obs;
  var featuredList = <ShopSkuCardVO>[].obs;
  var marketHeaderHeight = 0.obs;
  var featuredListCount = 0.obs;

  void resetMarketHeaderHeight() {
    int h = 244 + 20 + 36 + 18 + 24 + 6;
    int dividerHeight = 21;
    int itemHeight = 88;
    int length = trendingList.length;
    if (length > 0) {
      h += length * itemHeight + (length - 1) * dividerHeight;
    }
    marketHeaderHeight.value = h;
  }

  @override
  void onReqSuccess<T>(T t, int code, String msg, String path) {
    if (callback != null) {
      callback?.call(t, path);
    } else {
      if (t is FollowingListResp) {
        refresher?.load(t.result?.list);
        totalSize.value = refresher?.data?.length ?? 0;
        totalSize.refresh(); 
      } else if (t is CategoryFirstResp) {
        categoryFirstList.value = t.result ?? [];
      } else if (t is TrendingListResp) {
        var list = t.result ?? [];
        if (list.length >= 3) {
          list = list.sublist(0, 3);
        }
        trendingList.value = list;
        resetMarketHeaderHeight();
      } else if (t is FeaturedListResp) {
        refresher?.load(t.result?.records);
        featuredListCount.value = refresher?.data?.length ?? 0;
        featuredListCount.refresh();
        
      }
    }
  }

  
}
