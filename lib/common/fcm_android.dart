import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:eclife/common/push_service.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

/// 仅用于 Android：FCM 后台回调必须在 isolate 入口注册，且需先初始化 Firebase。
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) await Firebase.initializeApp();
  print('FCM background message: ${message.messageId}');
}

/// Android 端 FCM（纯 Flutter 插件，不手写 Kotlin Service）。
class FcmAndroid {
  FcmAndroid._();

  static bool _inited = false;
  static Future<void>? _initFuture;
  static String? pushToken;
  static Timer? _tokenRetryTimer;
  static bool _fetchingToken = false;

  static StreamSubscription<RemoteMessage>? _onMessageSub;
  static StreamSubscription<RemoteMessage>? _onMessageOpenedAppSub;
  static StreamSubscription<String>? _onTokenRefreshSub;

  static Future<void> init() async {
    if (_inited) {
      print('FcmAndroid already initialized, skip.');
      return;
    }
    if (_initFuture != null) {
      print('FcmAndroid is initializing, wait current task.');
      return _initFuture;
    }

    _initFuture = _doInit();
    try {
      await _initFuture;
      _inited = true;
    } finally {
      _initFuture = null;
    }
  }

  static Future<void> _doInit() async {
    print('FcmAndroid init');
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    final messaging = FirebaseMessaging.instance;

    final perm = await Permission.notification.request();
    if (kDebugMode) {
      print('FCM notification permission: $perm');
    }

    // app 在前台，如果 websocket 不在线，则走这里；如果 websocket 在线，则走 websocket
    _onMessageSub = FirebaseMessaging.onMessage.listen((
      RemoteMessage message,
    ) async {
      await PushService.handleForeground(
        PushPayload.fromRemoteMessage(message),
      );
    });

    // 热启动点击通知
    _onMessageOpenedAppSub = FirebaseMessaging.onMessageOpenedApp.listen((
      RemoteMessage message,
    ) {
      print('FCM onMessageOpenedApp: ${message.messageId}');
      PushService.handleOpened(PushPayload.fromRemoteMessage(message));
    });

    // 冷启动点击通知
    try {
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        print('FCM getInitialMessage: ${initialMessage.messageId}');
        PushService.handleOpened(PushPayload.fromRemoteMessage(initialMessage));
      }
    } catch (error) {
      if (kDebugMode) {
        print('FCM getInitialMessage failed: $error');
      }
    }

    _onTokenRefreshSub = messaging.onTokenRefresh.listen((token) {
      pushToken = token;
      if (PushService.readyToSyncToken) {
        PushService.syncPushTokenIfPossible(token: token);
      }
      if (kDebugMode) {
        print('FCM token refresh: $token');
      }
    });

    await _fetchTokenSafely(messaging);
  }

  static Future<void> _fetchTokenSafely(FirebaseMessaging messaging) async {
    if (_fetchingToken) return;
    _fetchingToken = true;
    try {
      final token = await messaging.getToken();
      print('FcmAndroid token: $token');
      pushToken = token;
      if (token != null && token.isNotEmpty) {
        _tokenRetryTimer?.cancel();
        _tokenRetryTimer = null;
        if (PushService.readyToSyncToken) {
          await PushService.syncPushTokenIfPossible(token: token);
        }
      } else {
        _scheduleTokenRetry(messaging);
      }
      if (kDebugMode) {
        print('FCM token: $token');
      }
    } catch (error) {
      if (kDebugMode) {
        print('FCM getToken failed: $error');
      }
      _scheduleTokenRetry(messaging);
    } finally {
      _fetchingToken = false;
    }
  }

  static void _scheduleTokenRetry(FirebaseMessaging messaging) {
    if (_tokenRetryTimer?.isActive == true) {
      return;
    }
    _tokenRetryTimer = Timer(const Duration(seconds: 15), () {
      _tokenRetryTimer = null;
      _fetchTokenSafely(messaging);
    });
  }

  /// 可选：页面退出/账号切换时手动释放监听。
  /// [resetInit] = true 时，允许后续再次调用 [init] 完整初始化。
  static Future<void> disposeSubscriptions({bool resetInit = false}) async {
    await _onMessageSub?.cancel();
    await _onMessageOpenedAppSub?.cancel();
    await _onTokenRefreshSub?.cancel();
    _tokenRetryTimer?.cancel();

    _onMessageSub = null;
    _onMessageOpenedAppSub = null;
    _onTokenRefreshSub = null;
    _tokenRetryTimer = null;
    _fetchingToken = false;

    if (resetInit) {
      _inited = false;
      print('FcmAndroid subscriptions disposed and init state reset.');
    } else {
      print('FcmAndroid subscriptions disposed.');
    }
  }
}
