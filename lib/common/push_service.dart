import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:eclife/common/App.dart';
import 'package:eclife/common/apns_ios.dart';
import 'package:eclife/common/device_info_utils.dart';
import 'package:eclife/common/fcm_android.dart';
import 'package:eclife/base/NetworkManager.dart';
import 'package:eclife/pages/forum/forum_page.dart';
import 'package:eclife/pages/main/main_page.dart';
import 'package:eclife/pages/message/message_activity_pages.dart';
import 'package:eclife/pages/message/message_api_service.dart';
import 'package:eclife/pages/message/message_chat_page.dart';
import 'package:eclife/pages/message/messages_page.dart';
import 'package:eclife/pages/mine/my_order_page.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

enum PushOpenTarget { message, activity, forum, mine, order, unknown }

class PushPayload {
  PushPayload({
    required this.raw,
    required this.title,
    required this.body,
    required this.target,
    this.conversationId,
    this.postId,
    this.userId,
    this.orderNumber,
    this.dimension,
    this.category,
  });

  final Map<String, dynamic> raw;
  final String title;
  final String body;
  final PushOpenTarget target;
  final int? conversationId;
  final String? postId;
  final String? userId;
  final String? orderNumber;
  final String? dimension;
  final String? category;

  bool get hasVisibleContent => title.isNotEmpty || body.isNotEmpty;

  factory PushPayload.fromRemoteMessage(RemoteMessage message) {
    return PushPayload.fromMap(
      message.data,
      fallbackTitle: message.notification?.title,
      fallbackBody: message.notification?.body,
    );
  }

  factory PushPayload.fromMap(
    Map<dynamic, dynamic> source, {
    String? fallbackTitle,
    String? fallbackBody,
  }) {
    final raw = _normalizeMap(source);
    final aps = _normalizeMap(raw['aps']);
    final alert = _normalizeMap(aps['alert']);
    final payload = _extractNestedPayload(raw);
    final merged = <String, dynamic>{...raw, ...payload};
    final title =
        _firstNonEmpty([
          fallbackTitle,
          merged['title'],
          merged['notificationTitle'],
          alert['title'],
        ]) ??
        '';
    final body =
        _firstNonEmpty([
          fallbackBody,
          merged['body'],
          merged['content'],
          merged['message'],
          merged['previewText'],
          alert['body'],
        ]) ??
        '';
    final category =
        _firstNonEmpty([
          merged['category'],
          merged['module'],
          merged['scene'],
          merged['businessType'],
          merged['targetType'],
          merged['type'],
        ])?.toLowerCase() ??
        '';
    final dimension = _firstNonEmpty([
      merged['dimension'],
      merged['notifyDimension'],
      merged['actionType'],
    ])?.toLowerCase();
    final conversationId = _asNullableInt(
      _firstNonEmpty([
        merged['conversationId'],
        merged['conversation_id'],
        merged['convId'],
      ]),
    );
    final notifyBox =
        _firstNonEmpty([merged['notifyBox']])?.toUpperCase() ?? '';
    final normalizedCategory = [category, dimension ?? ''].join(' ');
    final isOrderPush =
        normalizedCategory.contains('order') || notifyBox == 'ORDER';
    final orderNumber = isOrderPush
        ? resolveOrderNumberForDetail(
            orderNumber: _firstNonEmpty([merged['orderNumber']]),
            orderNo: _firstNonEmpty([merged['orderNo']]),
            businessId: _firstNonEmpty([merged['businessId'], merged['bizId']]),
            title: _firstNonEmpty([merged['title']]),
            content: _firstNonEmpty([merged['content']]),
            payload: _firstNonEmpty([merged['payload']])?.toString(),
          )
        : null;
    final postId = isOrderPush
        ? _firstNonEmpty([merged['postId'], merged['post_id']])
        : _firstNonEmpty([
            merged['postId'],
            merged['post_id'],
            merged['targetId'],
            merged['businessId'],
            merged['bizId'],
          ]);
    final userId = _firstNonEmpty([
      merged['userId'],
      merged['consumerId'],
      merged['senderId'],
      merged['targetUserId'],
    ]);
    return PushPayload(
      raw: merged,
      title: title,
      body: body,
      target: _resolveTarget(
        category,
        dimension,
        conversationId,
        postId,
        userId,
        orderNumber,
        notifyBox,
      ),
      conversationId: conversationId,
      postId: postId,
      userId: userId,
      orderNumber: orderNumber,
      dimension: dimension,
      category: category,
    );
  }
}

