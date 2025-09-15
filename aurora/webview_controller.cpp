/*
 * SPDX-FileCopyrightText: Copyright 2024 Open Mobile Platform LLC  <community@omp.ru>
 * SPDX-License-Identifier: BSD-3-Clause
 */
#include <iostream>
#include <memory>

#include <flutter/flutter_aurora_egl_api.h>

#include "webview_controller.h"
#include <extensions/iinputextension.h>
#include <QRectF>
#include <QJsonObject>
#include <QString>

namespace {

namespace TouchEvents {

constexpr auto kPress = "press";
constexpr auto kMove = "move";
constexpr auto kRelease = "release";
constexpr auto kCanceled = "canceled";

}  // namespace TouchEvents

namespace KeyEvents {

const auto kDown = "down";
const auto kChar = "char";
const auto kUp = "up";

}  // namespace KeyEvents

}  // namespace

WebViewRequestFilter::WebViewRequestFilter(std::int64_t webviewId, IWebviewControllerObserver& observer)
  : webview_id_(webviewId),
    observer_(observer) {}

bool WebViewRequestFilter::beforeUrlLoad(const QUrl &url,
                                      bool /*user_gesture*/,
                                      bool /*is_redirect*/) {
  const auto urlStr = url.url();
  if (!urlStr.isEmpty()) {
    observer_.onBeforeUrlLoad(webview_id_, urlStr.toStdString());
  }
  return true;
}

WebviewController::WebviewController(std::int64_t webviewId,
                                     IWebviewControllerObserver& observer,
                                     flutter::TextureRegistrar* texture_registrar)
    : webview_id_(webviewId),
      observer_(observer),
      request_filter_(std::make_shared<WebViewRequestFilter>(webviewId, observer)),
      browser_(std::make_unique<Aurora::WebView::WebView>()),
      textures_(texture_registrar),
      texture_variant_(
          flutter::OpenGLTexture([this](FlutterDesktopOpenGLTextureDescriptor* texture) {
            std::lock_guard lock(texture_mutex_);

            if (!texture_description_) {
              return false;
            }

            texture->textureId = texture_description_->textureId;
            texture->width = texture_description_->width;
            texture->height = texture_description_->height;
            texture->format = kFlutterDesktopOpenGLPixelFormatRGBA8888;

            return true;
          })),
      pixel_ratio_(FlutterAuroraGetDevicePixelRatio()) {
  texture_id_ = textures_->RegisterTexture(&texture_variant_);

  if (auto* rendering = browser_->renderingExtension()) {
    rendering->setFrameRate(60);
    rendering->setDeviceScaleFactor(pixel_ratio_);
    QObject::connect(
      rendering, &Aurora::WebView::IRendering::viewTextureReady, this, &WebviewController::onViewTextureReady);
  }
  if (auto* request = browser_->loadRequestExtension()) {
    request->setLoadRequestFilter(request_filter_);
  }

  if (auto* input = browser_->inputExtension()) {
    QObject::connect(input, &Aurora::WebView::IInputExtension::showKeyboard, this, &WebviewController::onShowKeyboard);
    QObject::connect(input, &Aurora::WebView::IInputExtension::hideKeyboard, this, &WebviewController::onHideKeyboard);
  }

  browser_->setUrl("about:blank");
  resizeImpl(640, 480);
}

WebviewController::~WebviewController() {
  std::int64_t texture_id = 0;
  {
    std::lock_guard lock(texture_mutex_);
    std::swap(texture_id_, texture_id);
  }
  textures_->UnregisterTexture(texture_id);
}

WebviewController::Result WebviewController::Resize(const flutter::EncodableValue& arguments) {
  const auto width = arguments.GetValue<std::int64_t>("width").value_or(0);
  const auto height = arguments.GetValue<std::int64_t>("height").value_or(0);
  resizeImpl(width, height);
  return Result();
}

