import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/widget/app_back_icon.dart';

class GoogleAccountPage extends StatelessWidget {
  const GoogleAccountPage({super.key});

  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _titleColor => AppColor.textPrimary;
  static Color get _headlineColor => AppColor.textPrimary;
  static Color get _subtitleColor => AppColor.textSecondary;
  static const Color _accentColor = Color(0xFFE45B3A);
  static Color get _captionColor => AppColor.textMuted;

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

            return SizedBox(
              width: width,
              height: constraints.maxHeight,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(color: _pageBackgroundColor),
                  ),
                  Container(
                    width: width,
                    height: s(92),
                    color: _surfaceColor,
                    child: Stack(
                      children: [
                        Positioned(
                          left: s(12),
                          top: s(50),
                          width: s(24),
                          height: s(24),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: Get.back,
                            child: AppBackIcon(size: s(24)),
                          ),
                        ),
                        Positioned(
                          top: s(54),
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Text(
                              'Google Account',
                              style: MinePageStyles.pageTitle(scale),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(height: 1, color: AppColor.divider),
                        ),
                      ],
                    ),
                  ),
                  Positioned.fill(
                    top: s(92),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(s(29), s(17), s(29), s(24)),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: max(0, constraints.maxHeight - s(109)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Container(
                              width: s(96),
                              height: s(96),
                              decoration: BoxDecoration(
                                color: AppColor.pageBackground,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: SvgPicture.asset(
                                'assets/images/connect_google_icon.svg',
                                width: s(46),
                                height: s(46),
                                fit: BoxFit.contain,
                              ),
                            ),
                            SizedBox(height: s(24)),
                            Text(
                              'Connect Google Account',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: s(20),
                                height: 28 / 20,
                                fontWeight: FontWeight.w700,
                                color: _headlineColor,
                                letterSpacing: -0.75 * scale,
                              ),
                            ),
                            SizedBox(height: s(8)),
                            SizedBox(
                              width: s(318),
                              child: Text(
                                'Link your Google account for faster login and better security. We will never post without your permission.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: s(14),
                                  height: 20 / 14,
                                  fontWeight: FontWeight.w400,
                                  color: _subtitleColor,
                                ),
                              ),
                            ),
                            SizedBox(height: s(32)),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                Get.back(result: '******@example.com');
                              },
                              child: Container(
                                width: double.infinity,
                                height: s(48),
                                decoration: BoxDecoration(
                                  color: _accentColor,
                                  borderRadius: BorderRadius.circular(s(14)),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x1A2B7FFF),
                                      blurRadius: 15,
                                      offset: Offset(0, 10),
                                    ),
                                    BoxShadow(
                                      color: Color(0x1A2B7FFF),
                                      blurRadius: 6,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                      'assets/images/connect_google_icon.svg',
                                      width: s(18),
                                      height: s(18),
                                      fit: BoxFit.contain,
                                    ),
                                    SizedBox(width: s(12)),
                                    Flexible(
                                      child: Text(
                                        'Connect with Google',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: s(16),
                                          height: 24 / 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: s(32)),
                            Container(
                              constraints: BoxConstraints(
                                maxWidth: width - s(58),
                                minHeight: s(27),
                              ),
                              padding: EdgeInsets.symmetric(horizontal: s(12)),
                              decoration: BoxDecoration(
                                color: AppColor.pageBackground,
                                borderRadius: BorderRadius.circular(40656600),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SvgPicture.asset(
                                    'assets/images/connect_google_secure.svg',
                                    width: s(13),
                                    height: s(13),
                                    fit: BoxFit.contain,
                                  ),
                                  SizedBox(width: s(8)),
                                  Flexible(
                                    child: Text(
                                      'Secure Connection via OAuth 2.0',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: s(10),
                                        height: 15 / 10,
                                        fontWeight: FontWeight.w400,
                                        color: _captionColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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
