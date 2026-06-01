import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:eclife/pages/mine/mine_api_service.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _titleColor => AppColor.textPrimary;
  static Color get _labelColor => AppColor.textSecondary;
  static Color get _lineColor => AppColor.border;
  static Color get _subtitleColor => AppColor.textSecondary;
  static const Color _accentColor = Color(0xFFE45B3A);

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final TextEditingController _oldController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _saving = false;

  bool get _canSubmit {
    final oldPassword = _oldController.text.trim();
    final newPassword = _newController.text.trim();
    final confirmPassword = _confirmController.text.trim();
    return !_saving &&
        oldPassword.isNotEmpty &&
        newPassword.isNotEmpty &&
        confirmPassword.isNotEmpty &&
        newPassword == confirmPassword &&
        newPassword.length >= 8 &&
        RegExp(r'[A-Za-z]').hasMatch(newPassword) &&
        RegExp(r'\d').hasMatch(newPassword);
  }

  @override
  void initState() {
    super.initState();
    _oldController.addListener(_handleChanged);
    _newController.addListener(_handleChanged);
    _confirmController.addListener(_handleChanged);
  }

  @override
  void dispose() {
    _oldController.removeListener(_handleChanged);
    _newController.removeListener(_handleChanged);
    _confirmController.removeListener(_handleChanged);
    _oldController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _handleChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _save() async {
    if (!_canSubmit) return;
    if (_newController.text.trim() != _confirmController.text.trim()) {
      Get.snackbar('Error', 'Passwords do not match');
      return;
    }
    setState(() {
      _saving = true;
    });
    try {
      await MineApiService.instance.changePassword(
        oldPassword: _oldController.text.trim(),
        newPassword: _newController.text.trim(),
        showLoading: false,
      );
      if (!mounted) return;
      Get.back(result: true);
    } catch (error) {
      logMineError(error);
      if (mounted) {
        Get.snackbar('Error', error.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChangePasswordPage._pageBackgroundColor,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final scale = width / 375;
            double s(double value) => value * scale;
            final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

            return SizedBox(
              width: width,
              height: constraints.maxHeight,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      color: ChangePasswordPage._pageBackgroundColor,
                    ),
                  ),
                  Container(
                    width: width,
                    height: s(92),
                    color: ChangePasswordPage._surfaceColor,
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
                              'Change Password',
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
                      padding: EdgeInsets.fromLTRB(
                        s(16),
                        s(16),
                        s(16),
                        keyboardInset + s(24),
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - s(108),
                        ),
                        child: Column(
                          children: [
                            _PasswordField(
                              scale: scale,
                              label: 'Current Password',
                              controller: _oldController,
                            ),
                            SizedBox(height: s(16)),
                            _PasswordField(
                              scale: scale,
                              label: 'New Password',
                              controller: _newController,
                            ),
                            SizedBox(height: s(16)),
                            _PasswordField(
                              scale: scale,
                              label: 'Confirm New Password',
                              controller: _confirmController,
                            ),
                            SizedBox(height: s(16)),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: s(343),
                                child: Text(
                                  'Password must be at least 8 characters long and contain\nboth letters and numbers.',
                                  style: TextStyle(
                                    fontSize: s(12),
                                    height: 16 / 12,
                                    fontWeight: FontWeight.w400,
                                    color: ChangePasswordPage._subtitleColor,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: s(103)),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _canSubmit ? _save : null,
                              child: Container(
                                width: double.infinity,
                                height: s(48),
                                decoration: BoxDecoration(
                                  color: _canSubmit
                                      ? ChangePasswordPage._accentColor
                                      : AppColor.textMuted,
                                  borderRadius: BorderRadius.circular(s(14)),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _saving ? 'Updating...' : 'Update Password',
                                  style: TextStyle(
                                    fontSize: s(16),
                                    height: 24 / 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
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

class _PasswordField extends StatelessWidget {
  final double scale;
  final String label;
  final TextEditingController controller;

  const _PasswordField({
    required this.scale,
    required this.label,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 343 * scale,
      height: 74 * scale,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 2 * scale,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14 * scale,
                height: 20 / 14,
                fontWeight: FontWeight.w400,
                color: ChangePasswordPage._labelColor,
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 24 * scale,
            child: Container(
              width: 343 * scale,
              height: 50 * scale,
              decoration: BoxDecoration(
                color: AppColor.surfaceMuted,
                borderRadius: BorderRadius.circular(14 * scale),
                border: Border.all(
                  color: ChangePasswordPage._lineColor,
                  width: 1.212 * scale,
                ),
              ),
              padding: EdgeInsets.symmetric(horizontal: 16 * scale),
              alignment: Alignment.centerLeft,
              child: TextField(
                controller: controller,
                obscureText: true,
                keyboardType: TextInputType.visiblePassword,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
                style: TextStyle(
                  fontSize: 14 * scale,
                  height: 20 / 14,
                  fontWeight: FontWeight.w400,
                  color: AppColor.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
