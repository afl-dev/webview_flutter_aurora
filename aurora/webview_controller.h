/*
 * SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC  <community@omp.ru>
 * SPDX-License-Identifier: BSD-3-Clause
 */
#ifndef FLUTTER_PLUGIN_WEBVIEW_CONTROLLER_H
#define FLUTTER_PLUGIN_WEBVIEW_CONTROLLER_H

#include <memory>
#include <mutex>

#include <QObject>

#include <webview.h>
#include <extensions/iloadrequestextension.h>
#include <extensions/irendering.h>

#include <flutter/encodable_value.h>
#include <flutter/error_or.h>
#include <flutter/flutter_aurora.h>
#include <flutter/texture_registrar.h>

struct IWebviewControllerObserver {
  virtual ~IWebviewControllerObserver() = default;

  virtual void onShowKeyboard(std::int64_t webviewId) = 0;
  virtual void onHideKeyboard(std::int64_t webviewId) = 0;

  virtual void onBeforeUrlLoad(std::int64_t webviewId, const std::string& url) = 0;
};

class WebViewRequestFilter final : public Aurora::WebView::ILoadRequestFilter {
 public:
  WebViewRequestFilter(std::int64_t webviewId, IWebviewControllerObserver& observer);
  ~WebViewRequestFilter() = default;

 private:
    //LoadRequestFilter
  bool beforeUrlLoad(const QUrl &url, bool userGesture, bool isRedirect) final;
  const std::int64_t webview_id_;
  IWebviewControllerObserver& observer_;
};

class WebviewController final: public QObject {
  Q_OBJECT
 public:
  using Result = flutter::ErrorOr<flutter::EncodableValue>;

  WebviewController(std::int64_t webviewId,
                    IWebviewControllerObserver& observer,
                    flutter::TextureRegistrar* texture_registrar);
  ~WebviewController();

  void Init(const flutter::EncodableValue& arguments);

  Result Resize(const flutter::EncodableValue& arguments);
  Result SendPointerEvent(const flutter::EncodableValue& arguments);
  Result SendKey(const flutter::EncodableValue& arguments);
  Result LoadUrl(const flutter::EncodableValue& arguments);
  Result LoadHTML(const flutter::EncodableValue& arguments);
  Result Reload();
  Result GetTitle();
  Result CurrentUrl();
  Result CanGoBack();
  Result GoBack();
  Result CanGoForward();
  Result GoForward();

  Result RequestRunJavascript();

  std::int64_t GetTextureId() const;

 public slots:
  void onViewTextureReady();
  void onShowKeyboard();
  void onHideKeyboard();

 private:
  bool handleUrlSchemeNatively(const QString url);

  void resizeImpl(std::int64_t width, std::int64_t height);

  const std::int64_t webview_id_;
  IWebviewControllerObserver& observer_;

  std::shared_ptr<WebViewRequestFilter> request_filter_;
  std::unique_ptr<Aurora::WebView::WebView> browser_;

  flutter::TextureRegistrar* textures_;
  flutter::TextureVariant texture_variant_;
  std::optional<Aurora::WebView::TextureDescription> texture_description_;

  mutable std::mutex texture_mutex_;
  std::int64_t texture_id_ = 0;

  const float pixel_ratio_;
};

#endif /* FLUTTER_PLUGIN_WEBVIEW_CONTROLLER_H */