WebviewController::Result WebviewController::SendPointerEvent(const flutter::EncodableValue& arguments) {
  Aurora::WebView::TouchEvent event = {};

  const auto type_name = arguments.GetValue<std::string>("type").value_or("");
  if (type_name == TouchEvents::kPress) {
    event.type = Aurora::WebView::TouchEventType::Press;
  } else if (type_name == TouchEvents::kMove) {
    event.type = Aurora::WebView::TouchEventType::Move;
  } else if (type_name == TouchEvents::kRelease) {
    event.type = Aurora::WebView::TouchEventType::Release;
  } else if (type_name == TouchEvents::kCanceled) {
    event.type = Aurora::WebView::TouchEventType::Canceled;
  } else {
    return Result::BadArgumentsError("invalid \"type\" property value");
  }

  const auto pointer = arguments.GetValue<std::int32_t>("pointer");
  if (!pointer) {
    return Result::BadArgumentsError("no \"pointer\" property");
  }
  event.id = *pointer;

  const auto x = arguments.GetValue<double>("x");
  if (!x) {
    return Result::BadArgumentsError("no \"x\" property");
  }
  event.x = *x * pixel_ratio_;

  const auto y = arguments.GetValue<double>("y");
  if (!y) {
    return Result::BadArgumentsError("no \"y\" property");
  }
  event.y = *y * pixel_ratio_;

  browser_->inputExtension()->sendTouchEvent(event);

  return Result();
}

WebviewController::Result WebviewController::SendKey(const flutter::EncodableValue& arguments) {
  Aurora::WebView::KeyEvent event = {};

  const auto type_name = arguments.GetValue<std::string>("type").value_or("");
  if (type_name == KeyEvents::kDown) {
    event.type = Aurora::WebView::KeyEventType::Press;
  } else if (type_name == KeyEvents::kChar) {
    event.type = Aurora::WebView::KeyEventType::Char;
  } else if (type_name == KeyEvents::kUp) {
    event.type = Aurora::WebView::KeyEventType::Release;
  } else {
    return Result::BadArgumentsError("invalid \"type\" property value");
  }

  event.modifiers = arguments.GetValue<std::int32_t>("modifiers").value_or(0);
  event.domCode = arguments.GetValue<std::int32_t>("windowsKeyCode").value_or(0);
  event.nativeCode = arguments.GetValue<std::int32_t>("nativeKeyCode").value_or(0);
  event.character = arguments.GetValue<std::int32_t>("character").value_or(0);

  browser_->inputExtension()->sendKeyEvent(event);

  return Result();
}

WebviewController::Result WebviewController::LoadUrl(const flutter::EncodableValue& arguments) {
  auto url = arguments.GetValue<std::string>("url").value_or("about:blank");
  if (url.empty()) {
    url = "about:blank";
  }
  browser_->setUrl(QString::fromStdString(url));

  return Result();
}

WebviewController::Result WebviewController::LoadHTML(const flutter::EncodableValue& arguments) {
  const auto html = arguments.GetValue<std::string>("html").value_or("");
  if (html.empty()) {
    browser_->setUrl("about:blank");
  } else {
    browser_->loadHtml(QString::fromStdString(html));
  }
  return Result();
}

WebviewController::Result WebviewController::Reload() {
  browser_->reload();
  return Result();
}

WebviewController::Result WebviewController::GetTitle() {
  return Result(flutter::EncodableValue(browser_->title().toStdString()));
}

WebviewController::Result WebviewController::CurrentUrl() {
  return Result(flutter::EncodableValue(browser_->url().toStdString()));
}

WebviewController::Result WebviewController::CanGoBack() {
  return Result(flutter::EncodableValue(browser_->canGoBack()));
}

WebviewController::Result WebviewController::GoBack() {
  browser_->goBack();
  return Result();
}

WebviewController::Result WebviewController::CanGoForward() {
  return Result(flutter::EncodableValue(browser_->canGoForward()));
}

WebviewController::Result WebviewController::GoForward() {
  browser_->goForward();
  return Result();
}

WebviewController::Result WebviewController::RequestRunJavascript() {
  return Result();
}

std::int64_t WebviewController::GetTextureId() const {
  std::lock_guard lock(texture_mutex_);
  return texture_id_;
}

void WebviewController::onViewTextureReady() {
  std::int64_t texture_id = 0;
  auto desctiption = browser_->renderingExtension()->viewTextureDescriptionGL();
  {
    std::lock_guard lock(texture_mutex_);
    texture_description_ = std::move(desctiption);
    if (texture_description_) {
      texture_id = texture_id_;
    }
  }
  if (texture_id != 0) {
    textures_->MarkTextureFrameAvailable(texture_id);
  }
}

void WebviewController::onShowKeyboard() {
  observer_.onShowKeyboard(webview_id_);
}

void WebviewController::onHideKeyboard() {
  observer_.onHideKeyboard(webview_id_);
}

void WebviewController::resizeImpl(std::int64_t width, std::int64_t height) {
  if (width != 0 && height != 0) {
    browser_->updateSize(QRectF(0,0,width * pixel_ratio_, height * pixel_ratio_));
  }
}

bool WebviewController::handleUrlSchemeNatively(const QString /*url*/) {
  return false;
}
