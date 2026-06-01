import 'package:eclife/common/app_color.dart';
import 'package:eclife/pages/mine/mine_page_styles.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:flutter/material.dart';

/// 我的模块通用顶栏：高度 92（按屏宽缩放），不随内容滚动。
class MinePageHeader extends StatelessWidget {
  const MinePageHeader({
    super.key,
    required this.title,
    required this.scale,
    this.onBack,
    this.trailing,
    this.backgroundColor,
  });

  final String title;
  final double scale;
  final VoidCallback? onBack;
  final Widget? trailing;
  final Color? backgroundColor;

  double s(double value) => value * scale;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: s(MinePageStyles.designHeaderHeight),
      color: backgroundColor ?? AppColor.surface,
      child: Stack(
        children: [
          Positioned(
            left: s(12),
            top: s(50),
            width: s(24),
            height: s(24),
            child: AppBackButton(onTap: onBack, size: s(24)),
          ),
          if (trailing != null)
            Positioned(
              right: s(12),
              top: s(50),
              child: trailing!,
            ),
          Positioned(
            left: 0,
            right: 0,
            top: s(54),
            child: Center(
              child: Text(
                title,
                style: MinePageStyles.pageTitle(scale),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Divider(
              height: 1,
              thickness: 1,
              color: AppColor.divider,
            ),
          ),
        ],
      ),
    );
  }
}

/// 固定顶栏 + 可滚动内容区（支持 [RefreshIndicator]）。
class MineFixedHeaderScrollPage extends StatelessWidget {
  const MineFixedHeaderScrollPage({
    super.key,
    required this.title,
    required this.scale,
    required this.viewportHeight,
    required this.body,
    this.onRefresh,
    this.onBack,
    this.trailing,
    this.headerBackgroundColor,
    this.scrollPadding,
    this.physics,
  });

  final String title;
  final double scale;
  final double viewportHeight;
  final Widget body;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onBack;
  final Widget? trailing;
  final Color? headerBackgroundColor;
  final EdgeInsetsGeometry? scrollPadding;
  final ScrollPhysics? physics;

  double s(double value) => value * scale;

  @override
  Widget build(BuildContext context) {
    final scrollView = SingleChildScrollView(
      physics: physics ??
          const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
      padding: scrollPadding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: viewportHeight - s(MinePageStyles.designHeaderHeight),
        ),
        child: body,
      ),
    );

    final scrollable = onRefresh == null
        ? scrollView
        : RefreshIndicator(onRefresh: onRefresh!, child: scrollView);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MinePageHeader(
          title: title,
          scale: scale,
          onBack: onBack,
          trailing: trailing,
          backgroundColor: headerBackgroundColor,
        ),
        Expanded(child: scrollable),
      ],
    );
  }
}
