import 'package:eclife/common/VImage.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/space.dart';
import 'package:eclife/common/SmartButton.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:get/route_manager.dart';
import 'package:get/state_manager.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? leftTitle;
  final String? centerTitle;
  final VoidCallback? onBackPressed;
  final VoidCallback? onMorePressed;
  final bool showBottomDivider;
  final Widget? rightButton;
  final Color? backgroundColor;

  const CustomAppBar({
    super.key,
    this.leftTitle,
    this.centerTitle,
    this.onBackPressed,
    this.onMorePressed,
    this.showBottomDivider = false,
    this.rightButton,
    this.backgroundColor,
  });

  @override
  Size get preferredSize => Size.fromHeight(92);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: preferredSize.height,
      padding: EdgeInsets.only(top: 44),
      color: backgroundColor ?? AppColor.surface,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Row(
              children: [
                W(12),
                GestureDetector(
                  onTap: () => onBackPressed == null
                      ? Get.back()
                      : onBackPressed?.call(),
                  child: const AppBackIcon(),
                ),
                Text(
                  leftTitle ?? '',
                  style: TextStyle(color: AppColor.textSecondary, fontSize: 16),
                ),
              ],
            ),
          ),
          Center(
            child: Text(
              centerTitle ?? '',
              style: TextStyle(
                color: AppColor.color333333,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Positioned(
            right: 14,
            top: 0,
            bottom: 0,
            child: rightButton ?? Empty(),
          ),
          showBottomDivider
              ? Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: D(color: AppColor.colorEF),
                )
              : Empty(),
        ],
      ),
    );
  }
}
