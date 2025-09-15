import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'aurora_webview_plugin.dart';

class AuroraWebViewCookieManagerCreationParams
    extends PlatformWebViewCookieManagerCreationParams {
  const AuroraWebViewCookieManagerCreationParams() : super();
}

/// Handles all cookie operations for the current platform.
class AuroraWebViewCookieManager extends PlatformWebViewCookieManager {
  AuroraWebViewCookieManager(super.params) : super.implementation();

  @override
  Future<bool> clearCookies() => AuroraWebViewPlugin.instance.clearCookies();

  @override
  Future<void> setCookie(WebViewCookie cookie) {
    if (!_isValidPath(cookie.path)) {
      throw ArgumentError(
          'The path property for the provided cookie was not given a legal value.');
    }
    return AuroraWebViewPlugin.instance
        .setCookie(cookie.domain, cookie.path, cookie.name, cookie.value);
  }

  static bool _isValidPath(String path) {
    // Permitted ranges based on RFC6265bis: https://datatracker.ietf.org/doc/html/draft-ietf-httpbis-rfc6265bis-02#section-4.1.1
    for (final int char in path.codeUnits) {
      if ((char < 0x20 || char > 0x3A) && (char < 0x3C || char > 0x7E)) {
        return false;
      }
    }
    return true;
  }
}
