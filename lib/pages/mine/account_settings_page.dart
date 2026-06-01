import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/bind_email_page.dart';
import 'package:eclife/pages/mine/bind_phone_number_page.dart';
import 'package:eclife/pages/mine/change_password_page.dart';
import 'package:eclife/pages/mine/google_account_page.dart';
import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _primaryTextColor => AppColor.textPrimary;
  static Color get _secondaryTextColor => AppColor.textSecondary;
  static Color get _labelColor => AppColor.textSecondary;
  static Color get _lineColor => AppColor.divider;
  static const Color _iosBlue = Color(0xFF007AFF);

  bool _showConfirmUnlink = false;
  bool _googleLinked = false;
  String? _googleEmail;
  bool _loading = true;
  String? _error;
  ProfileInfo? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await MineApiService.instance.fetchProfileInfo(showLoading: false);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _loading = false;
      });
    } catch (error) {
      logMineError(error);
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  String _maskPhone(String phone) {
    if (phone.isEmpty) return 'Not bound';
    if (phone.length < 7) return phone;
    return '${phone.substring(0, 3)}****${phone.substring(phone.length - 3)}';
  }

  String _maskEmail(String email) {
    if (email.isEmpty) return 'Not bound';
    final parts = email.split('@');
    if (parts.length != 2 || parts.first.length < 2) return email;
    return '${parts.first.substring(0, 2)}******@${parts.last}';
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MinePageHeader(
                        title: 'Account Settings',
                        scale: scale,
                        backgroundColor: _surfaceColor,
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.only(bottom: s(24)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.fromLTRB(s(16), s(16), s(16), 0),
                                child: Text(
                                  'Security',
                                  style: TextStyle(
                                    fontSize: s(12),
                                    height: 20 / 12,
                                    fontWeight: FontWeight.w500,
                                    color: _labelColor,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.fromLTRB(s(16), s(6), s(16), 0),
                                child: _AccountGroupCard(
                                  scale: scale,
                                  children: [
                                    _AccountRow(
                                      title: 'Phone number',
                                      value: _loading
                                          ? 'Loading...'
                                          : _maskPhone(_profile?.phone ?? ''),
                                      onTap: () async {
                                        final result = await Get.to(
                                          () => const BindPhoneNumberPage(),
                                        );
                                        if (result == true) _loadProfile();
                                      },
                                    ),
                                    const _AccountDivider(),
                                    _AccountRow(
                                      title: 'Email',
                                      value: _loading
                                          ? 'Loading...'
                                          : _maskEmail(_profile?.email ?? ''),
                                      onTap: () {
                                        Get.to(() => const BindEmailPage());
                                      },
                                    ),
                                    const _AccountDivider(),
                                    _AccountRow(
                                      title: 'Change password',
                                      onTap: () {
                                        Get.to(() => const ChangePasswordPage());
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              if (_error != null)
                                Padding(
                                  padding: EdgeInsets.fromLTRB(s(16), s(8), s(16), 0),
                                  child: Text(
                                    _error!,
                                    style: TextStyle(
                                      fontSize: s(12),
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ),
                              Padding(
                                padding: EdgeInsets.fromLTRB(s(16), s(16), s(16), 0),
                                child: Text(
                                  'Linked Account',
                                  style: TextStyle(
                                    fontSize: s(12),
                                    height: 20 / 12,
                                    fontWeight: FontWeight.w500,
                                    color: _labelColor,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.fromLTRB(s(16), s(6), s(16), 0),
                                child: _AccountGroupCard(
                                  scale: scale,
                                  children: [
                                    _AccountRow(
                                      title: 'Google',
                                      value: _googleEmail,
                                      onTap: () {
                                        if (_googleLinked) {
                                          setState(() {
                                            _showConfirmUnlink = true;
                                          });
                                        } else {
                                          Get.to<String?>(
                                            () => const GoogleAccountPage(),
                                          )?.then((value) {
                                            if (value != null && mounted) {
                                              setState(() {
                                                _googleLinked = true;
                                                _googleEmail = value;
                                              });
                                            }
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_showConfirmUnlink)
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
                                    color: const Color(0xD1B3B3B3),
                                  ),
                                ),
                                Positioned.fill(
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 20,
                                      sigmaY: 20,
                                    ),
                                    child: Container(
                                      color: const Color(0x80383838),
                                    ),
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
                                            'Confirm to Unlink',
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
                                            'Once unlinked, you will no longer be able\nto sign in with Google.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: s(13),
                                              height: 18 / 13,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.black,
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
                                          _DialogButton(
                                            scale: scale,
                                            title: 'Cancel',
                                            emphasized: false,
                                            onTap: () {
                                              setState(() {
                                                _showConfirmUnlink = false;
                                              });
                                            },
                                          ),
                                          Container(
                                            width: 0.333,
                                            color: const Color(0x5C3C3C43),
                                          ),
                                          _DialogButton(
                                            scale: scale,
                                            title: 'Confirm',
                                            emphasized: true,
                                            onTap: () {
                                              setState(() {
                                                _showConfirmUnlink = false;
                                                _googleLinked = false;
                                                _googleEmail = null;
                                              });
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

class _AccountGroupCard extends StatelessWidget {
  final double scale;
  final List<Widget> children;

  const _AccountGroupCard({required this.scale, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _AccountSettingsPageState._surfaceColor,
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  final String title;
  final String? value;
  final VoidCallback? onTap;

  const _AccountRow({required this.title, this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.of(context).size.width / 375;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 52 * scale,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16 * scale),
          child: Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14 * scale,
                  height: 20 / 14,
                  fontWeight: FontWeight.w400,
                  color: _AccountSettingsPageState._primaryTextColor,
                ),
              ),
              const Spacer(),
              if (value != null)
                Padding(
                  padding: EdgeInsets.only(right: 6 * scale),
                  child: Text(
                    value!,
                    style: TextStyle(
                      fontSize: 14 * scale,
                      height: 20 / 14,
                      fontWeight: FontWeight.w400,
                      color: _AccountSettingsPageState._secondaryTextColor,
                    ),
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

class _AccountDivider extends StatelessWidget {
  const _AccountDivider();

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.of(context).size.width / 375;
    return Container(
      margin: EdgeInsets.only(left: 48 * scale, right: 49 * scale),
      height: 1,
      color: _AccountSettingsPageState._lineColor,
    );
  }
}

class _DialogButton extends StatelessWidget {
  final double scale;
  final String title;
  final bool emphasized;
  final VoidCallback onTap;

  const _DialogButton({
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
              color: _AccountSettingsPageState._iosBlue,
              letterSpacing: -0.4 * scale,
            ),
          ),
        ),
      ),
    );
  }
}
