import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/common/cache_service.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/widget/app_back_icon.dart';

class ClearCachePage extends StatefulWidget {
  const ClearCachePage({super.key});

  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _primaryTextColor => AppColor.color111827;
  static Color get _secondaryTextColor => AppColor.color6A7282;
  static const Color _accentColor = Color(0xFFE45B3A);
  static Color get _dividerColor => AppColor.divider;

  @override
  State<ClearCachePage> createState() => _ClearCachePageState();
}

class _ClearCachePageState extends State<ClearCachePage> {
  int _cacheBytes = 0;
  bool _loading = true;
  bool _clearing = false;
  bool _cacheChanged = false;

  @override
  void initState() {
    super.initState();
    _loadCacheSize();
  }

  Future<void> _loadCacheSize() async {
    setState(() {
      _loading = true;
    });
    final bytes = await CacheService.calculateAppCacheBytes();
    if (!mounted) return;
    setState(() {
      _cacheBytes = bytes;
      _loading = false;
    });
  }

  Future<void> _clearSelected() async {
    if (_clearing || _cacheBytes <= 0) return;
    setState(() {
      _clearing = true;
    });
    final clearedBytes = await CacheService.clearAppCache();
    if (!mounted) return;
    await _loadCacheSize();
    Get.snackbar(
      'Success',
      clearedBytes > 0
          ? 'Cleared ${CacheService.formatBytes(clearedBytes)}'
          : 'Cache is already clean',
    );
    if (!mounted) return;
    setState(() {
      _clearing = false;
      _cacheChanged = true;
    });
  }

  void _handleBack() {
    Get.back(result: _cacheChanged);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        backgroundColor: ClearCachePage._pageBackgroundColor,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              final double scale = width / 375;
              double s(double value) => value * scale;

              final formatted = CacheService.formatBytes(_cacheBytes);
              final parts = formatted.split(' ');
              final numberText = parts.isNotEmpty ? parts.first : '0';
              final unitText = parts.length > 1 ? parts.last : 'MB';

              return SizedBox(
                width: width,
                height: constraints.maxHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        color: ClearCachePage._pageBackgroundColor,
                      ),
                    ),
                    Container(
                      width: width,
                      height: s(92),
                      color: ClearCachePage._surfaceColor,
                      child: Stack(
                        children: [
                          Positioned(
                            left: s(12),
                            top: s(56),
                            width: s(24),
                            height: s(24),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _handleBack,
                              child: AppBackIcon(size: s(24)),
                            ),
                          ),
                          Positioned(
                            top: s(60),
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Text(
                                'Clear Cache',
                                style: MinePageStyles.pageTitle(scale),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              height: 1,
                              color: ClearCachePage._dividerColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: s(92),
                      child: SizedBox(
                        height: s(720),
                        child: Column(
                          children: [
                            SizedBox(height: s(23)),
                            if (_loading)
                              const Padding(
                                padding: EdgeInsets.only(top: 24),
                                child: CircularProgressIndicator(),
                              )
                            else
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: numberText,
                                      style: TextStyle(
                                        fontSize: s(30),
                                        height: 36 / 30,
                                        fontWeight: FontWeight.w700,
                                        color: ClearCachePage._primaryTextColor,
                                        letterSpacing: -0.75 * scale,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' $unitText',
                                      style: TextStyle(
                                        fontSize: s(18),
                                        height: 28 / 18,
                                        fontWeight: FontWeight.w400,
                                        color:
                                            ClearCachePage._secondaryTextColor,
                                        letterSpacing: -0.75 * scale,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            SizedBox(height: s(16)),
                            Text(
                              'Free up space on your device',
                              style: TextStyle(
                                fontSize: s(14),
                                height: 20 / 14,
                                fontWeight: FontWeight.w400,
                                color: ClearCachePage._secondaryTextColor,
                              ),
                            ),
                            const Spacer(),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: s(16)),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap:
                                    (_loading || _clearing || _cacheBytes <= 0)
                                    ? null
                                    : _clearSelected,
                                child: Container(
                                  width: double.infinity,
                                  height: s(48),
                                  decoration: BoxDecoration(
                                    color:
                                        (_loading ||
                                            _clearing ||
                                            _cacheBytes <= 0)
                                        ? AppColor.textMuted
                                        : ClearCachePage._accentColor,
                                    borderRadius: BorderRadius.circular(s(14)),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColor.border,
                                        blurRadius: 3,
                                        offset: Offset(0, 1),
                                      ),
                                      BoxShadow(
                                        color: AppColor.border,
                                        blurRadius: 2,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SvgPicture.asset(
                                        'assets/images/clear_cache_trash.svg',
                                        width: s(19),
                                        height: s(19),
                                        fit: BoxFit.contain,
                                      ),
                                      SizedBox(width: s(8)),
                                      Text(
                                        _clearing
                                            ? 'Clearing...'
                                            : 'Clear Selected',
                                        style: TextStyle(
                                          fontSize: s(15),
                                          height: 22.5 / 15,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: s(235)),
                          ],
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
}
