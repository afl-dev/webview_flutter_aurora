/*
 * SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC  <community@omp.ru>
 * SPDX-License-Identifier: BSD-3-Clause
 */

#include <QSharedPointer>

#include <webenginecontext.h>
#include <cookies/cookiemanager.h>
#include <browsingdatamanager.h>

#include <flutter/flutter_aurora_capi.h>

#include "webview_flutter_aurora_plugin_impl.h"

namespace {

namespace Methods {

constexpr auto kCreateBrowser = "createBrowser";
constexpr auto kDisposeBrowser = "disposeBrowser";
constexpr auto kResize = "resize";
constexpr auto kSetCookie = "setCookie";
constexpr auto kClearCookies = "clearCookies";
constexpr auto kClearCache = "clearCache";
constexpr auto kSendTouchEvent = "sendTouchEvent";
constexpr auto kSendKey = "sendKey";
constexpr auto kLoadUrl = "loadUrl";
constexpr auto kLoadHTML = "loadHTML";
constexpr auto kLoadRequest = "loadRequest";
constexpr auto kCurrentUrl = "currentUrl";
constexpr auto kCanGoBack = "canGoBack";
constexpr auto kCanGoForward = "canGoForward";
constexpr auto kGoBack = "goBack";
constexpr auto kGoForward = "goForward";
constexpr auto kReload = "reload";
constexpr auto kRequestRunJavascript = "requestRunJavascript";
constexpr auto kGetTitle = "getTitle";

}  // namespace Methods

}  // namespace

WebviewFlutterAuroraPlugin::Impl::Impl(flutter::PluginRegistrar* registrar)
    : flutter::BasicPlugin<>("webview_flutter_aurora", registrar->messenger()),
      m_textureRegistrar(registrar->texture_registrar()) {}

WebviewFlutterAuroraPlugin::Impl::~Impl() {
  StopCef();
}

WebviewFlutterAuroraPlugin::Impl::Result WebviewFlutterAuroraPlugin::Impl::HandleMethodCall(
    const std::string& name,
    const flutter::EncodableValue* arguments) {
  StartCef();

  if (name.compare(Methods::kSetCookie) == 0) {
    return SetCookie();
  }
  if (name.compare(Methods::kClearCookies) == 0) {
    return ClearCookies();
  }
  if (name.compare(Methods::kClearCache) == 0) {
    return ClearCache();
  }

  if (!arguments) {
    return Result::NoArgumentsError("method invoked without args");
  }

  const auto webviewId = arguments->GetValue<std::int64_t>("webviewId");
  if (!webviewId) {
    return Result::BadArgumentsError("method '" + name + " has invalid 'webviewId' value");
  }

  if (name.compare(Methods::kDisposeBrowser) == 0) {
    RemoveController(*webviewId);
    return Result();
  }

  const auto controller = GetController(*webviewId);

  if (name.compare(Methods::kCreateBrowser) == 0) {
    return Result(flutter::EncodableValue(controller->GetTextureId()));
  }
  if (name.compare(Methods::kResize) == 0) {
    return controller->Resize(*arguments);
  }
  if (name.compare(Methods::kSendTouchEvent) == 0) {
    return controller->SendPointerEvent(*arguments);
  }
  if (name.compare(Methods::kSendKey) == 0) {
    return controller->SendKey(*arguments);
  }
  if (name == Methods::kLoadRequest || name == Methods::kLoadUrl) {
    // AuroraWebViewLibrary does not support request body, headers and type yet, so
    // we handle both methods as one.
    return controller->LoadUrl(*arguments);
  }
  if (name.compare(Methods::kLoadHTML) == 0) {
    return controller->LoadHTML(*arguments);
  }
  if (name.compare(Methods::kCurrentUrl) == 0) {
    return controller->CurrentUrl();
  }
  if (name.compare(Methods::kCanGoBack) == 0) {
    return controller->CanGoBack();
  }
  if (name.compare(Methods::kCanGoForward) == 0) {
    return controller->CanGoForward();
  }
  if (name.compare(Methods::kGoBack) == 0) {
    return controller->GoBack();
  }
  if (name.compare(Methods::kGoForward) == 0) {
    return controller->GoForward();
  }
  if (name.compare(Methods::kReload) == 0) {
    return controller->Reload();
  }
  if (name.compare(Methods::kRequestRunJavascript) == 0) {
    return controller->RequestRunJavascript();
  }
  if (name.compare(Methods::kGetTitle) == 0) {
    return controller->GetTitle();
  }

  return Result(flutter::NotImplemented());
}

WebviewFlutterAuroraPlugin::Impl::ControllerPtr WebviewFlutterAuroraPlugin::Impl::GetController(
    std::int64_t webviewId) {
  auto it = m_controllers.find(webviewId);
  if (it == m_controllers.end()) {
    it = m_controllers
             .emplace(webviewId,
                      std::shared_ptr<WebviewController>(
                        new WebviewController(webviewId, *this, m_textureRegistrar),
                        [](WebviewController* ptr) { ptr->deleteLater(); }))
             .first;
  }
  return it->second;
}

void WebviewFlutterAuroraPlugin::Impl::RemoveController(std::int64_t webviewId) {
  m_controllers.erase(webviewId);
}

void WebviewFlutterAuroraPlugin::Impl::StartCef() {
  if (cef_initialized_) {
    return;
  }

  std::array<char, 256> tmp{};
  const auto path_size = FlutterAuroraGetBundleLibPath(tmp.data(), tmp.size());

  QMap<QString, QString> params;
  params["private-libdir"] = QString::fromStdString(std::string(tmp.data(), path_size));

  Aurora::WebView::WebEngineContext::InitBrowser(params);
  cef_initialized_ = true;
}

void WebviewFlutterAuroraPlugin::Impl::StopCef() {
  if (!cef_initialized_) {
    return;
  }

  Aurora::WebView::WebEngineContext::Shutdown();
  cef_initialized_ = false;
}

WebviewFlutterAuroraPlugin::Impl::Result WebviewFlutterAuroraPlugin::Impl::SetCookie() {
  return Result();
}

WebviewFlutterAuroraPlugin::Impl::Result WebviewFlutterAuroraPlugin::Impl::ClearCookies() {
  const auto manager = Aurora::WebView::CookieManager::GetInstance();
  return Result(flutter::EncodableValue(manager && manager->deleteCookies(QString(), QString())));
}

WebviewFlutterAuroraPlugin::Impl::Result WebviewFlutterAuroraPlugin::Impl::ClearCache() {
  const auto manager = Aurora::WebView::BrowsingDataManager::GetInstance();
  if (manager && manager->isReady()) {
    manager->clearOverallBrowsingData(true, true);
  }
  return Result();
}

void WebviewFlutterAuroraPlugin::Impl::onShowKeyboard(std::int64_t webviewId) {
  flutter::EncodableMap args = {{"webviewId", webviewId}};
  InvokeMethod("onShowKeyboard", std::make_unique<flutter::EncodableValue>(args));
}

void WebviewFlutterAuroraPlugin::Impl::onHideKeyboard(std::int64_t webviewId) {
  flutter::EncodableMap args = {{"webviewId", webviewId}};
  InvokeMethod("onHideKeyboard", std::make_unique<flutter::EncodableValue>(args));
}

void WebviewFlutterAuroraPlugin::Impl::onBeforeUrlLoad(std::int64_t webviewId,
                                                       const std::string& url) {
  flutter::EncodableMap args = {
      {"webviewId", webviewId},
      {"url", url},
      {"isForMainFrame", true},
  };
  InvokeMethod("navigationRequest", std::make_unique<flutter::EncodableValue>(args));
}
