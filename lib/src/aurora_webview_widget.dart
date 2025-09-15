// SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC <community@omp.ru>
// SPDX-FileCopyrightText: Copyright 2023 ACCESS CO., LTD. All rights reserved.
// SPDX-FileCopyrightText: Copyright 2013 The Flutter Authors. All rights reserved.
// SPDX-License-Identifier: BSD-3-Clause

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_flutter_aurora/webview_flutter_aurora.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'aurora_webview_plugin.dart';
import 'native_key_code.dart';
import 'types/cef_types.dart';
import 'types/keyboard_code_enum.dart';
import 'utils.dart';
import 'windows_key_code.dart';

class AuroraWebViewWidget extends PlatformWebViewWidget {
  AuroraWebViewWidget(super.params)
    : super.implementation();

  @override
  Widget build(BuildContext context) =>
    WebViewAuroraWidget(creationParams: params);
}

class WebViewAuroraWidget extends StatefulWidget {
  const WebViewAuroraWidget({
    super.key,
    required this.creationParams,
    this.onWebViewPlatformCreated,
  });

  /// Initial parameters used to setup the WebView.
  ///
  /// Most of the [WebView](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebView-class.html)'s
  /// properties (e.g. [WebView.initialUrl](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebView/initialUrl.html),
  /// [WebView.userAgent](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebView/userAgent.html))
  /// are passed through to this backing property [WebViewAuroraWidget.creationParams].
  ///
  /// On Aurora, the behavior of some properties of [WebView](https://pub.dev/documentation/webview_flutter/3.0.4/webview_flutter/WebView-class.html)
  /// differ from that on Android/iOS due to limitations of the underlying
  /// browser or we have not yet implemented some features. The support status
  /// of each property is managed in README.md.
  ///
  /// As you can see from the description of [CreationParams], the properties
  /// directly under [CreationParams] are only effective when the
  /// [WebView] is first created, and the properties under
  /// [PlatformWebViewWidgetCreationParams.webSettings] are values that can be dynamically updated by
  /// [PlatformWebViewController.updateSettings]. Note that `userAgent` is
  /// present in both of them.
  final PlatformWebViewWidgetCreationParams creationParams;
  final void Function(PlatformWebViewController)? onWebViewPlatformCreated;

  @override
  State<WebViewAuroraWidget> createState() => _WebViewAuroraWidgetState();
}

