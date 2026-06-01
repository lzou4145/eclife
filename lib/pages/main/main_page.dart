import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/home/home_page.dart';

import 'package:eclife/pages/forum/forum_page.dart';
import 'package:eclife/pages/solution/solution_publish_page.dart';
import 'package:eclife/pages/message/messages_page.dart';
import 'package:eclife/pages/mine/mine_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key, this.initialIndex = homeIndex});

  /// 设计稿底部栏内容高度；需配合 [BottomAppBar.padding] 为 0，否则 M3 默认竖直 padding 12×2 会导致 30px 图标溢出。
  static const double bottomNavContentHeight = 48;

  static const int homeIndex = 0;
  static const int forumIndex = 1;
  static const int messageIndex = 3;
  static const int mineIndex = 4;

  final int initialIndex;

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  late int _currentIndex;

  final GlobalKey<HomePageState> _homePageKey = GlobalKey<HomePageState>();
  final GlobalKey<ForumPageState> _forumPageKey = GlobalKey<ForumPageState>();
  final GlobalKey<MessagesPageState> _messagesPageKey =
      GlobalKey<MessagesPageState>();

  /// [IndexedStack] 会一次性构建所有 child；论坛/消息/我的页 init 里会拉接口并 setState，
  /// 即使用户停留在首页也会抢 UI 线程。仅在首次进入对应 Tab 时再挂载。
  bool _forumSlotBuilt = false;
  bool _messagesSlotBuilt = false;
  bool _mineSlotBuilt = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _forumSlotBuilt = widget.initialIndex == MainPage.forumIndex;
    _messagesSlotBuilt = widget.initialIndex == MainPage.messageIndex;
    _mineSlotBuilt = widget.initialIndex == MainPage.mineIndex;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AdaptiveThemeMode>(
      valueListenable: AdaptiveTheme.of(context).modeChangeNotifier,
      builder: (context, mode, _) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: _currentPageBackgroundColor,
          body: _buildBody(mode),
          floatingActionButton: _buildFloatingButton(),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: _buildBottomNavBar(),
        );
      },
    );
  }

  Color get _currentPageBackgroundColor {
    if (_currentIndex == MainPage.messageIndex) {
      return AppColor.surface;
    }
    if (_currentIndex == MainPage.mineIndex) {
      return AppColor.surface;
    }
    return AppColor.pageBackground;
  }

  Widget _buildBody(AdaptiveThemeMode mode) {
    final modeKey = mode.name;
    return IndexedStack(
      index: _currentIndex,
      children: [
        HomePage(key: _homePageKey),
        _forumSlotBuilt
            ? ForumPage(key: _forumPageKey)
            : const SizedBox.shrink(),
        const SizedBox.shrink(),
        _messagesSlotBuilt
            ? MessagesPage(key: _messagesPageKey)
            : const SizedBox.shrink(),
        _mineSlotBuilt
            ? MinePage(key: ValueKey('mine-$modeKey'))
            : const SizedBox.shrink(),
      ],
    );
  }

  void _onBottomNavTap(int index) {
    if (_currentIndex == index && index == MainPage.homeIndex) {
      _homePageKey.currentState?.scrollCurrentTabToTopAndRefresh();
      return;
    }
    if (_currentIndex == index && index == MainPage.messageIndex) {
      _messagesPageKey.currentState?.reloadInbox();
      return;
    }
    if (_currentIndex == index && index == MainPage.forumIndex) {
      _forumPageKey.currentState?.scrollToTopAndRefresh();
      return;
    }
    if (_currentIndex == index) {
      return;
    }
    setState(() {
      if (index == MainPage.forumIndex) _forumSlotBuilt = true;
      if (index == MainPage.messageIndex) _messagesSlotBuilt = true;
      if (index == MainPage.mineIndex) _mineSlotBuilt = true;
      _currentIndex = index;
    });
    if (index == MainPage.messageIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _messagesPageKey.currentState?.reloadInbox();
      });
    }
  }

  Widget _buildFloatingButton() {
    return FloatingActionButton(
      onPressed: () {
        Get.to(() => const SolutionPublishPage());
      },
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: VImage("main_publish", width: 55, height: 55),
    );
  }

  Widget _buildBottomNavBar() {
    return BottomAppBar(
      height: MainPage.bottomNavContentHeight,
      padding: EdgeInsets.only(top: 10),
      color: AppColor.surface,
      shape: const CircularNotchedRectangle(),
      notchMargin: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildNavItem("figma_sync/ic_home_unselected.svg", "figma_sync/ic_home_selected.svg", '首页', 0),
          _buildNavItem(
            "figma_sync/ic_community_unselected.svg",
            "figma_sync/ic_community_selected.svg",
            '社区',
            1,
          ),
          const SizedBox(width: 48),
          _buildNavItem(
            "figma_sync/ic_notification_unselected.svg",
            "figma_sync/ic_notification_selected.svg",
            '消息',
            3,
          ),
          _buildNavItem("figma_sync/ic_mine_unselected.svg", "figma_sync/ic_mine_selected.svg", '我的', 4),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    String unselectedImage,
    String selectedImage,
    String label,
    int index,
  ) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onBottomNavTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            VImage(
              isSelected ? selectedImage : unselectedImage,
              width: 30,
              height: 30,
            ),
            // Text(
            //   label,
            //   style: TextStyle(
            //     fontSize: 12,
            //     color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
