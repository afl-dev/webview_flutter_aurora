import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

class AuroraNavigationDelegateCreationParams extends PlatformNavigationDelegateCreationParams {
  const AuroraNavigationDelegateCreationParams(PlatformNavigationDelegateCreationParams params);
}

class AuroraNavigationDelegate extends PlatformNavigationDelegate {
  AuroraNavigationDelegate(PlatformNavigationDelegateCreationParams params) : super.implementation(params);

  @override
  Future<void> setOnHttpAuthRequest(HttpAuthRequestCallback onHttpAuthRequest) async {
    onHttpAuthRequest = onHttpAuthRequest;
  }

  @override
  Future<void> setOnHttpError(HttpResponseErrorCallback onHttpError) async {
    onHttpError = onHttpError;
  }

  @override
  Future<void> setOnNavigationRequest(NavigationRequestCallback onNavigationRequest) async {
    onNavigationRequest = onNavigationRequest;
  }

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {
    onPageFinished = onPageFinished;
  }

  @override
  Future<void> setOnPageStarted(PageEventCallback onPageStarted) async {
    onPageStarted = onPageStarted;
  }

  @override
  Future<void> setOnProgress(ProgressCallback onProgress) async {
    onProgress = onProgress;
  }

  @override
  Future<void> setOnUrlChange(UrlChangeCallback onUrlChange) async {
    onUrlChange = onUrlChange;
  }

  @override
  Future<void> setOnWebResourceError(WebResourceErrorCallback onWebResourceError) async {
    onWebResourceError = onWebResourceError;
  }

  PageEventCallback? onPageFinished;
  PageEventCallback? onPageStarted;
  HttpResponseErrorCallback? onHttpError;
  ProgressCallback? onProgress;
  WebResourceErrorCallback? onWebResourceError;
  NavigationRequestCallback? onNavigationRequest;
  UrlChangeCallback? onUrlChange;
  HttpAuthRequestCallback? onHttpAuthRequest;
}
