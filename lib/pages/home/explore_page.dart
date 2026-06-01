import 'package:cached_network_image/cached_network_image.dart';
import 'package:eclife/common/Refresher.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/pages/WebPage.dart';
import 'package:eclife/pages/home/following_list_item.dart';
import 'package:eclife/pages/home/home_tab_scroll_refresh.dart';
import 'package:eclife/pages/home/model/BannerResp.dart';
import 'package:eclife/pages/home/model/FollowingListResp.dart';
import 'package:eclife/widget/SimpleCachedNetworkImage.dart';
import 'package:flutter/material.dart';
import 'package:eclife/controller/feed_like_controller.dart';
import 'package:eclife/controller/home_controller.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:flutter/rendering.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage>
    implements IRefresher, HomeTabScrollRefresh {
  late HomeController _homeController;
  late FeedLikeController _feedLikeController;
  static const String _feedLikeTag = 'explore_feed_like';
  List<BannerModel> banner = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _homeController = HomeController(callback: (data, path) {
      if (data is FollowingListResp) {
        print('mode: ${_homeController.refresher?.mode}');
        _homeController.refresher?.load(data.result?.list);
        setState(() {});
      } else if (data is BannerResp) {
        print('banner: ${data.result}');
        setState(() {
          banner = data.result ?? [];
        });
        // setState(() {
        //   banner = data.result ?? [];
        //   BannerModel bannerModel1 = BannerModel();
        //   bannerModel1.imgUrl = 'https://eclife1.oss-us-west-1.aliyuncs.com/1_1723225715355.webp';
        //   banner.add(bannerModel1);
        //   BannerModel bannerModel2 = BannerModel();
        //   bannerModel2.imgUrl = 'https://eclife1.oss-us-west-1.aliyuncs.com/3_1723225584580.webp';
        //   banner.add(bannerModel2);
        //   banner.add(bannerModel1);
        //   banner.add(bannerModel2);
        // });
      }
    });
    _homeController.refresher = Refresher(
      this,
      scrollController: _scrollController,
    );
    _feedLikeController = Get.put(
      FeedLikeController(
        getDataList: () =>
            _homeController.refresher?.data?.cast<FollowingModel>(),
        notifyListChanged: () {
          if (mounted) setState(() {});
        },
      ),
      tag: _feedLikeTag,
    );
    load();
    getBanner();
  }

  @override
  void dispose() {
    Get.delete<FeedLikeController>(tag: _feedLikeTag, force: true);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: _homeController.refresher?.build(buildList()) ?? SizedBox.shrink(),
    );
  }

  Widget buildList() {
    debugPrint('buildChild: ${_homeController.refresher?.data?.length}');
    final itemCount = _homeController.refresher?.data?.length ?? 0;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (banner.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: buildBanner(),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.only(left: 5, right: 5, top: 8, bottom: 12),
          sliver: SliverMasonryGrid.count(
            crossAxisCount: 2,
            mainAxisSpacing: 5,
            crossAxisSpacing: 5,
            childCount: itemCount,
            itemBuilder: (context, index) {
              final item =
                  _homeController.refresher?.data?[index] ?? FollowingModel();
              return FollowingListItem(
                following: item,
                onLikeTap: () => _feedLikeController.toggleLike(item),
                onContentDeleted: onRefresh,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget buildBanner() {
    if (banner.length >= 4) {
      return Column(mainAxisSize: MainAxisSize.min,
        children: [
          buildBannerRow(banner[0].imgUrl, banner[1].imgUrl, banner[0].bizUrlName, banner[1].bizUrlName),
          H(8),
          buildBannerRow(banner[2].imgUrl, banner[3].imgUrl, banner[2].bizUrlName, banner[3].bizUrlName),
        ],
      );
    } else if (banner.length >= 2) {
      return buildBannerRow(banner[0].imgUrl, banner[1].imgUrl, banner[0].bizUrlName, banner[1].bizUrlName);
    } else if (banner.length >= 1) {
      return buildSingleBannerItem(banner[0].imgUrl, banner[0].bizUrlName);
    }
    return SizedBox.shrink();
  }

  Widget buildSingleBannerItem(String? url, String? bizUrlName) {
    return Padding(padding: EdgeInsets.only(left: 6, right: 6), child:
      GestureDetector(onTap: () {
        String url = "https://m.eclife.com${bizUrlName ?? ''}";
        print('url: $url');
        Get.to(WebPage(url: url));
      }, child:
      ClipRRect( borderRadius: BorderRadius.circular(8), child: 
        SimpleCachedNetworkImage(width: double.infinity, height: 80, imageUrl: url ?? '')
      ),
    ));
  }

  Widget buildBannerRow(String? url0, String? url1, String? bizUrlName0, String? bizUrlName1) {
    String bizUrl0 = "https://m.eclife.com${bizUrlName0 ?? ''}";
    String bizUrl1 = "https://m.eclife.com${bizUrlName1 ?? ''}";
    return Padding(padding: EdgeInsetsGeometry.symmetric(horizontal: 6), child:
      Row(
        children: [
          ClipRRect( borderRadius: BorderRadius.circular(8), child: 
            GestureDetector(onTap: () {
              Get.to(WebPage(url: bizUrl0));
            }, child:
            CachedNetworkImage(
              imageUrl: url0 ?? '', width: 120, height: 80, fit: BoxFit.cover,
              placeholder: (context, url) => Container(height: 80, color: Color(0xffeaeaea)),
              errorWidget: (context, url, error) => Container(height: 80, color: Color(0xffeaeaea)),
            ),
          )),
          W(8),
          Expanded(child: 
            ClipRRect( borderRadius: BorderRadius.circular(8), child: 
              GestureDetector(onTap: () {
                Get.to(WebPage(url: bizUrl1));
              }, child:
                CachedNetworkImage(
                  imageUrl: url1 ?? '', width: double.infinity, height: 80, fit: BoxFit.cover,
                  placeholder: (context, url) => Container(height: 80, color: Color(0xffeaeaea)),
                  errorWidget: (context, url, error) => Container(height: 80, color: Color(0xffeaeaea)),
                ),
            ),
          )),
        ]
    ));
  }

  void getBanner() {
    _homeController.getBanner();
  }

  void load() {
    _homeController.getExploreList();
  }

  @override
  void finishLoadMoreWithNoMoreData() {
    _homeController.refresher?.finish();
  }

  @override
  void onLoadMore() {
    _homeController.refresher?.mode = Mode.loadMore;
    _homeController.page++;
    _homeController.getExploreList();
  }

  @override
  void onRefresh() {
    _homeController.refresher?.mode = Mode.refresh;
    _homeController.page = 1;
    _homeController.getExploreList();
  }

  @override
  void scrollToTopAndRefresh() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _homeController.refresher?.requestRefresh();
    });
  }
}
