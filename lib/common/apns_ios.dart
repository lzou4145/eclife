import 'dart:async';

import 'package:flutter/services.dart';

import 'push_service.dart';

/// iOS APNs 直连桥接（通过 AppDelegate 的 MethodChannel）。
class ApnsIos {
  ApnsIos._();

  static const MethodChannel _channel = MethodChannel('eclife/apns');

  static bool _inited = false;
  static Future<void>? _initFuture;
  static String? token;

  static final StreamController<Map<dynamic, dynamic>> _foregroundController =
      StreamController<Map<dynamic, dynamic>>.broadcast();
  static final StreamController<Map<dynamic, dynamic>> _openedController =
      StreamController<Map<dynamic, dynamic>>.broadcast();

  static Stream<Map<dynamic, dynamic>> get onForegroundMessage =>
      _foregroundController.stream;
  static Stream<Map<dynamic, dynamic>> get onOpenedApp =>
      _openedController.stream;

  static Future<void> init() async {
    if (_inited) {
      print('ApnsIos already initialized, skip.');
      return;
    }
    if (_initFuture != null) {
      print('ApnsIos is initializing, wait current task.');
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
    print('ApnsIos init');
    _channel.setMethodCallHandler(_handleNativeCall);

    final result =
        await _channel.invokeMethod<dynamic>('initPush')
            as Map<dynamic, dynamic>?;
    print('ApnsIos initPush result: $result');

    final latestToken = await _channel.invokeMethod<String>('getToken');
    if (latestToken != null && latestToken.isNotEmpty) {
      token = latestToken;
      print('ApnsIos token: $latestToken');
    }
  }

  static Future<dynamic> _handleNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'onToken':
        final args = call.arguments as Map<dynamic, dynamic>?;
        final newToken = args?['token']?.toString();
        if (newToken != null && newToken.isNotEmpty) {
          token = newToken;
          if (PushService.readyToSyncToken) {
            PushService.syncPushTokenIfPossible(token: newToken);
          }
          print('ApnsIos onToken: $newToken');
        }
        return;
      case 'onRegisterError':
        final args = call.arguments as Map<dynamic, dynamic>?;
        print('ApnsIos register error: ${args?['error']}');
        return;
      case 'onForegroundMessage':
        final args = (call.arguments as Map<dynamic, dynamic>?) ?? {};
        _foregroundController.add(args);

        print('ApnsIos foreground: $args');

        return;
      case 'onOpenedApp':
        final args = (call.arguments as Map<dynamic, dynamic>?) ?? {};
        _openedController.add(args);

        print('ApnsIos opened app: $args');

        return;
      case 'onBackgroundMessage':
        print('ApnsIos background: ${call.arguments}');

        return;
      default:
        return;
    }
  }
}
