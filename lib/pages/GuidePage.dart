import 'package:eclife/utils/SpUtil.dart';
import 'package:flutter/material.dart';
import 'package:eclife/widget/CustomImageIndicator.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/pages/auth/auth_page.dart';
import 'package:get/get.dart';
import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/constants/constant.dart';

class GuidePage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _GuidepageState();
  }
}

class _GuidepageState extends State<GuidePage> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  // 图片列表
  final List<String> imagePaths = [
    'assets/images/guide_image1.png',
    'assets/images/guide_image2.png',
    'assets/images/guide_image3.png',
  ];

  final List<List<String>> imageTexts = [
    ['assets/images/guide_text1_1.png', 'assets/images/guide_text1_2.png'],
    ['assets/images/guide_text2_1.png', 'assets/images/guide_text2_2.png'],
    ['assets/images/guide_text3_1.png', 'assets/images/guide_text3_2.png'],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      body: Stack(
        fit: StackFit.expand, // 让Stack铺满整个屏幕
        children: [
          PageView(
            controller: _pageController,
            // 滑动方向：水平
            scrollDirection: Axis.horizontal,
            // 是否反向滑动
            reverse: false,
            // 页面改变时的回调
            onPageChanged: (index) {
              print('当前页面：$index');
              setState(() {
                _currentPage = index;
              });
            },
            // 是否允许滑动
            physics: AlwaysScrollableScrollPhysics(),

            // 构建每一页
            children: imagePaths.map((path) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    path,
                    fit: BoxFit.cover, // 铺满全屏，可能会裁剪
                    width: double.infinity,
                    height: double.infinity,
                  ),
                  Positioned(
                    left: 41,
                    bottom: 164,
                    child: Container(
                      width: 282,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(imageTexts[_currentPage][0], width: 119),
                          H(8),
                          Image.asset(imageTexts[_currentPage][1], width: 282),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 44, // 距离底部40像素
            child: CustomImageIndicator(
              pageController: _pageController,
              itemCount: 3,
              selectedImage: 'assets/images/guide_indicate_selected.png',
              unselectedImage: 'assets/images/guide_indicate_unselected.png',
              selectedWidth: 39,
              selectedHeight: 7,
              unselectedWidth: 18,
              unselectedHeight: 7,
              spacing: 4,
            ),
          ),
          if (_currentPage == imagePaths.length - 1) ...[
            Positioned(
              left: 0,
              right: 0,
              bottom: 80,
              child: Center(
                child: SmartButton(
                  text: "Start Now",
                  radius: 6,
                  padding: EdgeInsets.all(0),
                  onPressed: () => _onEnterButtonTap(),
                  width: 200,
                  height: 38,
                  textColor: Colors.white,
                  fontWeight: FontWeight.w400,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _onEnterButtonTap() {
    SpUtil.putBool(Constant.KEY_SKIP_GUIDE, true);
    Get.off(() => AuthPage());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
