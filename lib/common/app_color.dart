import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

const double allPagePadding = 20;

class AppColor {
  static bool _isDarkMode = false;

  static void syncBrightness(Brightness brightness) {
    _isDarkMode = brightness == Brightness.dark;
  }

  static bool get _isDark => _isDarkMode;

  static bool isDark() {
    return _isDark;
  }

  static Color get pageBackground =>

      _isDark ? const Color(0xFF121212) : const Color(0xFFf6f6f6);


  static Color get surface => _isDark ? const Color(0xFF121212) : Colors.white;

  static Color get surfaceSoft =>
      _isDark ? const Color(0xFF202020) : const Color(0xFFF6F6F6);

  static Color get surfaceMuted =>
      _isDark ? const Color(0xFF2B2B2B) : const Color(0xFFF5F5F5);

  static Color get textPrimary =>
      _isDark ? const Color(0xCCFFFFFF) : const Color(0xFF333333);

  static Color get textButton =>
      _isDark ? const Color(0xB3FFFFFF) : const Color(0xFF666666);

  static Color get textSecondary =>
      _isDark ? const Color(0x99FFFFFF) : const Color(0xFF777777);

  static Color get textMuted =>
      _isDark ? const Color(0x66FFFFFF) : const Color(0xFFAAAAAA);

  static Color get border =>
      _isDark ? const Color(0x33FFFFFF) : const Color(0x1A000000);

  static Color get divider =>
      _isDark ? const Color(0x33FFFFFF) : const Color(0xFFEAEAEA);

  static Color get placeholder =>
      _isDark ? const Color(0xFF2B2B2B) : const Color(0xFFF5F5F5);

  static Color get shadow =>
      _isDark ? const Color(0x66000000) : const Color(0x14000000);

  static Color get overlay =>
      _isDark ? const Color(0x66101828) : const Color(0x33000000);

  // --- 设计稿颜色表（2026 规范，与上方旧 token 并存；按需逐步替换引用）---

  /// 顶部 / 底部栏背景（浅 FFFFFF · 深 121212）
  static Color get specTopBottom =>
      _isDark ? const Color(0xFF121212) : const Color(0xFFFFFFFF);

  /// 内容区 / 弹窗背景（浅 F6F6F6 · 深 202020）
  static Color get specContentSurface =>
      _isDark ? const Color(0xFF202020) : const Color(0xFFF6F6F6);

  static Color get homeCellBgColor =>
      _isDark ? const Color(0xFF202020) : const Color(0xFFFFFFFF);

  /// 输入框背景（浅 F5F5F5 · 深 2B2B2B）
  static Color get specInputFill =>
      _isDark ? const Color(0xFF2B2B2B) : const Color(0xFFF5F5F5);

  /// 标题 / 正文（浅 333333 · 深 白 80%）
  static Color get specTextTitleBody =>
      _isDark ? const Color(0xCCFFFFFF) : const Color(0xFF333333);

  /// 文字按钮（浅 666666 · 深 白 70%）
  static Color get specTextButton =>
      _isDark ? const Color(0xB3FFFFFF) : const Color(0xFF666666);

  /// 次级内容（浅 777777 · 深 白 60%）
  static Color get specTextSecondaryContent =>
      _isDark ? const Color(0x99FFFFFF) : const Color(0xFF777777);

  /// 提示 / 弱化文案（浅 AAAAAA · 深 白 40%）
  static Color get specTextHint =>
      _isDark ? const Color(0x66FFFFFF) : const Color(0xFFAAAAAA);

  /// 主色按钮等上的标题 / 文字（浅 FFFFFF · 深 333333）
  static Color get specTextOnAccent =>
      _isDark ? const Color(0xFF333333) : const Color(0xFFFFFFFF);

  static Color get homeLabelColor => _isDark ? const Color(0xFFFFFFFF) : const Color(0xFF191919);

  static Color get homeTextBlack => _isDark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);

  ///365EAB
  static get color365EAB => Color(0xff365EAB);

  ///App主颜色
  static get mainColor => Color(0xffE45B3A);

  static const Color primary = Color(0xffE45B3A);

  ///标签栏未选中字体灰色  输入框清楚按钮图片颜色
  static get colorB2B2B2 => Color(0xffB2B2B2);

  ///输入框字体深灰色
  static Color get color999999 => textMuted;


  static Color get color666 => specTextButton;


  ///绑定车贴码字体灰色
  static Color get color333333 => specTextTitleBody;

  ///通用灰色字体
  static Color get color888888 => textSecondary;

  static Color get colorCCC => border;

  ///扫码入库边框颜色
  static Color get colorDAE0E6 => border;

  ///我的页面边框颜色
  static Color get color000000 => textPrimary;

  ///登录页面输入框颜色
  static Color get colorF3F5F9 => surfaceMuted;

  ///登记页面背景色
  static Color get colorE9F0F6 => surfaceMuted;

  ///备注输入框背景色
  static Color get colorE5E5E5 => border;

  ///手机图标背景色
  static Color get color979797 => textMuted;

  ///分割线颜色
  static Color get colorSep => divider;

  ///登录页面输入框颜色
  static get color3F6BFF => Color(0xff3F6BFF);

  //车辆登记灰色字体
  static Color get colorGeryTextColor => textPrimary;

  //系统白色
  static get colorWhite => Colors.white;

  //系统黑色
  static Color get colorBlack => textPrimary;

  //系统透明
  static get colorTransparent => Colors.transparent;

  //主题色 102,103,171,1
  static get colorTheme => Color(0xFF6667AB);

  static Color get colorF4 => pageBackground;
  static Color get colorEF => divider;

  static Color get colorAAA => textMuted;

  static Color get color6A7282 => textSecondary;
  static Color get color777777 => textSecondary;
  static Color get color111827 => textPrimary;
  static Color get color191919 => textPrimary;
  static Color get colorF9FAFB => pageBackground;
  static Color get colorF5F5F5 => surfaceMuted;
  static Color get colorE6E6E6 => divider;
  static Color get colorEAEAEA => divider;
  static Color get colorAAAAAA => textMuted;

  //16进制色值获取颜色
  static Color getColorFromHex(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF" + hexColor;
    }
    return Color(int.parse(hexColor, radix: 16));
  }

  //随机色 用于测试使用
  static get colorRandomTest => Color.fromRGBO(
    Random().nextInt(256),
    Random().nextInt(256),
    Random().nextInt(256),
    1,
  );
}
