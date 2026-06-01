import 'package:eclife/common/VImage.dart';
import 'package:eclife/pages/home/explore_page.dart';
import 'package:eclife/pages/home/market_list_page.dart';
import 'package:eclife/pages/product/product_search_page.dart';
import 'package:eclife/pages/search/SearchHistoryPage.dart';
import 'package:eclife/widget/FixedSizeIndicator.dart';
import 'package:eclife/common/app_color.dart';
import 'package:flutter/material.dart';
import 'package:eclife/pages/home/following_page.dart';
import 'package:eclife/pages/home/home_tab_scroll_refresh.dart';
import 'package:get/get.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<StatefulWidget> createState() {
    return HomePageState();
  }
}

class HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final GlobalKey _followingKey = GlobalKey();
  final GlobalKey _exploreKey = GlobalKey();
  final GlobalKey _marketKey = GlobalKey();

  /// 底部栏再次点击「首页」时由 [MainPage] 调用：当前子 Tab 滚顶并触发下拉刷新。
  void scrollCurrentTabToTopAndRefresh() {
    final GlobalKey key;
    switch (_tabController.index) {
      case 0:
        key = _followingKey;
        break;
      case 1:
        key = _exploreKey;
        break;
      case 2:
        key = _marketKey;
        break;
      default:
        return;
    }
    final s = key.currentState;
    switch (s) {
      case final HomeTabScrollRefresh t:
        t.scrollToTopAndRefresh();
      default:
        break;
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 100,
            color: AppColor.surface,
            alignment: Alignment.bottomCenter,
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 40, right: 40),
                  child: TabBar(
                    controller: _tabController,
                    splashFactory: NoSplash.splashFactory,
                    overlayColor: WidgetStateProperty.all(Colors.transparent),
                    enableFeedback: false,
                    isScrollable: false,
                    labelColor: AppColor.homeLabelColor,
                    unselectedLabelColor: AppColor.specTextSecondaryContent,
                    indicatorColor: AppColor.primary,
                    labelPadding: EdgeInsets.symmetric(horizontal: 8),
                    tabs: const [
                      Tab(text: 'Following'),
                      Tab(text: 'Explore'),
                      Tab(text: 'Market'),
                    ],
                    indicator: const FixedSizeIndicator(
                      color: AppColor.primary,
                      width: 16,
                      height: 4,
                      radius: 2,
                      yOffset: -8,
                    ),
                    dividerColor: Colors.transparent, // 去掉底部的灰色分割线
                  ),
                ),
                Positioned(
                  right: 14,
                  bottom: 13,
                  child: GestureDetector(
                    onTap: () {
                      if (_tabController.index == 2) {
                        Get.to(() => const ProductSearchPage());
                      } else {
                        Get.to(() => SearchHistoryPage());
                      }
                    },
                    child: VImage('ic_search_24_24', width: 24, height: 24),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                FollowingPage(key: _followingKey),
                ExplorePage(key: _exploreKey),
                MarketListPage(key: _marketKey),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
