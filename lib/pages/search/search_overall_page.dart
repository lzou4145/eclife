import 'dart:math';

import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/controller/search_controller.dart';
import 'package:eclife/pages/search/SearchAppBar.dart';
import 'package:eclife/pages/search/SearchResultItem.dart';
import 'package:eclife/widget/FixedSizeIndicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';

class SearchOverallPage extends StatefulWidget {
  final String? keyword;
  const SearchOverallPage({super.key, this.keyword});

  @override
  State<SearchOverallPage> createState() => _SearchOverallPageState();
}

class _SearchOverallPageState extends State<SearchOverallPage>
    with SingleTickerProviderStateMixin {
  late SearchAllController _controller;
  late TabController _tabController;
  final GlobalKey _buttonKey = GlobalKey();
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<SearchAllController>()
        ? Get.find<SearchAllController>()
        : Get.put(SearchAllController());
    _controller.overallEditingController = TextEditingController();
    _controller.overallEditingController.text = widget.keyword ?? '';
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        _controller.onTabChanged(_tabController.index);
        print('itemType: ${_controller.itemType.value}');
      }
    });
    _controller.itemType.value = 'ALL';
    _controller.load = () {
      _controller.getSearchOverallResult();
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.doSearch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchAppBar(
            editingController: _controller.overallEditingController,
            onSearchPressed: (value) => _controller.doSearch(),
          ),
          _buildTabBar(),
          D(),
          Obx(() => _buildResultCount()),
          Expanded(
            child: Obx(
              () =>
                  _controller.refresher?.build(_buildResultList()) ??
                  SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      width: double.infinity,
      height: 44,
      color: AppColor.surface,
      child: 
        
      Container(
        width: 210,
        height: 44,
        padding: EdgeInsets.symmetric(horizontal: 0),
        color: AppColor.surface,
        child: TabBar(
          controller: _tabController,
          labelColor: AppColor.textPrimary,

          indicatorColor: AppColor.textSecondary,
          // isScrollable : true,
          labelPadding: EdgeInsets.symmetric(horizontal: 0),
          padding: EdgeInsets.zero,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Ideas'),
            Tab(text: 'Posts'),
            Tab(text: 'Users'),
          ],
          indicator: const FixedSizeIndicator(
            color: AppColor.primary,
            width: 16,
            height: 4,
            radius: 2,
            yOffset: -4,
          ),
          dividerColor: Colors.transparent, // 去掉底部的灰色分割线
        ),
      )
    );
  }

  Widget _buildResultCount() {
    if (_controller.itemType.value == 'USERS') {
      return SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      height: 44,
      // color: Colors.red,
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            '${_controller.getCountOfItemType()} results found',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColor.textMuted,
            ),
          ),
          Spacer(),
          SmartButton(
            key: _buttonKey,
            text: '${_controller.getOverallSortTypeText()}',
            onPressed: () => {_showPopup()},
            backgroundColor: Colors.transparent,
            textColor: AppColor.color333333,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            drawableRight: VImage(
              'search_ic_arrow_down',
              width: 12,
              height: 12,
            ),
            drawablePadding: 4,
          ),
        ],
      ),
    );
  }

  void _showPopup() {
    // 获取按钮的位置
    final RenderBox renderBox =
        _buttonKey.currentContext!.findRenderObject() as RenderBox;
    final Offset offset = renderBox.localToGlobal(Offset.zero);
    final Size size = renderBox.size;

    // 关闭已存在的浮层
    _hidePopup();
    _overlayEntry = OverlayEntry(
      builder: (context) => GestureDetector(
        onTap: _hidePopup, // 点击任何地方关闭
        behavior: HitTestBehavior.opaque, // 必须
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.transparent,
          child: Stack(
            children: [
              _buildPopup(
                offset: offset,
                buttonHeight: size.height,
                buttonWidth: size.width,
              ),
            ],
          ),
        ),
      ),
    );
    // 添加到 Overlay
    Overlay.of(context).insert(_overlayEntry!);
  }

  Widget _buildPopup({
    required Offset offset,
    required double buttonHeight,
    required double buttonWidth,
  }) {
    return Positioned(
      left: offset.dx + buttonWidth - 158,
      top: offset.dy + buttonHeight,
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 158,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColor.surface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => {
                    _controller.switchOverallSortType('RECOMMENDED'),
                    _hidePopup(),
                  },
                  child: Row(
                    children: [
                      Text(
                        'Recommended',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      Spacer(),
                      if (_controller.sortOverallType.value == 'RECOMMENDED')
                        VImage('search_checked', width: 14, height: 14),
                    ],
                  ),
                ),
                H(20),
                GestureDetector(
                  onTap: () => {
                    _controller.switchOverallSortType('NEWEST'),
                    _hidePopup(),
                  },
                  child: Row(
                    children: [
                      Text(
                        'Newest',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      Spacer(),
                      if (_controller.sortOverallType.value == 'NEWEST')
                        VImage('search_checked', width: 14, height: 14),
                    ],
                  ),
                ),
                H(20),
                GestureDetector(
                  onTap: () => {
                    _controller.switchOverallSortType('MOST_LIKED'),
                    _hidePopup(),
                  },
                  child: Row(
                    children: [
                      Text(
                        'Most Liked',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColor.textPrimary,
                        ),
                      ),
                      Spacer(),
                      if (_controller.sortOverallType.value == 'MOST_LIKED')
                        VImage('search_checked', width: 14, height: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _hidePopup() {
    if (_overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
    }
  }

  Widget _buildResultList() {
    if (_controller.itemType.value == 'USERS') {
      print('users');
      if (_controller.totalSize.value == 0) {
        return Center(
          child: Text(
            'No results found. Please try again later.',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColor.textPrimary,
            ),
          ),
        );
      }
      return ListView.separated(
        padding: EdgeInsets.zero,
        itemCount: _controller.totalSize.value,
        itemBuilder: (context, index) {
          return SearchResultItem(
            itemType: _controller.itemType.value,
            item: _controller.refresher?.data?[index],
          );
        },
        separatorBuilder: (context, index) {
          return D();
        },
      );
    } else {
      print('non-users');
      if (_controller.totalSize.value == 0) {
        return Center(
          child: Text(
            'No results found. Please try again later.',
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
        mainAxisSpacing: 5,
        crossAxisSpacing: 5,
        padding: EdgeInsets.only(left: 5, right: 5, top: 0, bottom: 12),
        itemCount: _controller.totalSize.value,
        itemBuilder: (context, index) {
          // print('index: $index');
          return SearchResultItem(
            itemType: _controller.itemType.value,
            item: _controller.refresher?.data?[index],
          );
        },
      );
    }
  }
}
