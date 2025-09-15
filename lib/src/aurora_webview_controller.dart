// SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC <community@omp.ru>
// SPDX-FileCopyrightText: Copyright 2023 ACCESS CO., LTD. All rights reserved.
// SPDX-License-Identifier: BSD-3-Clause

import 'dart:async';
import 'dart:developer' show log;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'aurora_navigation_delegate.dart';
import 'aurora_webview_plugin.dart';
import 'instance_manager.dart';
import 'javascript_result.dart';

/// To operate in the int32 range for CefProcessMessage to carry int on the C++ side.
typedef _JsRunId = int;

abstract class WebViewAuroraCallbacksHandler {
  void onShowKeyboard();
  void onHideKeyboard();
}

class AuroraWebViewController extends PlatformWebViewController {
  AuroraWebViewController(super.params)
      : super.implementation() {
    init();
  }

  static const kTextureUninitialized = 0;

  static final InstanceManager instanceManager = InstanceManager.instance;
  AuroraNavigationDelegate? navigationDelegate;
  WebViewAuroraCallbacksHandler? auroraCallbacksHandler;
  late final PlatformWebViewControllerCreationParams creationParams;

  JavaScriptMode? _javaScriptMode;
  String? _userAgent; 

  /// Completers to wait for javascript execution to complete.
  static final _jsCompleters = <_JsRunId, Completer<JavaScriptResult>>{};

  /// JS execution ID, rotates from 0 to int32 max
  static _JsRunId _nextJsRunId = 0;
  final int _kInt32Max = (1 << 31) - 1; // 2147483647

  int get webviewId => instanceManager.getInstanceId(this);

  final ValueNotifier<int> textureId = ValueNotifier(kTextureUninitialized);

  void init() => AuroraWebViewPlugin.instance.createBrowser(webviewId).then(
    (id) => textureId.value = id ?? kTextureUninitialized
  );

  void setAuroraCallbacksHandler(WebViewAuroraCallbacksHandler handler) =>
    auroraCallbacksHandler = handler;

  /// Close the browser
  Future<void> dispose() {
    int? id = instanceManager.removeInstance(this);
    return id != null ? AuroraWebViewPlugin.instance.disposeBrowser(id) : Future.value(null);
  }

  /// Send a touch event to the browser.
  Future<void> sendTouchEvent(TouchEventType type, int pointer, double x, double y) =>
    AuroraWebViewPlugin.instance.sendTouchEvent(webviewId, type, pointer, x, y);

  /// Send a Key event to the browser.
  Future<void> sendKey(KeyEventType type, int modifiers, int windowsKeyCode, int nativeKeyCode, int character) =>
    AuroraWebViewPlugin.instance.sendKey(webviewId, type, modifiers, windowsKeyCode, nativeKeyCode, character);

  /// Request a browser resolution change.
  Future<void> resize(int width, int height) => AuroraWebViewPlugin.instance.resize(webviewId, width, height);

  void onJavaScriptResult(
    int jsRunId,
    bool wasExecuted,
    bool isException,
    String result,
    bool isUndefined,
  ) {
    if (_jsCompleters[jsRunId] != null) {
      _jsCompleters[jsRunId]!.complete(JavaScriptResult(
          wasExecuted: wasExecuted, isException: isException, result: result, isUndefined: isUndefined));
      _jsCompleters.remove(jsRunId);
    } else {
      debugPrint('The js completer for jsRunId=$jsRunId does not exist');
    }
  }

  /// See [WebViewController.loadFile](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebViewController/loadFile.html)
  /// or [PlatformWebViewController.loadFile].
  @override
  Future<void> loadFile(String absoluteFilePath) =>
    AuroraWebViewPlugin.instance.loadFile(
      webviewId,
      absoluteFilePath.startsWith('file://') ? absoluteFilePath : 'file://$absoluteFilePath',
    );

