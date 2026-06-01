import 'package:eclife/common/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

/// 全站统一的页面返回箭头（浅色/深色通过 [color] 或默认 [AppColor.textPrimary] 着色）。
class AppBackIcon extends StatelessWidget {
  static const String assetPath = 'assets/images/edit_profile_back.svg';

  const AppBackIcon({
    super.key,
    this.size = 24,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(
        color ?? AppColor.textPrimary,
        BlendMode.srcIn,
      ),
    );
  }
}

/// 带点击区域的返回按钮，默认执行 [Get.back]。
class AppBackButton extends StatelessWidget {
  const AppBackButton({
    super.key,
    this.onTap,
    this.size = 24,
    this.color,
  });

  final VoidCallback? onTap;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap ?? Get.back,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: AppBackIcon(size: size, color: color),
        ),
      ),
    );
  }
}
