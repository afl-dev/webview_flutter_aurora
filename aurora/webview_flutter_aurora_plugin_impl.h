/*
 * SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC  <community@omp.ru>
 * SPDX-License-Identifier: BSD-3-Clause
 */
#ifndef FLUTTER_PLUGIN_WEBVIEW_FLUTTER_AURORA_PLUGIN_IMPL_H
#define FLUTTER_PLUGIN_WEBVIEW_FLUTTER_AURORA_PLUGIN_IMPL_H

#include <memory>
#include <unordered_map>

#include <flutter/basic_plugin.h>

#include <webview_flutter_aurora/webview_flutter_aurora_plugin.h>

#include <flutter/texture_registrar.h>

#include "webview_controller.h"

class WebviewFlutterAuroraPlugin::Impl final : public flutter::BasicPlugin<>,
                                               public IWebviewControllerObserver {
 public:
  Impl(flutter::PluginRegistrar* registrar);
  ~Impl();

 public:  // IWebviewControllerObserver
  void onShowKeyboard(std::int64_t webviewId) final;
  void onHideKeyboard(std::int64_t webviewId) final;
  void onBeforeUrlLoad(std::int64_t webviewId, const std::string& url) final;

 private:
  using ControllerPtr = std::shared_ptr<WebviewController>;
  using ControllersMap = std::unordered_map<std::int64_t, ControllerPtr>;

  // Called when a method is called on |channel_|;
  Result HandleMethodCall(const std::string& name, const flutter::EncodableValue* arguments) final;

  ControllerPtr GetController(std::int64_t webviewId);
  void RemoveController(std::int64_t webviewId);

  void StartCef();
  void StopCef();

  Result SetCookie();
  Result ClearCookies();
  Result ClearCache();

  flutter::TextureRegistrar* m_textureRegistrar;
  ControllersMap m_controllers;
  bool cef_initialized_ = false;
};

#endif /* FLUTTER_PLUGIN_WEBVIEW_FLUTTER_AURORA_PLUGIN_IMPL_H */
