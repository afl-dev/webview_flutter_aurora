// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import '../webview_flutter_aurora.dart';

/// Implementation of [WebViewPlatform] using the WebKit API.
class AuroraWebViewPlatform extends WebViewPlatform {
  /// Registers this class as the default instance of [WebViewPlatform].
  static void registerWith() {
    WebViewPlatform.instance = AuroraWebViewPlatform();
  }

  @override
  AuroraWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return AuroraWebViewController(params);
  }

  @override
  AuroraNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) {
    return AuroraNavigationDelegate(params);
  }

  @override
  AuroraWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    return AuroraWebViewWidget(params);
  }

  @override
  AuroraWebViewCookieManager createPlatformCookieManager(
    PlatformWebViewCookieManagerCreationParams params,
  ) {
    return AuroraWebViewCookieManager(params);
  }
}
