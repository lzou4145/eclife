import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/widget/app_back_icon.dart';

class BindEmailPage extends StatelessWidget {
  const BindEmailPage({super.key});

  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _titleColor => AppColor.textPrimary;
  static Color get _hintColor => AppColor.textMuted;
  static Color get _subtitleColor => AppColor.textSecondary;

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
                              'Bind Email',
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
                  Padding(
                    padding: EdgeInsets.fromLTRB(s(16), s(116), s(16), 0),
                    child: Column(
                      children: [
                        Container(
                          width: s(64),
                          height: s(64),
                          decoration: BoxDecoration(
                            color: AppColor.surfaceMuted,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: SvgPicture.asset(
                            'assets/images/bind_email_icon.svg',
                            width: s(31.995),
                            height: s(31.995),
                            fit: BoxFit.contain,
                          ),
                        ),
                        SizedBox(height: s(16)),
                        SizedBox(
                          width: s(278),
                          child: Text(
                            'Bind your email address to receive\nnotifications and recover your account.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: s(14),
                              height: 20 / 14,
                              fontWeight: FontWeight.w400,
                              color: _subtitleColor,
                            ),
                          ),
                        ),
                        SizedBox(height: s(48)),
                        _FieldLabel(scale: scale, text: 'Email Address'),
                        SizedBox(height: s(4)),
                        Container(
                          width: double.infinity,
                          height: s(48),
                          decoration: BoxDecoration(
                            color: AppColor.surfaceMuted,
                            borderRadius: BorderRadius.circular(s(14)),
                          ),
                          alignment: Alignment.centerLeft,
                          padding: EdgeInsets.symmetric(horizontal: s(16)),
                          child: Text(
                            'name@example.com',
                            style: TextStyle(
                              fontSize: s(14),
                              height: 17 / 14,
                              fontWeight: FontWeight.w400,
                              color: _hintColor,
                            ),
                          ),
                        ),
                        SizedBox(height: s(16)),
                        _FieldLabel(scale: scale, text: 'Verification Code'),
                        SizedBox(height: s(4)),
                        SizedBox(
                          height: s(48),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColor.surfaceMuted,
                                    borderRadius: BorderRadius.circular(s(14)),
                                  ),
                                  alignment: Alignment.centerLeft,
                                  padding: EdgeInsets.only(
                                    left: s(16),
                                    right: s(128),
                                  ),
                                  child: Text(
                                    'Enter 6-digit code',
                                    style: TextStyle(
                                      fontSize: s(14),
                                      height: 17 / 14,
                                      fontWeight: FontWeight.w400,
                                      color: _hintColor,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                top: s(8),
                                width: s(88.4),
                                height: s(31.995),
                                child: Container(
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Send Code',
                                    style: TextStyle(
                                      fontSize: s(12),
                                      height: 16 / 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColor.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: s(60)),
                        Container(
                          width: double.infinity,
                          height: s(48),
                          decoration: BoxDecoration(
                            color: AppColor.textMuted,
                            borderRadius: BorderRadius.circular(s(14)),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Bind Email',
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
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final double scale;
  final String text;

  const _FieldLabel({required this.scale, required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(left: 6 * scale),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12 * scale,
            height: 16 / 12,
            fontWeight: FontWeight.w400,
            color: AppColor.textSecondary,
          ),
        ),
      ),
    );
  }
}
