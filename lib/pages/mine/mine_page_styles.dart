import 'package:flutter/material.dart';

import 'package:eclife/common/app_color.dart';

abstract final class MinePageStyles {
  static const double designHeaderHeight = 92;
  static const double designTitleFontSize = 14;

  static double scaleOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width / 375;

  static TextStyle pageTitle(double scale, {Color? color}) => TextStyle(
        fontSize: designTitleFontSize * scale,
        height: 17 / 14,
        fontWeight: FontWeight.w600,
        color: color ?? AppColor.textPrimary,
        letterSpacing: -0.33 * scale,
      );
}