class PushService {
  PushService._();

  static bool _inited = false;
  static bool _networkReady = false;
  static PushPayload? _pendingOpenPayload;
  static StreamSubscription<Map<dynamic, dynamic>>? _iosForegroundSub;
  static StreamSubscription<Map<dynamic, dynamic>>? _iosOpenedSub;

  static Future<void> init() async {
    if (_inited) return;
    _inited = true;
    if (Platform.isIOS) {
      _iosForegroundSub = ApnsIos.onForegroundMessage.listen((payload) {
        handleForeground(PushPayload.fromMap(payload));
      });
      _iosOpenedSub = ApnsIos.onOpenedApp.listen((payload) {
        handleOpened(PushPayload.fromMap(payload));
      });
    }
    await syncPushTokenIfPossible();
  }

  static void markNetworkReady() {
    _networkReady = true;
  }

  static bool get readyToSyncToken => _networkReady;

  static Future<void> handleForeground(PushPayload payload) async {
    if (kDebugMode) {
      print('Push foreground: ${payload.raw}');
    }
    if (!payload.hasVisibleContent) return;
    final text = payload.body.isEmpty
        ? payload.title
        : '${payload.title}\n${payload.body}';
    await Fluttertoast.showToast(msg: text, toastLength: Toast.LENGTH_LONG);
  }

  static Future<void> handleOpened(PushPayload payload) async {
    if (kDebugMode) {
      print('Push opened: ${payload.raw}');
    }
    if (!App.isLogin() || Get.context == null) {
      _pendingOpenPayload = payload;
      return;
    }
    await _openPayload(payload);
  }

  static Future<void> handlePendingOpen() async {
    final payload = _pendingOpenPayload;
    if (payload == null || !App.isLogin() || Get.context == null) return;
    _pendingOpenPayload = null;
    await _openPayload(payload);
  }

  static Future<void> syncPushTokenIfPossible({String? token}) async {
    final pushToken = (token ?? currentPushToken()).trim();
    if (pushToken.isEmpty || !App.isLogin() || !_networkReady) return;
    try {
      final deviceId = await DeviceInfoUtils.getDeviceId();
      await NetworkManager().sendRequest(
        path: 'app/consumer/device/push-token',
        method: 'post',
        data: {
          'deviceId': deviceId,
          'pushToken': pushToken,
          'platform': Platform.isIOS ? 'ios' : 'android',
        },
      );
    } catch (error) {
      if (kDebugMode) {
        print('sync push token failed: $error');
      }
    }
  }

  static String currentPushToken() {
    if (Platform.isIOS) return ApnsIos.token ?? '';
    if (Platform.isAndroid) return FcmAndroid.pushToken ?? '';
    return '';
  }

  static Map<String, dynamic> loginPushFields(String deviceId) {
    final pushToken = currentPushToken();
    return {
      'deviceId': deviceId,
      if (pushToken.isNotEmpty) 'pushToken': pushToken,
      'pushPlatform': Platform.isIOS ? 'ios' : 'android',
    };
  }

  static Future<void> _openPayload(PushPayload payload) async {
    switch (payload.target) {
      case PushOpenTarget.message:
        await _openMessage(payload);
        return;
      case PushOpenTarget.activity:
        await _openActivity(payload);
        return;
      case PushOpenTarget.forum:
        await _openForum(payload);
        return;
      case PushOpenTarget.mine:
        Get.to(() => const MainPage(initialIndex: MainPage.mineIndex));
        return;
      case PushOpenTarget.order:
        _openOrder(payload);
        return;
      case PushOpenTarget.unknown:
        Get.to(() => const MainPage(initialIndex: MainPage.messageIndex));
        return;
    }
  }

