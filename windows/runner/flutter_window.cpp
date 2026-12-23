#include "flutter_window.h"

#include <flutter/standard_method_codec.h>

#include <optional>
#include <vector>

#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

void FlutterWindow::SetPrimaryWindow(FlutterWindow* primary_window) {
  primary_window_ = primary_window;
}

void FlutterWindow::NotifyThemeChanged(const std::string& theme_mode) {
  if (window_channel_) {
    window_channel_->InvokeMethod(
        "onThemeChanged",
        std::make_unique<flutter::EncodableValue>(theme_mode));
  }
}

void FlutterWindow::OpenSettingsWindow(const std::string& theme_mode) {
  if (settings_window_ && settings_window_->GetHandle() != nullptr) {
    HWND existing = settings_window_->GetHandle();
    ::ShowWindow(existing, SW_RESTORE);
    ::SetForegroundWindow(existing);
    return;
  }

  settings_window_.reset();

  flutter::DartProject settings_project(L"data");
  std::vector<std::string> args = {"--settings", theme_mode};
  settings_project.set_dart_entrypoint_arguments(std::move(args));

  auto settings = std::make_unique<FlutterWindow>(settings_project);
  settings->SetFloatingWidget(false);
  settings->SetQuitOnClose(false);
  settings->SetPrimaryWindow(this);

  Win32Window::Point origin(120, 120);
  Win32Window::Size size(500, 400);
  if (settings->Create(L"DEADclock — Settings", origin, size)) {
    settings_window_ = std::move(settings);
  }
}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());

  window_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(), "deadclock/window",
          &flutter::StandardMethodCodec::GetInstance());

  window_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() == "startDragging") {
          HWND hwnd = GetHandle();
          if (hwnd) {
            ::ReleaseCapture();
            ::SendMessage(hwnd, WM_NCLBUTTONDOWN, HTCAPTION, 0);
          }
          result->Success();
        } else if (call.method_name() == "openSettings") {
          std::string theme_mode = "light";
          if (const auto* arg = std::get_if<std::string>(call.arguments())) {
            theme_mode = *arg;
          }
          OpenSettingsWindow(theme_mode);
          result->Success();
        } else if (call.method_name() == "setThemeMode") {
          if (primary_window_) {
            if (const auto* mode =
                    std::get_if<std::string>(call.arguments())) {
              primary_window_->NotifyThemeChanged(*mode);
            }
          }
          result->Success();
        } else {
          result->NotImplemented();
        }
      });

  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (settings_window_) {
    settings_window_.reset();
  }
  window_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
