// SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC <community@omp.ru>
// SPDX-FileCopyrightText: Copyright 2023 ACCESS CO., LTD. All rights reserved.
// SPDX-License-Identifier: BSD-3-Clause

import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:webview_flutter_aurora/src/aurora_webview_controller.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

// Platform plugin keys channels
const channelMethods = "webview_flutter_aurora";

// Platform channel plugin methods
enum Methods {
  createBrowser,
  disposeBrowser,
  resize,
  setCookie,
  clearCookies,
  clearCache,
  sendTouchEvent,
  sendKey,
  loadUrl,
  loadHTML,
  loadRequest,
  currentUrl,
  canGoBack,
  canGoForward,
  goBack,
  goForward,
  reload,
  requestRunJavascript,
  getTitle,
  setUrl,
}

// Handlers for methods invoked by platform
enum Handlers {
  javascriptChannelMessage,
  navigationRequest,
  javascriptResult,
  onPageFinished,
  onProgress,
  onPageStarted,
  onWebResourceError,
  onShowKeyboard,
  onHideKeyboard,
}

enum TouchEventType { press, move, release, canceled }

enum KeyEventType { down, char, up }

class AuroraWebViewPlugin extends PlatformInterface {
  static final Object _token = Object();

  static AuroraWebViewPlugin get instance => _instance;

  static AuroraWebViewPlugin _instance = AuroraWebViewPlugin();

  final MethodChannel _channel = const MethodChannel(channelMethods);

  AuroraWebViewPlugin() : super(token: _token) {
    _channel.setMethodCallHandler(_onMethodCall);
  }