  static Future<void> _openMessage(PushPayload payload) async {
    final conversationId = payload.conversationId;
    if (conversationId == null) {
      Get.to(() => const MainPage(initialIndex: MainPage.messageIndex));
      return;
    }
    try {
      final conversation = await MessageApiService.instance
          .fetchConversationDetail(conversationId);
      if (conversation != null) {
        Get.to(() => MessageChatPage(conversation: conversation));
        return;
      }
    } catch (error) {
      if (kDebugMode) {
        print('open push conversation failed: $error');
      }
    }
    Get.to(() => const MessagesPage());
  }

  static Future<void> _openActivity(PushPayload payload) async {
    final dimension = (payload.dimension ?? payload.category ?? '')
        .toLowerCase();
    if (dimension.contains('like') || dimension.contains('save')) {
      Get.to(() => const MessageLikesSavesPage());
      return;
    }
    if (dimension.contains('comment') || dimension.contains('mention')) {
      Get.to(() => const MessageCommentsPage());
      return;
    }
    if (dimension.contains('follow')) {
      Get.to(() => const MessageFollowsPage());
      return;
    }
    Get.to(() => const MainPage(initialIndex: MainPage.messageIndex));
  }

  static Future<void> _openForum(PushPayload payload) async {
    final postId = payload.postId?.trim() ?? '';
    if (postId.isNotEmpty) {
      await openForumPostById(postId);
      return;
    }
    Get.to(() => const MainPage(initialIndex: MainPage.forumIndex));
  }

  static void _openOrder(PushPayload payload) {
    final orderNumber = payload.orderNumber?.trim() ?? '';
    if (orderNumber.isNotEmpty) {
      openOrderDetailsByNumber(orderNumber);
      return;
    }
    Get.to(() => const MainPage(initialIndex: MainPage.messageIndex));
  }

  static Future<void> dispose() async {
    await _iosForegroundSub?.cancel();
    await _iosOpenedSub?.cancel();
    _iosForegroundSub = null;
    _iosOpenedSub = null;
    _inited = false;
  }
}

PushOpenTarget _resolveTarget(
  String category,
  String? dimension,
  int? conversationId,
  String? postId,
  String? userId,
  String? orderNumber,
  String notifyBox,
) {
  final normalized = [category, dimension ?? ''].join(' ');
  if (conversationId != null ||
      normalized.contains('im') ||
      normalized.contains('chat')) {
    return PushOpenTarget.message;
  }
  if (normalized.contains('order') ||
      notifyBox == 'ORDER' ||
      orderNumber != null) {
    return PushOpenTarget.order;
  }
  if (normalized.contains('like') ||
      normalized.contains('save') ||
      normalized.contains('comment') ||
      normalized.contains('mention') ||
      normalized.contains('follow') ||
      normalized.contains('notify')) {
    return PushOpenTarget.activity;
  }
  if (postId != null ||
      normalized.contains('forum') ||
      normalized.contains('post')) {
    return PushOpenTarget.forum;
  }
  if (userId != null ||
      normalized.contains('mine') ||
      normalized.contains('profile')) {
    return PushOpenTarget.mine;
  }
  return PushOpenTarget.unknown;
}

Map<String, dynamic> _extractNestedPayload(Map<String, dynamic> raw) {
  for (final key in const ['payload', 'data', 'extra', 'extras']) {
    final value = raw[key];
    if (value is Map) return _normalizeMap(value);
    if (value is String && value.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map) return _normalizeMap(decoded);
      } catch (_) {
        continue;
      }
    }
  }
  return <String, dynamic>{};
}

Map<String, dynamic> _normalizeMap(dynamic source) {
  if (source is! Map) return <String, dynamic>{};
  return source.map((key, value) => MapEntry(key.toString(), value));
}

String? _firstNonEmpty(List<dynamic> values) {
  for (final value in values) {
    final text = value?.toString().trim() ?? '';
    if (text.isNotEmpty && text != 'null') return text;
  }
  return null;
}

int? _asNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}
