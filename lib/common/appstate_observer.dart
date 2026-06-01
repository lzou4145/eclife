// import 'package:cg_app/common/cg_app_version_utils.dart';
import 'package:flutter/cupertino.dart';

class AppStateObserver extends WidgetsBindingObserver {
  bool isInBackground = false;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        isInBackground = true;
        // 应用程序进入后台运行
        print("应用程序进入后台");

        break;
      case AppLifecycleState.resumed:
        isInBackground = false;
        // 应用程序返回前台运行
        print("应用程序进入前台，检查更新啥的");
        //冷啟動時，檢查版本
        // CGAppVersionUtils().checkAppVersion();
        break;
      default:
        break;
    }
  }
}
