import 'package:eclife/common/App.dart';
import 'package:eclife/common/google_signin_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/account_settings_page.dart';
import 'package:eclife/pages/mine/address_book_page.dart';
import 'package:eclife/pages/mine/general_page.dart';
import 'package:eclife/pages/mine/help_center_page.dart';
import 'package:eclife/pages/mine/my_coupon_page.dart';
import 'package:eclife/pages/mine/my_invitation_page.dart';
import 'package:eclife/pages/mine/my_order_page.dart';
import 'package:eclife/pages/mine/my_points_page.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/notifications_page.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/pages/auth/auth_page.dart';
import 'package:eclife/common/app_color.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _primaryTextColor => AppColor.color111827;
  static Color get _secondaryTextColor => AppColor.color6A7282;
  static Color get _lineColor => AppColor.divider;
  static const Color _logoutColor = Color(0xFFFF4757);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String? _error;
  String? _ordersCount;
  String? _pointsCount;
  String? _couponsCount;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _error = null;
    });
    try {
      final orders = await MineApiService.instance.fetchOrders(pageSize: 1, showLoading: false);
      final summary = await MineApiService.instance.fetchProfileSummary(showLoading: false);
      final coupons = await MineApiService.instance.fetchCoupons(
        status: 'UNAVAILABLE',
        pageSize: 100,
        showLoading: false,
      );
      if (!mounted) return;
      setState(() {
        _ordersCount = orders.total.toString();
        _pointsCount = summary.pointSum.toString();
        _couponsCount = coupons.total.toString();
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      setState(() {
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SettingsPage._pageBackgroundColor,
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
                    child: Container(
                      color: SettingsPage._pageBackgroundColor,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MinePageHeader(
                        title: 'Settings',
                        scale: scale,
                        backgroundColor: SettingsPage._surfaceColor,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.only(
                            bottom: MediaQuery.paddingOf(context).bottom +
                                s(88),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: s(12)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: s(16)),
                                child: _StatsCard(
                                  scale: scale,
                                  ordersCount: _ordersCount,
                                  pointsCount: _pointsCount,
                                  couponsCount: _couponsCount,
                                ),
                              ),
                              if (_error != null)
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    s(16),
                                    s(8),
                                    s(16),
                                    0,
                                  ),
                                  child: Text(
                                    _error!,
                                    style: TextStyle(
                                      fontSize: s(12),
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ),
                              SizedBox(height: s(12)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: s(16)),
                                child: _SettingsGroupCard(
                                  scale: scale,
                                  children: [
                                    _SettingsRow(
                                      scale: scale,
                                      icon: SvgPicture.asset(
                                        'assets/images/settings_account.svg',
                                        width: s(20),
                                        height: s(20),
                                        fit: BoxFit.contain,
                                      ),
                                      title: 'Account Settings',
                                      onTap: () {
                                        Get.to(() => const AccountSettingsPage());
                                      },
                                    ),
                                    _SettingsDivider(scale: scale),
                                    _SettingsRow(
                                      scale: scale,
                                      icon: SvgPicture.asset(
                                        'assets/images/settings_general.svg',
                                        width: s(20),
                                        height: s(20),
                                        fit: BoxFit.contain,
                                      ),
                                      title: 'General',
                                      onTap: () async {
                                        final changed = await Get.to<bool>(
                                          () => const GeneralPage(),
                                        );
                                        if (changed == true && mounted) {
                                          setState(() {});
                                        }
                                      },
                                    ),
                                    _SettingsDivider(scale: scale),
                                    _SettingsRow(
                                      scale: scale,
                                      icon: SvgPicture.asset(
                                        'assets/images/settings_notifications.svg',
                                        width: s(20),
                                        height: s(20),
                                        fit: BoxFit.contain,
                                      ),
                                      title: 'Notifications',
                                      onTap: () {
                                        Get.to(() => const NotificationsPage());
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: s(12)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: s(16)),
                                child: _SettingsGroupCard(
                                  scale: scale,
                                  children: [
                                    _SettingsRow(
                                      scale: scale,
                                      icon: SvgPicture.asset(
                                        'assets/images/settings_address.svg',
                                        width: s(20),
                                        height: s(20),
                                        fit: BoxFit.contain,
                                      ),
                                      title: 'Address Book',
                                      onTap: () {
                                        Get.to(() => const AddressBookPage());
                                      },
                                    ),
                                    _SettingsDivider(scale: scale),
                                    _SettingsRow(
                                      scale: scale,
                                      icon: SvgPicture.asset(
                                        'assets/images/settings_invitation.svg',
                                        width: s(20),
                                        height: s(20),
                                        fit: BoxFit.contain,
                                      ),
                                      title: 'Invitation Details',
                                      onTap: () {
                                        Get.to(() => const MyInvitationPage());
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: s(12)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: s(16)),
                                child: _SettingsGroupCard(
                                  scale: scale,
                                  children: [
                                    _SettingsRow(
                                      scale: scale,
                                      icon: SvgPicture.asset(
                                        'assets/images/settings_help_center.svg',
                                        width: s(20),
                                        height: s(20),
                                        fit: BoxFit.contain,
                                      ),
                                      title: 'Help Center',
                                      onTap: () {
                                        Get.to(() => const HelpCenterPage());
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: s(24)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    left: s(16),
                    right: s(16),
                    bottom: MediaQuery.paddingOf(context).bottom + s(16),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _logout,
                      child: Container(
                        width: double.infinity,
                        height: s(56),
                        decoration: BoxDecoration(
                          color: SettingsPage._surfaceColor,
                          borderRadius: BorderRadius.circular(s(16)),
                          boxShadow: [
                            BoxShadow(
                              color: AppColor.shadow,
                              blurRadius: 3,
                              offset: Offset(0, 1),
                            ),
                            BoxShadow(
                              color: AppColor.shadow,
                              blurRadius: 2,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'assets/images/settings_logout.svg',
                              width: s(20),
                              height: s(20),
                              fit: BoxFit.contain,
                            ),
                            SizedBox(width: s(8)),
                            Text(
                              'Log Out',
                              style: TextStyle(
                                fontSize: s(16),
                                height: 24 / 16,
                                fontWeight: FontWeight.w500,
                                color: SettingsPage._logoutColor,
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

  Future<void> _logout() async {
    try {
      await GoogleSignInService.signOut();
    } catch (_) {}
    App.exitLogin();
    if (!mounted) return;
    Get.offAll(() => AuthPage());
  }
}

class _StatsCard extends StatelessWidget {
  final double scale;
  final String? ordersCount;
  final String? pointsCount;
  final String? couponsCount;

  const _StatsCard({
    required this.scale,
    required this.ordersCount,
    required this.pointsCount,
    required this.couponsCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 343 * scale,
      height: 120 * scale,
      decoration: BoxDecoration(
        color: SettingsPage._surfaceColor,
        borderRadius: BorderRadius.circular(16 * scale),
        boxShadow: [
          BoxShadow(
            color: AppColor.shadow,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: AppColor.shadow,
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 16 * scale,
            top: 16 * scale,
            width: 103 * scale,
            height: 88 * scale,
            child: _StatItem(
              scale: scale,
              iconAsset: 'assets/images/settings_orders_stat.svg',
              iconBackground: Get.isDarkMode
                  ? AppColor.surfaceSoft
                  : const Color(0xFFEFF6FF),
              value: ordersCount,
              label: 'Orders',
              onTap: () {
                Get.to(() => const MyOrderPage());
              },
            ),
          ),
          Positioned(
            left: 119 * scale,
            top: 40 * scale,
            child: _VerticalDivider(scale: scale),
          ),
          Positioned(
            left: 120 * scale,
            top: 16 * scale,
            width: 103 * scale,
            height: 88 * scale,
            child: _StatItem(
              scale: scale,
              iconAsset: 'assets/images/settings_points.svg',
              iconBackground: Get.isDarkMode
                  ? AppColor.surfaceSoft
                  : const Color(0xFFFEFCE8),
              value: pointsCount,
              label: 'Points',
              onTap: () {
                Get.to(() => const MyPointsPage());
              },
            ),
          ),
          Positioned(
            left: 235 * scale,
            top: 40 * scale,
            child: _VerticalDivider(scale: scale),
          ),
          Positioned(
            left: 224 * scale,
            top: 16 * scale,
            width: 103 * scale,
            height: 88 * scale,
            child: _StatItem(
              scale: scale,
              iconAsset: 'assets/images/settings_coupons.svg',
              iconBackground: Get.isDarkMode
                  ? AppColor.surfaceSoft
                  : const Color(0xFFFDF2F8),
              value: couponsCount,
              label: 'Coupons',
              onTap: () {
                Get.to(() => const MyCouponPage());
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final double scale;
  final String iconAsset;
  final Color iconBackground;
  final String? value;
  final String label;
  final VoidCallback? onTap;

  const _StatItem({
    required this.scale,
    required this.iconAsset,
    required this.iconBackground,
    required this.value,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 36 * scale,
            height: 36 * scale,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: SvgPicture.asset(
              iconAsset,
              width: 21 * scale,
              height: 20 * scale,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(height: 8 * scale),
          Text(
            value ?? '--',
            style: TextStyle(
              fontSize: 14 * scale,
              fontWeight: FontWeight.w700,
              color: SettingsPage._primaryTextColor,
            ),
          ),
          SizedBox(height: 8 * scale),
          Text(
            label,
            style: TextStyle(
              fontSize: 12 * scale,
              fontWeight: FontWeight.w400,
              color: SettingsPage._secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  final double scale;

  const _VerticalDivider({required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 40 * scale,
      color: SettingsPage._lineColor,
    );
  }
}

class _SettingsGroupCard extends StatelessWidget {
  final double scale;
  final List<Widget> children;

  const _SettingsGroupCard({required this.scale, required this.children});

  @override
  Widget build(BuildContext context) {
    final double computedHeight = children.fold<double>(
      0,
      (sum, child) => sum + (child is _SettingsDivider ? 1 : 52 * scale),
    );
    return Container(
      width: double.infinity,
      height: computedHeight,
      decoration: BoxDecoration(
        color: SettingsPage._surfaceColor,
        borderRadius: BorderRadius.circular(16 * scale),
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
      child: Column(children: children),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  final double scale;

  const _SettingsDivider({required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 48 * scale, right: 49 * scale),
      height: 1,
      color: SettingsPage._lineColor,
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final double scale;
  final Widget icon;
  final String title;
  final VoidCallback? onTap;

  const _SettingsRow({
    required this.scale,
    required this.icon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 52 * scale,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.998 * scale),
          child: Row(
            children: [
              SizedBox(width: 20 * scale, height: 20 * scale, child: icon),
              SizedBox(width: 15.998 * scale),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14 * scale,
                    height: 20 / 14,
                    fontWeight: FontWeight.w400,
                    color: SettingsPage._primaryTextColor,
                  ),
                ),
              ),
              SizedBox(
                width: 16 * scale,
                height: 16 * scale,
                child: Image.asset(
                  'assets/images/ic_right_arrow_gray_16_16.png',
                  width: 16 * scale,
                  height: 16 * scale,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
