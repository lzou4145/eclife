import 'dart:async';
import 'dart:io';

import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:eclife/base/NetworkManager.dart';
import 'package:eclife/common/app_loading.dart';
import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/appstate_observer.dart';

import 'package:eclife/common/apns_ios.dart';
import 'package:eclife/common/fcm_android.dart';
import 'package:eclife/common/firebase_bootstrap.dart';

import 'package:eclife/common/my_http_overrides.dart';
import 'package:eclife/common/push_service.dart';
import 'package:eclife/controller/cart_controller.dart';
import 'package:eclife/network/interceptor.dart';
import 'package:eclife/utils/SpUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
// import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
// import 'bottom_navigation_page.dart';
import 'animation_page.dart';
import 'pages/auth/auth_page.dart';
// import 'package:event_bus/event_bus.dart';

final GlobalKey<NavigatorState> navigatorKey = new GlobalKey<NavigatorState>();

///Android沉浸式状态栏设置
class Global {
  static Future init(VoidCallback callback) async {
    WidgetsFlutterBinding.ensureInitialized();
    callback();
  }

  // static EventBus updateCarList = EventBus();
  // static EventBus updateCarList2 = EventBus();
  // static EventBus getParts = EventBus();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final savedThemeMode = await AdaptiveTheme.getThemeMode();
  await configureFirebaseAndCrashlytics();
  if (Platform.isAndroid) {
    print('Platform.isAndroid');
    await FcmAndroid.init();
  } else if (Platform.isIOS) {
    print('Platform.isIOS');
    await ApnsIos.init();
  }
  await SpUtil.getInstance();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  NetworkManager().setConfig(
    NetworkConfig(
      baseUrl: 'http://121.199.168.208:8089/openApi/', //测试地址
      // baseUrl: 'http://47.77.176.222:8089/openApi/',  //美国测试地址
      interceptors: [HeaderInterceptor(), LoggingInterceptor()],
    ),
  );
  PushService.markNetworkReady();
  var appStateObserver = AppStateObserver();
  WidgetsBinding.instance.addObserver(appStateObserver);
  HttpOverrides.global = new MyHttpOverrides();
  Get.put(CartController(), permanent: true);
  await PushService.init();
  Global.init(() {
    runApp(Eclife(savedThemeMode: savedThemeMode));
  });
}

final RouteObserver<Route<dynamic>> routeObserver = RouteObserver();

class Eclife extends StatelessWidget {
  const Eclife({super.key, this.savedThemeMode});

  final AdaptiveThemeMode? savedThemeMode;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(750, 1624),
      builder: (context, child) => AdaptiveTheme(
        light: _buildTheme(Brightness.light),
        dark: _buildTheme(Brightness.dark),
        initial: savedThemeMode ?? AdaptiveThemeMode.light,
        builder: (theme, darkTheme) {
          AppColor.syncBrightness(theme.brightness);
          return GetMaterialApp(
            defaultTransition: Transition.cupertino,
            popGesture: true,
            getPages: [
              GetPage(name: '/Auth', page: () => AuthPage()),
              // GetPage(name: '/CGCarDetail', page: () => CGCarDetail(batchModel: CGRecordListModel.empty()))
            ],
            navigatorKey: navigatorKey,
            navigatorObservers: [routeObserver],
            debugShowCheckedModeBanner: false,
            title: 'ECLife',
            theme: theme,
            darkTheme: darkTheme,
            home: AnimationPage(),
            builder: (context, child) {
              AppLoading.configure();
              EasyLoading.init();

              final safeChild = child ?? const SizedBox.shrink();

              // 不跟随系统：字号缩放、辅助功能「粗体文本」；具体字形由 ThemeData.fontFamily 统一
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: TextScaler.linear(1.0),
                  boldText: false,
                ),
                child: RefreshConfiguration(
                  enableScrollWhenRefreshCompleted: true,
                  child: FlutterEasyLoading(child: safeChild),
                ),
              );
            },
          );
        },
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: AppColor.pageBackground,
      primaryColor: AppColor.primary,

      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: AppColor.surface,
        iconTheme: IconThemeData(color: AppColor.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColor.textPrimary,
          fontSize: 36.0.sp,
          fontWeight: FontWeight.normal,
        ),
        centerTitle: true,
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColor.primary,
        brightness: brightness,
        surface: AppColor.surface,
        background: AppColor.pageBackground,
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          color: AppColor.textPrimary,
          fontSize: 56.0.sp,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(
          height: 1.1,
          fontSize: 28.sp,
          color: AppColor.textPrimary,
        ),
        bodyMedium: TextStyle(
          height: 1.1,
          fontSize: 28.sp,
          color: AppColor.textSecondary,
        ),
        labelLarge: TextStyle(
          height: 1.1,
          fontSize: 28.sp,
          color: AppColor.textPrimary,
        ),
      ),
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}
