import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

/// Debug + iOS 开发用 HTTP 代理（如模拟器访问 maps.googleapis.com）。
/// **Release / Profile / Android 均不启用**，即使传入 `DEV_HTTP_PROXY` 也忽略。
///
/// ```bash
/// # iOS 模拟器访问 Mac 本机代理常用 127.0.0.1
/// flutter run --dart-define=DEV_HTTP_PROXY=127.0.0.1:7890
/// ```
class DioProxyUtil {
  DioProxyUtil._();

  /// 仅 Debug 且运行在 iOS（含模拟器）时允许代理。
  static bool get proxyEnabled =>
      !kReleaseMode && kDebugMode && defaultTargetPlatform == TargetPlatform.iOS;

  static String? get configuredProxy {
    if (!proxyEnabled) return null;

    const fromDefine = String.fromEnvironment('DEV_HTTP_PROXY');
    if (fromDefine.isNotEmpty) return fromDefine;

    final env = Platform.environment['HTTP_PROXY'] ??
        Platform.environment['http_proxy'] ??
        Platform.environment['HTTPS_PROXY'] ??
        Platform.environment['https_proxy'];
    final trimmed = env?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return null;
  }

  static ({String host, int port})? parseHostPort(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return null;
    if (s.contains('://')) {
      final uri = Uri.tryParse(s);
      if (uri == null || uri.host.isEmpty) return null;
      return (host: uri.host, port: uri.port > 0 ? uri.port : 80);
    }
    final colon = s.lastIndexOf(':');
    if (colon <= 0 || colon >= s.length - 1) return null;
    final host = s.substring(0, colon);
    final port = int.tryParse(s.substring(colon + 1));
    if (host.isEmpty || port == null) return null;
    return (host: host, port: port);
  }

  /// 仅 Debug + iOS 生效。
  static void applyTo(Dio dio, {String logTag = 'DioProxy'}) {
    if (!proxyEnabled) return;

    final raw = configuredProxy;
    if (raw == null) return;

    final hp = parseHostPort(raw);
    if (hp == null) {
      // ignore: avoid_print
      print('[$logTag] invalid DEV_HTTP_PROXY: $raw');
      return;
    }

    final proxyUri = 'PROXY ${hp.host}:${hp.port}';
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.findProxy = (_) => proxyUri;
        return client;
      },
    );
    // ignore: avoid_print
    print('[$logTag] debug proxy $proxyUri (from $raw)');
  }
}
