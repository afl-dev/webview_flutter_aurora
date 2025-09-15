/*
 * SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC  <community@omp.ru>
 * SPDX-License-Identifier: BSD-3-Clause
 */
#include <flutter/flutter_aurora_egl_api.h>

#include "egl_context_delegate.h"

void EglContextDelegate::GetEGLConfig(void** egl_config) {
  FlutterAuroraGetEGLConfig(egl_config);
}

void EglContextDelegate::GetEGLDisplay(void** egl_display) {
  FlutterAuroraGetEGLDisplay(egl_display);
}

void EglContextDelegate::GetNativeDisplay(void** native_display) {
  FlutterAuroraGetNativeDisplay(native_display);
}

void EglContextDelegate::GetEGLGetProcAddress(void** func) {
  FlutterAuroraGetEGLGetProcAddress(func);
}

void EglContextDelegate::GetEGLContextHandle(void** egl_context) {
  FlutterAuroraGetEGLOffscreenContextHandle(egl_context);
}

std::uint32_t EglContextDelegate::CheckStickyGraphicsResetStatus() {
  return 0;
}
