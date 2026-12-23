#include "flutter_window.h"

#include <flutter/standard_method_codec.h>

#include <optional>
#include <vector>

#include "flutter/generated_plugin_registrant.h"
#include "resource.h"

namespace {

constexpr UINT kTrayIconId = 1;
constexpr UINT kTrayCallbackMessage = WM_APP + 1;
constexpr UINT kForceCloseSettingsMessage = WM_APP + 2;
constexpr UINT_PTR kMenuOpenSettings = 1001;
constexpr UINT_PTR kMenuToggleClock = 1002;
constexpr UINT_PTR kMenuExit = 1003;
constexpr const wchar_t kStartupRunSubkey[] =
    L"Software\\Microsoft\\Windows\\CurrentVersion\\Run";
constexpr const wchar_t kStartupValueName[] = L"DEADclock";
constexpr const wchar_t kWindowClassName[] = L"FLUTTER_RUNNER_WIN32_WINDOW";
constexpr const wchar_t kClockWindowTitle[] = L"DEADclock";
constexpr const wchar_t kSettingsWindowTitle[] = L"DEADclock - Settings";

constexpr ULONG_PTR kIpcThemeChanged = 1;
constexpr ULONG_PTR kIpcCountdownConfig = 2;
constexpr ULONG_PTR kIpcStartupBehavior = 3;
constexpr ULONG_PTR kIpcWidgetConfig = 4;
constexpr ULONG_PTR kIpcWidgetReposition = 5;

bool ReadBoolArg(const flutter::EncodableMap& map,
                 const char* key,
                 bool fallback) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it != map.end()) {
    if (const auto* val = std::get_if<bool>(&it->second)) {
      return *val;
    }
  }
  return fallback;
}

std::optional<int> ReadIntArg(const flutter::EncodableMap& map,
                              const char* key) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it != map.end()) {
    if (const auto* val = std::get_if<int>(&it->second)) {
      return *val;
    }
    if (const auto* dval = std::get_if<double>(&it->second)) {
      return static_cast<int>(*dval);
    }
  }
  return std::nullopt;
}

std::string ReadStringArg(const flutter::EncodableMap& map,
                          const char* key,
                          const std::string& fallback) {
  auto it = map.find(flutter::EncodableValue(key));
  if (it != map.end()) {
    if (const auto* val = std::get_if<std::string>(&it->second)) {
      return *val;
    }
  }
  return fallback;
}

