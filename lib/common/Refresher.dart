import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class Refresher<T> {
  Mode? mode;
  IRefresher? refresherImpl;
  bool enablePullDown;
  bool enablePullUp;
  Widget header;
  Widget footer;
  RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  List<T>? data;
  SmartRefresher? smartRefresher;
  List<Widget>? extraHeader;
  final void Function(T, int)? buildItem;

  /// 仅 Explore 等「SmartRefresher + 单一路径 CustomScrollView」页面使用。
  /// Following/Market 等子组件自带 [ScrollView] 时切勿传入，否则手指下拉会失效。
  final ScrollController? scrollController;
  final ScrollPhysics? physics;

  Refresher(this.refresherImpl, {
    this.enablePullDown = true,
    this.enablePullUp = true,
    this.header = const ClassicHeader(refreshStyle: RefreshStyle.Follow,),
    this.footer = const ClassicFooter(),
    this.extraHeader,
    this.buildItem,
    this.scrollController,
    this.physics,
  }) {
    // this.data = [];
  }

  Widget build(Widget? content) {
    smartRefresher = SmartRefresher(
        // scrollDirection: Axis.vertical,
        // shrinkWrap: true,

        enablePullDown: this.enablePullDown,
        enablePullUp: this.enablePullUp,
        header: this.header,
        footer: this.footer,
        controller: _refreshController,
        scrollController: scrollController,
        physics: physics,
        onRefresh: refresherImpl?.onRefresh,
        onLoading: refresherImpl?.onLoadMore,
        child: content);
    return this.smartRefresher!;
  }

  void load(List<T>? data) {
    if (this.data == null) {
      this.data = [];
    }
    final bool finishingPullRefresh = mode == Mode.refresh;
    if (mode == Mode.refresh) {
      mode = Mode.none;
      this.data?.clear();
      this.enablePullUp = true;
    }
    if (data?.isNotEmpty == true) {
      if (mode == Mode.loadPrevious) {
        this.data?.insertAll(0, data!);
      } else {
        this.data?.addAll(data!);
      }
    } else {
      if (mode == Mode.loadMore) {
        _refreshController.loadNoData();
        refresherImpl?.finishLoadMoreWithNoMoreData();
        this.enablePullUp = false;
      }
    }
    // 先写入数据再结束 header，避免刷新中列表被清空时高度塌陷导致松手后停在负 offset（如 -300）。
    if (finishingPullRefresh) {
      _refreshController.refreshCompleted();
      // 仅传了 [scrollController] 的页面（Explore）需要复位 offset。
      if (scrollController != null) {
        _resetScrollOffsetAfterRefresh();
      }
    }
    // 仅在下拉刷新结束时关闭 header。首屏加载、上拉加载若也 refreshCompleted，
    // 会与 setState/finish、onReqFinish 叠成多次 completed，pull_to_refresh 易间歇性卡死纵向滑动。
    _refreshController.loadComplete();
  }

  /// 收起刷新头后把列表滚回顶部（Follow 样式 + CustomScrollView 易残留负 offset）。
  void _resetScrollOffsetAfterRefresh() {
    void align() {
      final pos = _refreshController.position;
      if (pos != null && pos.hasPixels && pos.pixels < pos.minScrollExtent + 1) {
        pos.jumpTo(pos.minScrollExtent);
      }
      final sc = scrollController;
      if (sc != null && sc.hasClients && sc.offset < 1) {
        if (sc.offset != 0) {
          sc.jumpTo(0);
        }
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      align();
      WidgetsBinding.instance.addPostFrameCallback((_) => align());
    });
  }

  void insert2First(T? t) {
    if (this.data == null) {
      this.data = [];
    }
    if (t == null) return;
    this.data?.insert(0, t);
  }

  /// 请求链路末尾调用（如 BaseController.onReqFinish）：只复位 footer，不再动 header。
  void finish() {
    _refreshController.loadComplete();
  }

  /// 请求失败时避免 header 一直停在 refreshing、footer 停在 loading。
  void notifyRequestFailed() {
    if (_refreshController.isRefresh) {
      _refreshController.refreshFailed();
    }
    if (_refreshController.isLoading) {
      _refreshController.loadFailed();
    }
    _refreshController.loadComplete();
  }

  /// 程序化触发与下拉刷新相同的 [IRefresher.onRefresh]（需在首帧后调用）。
  void requestRefresh() {
    _refreshController.requestRefresh();
  }

  /// 滚到列表顶部（配合 [SmartRefresher] 外层滚动，勿在内层列表单独绑 controller）。
  void scrollToTop() {
    final pos = _refreshController.position;
    if (pos != null && pos.hasPixels) {
      pos.jumpTo(pos.minScrollExtent);
    }
  }
}

abstract class IRefresher {
  void onLoadMore();

  void onRefresh();

  void finishLoadMoreWithNoMoreData();
}

enum Mode {
  none, //无模式，
  refresh, //下拉刷新
  loadMore, //上拉加载更多
  loadPrevious //下拉加载更多
}
