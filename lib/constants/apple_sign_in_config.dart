/// Android / Web 走 OAuth 时必填；与 Apple Developer → Services ID、Return URLs 一致。
///
/// 推荐通过构建注入，避免把生产 Service ID 写死在仓库：
/// `flutter run --dart-define=APPLE_SERVICE_ID=com.example.siwa --dart-define=APPLE_REDIRECT_URI=https://api.example.com/openApi/app/consumer/auth/apple/callback`
class AppleSignInConfig {
  AppleSignInConfig._();

  static const String serviceId = String.fromEnvironment('APPLE_SERVICE_ID');
  static const String redirectUri = String.fromEnvironment('APPLE_REDIRECT_URI');

  static bool get isWebAuthConfigured =>
      serviceId.isNotEmpty && redirectUri.isNotEmpty;
}
