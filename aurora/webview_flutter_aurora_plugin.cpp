/*
 * SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC  <community@omp.ru>
 * SPDX-License-Identifier: BSD-3-Clause
 */
#include <QtCrypto>

#include <stdexcept>
#include <filesystem>

#include <webview_flutter_aurora/webview_flutter_aurora_plugin.h>

#include "egl_context_delegate.h"
#include "webview_flutter_aurora_plugin_impl.h"

#include <webenginecontext.h>

#include "webview_flutter_aurora_plugin_impl.h"

void WebviewFlutterAuroraPlugin::RegisterWithRegistrar(flutter::PluginRegistrar* registrar) {
  registrar->AddPlugin(std::make_unique<WebviewFlutterAuroraPlugin>(registrar));
}

void WebviewFlutterAuroraPlugin::InitQCA() {
  static QCA::Initializer qcaInitializer;
}

WebviewFlutterAuroraPlugin::WebviewFlutterAuroraPlugin(flutter::PluginRegistrar* registrar)
    : m_impl(new Impl(registrar), [](Impl* ptr) { delete ptr; }) {}

WebviewFlutterAuroraPlugin::~WebviewFlutterAuroraPlugin() {}

void WebviewFlutterAuroraPlugin::StartProcess(int argc, char* argv[], const std::string& subprocess_path) {
  if (subprocess_path.empty() || !std::filesystem::exists(subprocess_path)) {
    throw std::runtime_error("Invalid subprocess path");
  }
  Aurora::WebView::WebEngineContext::StartProcess(argc, argv,
    {
      std::string("--browser-subprocess-path=") + subprocess_path,
      "--enable-features=ConversionMeasurement,AttributionReportingCrossAppWeb",
    },
    std::make_shared<EglContextDelegate>());
}