  static set instance(AuroraWebViewPlugin instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<bool?> _onMethodCall(MethodCall call) async {
    if (call.method == Handlers.javascriptChannelMessage.name) {
      log('javascriptChannelMessage is not implemented');
      return null;
    }

    int webviewId = call.arguments['webviewId'] as int;
    final controller = AuroraWebViewController.instanceManager
        .getInstance(webviewId) as AuroraWebViewController?;
    if (controller == null) {
      throw 'WebView with webviewId=$webviewId is not found';
    }

    if (call.method == Handlers.navigationRequest.name) {
      final NavigationRequest request = NavigationRequest(
        url: call.arguments['url'] as String,
        isMainFrame: call.arguments['isForMainFrame'] as bool,
      );
      final NavigationDecision? result = await controller
          .navigationDelegate?.onNavigationRequest
          ?.call(request);
      return result == NavigationDecision.navigate;
    }
    if (call.method == Handlers.javascriptResult.name) {
      controller.onJavaScriptResult(
        call.arguments['jsRunId'] as int,
        call.arguments['wasExecuted'] as bool,
        call.arguments['isException'] as bool,
        call.arguments['result'] as String,
        call.arguments['isUndefined'] as bool,
      );

      return true;
    }
    if (call.method == Handlers.onPageFinished.name) {
      controller.navigationDelegate?.onPageFinished
          ?.call(call.arguments['url'] as String);
      return null;
    }
    if (call.method == Handlers.onProgress.name) {
      controller.navigationDelegate?.onProgress
          ?.call(call.arguments['progress'] as int);
      return null;
    }
    if (call.method == Handlers.onPageStarted.name) {
      controller.navigationDelegate?.onPageStarted
          ?.call(call.arguments['url'] as String);
      return null;
    }
    if (call.method == Handlers.onWebResourceError.name) {
      controller.navigationDelegate?.onWebResourceError?.call(
        WebResourceError(
          errorCode: call.arguments['errorCode'] as int,
          description: call.arguments['description'] as String,
          url: call.arguments['failingUrl'] as String?,
          // TODO(Ino): support domain
          errorType: call.arguments['errorType'] == null
              ? null
              : WebResourceErrorType.values.firstWhere(
                  (WebResourceErrorType type) {
                    return type.toString() ==
                        '$WebResourceErrorType.${call.arguments['errorType']}';
                  },
                ),
        ),
      );
      return null;
    }
    if (call.method == Handlers.onShowKeyboard.name) {
      controller.auroraCallbacksHandler?.onShowKeyboard();
      return null;
    }
    if (call.method == Handlers.onHideKeyboard.name) {
      controller.auroraCallbacksHandler?.onHideKeyboard();
      return null;
    }

    throw MissingPluginException(
        '${call.method} was invoked but has no handler');
  }

  Future<int?> createBrowser(int webviewId) => _channel.invokeMethod(
      Methods.createBrowser.name, <String, dynamic>{'webviewId': webviewId});

  Future<void> disposeBrowser(int webviewId) =>
      _channel.invokeMethod(Methods.disposeBrowser.name, <String, dynamic>{
        'webviewId': webviewId,
      });

  /// Send a touch event to the browser.
  Future<void> sendTouchEvent(int webviewId, TouchEventType type, int pointer,
          double x, double y) =>
      _channel.invokeMethod(Methods.sendTouchEvent.name, <String, dynamic>{
        'webviewId': webviewId,
        'type': type.name,
        'pointer': pointer,
        'x': x,
        'y': y,
      });

  Future<void> sendKey(int webviewId, KeyEventType type, int modifiers,
          int windowsKeyCode, int nativeKeyCode, int character) =>
      _channel.invokeMethod(Methods.sendKey.name, <String, dynamic>{
        'webviewId': webviewId,
        'type': type.name,
        'modifiers': modifiers,
        'windowsKeyCode': windowsKeyCode,
        'nativeKeyCode': nativeKeyCode,
        'character': character,
      });

  Future<void> resize(int webviewId, int width, int height) =>
      _channel.invokeMethod(Methods.resize.name, <String, dynamic>{
        'webviewId': webviewId,
        'width': width,
        'height': height,
      });

  Future<void> loadFile(int webviewId, String url) =>
      _channel.invokeMethod(Methods.loadUrl.name, <String, dynamic>{
        'webviewId': webviewId,
        'url': url,
      });

  Future<void> loadFlutterAsset(int webviewId, String url) =>
      _channel.invokeMethod(Methods.loadUrl.name, <String, dynamic>{
        'webviewId': webviewId,
        'url': url,
      });

  Future<void> loadHtmlString(int webviewId, String html, [String? baseUrl]) =>
      _channel.invokeMethod(Methods.loadHTML.name, <String, dynamic>{
        'webviewId': webviewId,
        'html': html,
      });

  Future<void> loadUrl(int webviewId, String url) =>
      _channel.invokeMethod(Methods.loadUrl.name, <String, dynamic>{
        'webviewId': webviewId,
        'url': url,
      });

  Future<void> loadRequest(int webviewId, String url, String method,
          Map<String, String> headers, Uint8List body) =>
      _channel.invokeMethod(Methods.loadRequest.name, <String, dynamic>{
        'webviewId': webviewId,
        'url': url,
        'method': method,
        'headers': headers,
        'body': body,
      });

  Future<String?> currentUrl(int webviewId) =>
      _channel.invokeMethod(Methods.currentUrl.name, <String, dynamic>{
        'webviewId': webviewId,
      });

  Future<bool> canGoBack(int webviewId) async {
    bool? result =
        await _channel.invokeMethod(Methods.canGoBack.name, <String, dynamic>{
      'webviewId': webviewId,
    });
    return result!;
  }

  Future<bool> canGoForward(int webviewId) async {
    bool? result = await _channel
        .invokeMethod(Methods.canGoForward.name, <String, dynamic>{
      'webviewId': webviewId,
    });
    return result!;
  }

  Future<void> goBack(int webviewId) => _channel.invokeMethod(
      Methods.goBack.name, <String, dynamic>{'webviewId': webviewId});

  Future<void> goForward(int webviewId) => _channel.invokeMethod(
      Methods.goForward.name, <String, dynamic>{'webviewId': webviewId});

  Future<void> reload(int webviewId) => _channel.invokeMethod(
      Methods.reload.name, <String, dynamic>{'webviewId': webviewId});

  Future<void> requestRunJavaScript(int webviewId, int jsRunId, String js) =>
      _channel
          .invokeMethod(Methods.requestRunJavascript.name, <String, dynamic>{
        'webviewId': webviewId,
        'jsRunId': jsRunId,
        'javascript': js,
      });

  Future<String?> getTitle(int webviewId) => _channel.invokeMethod(
      Methods.getTitle.name, <String, dynamic>{'webviewId': webviewId});

  Future<void> clearCache() => _channel.invokeMethod(Methods.clearCache.name);

  Future<bool> clearCookies() async {
    bool? result = await _channel.invokeMethod<bool>(Methods.clearCookies.name);
    return result ?? false;
  }

  Future<void> setCookie(
          String domain, String path, String name, String value) =>
      _channel.invokeMethod<void>(Methods.setCookie.name, <String, dynamic>{
        'domain': domain,
        'path': path,
        'name': name,
        'value': value,
      });
}
