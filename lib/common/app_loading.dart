import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:eclife/common/app_color.dart';

class AppLoading {
  AppLoading._();

  static int _activeCount = 0;

  static void configure() {
    EasyLoading.instance
      ..displayDuration = const Duration(milliseconds: 1200)
      ..indicatorType = EasyLoadingIndicatorType.circle
      ..loadingStyle = EasyLoadingStyle.custom
      ..backgroundColor = AppColor.surface.withValues(alpha: 0.96)
      ..indicatorColor = AppColor.primary
      ..textColor = AppColor.textPrimary
      ..maskColor = AppColor.overlay
      ..maskType = EasyLoadingMaskType.black
      ..radius = 12
      ..contentPadding = const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 16,
      )
      ..userInteractions = false
      ..dismissOnTap = false;
  }

  static void show([String status = 'Loading...']) {
    _activeCount += 1;
    if (_activeCount == 1) {
      EasyLoading.show(status: status);
    } else {
      EasyLoading.show(status: status);
    }
  }

  static void dismiss() {
    if (_activeCount <= 0) {
      _activeCount = 0;
      EasyLoading.dismiss();
      return;
    }
    _activeCount -= 1;
    if (_activeCount == 0) {
      EasyLoading.dismiss();
    }
  }

  static Future<T> wrap<T>(
    Future<T> future, {
    String status = 'Loading...',
  }) async {
    show(status);
    try {
      return await future;
    } finally {
      dismiss();
    }
  }
}
