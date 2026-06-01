/// Resolves CDN/OSS image URLs to hosts that are reachable in the current environment.
class AppImageUrl {
  AppImageUrl._();

  /// US-west bucket host that often fails TLS handshake from CN networks.
  static const String legacyUsOssHost = 'eclife1.oss-us-west-1.aliyuncs.com';

  /// Dev/staging US-west bucket — same TLS issue as [legacyUsOssHost].
  static const String legacyUsOssDevHost =
      'eclife1dev.oss-us-west-1.aliyuncs.com';

  /// Test/staging bucket used by order APIs in the current backend.
  static const String preferredCnOssHost =
      'ubaytest.oss-cn-hangzhou.aliyuncs.com';

  static const Map<String, String> _hostReplacements = {
    legacyUsOssHost: preferredCnOssHost,
    legacyUsOssDevHost: preferredCnOssHost,
  };

  /// 论坛头像、帖子图等：保持接口返回的 OSS 域名，不做桶域名替换。
  /// （替换到杭州测试桶后对象往往不存在，会导致大量 404。）
  static String networkUrl(String? raw) => raw?.trim() ?? '';

  static String resolve(String? raw) {
    final url = raw?.trim() ?? '';
    if (url.isEmpty) {
      return '';
    }
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) {
      return url;
    }
    final replacement = _hostReplacements[uri.host.toLowerCase()];
    if (replacement == null) {
      return url;
    }
    return uri.replace(host: replacement).toString();
  }

  static List<String> resolveAll(Iterable<String?> urls) {
    final resolved = <String>[];
    for (final url in urls) {
      final normalized = resolve(url);
      if (normalized.isNotEmpty && !resolved.contains(normalized)) {
        resolved.add(normalized);
      }
    }
    return resolved;
  }

  /// Order notification cards should only use product preview images.
  static bool isOrderProductPreviewUrl(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) {
      return false;
    }
    if (usesLegacyUsOssHost(text)) {
      return false;
    }
    final resolved = resolve(text);
    if (resolved.isEmpty) {
      return false;
    }
    final lower = resolved.toLowerCase();
    if (lower.contains('/avatar_') || lower.contains('/avatar/')) {
      return false;
    }
    return true;
  }

  static List<String> resolveOrderProductPreviewUrls(Iterable<String?> urls) {
    final resolved = <String>[];
    for (final url in urls) {
      if (!isOrderProductPreviewUrl(url)) {
        continue;
      }
      final normalized = resolve(url);
      if (normalized.isNotEmpty && !resolved.contains(normalized)) {
        resolved.add(normalized);
      }
    }
    return resolved;
  }

  static bool usesLegacyUsOssHost(String? raw) {
    final url = raw?.trim() ?? '';
    if (url.isEmpty) {
      return false;
    }
    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    return host == legacyUsOssHost || host == legacyUsOssDevHost;
  }
}
