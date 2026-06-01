import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:eclife/common/device_info_utils.dart';
import 'package:eclife/constants/constant.dart';
import 'package:eclife/utils/SpUtil.dart';

class MessageRealtimeEvent {
  const MessageRealtimeEvent({
    required this.type,
    required this.payload,
  });

  final String type;
  final Map<String, dynamic> payload;
}

class MessageRealtimeService {
  MessageRealtimeService._();

  static final MessageRealtimeService instance = MessageRealtimeService._();

  final StreamController<MessageRealtimeEvent> _eventController =
      StreamController<MessageRealtimeEvent>.broadcast();

  WebSocket? _socket;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;
  bool _connecting = false;
  int _retryCount = 0;

  Stream<MessageRealtimeEvent> get events => _eventController.stream;

  Future<void> ensureConnected() async {
    if (_connecting) return;
    if (_socket != null) return;

    final token = SpUtil.getString(Constant.KEY_TOKEN);
    if (token.trim().isEmpty) return;

    final consumerId = _extractUserIdFromToken(token);
    if (consumerId.isEmpty) return;

    _connecting = true;
    try {
      final deviceId = await DeviceInfoUtils.getDeviceId();
      final safeDeviceId = deviceId.trim().isEmpty
          ? 'mobile'
          : deviceId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
      final consumerKey = '${consumerId}_$safeDeviceId';
      final socket = await WebSocket.connect(
        'ws://121.199.168.208:8089/openApi/im/ws/$consumerKey',
        protocols: [token],
      );
      _socket = socket;
      _retryCount = 0;
      _startHeartbeat();
      socket.listen(
        _handleMessage,
        onDone: _handleDisconnect,
        onError: (_) => _handleDisconnect(),
        cancelOnError: true,
      );
    } catch (_) {
      _scheduleReconnect();
    } finally {
      _connecting = false;
    }
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _heartbeatTimer?.cancel();
    _reconnectTimer = null;
    _heartbeatTimer = null;
    _socket?.close();
    _socket = null;
    _connecting = false;
  }

  void _handleMessage(dynamic raw) {
    if (raw == null) return;
    final text = raw.toString().trim();
    if (text.isEmpty || text == 'pong') return;
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map) return;
      final map = decoded.map(
        (key, value) => MapEntry(key.toString(), value),
      );
      final payload = map['payload'];
      _eventController.add(
        MessageRealtimeEvent(
          type: map['eventType']?.toString() ?? '',
          payload: payload is Map
              ? payload.map((key, value) => MapEntry(key.toString(), value))
              : <String, dynamic>{},
        ),
      );
    } catch (_) {
      // Ignore malformed realtime payloads.
    }
  }

  void _handleDisconnect() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _socket = null;
    _scheduleReconnect();
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      try {
        _socket?.add('ping');
      } catch (_) {
        _handleDisconnect();
      }
    });
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    final delay = min<int>(1 << _retryCount, 30);
    _retryCount = min(_retryCount + 1, 5);
    _reconnectTimer = Timer(Duration(seconds: delay), () {
      ensureConnected();
    });
  }

  String _extractUserIdFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length < 2) return '';
      final normalized = base64Url.normalize(parts[1]);
      final payload = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(payload);
      if (map is Map && map['userId'] != null) {
        return map['userId'].toString();
      }
    } catch (_) {
      return '';
    }
    return '';
  }
}
