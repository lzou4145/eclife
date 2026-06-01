import 'package:flutter/material.dart';

import 'package:eclife/common/app_color.dart';

abstract final class MessagePageStyles {
  static const double headerHeight = 92;
  static const double headerActionTop = 56;
  static const double headerTitleTop = 58;
  static const double listItemHeight = 70;

  static Color get activityPageBackground => AppColor.surface;

  static TextStyle get pageTitle => TextStyle(
        fontSize: 14,
        height: 17 / 14,
        fontWeight: FontWeight.w600,
        color: AppColor.textPrimary,
        letterSpacing: -0.33,
      );
}