class _WebViewAuroraWidgetState extends State<WebViewAuroraWidget>
    implements WebViewAuroraCallbacksHandler, TextInputClient {

  late final AuroraWebViewController _controller;

  TextInputConnection? _textInputConnection;
  final TextEditingValue _textEditingValue = const TextEditingValue(text: "");
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    _controller = widget.creationParams.controller as AuroraWebViewController;
    // Set handler to hide and show keyboard.
    _controller.setAuroraCallbacksHandler(this);

    // Resize the browser when the widget is rendered.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.size == null) {
        debugPrint('context.size is null');
        return;
      }

      debugPrint('Resize(): context.size: ${context.size}');
      _controller.resize(context.size!.width.toInt(), context.size!.height.toInt());
    });
  }

  @override
  void dispose() {
    connectionClosed();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _controller.textureId,
      builder: (context, textureId, _) {
        if (textureId == AuroraWebViewController.kTextureUninitialized) {
          return const SizedBox.expand();
        }

        final Widget texture = Transform.flip(
          flipX: false,
          flipY: true,
          child: Texture(textureId: textureId),
        );

        Widget webviewInputHandler(Widget screen) {
          return Focus(
            focusNode: _focusNode,
            onKeyEvent: _onKeyEvent,
            onFocusChange: _onFocusChange,
            child: Listener(
              onPointerDown: _onPointerDown,
              onPointerMove: _onPointerMove,
              onPointerUp: _onPointerUp,
              onPointerCancel: _onPointerCancel,
              child: screen,
            ),
          );
        }

        bool onSizeChangedLayoutNotification(SizeChangedLayoutNotification notification) {
          if (context.size == null) {
            debugPrint('context.size is null');
            return true;
          }
          debugPrint('resize: ${context.size}');
          _controller.resize(context.size!.width.toInt(), context.size!.height.toInt());
          return true;
        }

        Widget resizeNotifier = NotificationListener<SizeChangedLayoutNotification>(
          onNotification: onSizeChangedLayoutNotification,
          child: SizeChangedLayoutNotifier(child: webviewInputHandler(texture)),
        );

        return resizeNotifier;
      },
    );
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    debugPrint('${event is KeyUpEvent ? '⬆' : event is KeyDownEvent ? '⬇' : 'REPEAT'} KeyEvent: ${event.runtimeType}\n'
        '  LogicalKey: ${event.logicalKey}\n'
        '  PhysicalKey: ${event.physicalKey}');

    int getCharCode(String? character) {
      if (character == null || character.isEmpty) return 0;
      if (character.length == 1) {
        return character[0].codeUnits[0];
      }
      return 0;
    }

    final KeyboardCode windowsKeyCode = getWindowsKeyCodeWithoutLocation(getWindowsKeyCode(event.logicalKey));
    final int nativeKeyCode = getNativeKeyCode(event.physicalKey.usbHidUsage);
    final int modifiers = 0 | (isNumpadKey(event.logicalKey) ? CefEventFlags.EVENTFLAG_IS_KEY_PAD.value : 0);
    final int unmodifiedCharacter = (windowsKeyCode == KeyboardCode.VKEY_RETURN
        ? 0x0d /* '\r' */
        : getCharCode(event.character));

    final bool isShiftDown = modifiers & CefEventFlags.EVENTFLAG_SHIFT_DOWN.value != 0;
    final bool isControlDown = modifiers & CefEventFlags.EVENTFLAG_CONTROL_DOWN.value != 0;
    // If ctrl key is pressed down, then control character shall be input.
    final int character = isControlDown ? getControlCharacter(windowsKeyCode, isShiftDown) : unmodifiedCharacter;

    if (event is KeyDownEvent || event is KeyRepeatEvent) {
      debugPrint('KeyDownEvent: $event');

      _controller.sendKey(KeyEventType.down, modifiers, windowsKeyCode.code, nativeKeyCode, character);

      if (!isControlDown && character != 0) {
        _controller.sendKey(KeyEventType.char, modifiers, windowsKeyCode.code, nativeKeyCode, character);
      }
      return KeyEventResult.handled;
    }

    if (event is KeyUpEvent) {
      debugPrint('KeyUpEvent: $event');
      _controller.sendKey(KeyEventType.up, modifiers, windowsKeyCode.code, nativeKeyCode, character);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  void _onPointerDown(PointerDownEvent event) {
    debugPrint('onPointerDown:\n'
        '  details: ${event.toString()}\n'
        '  pointer: ${event.pointer}');
    _controller.sendTouchEvent(TouchEventType.press, event.pointer, event.localPosition.dx, event.localPosition.dy);
  }

  void _onPointerMove(PointerMoveEvent event) {
    debugPrint('onPointerMove:\n'
        '  details: ${event.toString()}\n'
        '  pointer: ${event.pointer}');
    _controller.sendTouchEvent(TouchEventType.move, event.pointer, event.localPosition.dx, event.localPosition.dy);
  }

  void _onPointerUp(PointerUpEvent event) {
    debugPrint('onPointerUp:\n'
        '  details: ${event.toString()}\n'
        '  pointer: ${event.pointer}');
    _controller.sendTouchEvent(TouchEventType.release, event.pointer, event.localPosition.dx, event.localPosition.dy);
  }

  void _onPointerCancel(PointerCancelEvent event) {
    debugPrint('onPointerCancel:\n'
        '  details: ${event.toString()}\n'
        '  pointer: ${event.pointer}');
    _controller.sendTouchEvent(TouchEventType.canceled, event.pointer, event.localPosition.dx, event.localPosition.dy);
  }

  void _onFocusChange(bool hasFocus) {
    if (hasFocus) {
      _textInputConnection?.close();
      _textInputConnection = TextInput.attach(this, const TextInputConfiguration());
      _textInputConnection?.setEditingState(_textEditingValue);
      _textInputConnection?.show();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        SystemChannels.textInput.invokeMethod('TextInput.show');
      });
    } else {
      _textInputConnection?.close();
      _textInputConnection = null;
      SystemChannels.textInput.invokeMethod('TextInput.hide');
    }
  }

  @override
  void onShowKeyboard() {
    setState(() {
      if (!_focusNode.hasFocus) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void onHideKeyboard() {
    setState(() {
      _focusNode.unfocus();
    });
  }

  @override
  void performAction(TextInputAction action) {
    switch (action) {
      case TextInputAction.none:
      case TextInputAction.unspecified:
      case TextInputAction.done:
      case TextInputAction.go:
      case TextInputAction.search:
      case TextInputAction.send:
      case TextInputAction.continueAction:
      case TextInputAction.join:
      case TextInputAction.route:
      case TextInputAction.emergencyCall:
      case TextInputAction.newline:
        _focusNode.unfocus();
      case TextInputAction.next:
        _focusNode.nextFocus();
      case TextInputAction.previous:
        _focusNode.previousFocus();
    }
  }

  @override
  void connectionClosed() {
    onHideKeyboard();
  }

  @override
  AutofillScope? get currentAutofillScope => throw UnimplementedError();

  @override
  TextEditingValue? get currentTextEditingValue => throw UnimplementedError();

  @override
  void didChangeInputControl(TextInputControl? oldControl, TextInputControl? newControl) {}

  @override
  void insertContent(KeyboardInsertedContent content) {}

  @override
  void insertTextPlaceholder(Size size) {}

  @override
  void performPrivateCommand(String action, Map<String, dynamic> data) {}

  @override
  void performSelector(String selectorName) {}

  @override
  void removeTextPlaceholder() {}

  @override
  void showAutocorrectionPromptRect(int start, int end) {}

  @override
  void showToolbar() {}

  @override
  void updateEditingValue(TextEditingValue value) {}

  @override
  void updateFloatingCursor(RawFloatingCursorPoint point) {}
}