  /// See [WebViewController.loadFlutterAsset](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebViewController/loadFlutterAsset.html)
  /// or [PlatformWebViewController.loadFlutterAsset].
  @override
  Future<void> loadFlutterAsset(String key) =>
      AuroraWebViewPlugin.instance.loadFlutterAsset(
        webviewId,
        "file://${p.dirname(Platform.resolvedExecutable)}/data/flutter_assets/$key",
      );

  /// See [WebViewController.loadHtmlString](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebViewController/loadHtmlString.html)
  /// or [PlatformWebViewController.loadHtmlString].
  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) =>
      AuroraWebViewPlugin.instance.loadHtmlString(webviewId, html);

  /// See [WebViewController.loadUrl](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebViewController/loadUrl.html)
  /// or [PlatformWebViewController.loadUrl].
  ///
  /// ## Limitations on Aurora
  ///
  /// Requests with [headers] cannot be made for an origin different from the
  /// current page. You must first navigate to the request origin (scheme + domain)
  /// using some other mechanism ([loadUrl] without headers, link click, etc).
  ///
  /// This is due to CEF (the underlying browser) limitations.
  ///
  /// [loadUrl] calls CefFrame::LoadURL or CefFrame::LoadRequest on the native side.
  /// CefFrame::LoadURL is used when no header is specified, and CefFrame::LoadRequest
  /// is used when a header is specified. However, the LoadRequest method will fail
  /// the LoadRequest method will fail with a "bad IPC message" error unless you
  /// first navigate to the request origin.
  ///
  /// For more detail:
  /// https://bitbucket.org/chromiumembedded/cef/wiki/GeneralUsage#markdown-header-custom-requests
  ///
  /// ## Known bug
  ///
  /// The timing of when Future is resolved is different from that expected on
  /// Android/iOS (see the integration test).
  /// When [loadUrl] is resolved, the new URL is expected to be available in
  /// [currentUrl], but the current implementation does not do so.
  ///
  /// TODO(Ino): Fix [loadUrl] so that the expected URL is available in [currentUrl].
  Future<void> loadUrl(String url, Map<String, String>? headers) =>
    headers == null || headers.isEmpty
      ? AuroraWebViewPlugin.instance.loadUrl(webviewId, url)
      : loadRequest(LoadRequestParams(
          uri: Uri.parse(url),
          method: LoadRequestMethod.get,
          headers: headers,
        ));

  /// See [WebViewController.loadRequest](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebViewController/loadRequest.html)
  /// or [PlatformWebViewController.loadRequest].
  ///
  /// ## Limitations on Aurora
  ///
  /// There is no possibility to specify request type, headers and body,
  /// since AuroraWebView library does not support it.
  @override
  Future<void> loadRequest(LoadRequestParams request) =>
    AuroraWebViewPlugin.instance.loadRequest(
      webviewId,
      request.uri.toString(),
      request.method.serialize().toUpperCase(),
      request.headers,
      request.body ?? Uint8List(0),
    );

  @override
  Future<String?> currentUrl() => AuroraWebViewPlugin.instance.currentUrl(webviewId);

  @override
  Future<bool> canGoBack() => AuroraWebViewPlugin.instance.canGoBack(webviewId);

  @override
  Future<bool> canGoForward() => AuroraWebViewPlugin.instance.canGoForward(webviewId);

  @override
  Future<void> goBack() => AuroraWebViewPlugin.instance.goBack(webviewId);

  @override
  Future<void> goForward() => AuroraWebViewPlugin.instance.goForward(webviewId);

  @override
  Future<void> reload() => AuroraWebViewPlugin.instance.reload(webviewId);

  @override
  Future<void> runJavaScript(String javaScript) => _runJavascriptInternal(webviewId, javaScript);

  /// See [WebViewController.runJavascriptReturningResult](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebViewController/runJavascriptReturningResult.html)
  /// or [PlatformWebViewController.runJavaScriptReturningResult].
  ///
  /// On Aurora, returns the evaluation result as a JSON formatted string.
  @override
  Future<Object> runJavaScriptReturningResult(String javascript) async {
    JavaScriptResult jsResult = await _runJavascriptInternal(webviewId, javascript);
    if (!jsResult.wasExecuted) {
      throw "javascript was not executed for some reason";
    }
    if (jsResult.isException) {
      throw jsResult.result; // js error string
    }
    if (jsResult.isUndefined) {
      return "undefined";
    }
    return jsResult.result;
  }

  /// Calls the native runJavascript method and waits for the result. The result
  /// comes ascynhronously to [onMethodCall] with a `javascriptResult` method call
  /// from the native side on the method channel.
  Future<JavaScriptResult> _runJavascriptInternal(int webviewId, String javascript) async {
    final completer = Completer<JavaScriptResult>();

    // limit to the range 0 to int32 max
    _nextJsRunId = _nextJsRunId < _kInt32Max ? _nextJsRunId + 1 : 0;

    final _JsRunId jsRunId = _nextJsRunId;
    debugPrint('_runJavascriptInternal: waiting for complete: jsRunId: $jsRunId');

    // Save the completer and wait until it is completed.
    //
    // The completer is completed when the `javascriptResult` method is called back
    // from the native side on the method channel.
    _jsCompleters[jsRunId] = completer;
    await AuroraWebViewPlugin.instance.requestRunJavaScript(webviewId, jsRunId, javascript);

    JavaScriptResult jsResult = await completer.future;
    debugPrint('_runJavascriptInternal: completed: jsRunId: $jsRunId');
    return jsResult;
  }

  @override
  Future<String?> getTitle() => AuroraWebViewPlugin.instance.getTitle(webviewId);

  @override
  Future<void> setPlatformNavigationDelegate(PlatformNavigationDelegate handler) async {
    if (handler is! AuroraNavigationDelegate) {
      return Future.error('Expected AuroraNavigationDelegate but got ${handler.runtimeType} instead.');
    }
    navigationDelegate = handler;
  }

  @override
  Future<String?> getUserAgent() async => _userAgent;

  @override
  Future<void> setJavaScriptMode(JavaScriptMode? javaScriptMode) async => _javaScriptMode = javaScriptMode;

  @override
  Future<void> setUserAgent(String? userAgent) async => _userAgent = userAgent;

  /// See [WebViewController.scrollTo](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebViewController/scrollTo.html)
  /// or [PlatformWebViewController.scrollTo] for the original descriptions.
  @override
  Future<void> scrollTo(int x, int y) {
    log('WebView scrollTo is not implemented on the current platform');
    return Future.value(null);
  }

  /// See [WebViewController.clearCache](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebViewController/clearCache.html)
  /// or [PlatformWebViewController.clearCache] for the original descriptions.
  @override
  Future<void> clearCache() => AuroraWebViewPlugin.instance.clearCache();

  /// See [WebViewController.scrollBy](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebViewController/scrollBy.html)
  /// or [PlatformWebViewController.scrollBy] for the original descriptions.
  ///
  /// TODO(Ino): implement [scrollBy]
  @override
  Future<void> scrollBy(int x, int y) {
    log('WebView scrollBy is not implemented on the current platform');
    return Future.value(null);
  }

  /// See [WebViewController.getScrollY](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebViewController/getScrollY.html)
  /// or [PlatformWebViewController.getScrollPosition] for the original descriptions.
  ///
  /// TODO(Ino): implement [getScrollPosition]
  @override
  Future<Offset> getScrollPosition() {
    log('WebView getScrollPosition is not implemented on the current platform');
    return Future.value(Offset.zero);
  }


  /// See [PlatformWebViewController.clearLocalStorage] for the original
  /// description.
  ///
  /// TODO(Ino): implement [clearLocalStorage]
  @override
  Future<void> clearLocalStorage() {
    // TODO: implement clearLocalStorage
    log('WebView clearLocalStorage is not implemented on the current platform');
    return Future.value(null);
  }


  /// See [PlatformWebViewController.enableZoom] for the original
  /// description.
  ///
  /// TODO(Ino): implement [enableZoom]
  @override
  Future<void> enableZoom(bool enabled) {
    // TODO: implement enableZoom
    log('WebView enableZoom is not implemented on the current platform');
    return Future.value(null);
  }


  /// See [PlatformWebViewController.addJavaScriptChannel] for the original
  /// description.
  ///
  /// TODO(Ino): implement [addJavaScriptChannel]
  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams javaScriptChannelParams) async {
    log('WebView addJavascriptChannels is not implemented on the current platform');
    return Future.value(null);
  }


  /// See [PlatformWebViewController.removeJavaScriptChannel] for the original
  /// description.
  ///
  /// TODO(Ino): implement [removeJavaScriptChannel]
  @override
  Future<void> removeJavaScriptChannel(String javascriptChannelName) {
    log('WebView removeJavaScriptChannel is not implemented on the current platform');
    return Future.value(null);
  }


  /// See [PlatformWebViewController.setBackgroundColor] for the original
  /// description.
  ///
  /// TODO(Ino): implement [setBackgroundColor]
  @override
  Future<void> setBackgroundColor(Color color) {
    log('WebView setBackgroundColor is not implemented on the current platform');
    return Future.value(null);
  }


  /// See [PlatformWebViewController.setBackgroundColor] for the original
  /// description.
  ///
  /// TODO(Ino): implement [setBackgroundColor]
  @override
  Future<void> setOnConsoleMessage(void Function(JavaScriptConsoleMessage consoleMessage) onConsoleMessage) {
    log('WebView setBackgroundColor is not implemented on the current platform');
    return Future.value(null);
  }


  /// See [PlatformWebViewController.setOnJavaScriptAlertDialog] for the original
  /// description.
  ///
  /// TODO(Ino): implement [setOnJavaScriptAlertDialog]
  @override
  Future<void> setOnJavaScriptAlertDialog(
      Future<void> Function(JavaScriptAlertDialogRequest request) onJavaScriptAlertDialog) {
    log('WebView setOnJavaScriptAlertDialog is not implemented on the current platform');
    return Future.value(null);
  }


  /// See [PlatformWebViewController.setOnJavaScriptConfirmDialog] for the original
  /// description.
  ///
  /// TODO(Ino): implement [setOnJavaScriptConfirmDialog]
  @override
  Future<void> setOnJavaScriptConfirmDialog(
      Future<bool> Function(JavaScriptConfirmDialogRequest request) onJavaScriptConfirmDialog) {
    log('WebView setOnJavaScriptConfirmDialog is not implemented on the current platform');
    return Future.value(null);
  }


  /// See [PlatformWebViewController.setOnJavaScriptTextInputDialog] for the original
  /// description.
  ///
  /// TODO(Ino): implement [setOnJavaScriptTextInputDialog]
  @override
  Future<void> setOnJavaScriptTextInputDialog(
      Future<String> Function(JavaScriptTextInputDialogRequest request) onJavaScriptTextInputDialog) {
    log('WebView setOnJavaScriptTextInputDialog is not implemented on the current platform');
    return Future.value(null);
  }


  /// See [PlatformWebViewController.setOnPlatformPermissionRequest] for the original
  /// description.
  ///
  /// TODO(Ino): implement [setOnPlatformPermissionRequest]
  @override
  Future<void> setOnPlatformPermissionRequest(
      void Function(PlatformWebViewPermissionRequest request) onPermissionRequest) {
    log('WebView setOnPlatformPermissionRequest is not implemented on the current platform');
    return Future.value(null);
  }


  /// See [PlatformWebViewController.setOnScrollPositionChange] for the original
  /// description.
  ///
  /// TODO(Ino): implement [setOnScrollPositionChange]
  @override
  Future<void> setOnScrollPositionChange(
      void Function(ScrollPositionChange scrollPositionChange)? onScrollPositionChange) {
    log('WebView setOnScrollPositionChange is not implemented on the current platform');
    return Future.value(null);
  }
}
