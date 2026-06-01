import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/common/cache_service.dart';
import 'package:eclife/pages/mine/about_us_page.dart';
import 'package:eclife/pages/mine/clear_cache_page.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';

class GeneralPage extends StatefulWidget {
  const GeneralPage({super.key});

  @override
  State<GeneralPage> createState() => _GeneralPageState();
}

class _GeneralPageState extends State<GeneralPage> {
  int _cacheBytes = 0;
  bool _cacheLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCacheSize();
  }

  Future<void> _loadCacheSize() async {
    setState(() {
      _cacheLoading = true;
    });
    final bytes = await CacheService.calculateAppCacheBytes();
    if (!mounted) return;
    setState(() {
      _cacheBytes = bytes;
      _cacheLoading = false;
    });
  }

  void _closePage() {
    Get.back(result: true);
  }

  @override
  Widget build(BuildContext context) {
    final adaptiveTheme = AdaptiveTheme.of(context);
    final theme = Theme.of(context);
    final isDark = adaptiveTheme.mode.isDark;
    final pageBackgroundColor = AppColor.pageBackground;
    final surfaceColor = AppColor.surface;
    final primaryTextColor = AppColor.textPrimary;
    final secondaryTextColor = AppColor.textSecondary;
    final dividerColor = AppColor.divider;
    final switchTrackColor = AppColor.border;
    final cardShadowColor = AppColor.shadow;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _closePage();
      },
      child: Scaffold(
        backgroundColor: pageBackgroundColor,
        body: SafeArea(
          top: false,
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              final double scale = width / 375;
              double s(double value) => value * scale;

              return SizedBox(
                width: width,
                height: constraints.maxHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(color: pageBackgroundColor),
                    ),
                    Container(
                      width: width,
                      height: s(92),
                      color: surfaceColor,
                      child: Stack(
                        children: [
                          Positioned(
                            left: s(12),
                            top: s(50),
                            width: s(24),
                            height: s(24),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => Get.back(result: true),
                              child: AppBackIcon(
                                size: s(24),
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          Positioned(
                            top: s(54),
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Text(
                                'General',
                                style: MinePageStyles.pageTitle(scale),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(height: 1, color: dividerColor),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: s(16),
                      top: s(104),
                      width: s(343),
                      height: s(52),
                      child: _GeneralCard(
                        scale: scale,
                        backgroundColor: surfaceColor,
                        shadowColor: cardShadowColor,
                        child: _GeneralRow(
                          scale: scale,
                          title: 'Language',
                          titleColor: primaryTextColor,
                          trailing: Text(
                            'English(US)',
                            style: TextStyle(
                              fontSize: s(14),
                              height: 20 / 14,
                              fontWeight: FontWeight.w400,
                              color: secondaryTextColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: s(16),
                      top: s(172),
                      width: s(343),
                      height: s(52),
                      child: _GeneralCard(
                        scale: scale,
                        backgroundColor: surfaceColor,
                        shadowColor: cardShadowColor,
                        child: _GeneralRow(
                          scale: scale,
                          title: 'Dark mode',
                          titleColor: primaryTextColor,
                          trailing: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _toggleDarkMode(context),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: s(42),
                              height: s(24),
                              padding: EdgeInsets.all(s(1)),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColor.primary
                                    : switchTrackColor,
                                borderRadius: BorderRadius.circular(s(12)),
                              ),
                              child: Align(
                                alignment: isDark
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  width: s(22),
                                  height: s(22),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: s(16),
                      top: s(240),
                      width: s(343),
                      height: s(52),
                      child: _GeneralCard(
                        scale: scale,
                        backgroundColor: surfaceColor,
                        shadowColor: cardShadowColor,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () async {
                            final cleared = await Get.to<bool>(
                              () => const ClearCachePage(),
                            );
                            if (cleared == true) {
                              _loadCacheSize();
                            }
                          },
                          child: _GeneralRow(
                            scale: scale,
                            title: 'Clear cache',
                            titleColor: primaryTextColor,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _cacheLoading
                                      ? 'Loading...'
                                      : CacheService.formatBytes(_cacheBytes),
                                  style: TextStyle(
                                    fontSize: s(14),
                                    height: 20 / 14,
                                    fontWeight: FontWeight.w400,
                                    color: secondaryTextColor,
                                  ),
                                ),
                                SizedBox(width: s(6)),
                                Image.asset(
                                  'assets/images/ic_right_arrow_gray_16_16.png',
                                  width: s(16),
                                  height: s(16),
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: s(16),
                      top: s(308),
                      width: s(343),
                      height: s(52),
                      child: _GeneralCard(
                        scale: scale,
                        backgroundColor: surfaceColor,
                        shadowColor: cardShadowColor,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            Get.to(() => const AboutUsPage());
                          },
                          child: _GeneralRow(
                            scale: scale,
                            title: 'About us',
                            titleColor: primaryTextColor,
                            trailing: Image.asset(
                              'assets/images/ic_right_arrow_gray_16_16.png',
                              width: s(16),
                              height: s(16),
                              fit: BoxFit.contain,
                            ),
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
      ),
    );
  }

  void _toggleDarkMode(BuildContext context) {
    final themeManager = AdaptiveTheme.of(context);
    if (themeManager.mode.isDark) {
      themeManager.setLight();
    } else {
      themeManager.setDark();
    }
  }
}

class _GeneralCard extends StatelessWidget {
  final double scale;
  final Color backgroundColor;
  final Color shadowColor;
  final Widget child;

  const _GeneralCard({
    required this.scale,
    required this.backgroundColor,
    required this.shadowColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16 * scale),
        boxShadow: [
          BoxShadow(color: shadowColor, blurRadius: 3, offset: Offset(0, 1)),
          BoxShadow(color: shadowColor, blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: child,
    );
  }
}

class _GeneralRow extends StatelessWidget {
  final double scale;
  final String title;
  final Color titleColor;
  final Widget trailing;

  const _GeneralRow({
    required this.scale,
    required this.title,
    required this.titleColor,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16 * scale),
      child: SizedBox(
        height: 52 * scale,
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14 * scale,
                height: 20 / 14,
                fontWeight: FontWeight.w400,
                color: titleColor,
              ),
            ),
            const Spacer(),
            trailing,
          ],
        ),
      ),
    );
  }
}
