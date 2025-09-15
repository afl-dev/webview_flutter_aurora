// SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC <community@omp.ru>
// SPDX-FileCopyrightText: Copyright 2023 ACCESS CO., LTD. All rights reserved.
// SPDX-License-Identifier: BSD-3-Clause

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter_aurora/webview_flutter_aurora.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

void main() => runApp(const MaterialApp(home: _WebViewExample()));

class _WebViewExample extends StatefulWidget {
  const _WebViewExample();

  @override
  _WebViewExampleState createState() => _WebViewExampleState();
}

class _WebViewExampleState extends State<_WebViewExample>
    with WidgetsBindingObserver {
  final PlatformWebViewController _controller = PlatformWebViewController(
      const PlatformWebViewControllerCreationParams())
    ..loadRequest(LoadRequestParams(uri: Uri.parse('https://auroraos.ru/')));
  final PlatformWebViewCookieManager cookieManager =
      PlatformWebViewCookieManager(
          const AuroraWebViewCookieManagerCreationParams());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aurora Webview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.html),
            onPressed: () async {
              final String html =
                  await rootBundle.loadString('assets/demo_page.html');
              _controller.loadHtmlString(html);
            },
          ),
        ],
      ),
      body: WebViewAuroraWidget(
          creationParams:
              PlatformWebViewWidgetCreationParams(controller: _controller)),
      floatingActionButton: favoriteButton,
    );
  }

  Widget get favoriteButton => FloatingActionButton(
        onPressed: () async {
          final String useragent = (await _controller
                  .runJavaScriptReturningResult('navigator.userAgent'))
              .toString();
          final String title = (await _controller.getTitle())!;
          final String url = (await _controller.currentUrl())!;
          final String cookies = _controller
              .runJavaScriptReturningResult('document.cookie')
              .toString();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    'userAgent: $useragent, title: $title, url: $url, cookie: $cookies'),
              ),
            );
          }
        },
        child: const Icon(Icons.favorite),
      );
}
