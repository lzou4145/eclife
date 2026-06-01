import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/mine/mine_page_header_layout.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  static Color get _pageBackgroundColor => AppColor.pageBackground;
  static Color get _surfaceColor => AppColor.surface;
  static Color get _titleColor => AppColor.textPrimary;
  static Color get _labelColor => AppColor.textMuted;
  static Color get _valueColor => AppColor.textPrimary;
  static Color get _lineColor => AppColor.divider;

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

            return MineFixedHeaderScrollPage(
              title: 'Contact Us',
              scale: scale,
              viewportHeight: constraints.maxHeight,
              headerBackgroundColor: _surfaceColor,
              physics: const BouncingScrollPhysics(),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      s(18),
                      s(13),
                      s(18),
                      0,
                    ),
                    child: Text(
                      'Get in Touch',
                      style: TextStyle(
                        fontSize: s(16),
                        height: 24 / 16,
                        fontWeight: FontWeight.w600,
                        color: _titleColor,
                        letterSpacing: -0.3125 * scale,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      s(18),
                      s(16),
                      s(18),
                      0,
                    ),
                    child: _ContactCard(
                      scale: scale,
                      children: [
                        _ContactRow(
                          scale: scale,
                          iconAsset: 'assets/images/contact_mail.svg',
                          title: 'Email',
                          subtitle: 'service@eclife.com',
                        ),
                        _ContactDivider(scale: scale),
                        _ContactRow(
                          scale: scale,
                          iconAsset: 'assets/images/contact_phone.svg',
                          title: 'Phone',
                          subtitle: '+1 (323) 393-8260',
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      s(18),
                      s(23),
                      s(18),
                      0,
                    ),
                    child: Text(
                      'Follow Us',
                      style: TextStyle(
                        fontSize: s(16),
                        height: 24 / 16,
                        fontWeight: FontWeight.w600,
                        color: _titleColor,
                        letterSpacing: -0.3125 * scale,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      s(18),
                      s(16),
                      s(18),
                      0,
                    ),
                    child: _ContactCard(
                      scale: scale,
                      children: [
                        _ContactRow(
                          scale: scale,
                          iconAsset:
                              'assets/images/contact_instagram.svg',
                          title: 'Instagram',
                          subtitle: '@eclife_create',
                        ),
                        _ContactDivider(scale: scale),
                        _ContactRow(
                          scale: scale,
                          iconAsset:
                              'assets/images/contact_pinterest.svg',
                          title: 'Pinterest',
                          subtitle: '@ECLIFE_CREATE',
                        ),
                        _ContactDivider(scale: scale),
                        _ContactRow(
                          scale: scale,
                          iconAsset:
                              'assets/images/contact_twitter.svg',
                          title: 'Twitter',
                          subtitle: '@example',
                        ),
                        _ContactDivider(scale: scale),
                        _ContactRow(
                          scale: scale,
                          iconAsset:
                              'assets/images/contact_facebook.svg',
                          title: 'Facebook',
                          subtitle: '@example',
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: s(34)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final double scale;
  final List<Widget> children;

  const _ContactCard({required this.scale, required this.children});

  @override
  Widget build(BuildContext context) {
    final double height = children.fold<double>(
      0,
      (sum, child) => sum + (child is _ContactDivider ? 1 : 76),
    );
    return Container(
      width: double.infinity,
      height: height * scale,
      decoration: BoxDecoration(
        color: ContactUsPage._surfaceColor,
        borderRadius: BorderRadius.circular(12 * scale),
      ),
      child: Column(children: children),
    );
  }
}

class _ContactDivider extends StatelessWidget {
  final double scale;

  const _ContactDivider({required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 16 * scale, right: 16 * scale),
      height: 0.833 * scale,
      color: ContactUsPage._lineColor,
    );
  }
}

class _ContactRow extends StatelessWidget {
  final double scale;
  final String iconAsset;
  final String title;
  final String subtitle;

  const _ContactRow({
    required this.scale,
    required this.iconAsset,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76 * scale,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.99 * scale),
        child: Row(
          children: [
            Container(
              width: 39.998 * scale,
              height: 39.998 * scale,
              decoration: BoxDecoration(
                color: AppColor.surfaceMuted,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(
                iconAsset,
                width: 19.999 * scale,
                height: 19.999 * scale,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(width: 11.997 * scale),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 15.99 * scale),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13 * scale,
                        height: 19.5 / 13,
                        fontWeight: FontWeight.w400,
                        color: ContactUsPage._labelColor,
                        letterSpacing: -0.0762 * scale,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 15 * scale,
                        height: 22.5 / 15,
                        fontWeight: FontWeight.w500,
                        color: ContactUsPage._valueColor,
                        letterSpacing: -0.2344 * scale,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 15.991 * scale,
              height: 15.991 * scale,
              child: Image.asset(
                'assets/images/ic_right_arrow_gray_16_16.png',
                width: 15.991 * scale,
                height: 15.991 * scale,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
