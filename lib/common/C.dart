import 'dart:ui';

import 'package:eclife/common/app_color.dart';
import 'package:flutter/material.dart';

class C {
  static const Color primary = Color(0xFFFE3A3A);
  static Color get bg => AppColor.surface;
  static Color get gray333 => AppColor.textPrimary;
  static Color get gray666 => AppColor.textButton;
  static Color get gray999 => AppColor.textMuted;
  static Color get grayF6 => AppColor.surfaceSoft;
  static const Color gray1A = Color(0xff1A1A1A);
  static Color get gray0D0E15 => AppColor.textPrimary;
  static const Color yellow = Color(0xffFFDD00);
  static const Color grayDDD = Color(0xffdddddd);
  static const Color grayC3 = Color(0xffC3C3C3);
  static const Color orange = Color(0xffFE8B00);

  Map<int, Color> colorCodes = {
    50: Color.fromRGBO(147, 205, 72, .1),
    100: Color.fromRGBO(147, 205, 72, .2),
    200: Color.fromRGBO(147, 205, 72, .3),
    300: Color.fromRGBO(147, 205, 72, .4),
    400: Color.fromRGBO(147, 205, 72, .5),
    500: Color.fromRGBO(147, 205, 72, .6),
    600: Color.fromRGBO(147, 205, 72, .7),
    700: Color.fromRGBO(147, 205, 72, .8),
    800: Color.fromRGBO(147, 205, 72, .9),
    900: Color.fromRGBO(147, 205, 72, 1),
  };
}
