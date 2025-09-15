/*
 * SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC  <community@omp.ru>
 * SPDX-License-Identifier: BSD-3-Clause
 */
#ifndef FLUTTER_PLUGIN_WEBVIEW_FLUTTER_AURORA_PLUGIN_H
#define FLUTTER_PLUGIN_WEBVIEW_FLUTTER_AURORA_PLUGIN_H

#include <webview_flutter_aurora/globals.h>

#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <flutter/plugin_registrar.h>
#include <flutter/standard_method_codec.h>

// Flutter encodable
typedef flutter::EncodableValue EncodableValue;
typedef flutter::EncodableMap EncodableMap;
typedef flutter::EncodableList EncodableList;
// Flutter methods
typedef flutter::MethodChannel<EncodableValue> MethodChannel;
typedef flutter::MethodCall<EncodableValue> MethodCall;
typedef flutter::MethodResult<EncodableValue> MethodResult;

class WebviewController;

class FLUTTER_PLUGIN_WEBVIEW_EXPORT WebviewFlutterAuroraPlugin final : public flutter::Plugin {
 public:
  explicit WebviewFlutterAuroraPlugin(flutter::PluginRegistrar* registrar);
  ~WebviewFlutterAuroraPlugin() final;

  static void StartProcess(int argc, char* argv[], const std::string& subprocess_path);
  static void InitQCA();
  static void RegisterWithRegistrar(flutter::PluginRegistrar* registrar);

 private:
  class Impl;
  std::unique_ptr<Impl, void (*)(Impl*)> m_impl;
};

#endif /* FLUTTER_PLUGIN_WEBVIEW_FLUTTER_AURORA_PLUGIN_H */
