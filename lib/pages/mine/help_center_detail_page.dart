import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';

class HelpCenterDetailPage extends StatelessWidget {
  final String title;
  final String content;

  const HelpCenterDetailPage({
    super.key,
    required this.title,
    required this.content,
  });

  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _dividerColor => AppColor.divider;
  static Color get _titleColor => AppColor.textPrimary;
  static Color get _bodyColor => AppColor.textPrimary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackgroundColor,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final scale = width / 375;
            double s(double value) => value * scale;

            return MineFixedHeaderScrollPage(
              title: 'Problem Details',
              scale: scale,
              viewportHeight: constraints.maxHeight,
              headerBackgroundColor: _surfaceColor,
              physics: const BouncingScrollPhysics(),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                      padding: EdgeInsets.fromLTRB(s(16), s(20), s(16), 0),
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: s(14),
                          height: 18 / 14,
                          fontWeight: FontWeight.w500,
                          color: _bodyColor,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(s(16), s(20), s(16), s(24)),
                      child: Text(
                        content,
                        style: TextStyle(
                          fontSize: s(15),
                          height: 1.35,
                          fontWeight: FontWeight.w400,
                          color: _bodyColor,
                          letterSpacing: -0.33 * scale,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
