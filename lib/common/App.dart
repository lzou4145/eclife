import 'package:eclife/pages/auth/auth_page.dart';
import 'package:get/get.dart';

import 'push_service.dart';

import '../constants/constant.dart';
import '../utils/SpUtil.dart';

class App {
  static bool _handlingLoginExpired = false;

  /// 获取用户是否在线
  static bool isLogin() {
    return SpUtil.getString(Constant.KEY_TOKEN).isNotEmpty;
  }

  static void loginSuccess(String token, [String? imId, String? imPwd]) {
    _handlingLoginExpired = false;
    SpUtil.putString(Constant.KEY_TOKEN, token);
    Future.microtask(() async {
      await PushService.syncPushTokenIfPossible();
      await PushService.handlePendingOpen();
    });
  }

  static void exitLogin() {
    SpUtil.remove(Constant.KEY_TOKEN);
  }

  static void handleLoginExpired() {
    if (_handlingLoginExpired) {
      return;
    }
    _handlingLoginExpired = true;
    exitLogin();
    Future.microtask(() {
      if (Get.context != null) {
        Get.offAll(() => AuthPage());
      } else {
        _handlingLoginExpired = false;
      }
    });
  }

  static bool isSkipGuide() {
    return SpUtil.getBool(Constant.KEY_SKIP_GUIDE, defValue: false);
  }
}
