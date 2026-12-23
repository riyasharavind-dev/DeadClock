#include "flutter_window.h"

#include <flutter/standard_method_codec.h>

#include <optional>
#include <vector>

#include "flutter/generated_plugin_registrant.h"
#include "resource.h"

namespace {

constexpr UINT kTrayIconId = 1;
constexpr UINT kTrayCallbackMessage = WM_APP + 1;
constexpr UINT_PTR kMenuOpenSettings = 1001;
constexpr UINT_PTR kMenuToggleClock = 1002;
constexpr UINT_PTR kMenuExit = 1003;

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

void FlutterWindow::SetPrimaryWindow(FlutterWindow* primary_window) {
  primary_window_ = primary_window;
}

void FlutterWindow::NotifyThemeChanged(const std::string& theme_mode) {
  current_theme_mode_ = theme_mode;
  if (window_channel_) {
    window_channel_->InvokeMethod(
        "onThemeChanged",
        std::make_unique<flutter::EncodableValue>(theme_mode));
  }
}

void FlutterWindow::OpenSettingsWindow(const std::string& theme_mode) {
  current_theme_mode_ = theme_mode;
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

void FlutterWindow::AddTrayIcon() {
  if (primary_window_ != nullptr || tray_icon_added_) {
    return;
  }
  HWND hwnd = GetHandle();
  if (!hwnd) {
    return;
  }

  tray_icon_data_ = {};
  tray_icon_data_.cbSize = sizeof(NOTIFYICONDATAW);
  tray_icon_data_.hWnd = hwnd;
  tray_icon_data_.uID = kTrayIconId;
  tray_icon_data_.uFlags = NIF_MESSAGE | NIF_ICON | NIF_TIP;
  tray_icon_data_.uCallbackMessage = kTrayCallbackMessage;
  tray_icon_data_.hIcon =
      ::LoadIcon(GetModuleHandle(nullptr), MAKEINTRESOURCE(IDI_APP_ICON));
  wcsncpy_s(tray_icon_data_.szTip, L"DEADclock", _TRUNCATE);

  tray_icon_added_ = ::Shell_NotifyIconW(NIM_ADD, &tray_icon_data_) == TRUE;
}

void FlutterWindow::RemoveTrayIcon() {
  if (!tray_icon_added_) {
    return;
  }
  ::Shell_NotifyIconW(NIM_DELETE, &tray_icon_data_);
  tray_icon_added_ = false;
}

void FlutterWindow::ShowTrayContextMenu() {
  HWND hwnd = GetHandle();
  if (!hwnd) {
    return;
  }

  HMENU menu = ::CreatePopupMenu();
  if (!menu) {
    return;
  }

  const bool clock_visible = ::IsWindowVisible(hwnd) == TRUE;
  ::AppendMenuW(menu, MF_STRING, kMenuOpenSettings, L"Open Settings");
  ::AppendMenuW(menu, MF_STRING, kMenuToggleClock,
                clock_visible ? L"Hide Clock" : L"Show Clock");
  ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  ::AppendMenuW(menu, MF_STRING, kMenuExit, L"Exit DEADclock");

  POINT cursor{};
  ::GetCursorPos(&cursor);
  ::SetForegroundWindow(hwnd);
  ::TrackPopupMenu(menu, TPM_RIGHTBUTTON | TPM_BOTTOMALIGN, cursor.x, cursor.y,
                   0, hwnd, nullptr);
  ::PostMessage(hwnd, WM_NULL, 0, 0);
  ::DestroyMenu(menu);
}

void FlutterWindow::ToggleClockVisibility() {
  HWND hwnd = GetHandle();
  if (!hwnd) {
    return;
  }
  if (::IsWindowVisible(hwnd)) {
    ::ShowWindow(hwnd, SW_HIDE);
  } else {
    ::ShowWindow(hwnd, SW_SHOW);
    ::SetForegroundWindow(hwnd);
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
          std::string theme_mode = current_theme_mode_;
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

  if (primary_window_ == nullptr) {
    taskbar_created_message_ = ::RegisterWindowMessageW(L"TaskbarCreated");
    AddTrayIcon();
  }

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
  RemoveTrayIcon();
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

  if (taskbar_created_message_ != 0 && message == taskbar_created_message_) {
    tray_icon_added_ = false;
    AddTrayIcon();
    return 0;
  }

  switch (message) {
    case kTrayCallbackMessage:
      if (lparam == WM_LBUTTONUP || lparam == WM_LBUTTONDBLCLK) {
        OpenSettingsWindow(current_theme_mode_);
      } else if (lparam == WM_RBUTTONUP || lparam == WM_CONTEXTMENU) {
        ShowTrayContextMenu();
      }
      return 0;

    case WM_COMMAND:
      switch (LOWORD(wparam)) {
        case kMenuOpenSettings:
          OpenSettingsWindow(current_theme_mode_);
          return 0;
        case kMenuToggleClock:
          ToggleClockVisibility();
          return 0;
        case kMenuExit:
          ::DestroyWindow(hwnd);
          return 0;
      }
      break;

    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
