import 'package:eclife/common/Refresher.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/controller/feed_like_controller.dart';
import 'package:eclife/controller/home_controller.dart';
import 'package:eclife/pages/home/following_list_item.dart';
import 'package:eclife/pages/home/home_tab_scroll_refresh.dart';
import 'package:eclife/pages/home/model/FollowingListResp.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';

class FollowingPage extends StatefulWidget {
  const FollowingPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _FollowingPageState();
  }
}

class _FollowingPageState extends State<FollowingPage>
    implements IRefresher, HomeTabScrollRefresh {
  late HomeController _homeController;
  late FeedLikeController _feedLikeController;
  static const String _feedLikeTag = 'following_feed_like';

  @override
  void initState() {
    super.initState();
    _homeController = HomeController();
    _homeController.load = () {
      _homeController.getFollowingList();
    };
    // 必须先挂上 Refresher，再请求。否则首包返回时 refresher?.load 仍是 null。
    _homeController.refresher = Refresher(this);
    _feedLikeController = Get.put(
      FeedLikeController(
        getDataList: () =>
            _homeController.refresher?.data?.cast<FollowingModel>(),
        notifyListChanged: () => _homeController.totalSize.refresh(),
      ),
      tag: _feedLikeTag,
    );
    _homeController.getFollowingList();
  }

  @override
  void dispose() {
    Get.delete<FeedLikeController>(tag: _feedLikeTag, force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: Obx(() {
        // 订阅列表长度，驱动整页重建；Obx 须放在最外层，勿包在 SmartRefresher 的 child 内。
        final count = _homeController.totalSize.value;
        return _homeController.refresher?.build(buildChild(count)) ??
            const SizedBox.shrink();
      }),
    );
  }

  Widget buildChild(int count) {
    final list =
        _homeController.refresher?.data ?? const <FollowingModel>[];

    if (list.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.45,
            child: Center(
              child: Text(
                "You haven't followed any users yet.",
                style: TextStyle(
                  color: AppColor.specTextSecondaryContent,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return MasonryGridView.count(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      crossAxisCount: 2,
      mainAxisSpacing: 5,
      crossAxisSpacing: 5,
      padding: const EdgeInsets.only(left: 5, right: 5, top: 12, bottom: 12),
      itemCount: count,
      itemBuilder: (context, index) {
        final item =
            _homeController.refresher?.data?[index] ?? FollowingModel();
        return FollowingListItem(
          following: item,
          onLikeTap: () => _feedLikeController.toggleLike(item),
          onContentDeleted: onRefresh,
        );
      },
    );
  }

  @override
  void finishLoadMoreWithNoMoreData() {
    _homeController.refresher?.finish();
  }

  @override
  void onLoadMore() {
    _homeController.refresher?.mode = Mode.loadMore;
    _homeController.page++;
    _homeController.getFollowingList();
  }

  @override
  void onRefresh() {
    _homeController.refresher?.mode = Mode.refresh;
    _homeController.page = 1;
    _homeController.getFollowingList();
  }

  @override
  void scrollToTopAndRefresh() {
    _homeController.refresher?.scrollToTop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _homeController.refresher?.requestRefresh();
    });
  }
}
