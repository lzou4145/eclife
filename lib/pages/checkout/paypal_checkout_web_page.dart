import 'package:eclife/common/app_color.dart';
import 'package:eclife/common/paypal_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// WebView 关闭时通过 [Get.back] 交给 `Get.to(...).then`。
class PayPalCheckoutWebResult {
  const PayPalCheckoutWebResult._({
    required this.status,
    this.returnUrl,
  });

  final PayPalWebCheckoutStatus status;

  /// 仅当 [status] 为 [PayPalWebCheckoutStatus.returnedFromPayPal] 时有值：
  /// PayPal 重定向到 return scheme 的完整 URL（query 可能敏感，勿对外打印）。
  final String? returnUrl;

  bool get isReturnedFromPayPal =>
      status == PayPalWebCheckoutStatus.returnedFromPayPal;

  bool get isUserCancelled => status == PayPalWebCheckoutStatus.userCancelled;

  factory PayPalCheckoutWebResult.returnedFromPayPal(String returnUrl) {
    return PayPalCheckoutWebResult._(
      status: PayPalWebCheckoutStatus.returnedFromPayPal,
      returnUrl: returnUrl,
    );
  }

  factory PayPalCheckoutWebResult.userCancelled() {
    return const PayPalCheckoutWebResult._(
      status: PayPalWebCheckoutStatus.userCancelled,
      returnUrl: null,
    );
  }
}

enum PayPalWebCheckoutStatus {
  /// 拦截到 PayPal 跳回 App 的 return URL（授权结果以后端 capture / Webhook 为准）。
  returnedFromPayPal,

  /// 用户点返回或系统返回，未完成 return 跳转。
  userCancelled,
}

bool _isPayPalHttpsHost(String host) {
  final h = host.toLowerCase();
  return h == 'www.paypal.com' ||
      h == 'www.sandbox.paypal.com' ||
      h == 'paypal.com' ||
      h.endsWith('.paypal.com');
}

/// 使用后端返回的 `approveUrl` 在应用内打开 PayPal 收银台（与 Orders v2 服务端建单一致）。
///
/// 当用户被重定向到 [PayPalService.payPalReturnUrl] 时自动关闭页面（需在 PayPal 应用配置中填写相同 Return URL）。
class PayPalCheckoutWebPage extends StatefulWidget {
  final String initialUrl;

  const PayPalCheckoutWebPage({
    super.key,
    required this.initialUrl,
  });

  /// 仅允许加载已知 PayPal 域名，防止被注入任意链接。
  static bool isTrustedApproveUrl(String url) {
    final u = Uri.tryParse(url.trim());
    if (u == null || u.scheme != 'https') return false;
    return _isPayPalHttpsHost(u.host);
  }

  @override
  State<PayPalCheckoutWebPage> createState() => _PayPalCheckoutWebPageState();
}

class _PayPalCheckoutWebPageState extends State<PayPalCheckoutWebPage> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _finished = false;

  void _popWithResult(PayPalCheckoutWebResult result) {
    if (!mounted || _finished) return;
    _finished = true;
    Get.back(result: result);
  }

  Uri? _returnUri() {
    return Uri.tryParse(PayPalService.payPalReturnUrl);
  }

  bool _isAppReturnDeepLink(Uri uri) {
    final r = _returnUri();
    if (r == null) return false;
    return uri.scheme == r.scheme && uri.host == r.host;
  }

  @override
  void initState() {
    super.initState();
    final initial = Uri.tryParse(widget.initialUrl);
    debugPrint(
      'checkout/paypal WebView: load host=${initial?.host} '
      'scheme=${initial?.scheme}',
    );
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            final uri = Uri.tryParse(request.url);
            if (uri == null) {
              debugPrint('checkout/paypal WebView: block (unparseable url)');
              return NavigationDecision.prevent;
            }
            if (_isAppReturnDeepLink(uri)) {
              debugPrint(
                'checkout/paypal WebView: app return deep link → pop '
                '(scheme=${uri.scheme} host=${uri.host})',
              );
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  _popWithResult(
                    PayPalCheckoutWebResult.returnedFromPayPal(
                      request.url,
                    ),
                  );
                }
              });
              return NavigationDecision.prevent;
            }
            if (uri.scheme == 'https' || uri.scheme == 'http') {
              if (_isPayPalHttpsHost(uri.host)) {
                debugPrint('checkout/paypal WebView: navigate ${uri.host}');
                return NavigationDecision.navigate;
              }
              debugPrint(
                'checkout/paypal WebView: block non-PayPal https host=${uri.host}',
              );
              return NavigationDecision.prevent;
            }
            debugPrint(
              'checkout/paypal WebView: block scheme=${uri.scheme}',
            );
            return NavigationDecision.prevent;
          },
          onPageStarted: (String url) {
            final u = Uri.tryParse(url);
            debugPrint('checkout/paypal WebView: pageStarted ${u?.host}');
            setState(() => _isLoading = true);
          },
          onPageFinished: (String url) {
            final u = Uri.tryParse(url);
            debugPrint('checkout/paypal WebView: pageFinished ${u?.host}');
            setState(() => _isLoading = false);
          },
          onWebResourceError: (error) {
            debugPrint('checkout/paypal WebView: resourceError $error');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.initialUrl));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _popWithResult(PayPalCheckoutWebResult.userCancelled());
      },
      child: Scaffold(
        backgroundColor: AppColor.pageBackground,
        appBar: AppBar(
          backgroundColor: AppColor.surface,
          foregroundColor: AppColor.textPrimary,
          title: const Text('PayPal'),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
