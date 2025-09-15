/*
 * SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC  <community@omp.ru>
 * SPDX-License-Identifier: BSD-3-Clause
 */
#ifndef FLUTTER_PLUGIN_EGL_CONTEXT_DELEGATE_H
#define FLUTTER_PLUGIN_EGL_CONTEXT_DELEGATE_H

#include <ieglcontextdelegate.h>

class EglContextDelegate final : public Aurora::WebView::IEglContextDelegate {
 public:
  void GetEGLConfig(void** egl_config) final;
  void GetEGLDisplay(void** egl_display) final;
  void GetNativeDisplay(void** native_display) final;
  void GetEGLGetProcAddress(void** func) final;
  void GetEGLContextHandle(void** egl_context) final;
  std::uint32_t CheckStickyGraphicsResetStatus() final;
};

#endif /* FLUTTER_PLUGIN_EGL_CONTEXT_DELEGATE_H */
