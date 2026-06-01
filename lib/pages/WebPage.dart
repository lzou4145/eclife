import 'dart:convert';

import 'package:eclife/common/app_color.dart';
import 'package:eclife/widget/app_back_icon.dart';
import 'package:eclife/constants/constant.dart';
import 'package:eclife/utils/SpUtil.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// H5 在 App 内 WebView 打开时，用于让前端隐藏 Cookie 条等（与站点约定）。
const String kEclifeInAppQueryKey = 'eclife_in_app';
const String kEclifeInAppQueryValue = '1';

/// User-Agent 后缀；H5 可用 `navigator.userAgent.includes('EClifeAppWebView')` 判断。
const String kEclifeWebViewUserAgentToken = 'EClifeAppWebView/1';

bool _hostShouldEmbedHint(String host) {
  final h = host.toLowerCase();
  return h == 'm.eclife.com' || h.endsWith('.eclife.com');
}

/// 为自有 H5 追加 `eclife_in_app=1`，以及登录 `token`（与站点约定）。
Uri _uriWithInAppHint(Uri uri) {
  if (uri.scheme != 'http' && uri.scheme != 'https') return uri;
  if (!_hostShouldEmbedHint(uri.host)) return uri;
  final next = Map<String, String>.from(uri.queryParameters)
    ..[kEclifeInAppQueryKey] = kEclifeInAppQueryValue;
  final token = SpUtil.getString(Constant.KEY_TOKEN).trim();
  if (token.isNotEmpty) {
    next['token'] = token;
  }
  return uri.replace(queryParameters: next);
}

/// 与常见 Chrome Mobile UA 接近，避免站点把 WebView 当成「异常爬虫」；末尾带自有标记。
String _inAppUserAgent() {
  return 'Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 (KHTML, like Gecko) '
      'Chrome/125.0.0.0 Mobile Safari/537.36 $kEclifeWebViewUserAgentToken';
}

class WebPage extends StatefulWidget {
  final String? content;

  final String? url;
  final String? title;

  /// 为 `null` 时：仅对 `m.eclife.com` / `*.eclife.com` 自动加 query + UA。
  /// `true`：任意 http(s) URL 都加 query（慎用，第三方链接可能不适用）。
  /// `false`：不加 query、不替换 UA（如 PayPal 等第三方页）。
  final bool? embedInAppHint;

  /// 为 `true` 时，在 [NavigationDelegate.onPageFinished] 解析 URL 中全部 query（`?a=1&b=2`），
  /// 再拼上本地登录 `token`，注入 `window.__ECLIFE_APP_CONTEXT__`。
  final bool injectAppPaymentContext;

  const WebPage({
    Key? key,
    this.content,
    this.url,
    this.title,
    this.embedInAppHint,
    this.injectAppPaymentContext = false,
  }) : super(key: key);

  @override
  _WebPageState createState() => _WebPageState();
}

class _WebPageState extends State<WebPage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  bool _useEmbedHintForUri(Uri uri) {
    if (widget.embedInAppHint == false) return false;
    final isHttp = uri.scheme == 'http' || uri.scheme == 'https';
    if (!isHttp) return false;
    if (widget.embedInAppHint == true) return true;
    return _hostShouldEmbedHint(uri.host);
  }

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()

      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)

      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) async {
            setState(() {
              _isLoading = false;
            });
            if (widget.injectAppPaymentContext) {
              await _injectEclifeAppPaymentContext(url);
            }
            // loadHtmlString（条款等）无 host 判断时，仍给内嵌页一个可侦测标记
            if (widget.url == null || widget.url!.isEmpty) {
              try {
                await _controller.runJavaScript(
                  'window.__ECLIFE_IN_APP_WEBVIEW__=true;',
                );
              } catch (_) {}
            }
          },
          onWebResourceError: (error) {
            print('WebView error: $error');
          },
        ),
      );


    if (widget.url?.isNotEmpty == true) {
      final parsed = Uri.parse(widget.url!);
      if (_useEmbedHintForUri(parsed)) {
        _controller.setUserAgent(_inAppUserAgent());
        print('loadRequest: ${_uriWithInAppHint(parsed)}');
        _controller.loadRequest(_uriWithInAppHint(parsed));
      } else {
        _controller.loadRequest(parsed);
      }

    } else {
      _controller.loadHtmlString(widget.content!);
    }
  }

  /// 先解析 [WebPage.url] 与 [pageUrl] 的 query（`?key=value`，后者覆盖同名 key），再写入本地 `token`。
  Map<String, String> _buildAppPaymentContextFromUrl(String pageUrl) {
    final payload = <String, String>{};

    void mergeQueryFrom(String? raw) {
      final s = raw?.trim() ?? '';
      if (s.isEmpty) return;
      try {
        final query = Uri.parse(s).queryParameters;
        for (final entry in query.entries) {
          final value = entry.value.trim();
          if (value.isNotEmpty) {
            payload[entry.key] = value;
          }
        }
      } catch (_) {}
    }

    mergeQueryFrom(widget.url);
    mergeQueryFrom(pageUrl);

    final token = SpUtil.getString(Constant.KEY_TOKEN).trim();
    if (token.isNotEmpty) {
      payload['token'] = token;
    }
    payload['source'] = 'APPLE_PAY_WEBVIEW_JS_SDK';
    return payload;
  }

  Future<void> _injectEclifeAppPaymentContext(String pageUrl) async {
    final payload = _buildAppPaymentContextFromUrl(pageUrl);
    if (payload.isEmpty) {
      debugPrint('WebPage: skip __ECLIFE_APP_CONTEXT__ (no query params / token)');
      return;
    }
    try {
      print('injectEclifeAppPaymentContext: ${jsonEncode(payload)}');
      await _controller.runJavaScript(
        'window.__ECLIFE_APP_CONTEXT__ = ${jsonEncode(payload)};',
      );
      print('injectEclifeAppPaymentContext success');
    } catch (e) {
      debugPrint('WebPage: inject __ECLIFE_APP_CONTEXT__ failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColor.surface,
        foregroundColor: AppColor.textPrimary,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const AppBackIcon(),
        ),
        title: Text(widget.title ?? 'web page'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),

          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
