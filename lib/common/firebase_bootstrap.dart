import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// 全平台一次初始化 Firebase + 把 Flutter 异常交给 Crashlytics。
Future<void> configureFirebaseAndCrashlytics() async {
  await Firebase.initializeApp();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    FirebaseCrashlytics.instance.recordFlutterFatalError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  await FirebaseCrashlytics.instance
      .setCrashlyticsCollectionEnabled(true);

  // 验证上报：flutter run --dart-define=CRASHLYTICS_TEST=true
  const crashlyticsTest =
      bool.fromEnvironment('CRASHLYTICS_TEST', defaultValue: false);
  if (crashlyticsTest) {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
    Future<void>.delayed(const Duration(seconds: 3), () async {
      await FirebaseCrashlytics.instance.recordError(
        Exception('Crashlytics pipeline test'),
        StackTrace.current,
        reason: 'dart-define CRASHLYTICS_TEST',
      );
      print(
          'Crashlytics: non-fatal test sent; open Firebase Console → Crashlytics in a few minutes.',
        );
      
    });
  }
}