std::wstring Utf8ToWide(const std::string& input) {
  if (input.empty()) return {};
  int len = ::MultiByteToWideChar(CP_UTF8, 0, input.c_str(),
                                  static_cast<int>(input.size()), nullptr, 0);
  if (len <= 0) return {};
  std::wstring out(len, L'\0');
  ::MultiByteToWideChar(CP_UTF8, 0, input.c_str(),
                        static_cast<int>(input.size()), out.data(), len);
  return out;
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

void FlutterWindow::SetSettingsMode(bool is_settings) {
  is_settings_window_ = is_settings;
}

void FlutterWindow::NotifyThemeChanged(const std::string& theme_mode) {
  current_theme_mode_ = theme_mode;
  if (window_channel_) {
    window_channel_->InvokeMethod(
        "onThemeChanged",
        std::make_unique<flutter::EncodableValue>(theme_mode));
  }
}

void FlutterWindow::NotifyCountdownConfigChanged(
    const std::string& json_config) {
  if (window_channel_) {
    window_channel_->InvokeMethod(
        "onCountdownConfigChanged",
        std::make_unique<flutter::EncodableValue>(json_config));
  }
}

void FlutterWindow::NotifyStartupBehaviorChanged(
    const std::string& json_config) {
  if (window_channel_) {
    window_channel_->InvokeMethod(
        "onStartupBehaviorChanged",
        std::make_unique<flutter::EncodableValue>(json_config));
  }
}

void FlutterWindow::NotifyWidgetConfigChanged(const std::string& json_config,
                                              bool reposition) {
  if (window_channel_) {
    flutter::EncodableMap payload;
    payload[flutter::EncodableValue("json")] =
        flutter::EncodableValue(json_config);
    payload[flutter::EncodableValue("reposition")] =
        flutter::EncodableValue(reposition);
    window_channel_->InvokeMethod(
        "onWidgetConfigChanged",
        std::make_unique<flutter::EncodableValue>(payload));
  }
}

void FlutterWindow::SendIpcToPrimary(ULONG_PTR message_type,
                                     const std::string& payload) {
  HWND primary = ::FindWindowW(kWindowClassName, kClockWindowTitle);
  if (!primary) {
    return;
  }
  COPYDATASTRUCT cds{};
  cds.dwData = message_type;
  cds.cbData = static_cast<DWORD>(payload.size());
  cds.lpData = payload.empty() ? nullptr : const_cast<char*>(payload.data());
  ::SendMessageW(primary, WM_COPYDATA, reinterpret_cast<WPARAM>(GetHandle()),
                 reinterpret_cast<LPARAM>(&cds));
}

void FlutterWindow::OpenSettingsWindow(const std::string& theme_mode) {
  current_theme_mode_ = theme_mode;
  HWND existing = ::FindWindowW(kWindowClassName, kSettingsWindowTitle);
  if (existing != nullptr) {
    ::ShowWindow(existing, SW_SHOW);
    ::ShowWindow(existing, SW_RESTORE);
    ::SetForegroundWindow(existing);
    return;
  }

  wchar_t exe_path[MAX_PATH] = {};
  DWORD len = ::GetModuleFileNameW(nullptr, exe_path, MAX_PATH);
  if (len == 0 || len >= MAX_PATH) {
    return;
  }

  std::wstring cmd = std::wstring(L"\"") + exe_path + L"\" --settings " +
                     Utf8ToWide(theme_mode);
  std::vector<wchar_t> cmd_buf(cmd.begin(), cmd.end());
  cmd_buf.push_back(L'\0');

  STARTUPINFOW si{};
  si.cb = sizeof(si);
  PROCESS_INFORMATION pi{};
  if (::CreateProcessW(exe_path, cmd_buf.data(), nullptr, nullptr, FALSE, 0,
                       nullptr, nullptr, &si, &pi)) {
    ::CloseHandle(pi.hProcess);
    ::CloseHandle(pi.hThread);
  }
}

void FlutterWindow::AddTrayIcon() {
  if (is_settings_window_ || tray_icon_added_) {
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
                clock_visible ? L"Hide Widget" : L"Show Widget");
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

void FlutterWindow::RestoreClockVisibility() {
  HWND hwnd = GetHandle();
  if (!hwnd) {
    return;
  }
  if (!::IsWindowVisible(hwnd)) {
    ::SetWindowPos(hwnd, HWND_BOTTOM, 0, 0, 0, 0,
                   SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE | SWP_SHOWWINDOW);
  }
}

void FlutterWindow::ToggleClockVisibility() {
  HWND hwnd = GetHandle();
  if (!hwnd) {
    return;
  }
  if (::IsWindowVisible(hwnd)) {
    ::ShowWindow(hwnd, SW_HIDE);
  } else {
    ::SetWindowPos(hwnd, HWND_BOTTOM, 0, 0, 0, 0,
                   SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE | SWP_SHOWWINDOW);
  }
}

void FlutterWindow::ApplyBehaviorConfig(const flutter::EncodableMap& args) {
  close_to_tray_ = ReadBoolArg(args, "closeToTray", close_to_tray_);
  minimize_to_tray_ = ReadBoolArg(args, "minimizeToTray", minimize_to_tray_);
  remember_widget_position_ =
      ReadBoolArg(args, "rememberWidgetPosition", remember_widget_position_);
  const bool show_tray = ReadBoolArg(args, "showTrayIcon", true);
  const bool start_minimized = ReadBoolArg(args, "startMinimized", false);

  if (!is_settings_window_) {
    if (show_tray) {
      AddTrayIcon();
    } else {
      RemoveTrayIcon();
    }

    HWND hwnd = GetHandle();
    if (!initial_behavior_applied_ && hwnd != nullptr) {
      initial_behavior_applied_ = true;
      if (remember_widget_position_) {
        const auto x = ReadIntArg(args, "lastWidgetX");
        const auto y = ReadIntArg(args, "lastWidgetY");
        if (x.has_value() && y.has_value()) {
          ::SetWindowPos(hwnd, HWND_BOTTOM, *x, *y, 0, 0,
                         SWP_NOSIZE | SWP_NOACTIVATE);
        }
      }
      if (start_minimized) {
        ::ShowWindow(hwnd, SW_HIDE);
      }
    }
  }
}

void FlutterWindow::ApplyWidgetConfig(const flutter::EncodableMap& args) {
  if (is_settings_window_) {
    return;
  }
  HWND hwnd = GetHandle();
  if (!hwnd) {
    return;
  }

  const int logical_w = ReadIntArg(args, "width").value_or(420);
  const int logical_h = ReadIntArg(args, "height").value_or(130);
  allow_manual_resizing_ =
      ReadBoolArg(args, "allowManualResizing", allow_manual_resizing_);
  const bool remember_pos = ReadBoolArg(args, "rememberPosition", true);
  const bool reposition = ReadBoolArg(args, "reposition", false);

  LONG_PTR style = ::GetWindowLongPtr(hwnd, GWL_STYLE);
  const LONG_PTR next_style = allow_manual_resizing_
                                  ? (style | WS_THICKFRAME)
                                  : (style & ~WS_THICKFRAME);
  if (next_style != style) {
    ::SetWindowLongPtr(hwnd, GWL_STYLE, next_style);
  }

  HMONITOR monitor = MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
  UINT dpi = FlutterDesktopGetDpiForMonitor(monitor);
  double scale = dpi / 96.0;
  int phys_w = static_cast<int>(logical_w * scale);
  int phys_h = static_cast<int>(logical_h * scale);

  UINT flags = SWP_NOZORDER | SWP_NOACTIVATE | SWP_FRAMECHANGED;
  int target_x = 0;
  int target_y = 0;

  if (reposition) {
    RECT work_area{};
    if (::SystemParametersInfo(SPI_GETWORKAREA, 0, &work_area, 0)) {
      const int margin = static_cast<int>(24 * scale);
      const std::string h_align =
          ReadStringArg(args, "horizontalAlignment", "right");
      const std::string v_align =
          ReadStringArg(args, "verticalAlignment", "top");

      if (h_align == "left") {
        target_x = work_area.left + margin;
      } else if (h_align == "center") {
        target_x =
            work_area.left + ((work_area.right - work_area.left - phys_w) / 2);
      } else {
        target_x = work_area.right - phys_w - margin;
      }

      if (v_align == "center") {
        target_y =
            work_area.top + ((work_area.bottom - work_area.top - phys_h) / 2);
      } else if (v_align == "bottom") {
        target_y = work_area.bottom - phys_h - margin;
      } else {
        target_y = work_area.top + margin;
      }
    } else {
      flags |= SWP_NOMOVE;
    }
  } else if (!initial_widget_applied_ && remember_pos) {
    const auto saved_x = ReadIntArg(args, "lastX");
    const auto saved_y = ReadIntArg(args, "lastY");
    if (saved_x.has_value() && saved_y.has_value()) {
      target_x = *saved_x;
      target_y = *saved_y;
    } else {
      flags |= SWP_NOMOVE;
    }
  } else {
    flags |= SWP_NOMOVE;
  }

  initial_widget_applied_ = true;
  ::SetWindowPos(hwnd, HWND_BOTTOM, target_x, target_y, phys_w, phys_h, flags);
}

bool FlutterWindow::SetLaunchAtStartup(bool enabled, std::string* error_out) {
  HKEY key = nullptr;
  LONG open_result = ::RegOpenKeyExW(HKEY_CURRENT_USER, kStartupRunSubkey, 0,
                                     KEY_SET_VALUE, &key);
  if (open_result != ERROR_SUCCESS) {
    if (error_out) {
      *error_out = "Unable to access Windows startup registry key (error " +
                   std::to_string(open_result) + ").";
    }
    return false;
  }

  LONG op_result = ERROR_SUCCESS;
  if (enabled) {
    wchar_t exe_path[MAX_PATH] = {};
    DWORD len = ::GetModuleFileNameW(nullptr, exe_path, MAX_PATH);
    if (len == 0 || len >= MAX_PATH) {
      ::RegCloseKey(key);
      if (error_out) {
        *error_out = "Unable to resolve application executable path.";
      }
      return false;
    }
    std::wstring command = std::wstring(L"\"") + exe_path + L"\"";
    op_result = ::RegSetValueExW(
        key, kStartupValueName, 0, REG_SZ,
        reinterpret_cast<const BYTE*>(command.c_str()),
        static_cast<DWORD>((command.size() + 1) * sizeof(wchar_t)));
  } else {
    op_result = ::RegDeleteValueW(key, kStartupValueName);
    if (op_result == ERROR_FILE_NOT_FOUND) {
      op_result = ERROR_SUCCESS;
    }
  }

  ::RegCloseKey(key);
  if (op_result != ERROR_SUCCESS) {
    if (error_out) {
      *error_out = "Failed to update Windows startup entry (error " +
                   std::to_string(op_result) + ").";
    }
    return false;
  }
  return true;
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
          if (is_settings_window_) {
            if (const auto* mode =
                    std::get_if<std::string>(call.arguments())) {
              SendIpcToPrimary(kIpcThemeChanged, *mode);
            }
          }
          result->Success();
        } else if (call.method_name() == "setCountdownConfig") {
          if (is_settings_window_) {
            if (const auto* json_config =
                    std::get_if<std::string>(call.arguments())) {
              SendIpcToPrimary(kIpcCountdownConfig, *json_config);
            }
          }
          result->Success();
        } else if (call.method_name() == "setStartupBehaviorConfig") {
          if (is_settings_window_) {
            if (const auto* json_config =
                    std::get_if<std::string>(call.arguments())) {
              SendIpcToPrimary(kIpcStartupBehavior, *json_config);
            }
          }
          result->Success();
        } else if (call.method_name() == "setWidgetConfig") {
          if (is_settings_window_) {
            if (const auto* args =
                    std::get_if<flutter::EncodableMap>(call.arguments())) {
              const std::string json_config = ReadStringArg(*args, "json", "");
              const bool reposition = ReadBoolArg(*args, "reposition", false);
              if (!json_config.empty()) {
                SendIpcToPrimary(
                    reposition ? kIpcWidgetReposition : kIpcWidgetConfig,
                    json_config);
              }
            }
          }
          result->Success();
        } else if (call.method_name() == "applyWidgetConfig") {
          if (!is_settings_window_) {
            if (const auto* args =
                    std::get_if<flutter::EncodableMap>(call.arguments())) {
              ApplyWidgetConfig(*args);
            }
          }
          result->Success();
        } else if (call.method_name() == "applyBehaviorConfig") {
          if (const auto* args =
                  std::get_if<flutter::EncodableMap>(call.arguments())) {
            ApplyBehaviorConfig(*args);
          }
          result->Success();
        } else if (call.method_name() == "setLaunchAtStartup") {
          const bool enabled =
              call.arguments() && std::holds_alternative<bool>(*call.arguments())
                  ? std::get<bool>(*call.arguments())
                  : false;
          std::string error;
          if (SetLaunchAtStartup(enabled, &error)) {
            result->Success();
          } else {
            result->Error("STARTUP_ERROR", error);
          }
        } else {
          result->NotImplemented();
        }
      });

  if (!is_settings_window_) {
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
  if (!is_settings_window_) {
    HWND settings_hwnd = ::FindWindowW(kWindowClassName, kSettingsWindowTitle);
    if (settings_hwnd != nullptr) {
      ::PostMessageW(settings_hwnd, kForceCloseSettingsMessage, 0, 0);
    }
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
        RestoreClockVisibility();
        OpenSettingsWindow(current_theme_mode_);
      } else if (lparam == WM_RBUTTONUP || lparam == WM_CONTEXTMENU) {
        ShowTrayContextMenu();
      }
      return 0;

    case kForceCloseSettingsMessage:
      if (is_settings_window_) {
        ::DestroyWindow(hwnd);
        return 0;
      }
      break;

    case WM_COPYDATA:
      if (!is_settings_window_ && lparam != 0) {
        const auto* cds = reinterpret_cast<const COPYDATASTRUCT*>(lparam);
        const std::string payload(
            cds->lpData ? static_cast<const char*>(cds->lpData) : "",
            cds->cbData);
        switch (cds->dwData) {
          case kIpcThemeChanged:
            NotifyThemeChanged(payload);
            return TRUE;
          case kIpcCountdownConfig:
            NotifyCountdownConfigChanged(payload);
            return TRUE;
          case kIpcStartupBehavior:
            NotifyStartupBehaviorChanged(payload);
            return TRUE;
          case kIpcWidgetConfig:
            NotifyWidgetConfigChanged(payload, false);
            return TRUE;
          case kIpcWidgetReposition:
            NotifyWidgetConfigChanged(payload, true);
            return TRUE;
        }
      }
      break;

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

    case WM_GETMINMAXINFO:
      if (!is_settings_window_) {
        auto* mmi = reinterpret_cast<MINMAXINFO*>(lparam);
        HMONITOR monitor = MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
        UINT dpi = FlutterDesktopGetDpiForMonitor(monitor);
        double scale = dpi / 96.0;
        mmi->ptMinTrackSize.x = static_cast<LONG>(320 * scale);
        mmi->ptMinTrackSize.y = static_cast<LONG>(100 * scale);
        return 0;
      }
      break;

    case WM_EXITSIZEMOVE:
      if (!is_settings_window_ && window_channel_) {
        RECT rect{};
        if (::GetWindowRect(hwnd, &rect)) {
          if (remember_widget_position_) {
            flutter::EncodableMap payload;
            payload[flutter::EncodableValue("x")] =
                flutter::EncodableValue(static_cast<int>(rect.left));
            payload[flutter::EncodableValue("y")] =
                flutter::EncodableValue(static_cast<int>(rect.top));
            window_channel_->InvokeMethod(
                "onWidgetPositionChanged",
                std::make_unique<flutter::EncodableValue>(payload));
          }
          if (allow_manual_resizing_) {
            HMONITOR monitor =
                MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
            UINT dpi = FlutterDesktopGetDpiForMonitor(monitor);
            double scale = dpi / 96.0;
            flutter::EncodableMap size_payload;
            size_payload[flutter::EncodableValue("width")] =
                flutter::EncodableValue(
                    static_cast<double>((rect.right - rect.left) / scale));
            size_payload[flutter::EncodableValue("height")] =
                flutter::EncodableValue(
                    static_cast<double>((rect.bottom - rect.top) / scale));
            window_channel_->InvokeMethod(
                "onWidgetSizeChanged",
                std::make_unique<flutter::EncodableValue>(size_payload));
          }
        }
      }
      break;

    case WM_CLOSE:
      if (is_settings_window_ && close_to_tray_) {
        ::ShowWindow(hwnd, SW_HIDE);
        return 0;
      }
      break;

    case WM_SYSCOMMAND:
      if (is_settings_window_ && minimize_to_tray_ &&
          (wparam & 0xFFF0) == SC_MINIMIZE) {
        ::ShowWindow(hwnd, SW_HIDE);
        return 0;
      }
      break;

    case WM_POWERBROADCAST:
      if (!is_settings_window_ && window_channel_ &&
          (wparam == PBT_APMRESUMEAUTOMATIC || wparam == PBT_APMRESUMESUSPEND)) {
        window_channel_->InvokeMethod("onPowerResume", nullptr);
      }
      break;

    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
