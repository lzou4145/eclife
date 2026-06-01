import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/WebPage.dart';
import 'package:eclife/pages/mine/contact_us_page.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';

class AboutUsPage extends StatefulWidget {
  const AboutUsPage({super.key});

  @override
  State<AboutUsPage> createState() => _AboutUsPageState();
}

class _AboutUsPageState extends State<AboutUsPage> {
  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _titleColor => AppColor.textPrimary;
  static Color get _subtitleColor => AppColor.textSecondary;
  static Color get _lineColor => AppColor.divider;
  static Color get _labelColor => AppColor.textMuted;
  static const Color _iosBlue = Color(0xFF007AFF);

  bool _showUpdateDialog = false;
  bool _loadingVersion = true;
  bool _openingPolicy = false;
  AppVersionInfo? _versionInfo;
  String _versionText = 'Version -- (Build --)';

  bool get _hasAvailableUpdate =>
      !_loadingVersion && (_versionInfo?.hasUpdate ?? false);

  void _openUpdateDialogIfAvailable() {
    if (!_hasAvailableUpdate) return;
    setState(() {
      _showUpdateDialog = true;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadVersionInfo();
  }

  Future<void> _openPolicyPage(String code, String title) async {
    if (_openingPolicy) return;
    setState(() {
      _openingPolicy = true;
    });
    try {
      final content = await MineApiService.instance.fetchPolicyContent(code);
      if (!mounted) return;
      Get.to(() => WebPage(content: content, title: title));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _openingPolicy = false;
        });
      }
    }
  }

  Future<void> _loadVersionInfo() async {
    setState(() {
      _loadingVersion = true;
    });
    try {
      final versionInfo = await MineApiService.instance.checkAppVersion();
      if (!mounted) return;
      setState(() {
        _versionInfo = versionInfo;
        if (versionInfo.versionName.isNotEmpty) {
          _versionText =
              'Version ${versionInfo.versionName} (Build ${versionInfo.versionCode})';
        }
        if (!versionInfo.hasUpdate) {
          _showUpdateDialog = false;
        }
      });
    } catch (error) {
      logMineError(error);
    } finally {
      if (mounted) {
        setState(() {
          _loadingVersion = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackgroundColor,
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
                    child: Container(color: _pageBackgroundColor),
                  ),
                  Column(
                    children: [
                      MinePageHeader(
                        title: 'About Us',
                        scale: scale,
                        backgroundColor: _surfaceColor,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              SizedBox(height: s(40)),
                              Image.asset(
                                'assets/images/about_logo.png',
                                width: s(81),
                                height: s(81),
                                fit: BoxFit.cover,
                              ),
                              SizedBox(height: s(8)),
                              Text(
                                'ECLife',
                                style: TextStyle(
                                  fontSize: s(20),
                                  height: 28 / 20,
                                  fontWeight: FontWeight.w700,
                                  color: _titleColor,
                                ),
                              ),
                              SizedBox(height: s(8)),
                              Text(
                                _versionText,
                                style: TextStyle(
                                  fontSize: s(14),
                                  height: 20 / 14,
                                  fontWeight: FontWeight.w400,
                                  color: _subtitleColor,
                                ),
                              ),
                              SizedBox(height: s(31)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: s(16)),
                                child: _AboutGroupCard(
                                  scale: scale,
                                  children: [
                                    _AboutRow(
                                      scale: scale,
                                      title: 'Version Update',
                                      icon: SvgPicture.asset(
                                        'assets/images/about_update.svg',
                                        width: s(20),
                                        height: s(20),
                                        fit: BoxFit.contain,
                                      ),
                                      trailingDot: _hasAvailableUpdate,
                                      onTap: _hasAvailableUpdate
                                          ? _openUpdateDialogIfAvailable
                                          : null,
                                    ),
                                    _AboutDivider(scale: scale),
                                    _AboutRow(
                                      scale: scale,
                                      title: 'Privacy & Security',
                                      icon: SvgPicture.asset(
                                        'assets/images/about_privacy.svg',
                                        width: s(20),
                                        height: s(20),
                                        fit: BoxFit.contain,
                                      ),
                                      onTap: () => _openPolicyPage(
                                        'privacyAndSecurityApp',
                                        'Privacy Policy',
                                      ),
                                    ),
                                    _AboutDivider(scale: scale),
                                    _AboutRow(
                                      scale: scale,
                                      title: 'Term of Conditions',
                                      icon: SvgPicture.asset(
                                        'assets/images/about_terms.svg',
                                        width: s(20),
                                        height: s(20),
                                        fit: BoxFit.contain,
                                      ),
                                      onTap: () => _openPolicyPage(
                                        'termsOfConditionsApp',
                                        'Terms & Service',
                                      ),
                                    ),
                                    _AboutDivider(scale: scale),
                                    _AboutRow(
                                      scale: scale,
                                      title: 'Open Source License',
                                      icon: SvgPicture.asset(
                                        'assets/images/about_open_source.svg',
                                        width: s(20),
                                        height: s(20),
                                        fit: BoxFit.contain,
                                      ),
                                      onTap: () => _openPolicyPage(
                                        'openSourceLicenseApp',
                                        'Open Source License',
                                      ),
                                    ),
                                    _AboutDivider(scale: scale),
                                    _AboutRow(
                                      scale: scale,
                                      title: 'Shipping Policy',
                                      icon: SvgPicture.asset(
                                        'assets/images/about_shipping.svg',
                                        width: s(20),
                                        height: s(20),
                                        fit: BoxFit.contain,
                                      ),
                                      onTap: () => _openPolicyPage(
                                        'shippingPolicyApp',
                                        'Shipping Policy',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: s(20)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: s(16)),
                                child: _AboutGroupCard(
                                  scale: scale,
                                  children: [
                                    _AboutRow(
                                      scale: scale,
                                      title: 'Contact Us',
                                      icon: SvgPicture.asset(
                                        'assets/images/about_contact.svg',
                                        width: s(20),
                                        height: s(20),
                                        fit: BoxFit.contain,
                                      ),
                                      onTap: () {
                                        Get.to(() => const ContactUsPage());
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: s(40)),
                              SizedBox(
                                width: s(310),
                                child: Column(
                                  children: [
                                    Text(
                                      '© 2023 UBAY INC. All rights reserved.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: s(10),
                                        height: 16.25 / 10,
                                        fontWeight: FontWeight.w400,
                                        color: _labelColor.withValues(alpha: 0.58),
                                      ),
                                    ),
                                    SizedBox(height: s(4)),
                                    Text(
                                      'Designed in California, assembled in the Cloud.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: s(10),
                                        height: 16.25 / 10,
                                        fontWeight: FontWeight.w400,
                                        color: _labelColor.withValues(alpha: 0.58),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: s(54)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_showUpdateDialog && _hasAvailableUpdate)
                    Positioned.fill(
                      child: Center(
                        child: SizedBox(
                          width: s(270),
                          height: s(138),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(s(14)),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Container(
                                    color: const Color(0xFFF2F2F2),
                                  ),
                                ),
                                Column(
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        s(16),
                                        s(19),
                                        s(16),
                                        s(14),
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            'Update Available',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: s(17),
                                              height: 22 / 17,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black,
                                              letterSpacing: -0.4 * scale,
                                            ),
                                          ),
                                          SizedBox(height: s(2)),
                                          Text(
                                            (_versionInfo?.releaseNotes
                                                        .trim()
                                                        .isNotEmpty ??
                                                    false)
                                                ? _versionInfo!.releaseNotes
                                                : 'A new version has been released with\nimprovements and bug fixes.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: s(13),
                                              height: 18 / 13,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.black,
                                              letterSpacing: -0.4 * scale,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      height: 0.333,
                                      color: const Color(0x5C3C3C43),
                                    ),
                                    Expanded(
                                      child: Row(
                                        children: [
                                          _AboutDialogButton(
                                            scale: scale,
                                            title: 'Ignore',
                                            emphasized: false,
                                            onTap: () {
                                              setState(() {
                                                _showUpdateDialog = false;
                                              });
                                            },
                                          ),
                                          Container(
                                            width: 0.333,
                                            color: const Color(0x5C3C3C43),
                                          ),
                                          _AboutDialogButton(
                                            scale: scale,
                                            title: 'Update',
                                            emphasized: true,
                                            onTap: () {
                                              setState(() {
                                                _showUpdateDialog = false;
                                              });
                                              final downloadUrl =
                                                  _versionInfo?.downloadUrl ??
                                                  '';
                                              if (downloadUrl.isNotEmpty) {
                                                Get.to(
                                                  () => WebPage(
                                                    url: downloadUrl,
                                                    title: 'Version Update',
                                                  ),
                                                );
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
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
    );
  }
}

class _AboutGroupCard extends StatelessWidget {
  final double scale;
  final List<Widget> children;

  const _AboutGroupCard({required this.scale, required this.children});

  @override
  Widget build(BuildContext context) {
    final double computedHeight = children.fold<double>(
      0,
      (sum, child) => sum + (child is _AboutDivider ? 1 : 52 * scale),
    );
    return Container(
      width: double.infinity,
      height: computedHeight,
      decoration: BoxDecoration(
        color: _AboutUsPageState._surfaceColor,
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

class _AboutRow extends StatelessWidget {
  final double scale;
  final Widget icon;
  final String title;
  final bool trailingDot;
  final VoidCallback? onTap;

  const _AboutRow({
    required this.scale,
    required this.icon,
    required this.title,
    this.trailingDot = false,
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
          padding: EdgeInsets.symmetric(horizontal: 16 * scale),
          child: Row(
            children: [
              SizedBox(width: 20 * scale, height: 20 * scale, child: icon),
              SizedBox(width: 16 * scale),
              Expanded(
                child: Row(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14 * scale,
                        height: 20 / 14,
                        fontWeight: FontWeight.w400,
                        color: _AboutUsPageState._titleColor,
                      ),
                    ),
                    if (trailingDot)
                      Container(
                        margin: EdgeInsets.only(left: 2 * scale),
                        width: 6 * scale,
                        height: 6 * scale,
                        decoration: BoxDecoration(
                          color: Color(0xFFFF3B30),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
              Image.asset(
                'assets/images/ic_right_arrow_gray_16_16.png',
                width: 16 * scale,
                height: 16 * scale,
                fit: BoxFit.contain,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AboutDivider extends StatelessWidget {
  final double scale;

  const _AboutDivider({required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 48 * scale, right: 49 * scale),
      height: 1,
      color: _AboutUsPageState._lineColor,
    );
  }
}

class _AboutDialogButton extends StatelessWidget {
  final double scale;
  final String title;
  final bool emphasized;
  final VoidCallback onTap;

  const _AboutDialogButton({
    required this.scale,
    required this.title,
    required this.emphasized,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 17 * scale,
              height: 22 / 17,
              fontWeight: emphasized ? FontWeight.w600 : FontWeight.w400,
              color: _AboutUsPageState._iosBlue,
              letterSpacing: -0.4 * scale,
            ),
          ),
        ),
      ),
    );
  }
}
