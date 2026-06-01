import 'dart:math';

import 'package:eclife/constants/apple_sign_in_config.dart';
import 'package:flutter/foundation.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// 向 Apple 取凭证，供后端校验。
class AppleSignInTokens {
  const AppleSignInTokens({
    required this.identityToken,
    this.authorizationCode,
  });

  final String identityToken;
  final String? authorizationCode;
}

class AppleSignInService {
  AppleSignInService._();

  static const String _tag = '[AppleSignIn]';

  static bool get _needsWebOAuth {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android;
  }

  static WebAuthenticationOptions? _webOptions() {
    if (!AppleSignInConfig.isWebAuthConfigured) return null;
    return WebAuthenticationOptions(
      clientId: AppleSignInConfig.serviceId,
      redirectUri: Uri.parse(AppleSignInConfig.redirectUri),
    );
  }

  /// 成功返回 token；用户取消返回 `null`；配置缺失 / 不可用 / 其它错误会 toast 并返回 `null`。
  static Future<AppleSignInTokens?> requestTokens() async {
    debugPrint(
      '$_tag start web=$kIsWeb platform=$defaultTargetPlatform '
      'webOAuth=$_needsWebOAuth webConfigured=${AppleSignInConfig.isWebAuthConfigured}',
    );

    if (_needsWebOAuth && !AppleSignInConfig.isWebAuthConfigured) {
      debugPrint(
        '$_tag missing dart-define: APPLE_SERVICE_ID / APPLE_REDIRECT_URI',
      );
      Fluttertoast.showToast(
        msg: 'Apple Sign In is not configured for this platform',
      );
      return null;
    }

    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      try {
        final available = await SignInWithApple.isAvailable();
        if (!available) {
          debugPrint('$_tag SignInWithApple.isAvailable -> false');
          Fluttertoast.showToast(msg: 'Apple Sign In is not available');
          return null;
        }
      } catch (e, st) {
        debugPrint('$_tag isAvailable failed: $e\n$st');
        Fluttertoast.showToast(msg: 'Apple Sign In is not available');
        return null;
      }
    }

    final nonce = _randomNonce();
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
        webAuthenticationOptions: _webOptions(),
      );

      final token = credential.identityToken;
      if (token == null || token.isEmpty) {
        debugPrint('$_tag identityToken is null or empty');
        Fluttertoast.showToast(msg: 'Apple Sign In failed: no token');
        return null;
      }
      final code = credential.authorizationCode;
      debugPrint(
        '$_tag credential ok user=${credential.userIdentifier} '
        'idTokenLen=${token.length} authCodeLen=${code.length} '
        'emailProvided=${credential.email?.isNotEmpty == true}',
      );
      return AppleSignInTokens(
        identityToken: token,
        authorizationCode: code,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        debugPrint('$_tag user canceled');
        return null;
      }
      debugPrint('$_tag authorization error: ${e.code} ${e.message}');
      Fluttertoast.showToast(
        msg: e.message.isEmpty ? 'Apple Sign In failed' : e.message,
      );
      return null;
    } catch (e, st) {
      debugPrint('$_tag getAppleIDCredential failed: $e\n$st');
      Fluttertoast.showToast(msg: 'Apple Sign In failed');
      return null;
    }
  }

  static String _randomNonce() {
    final r = Random.secure();
    return List.generate(
      32,
      (_) => r.nextInt(256),
    ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
