/*
 * SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC  <community@omp.ru>
 * SPDX-License-Identifier: BSD-3-Clause
 */
#include <QGuiApplication>
#include <QtGlobal>

#include <auroraapp.h>

#include <flutter/flutter_aurora.h>
#include <flutter/flutter_compatibility_qt.h>  // <- Add for Qt

#include <webview_flutter_aurora/webview_flutter_aurora_plugin.h>

#include "generated_plugin_registrant.h"

int ProcessQtEvents(void* app) {
  static_cast<QGuiApplication*>(app)->processEvents();
  return G_SOURCE_CONTINUE;
}

int main(int argc, char* argv[]) {
  WebviewFlutterAuroraPlugin::StartProcess(argc, argv, WEBVIEW_SUBPROCESS_LAUNCHER_INSTALL_PATH);
  WebviewFlutterAuroraPlugin::InitQCA();

  aurora::Initialize(argc, argv);

  auto* app = Aurora::Application::application(argc, argv);
  app->setOrganizationName("ru.auroraos");
  app->setApplicationName("webview_example");

  GSource* source = g_timeout_source_new(150);
  g_source_set_priority(source, G_PRIORITY_LOW);
  g_source_set_callback(source, ProcessQtEvents, app, nullptr);

  aurora::AttachEventSource(source);
  aurora::RegisterPlugins();
  aurora::Launch();

  return 0;
}
