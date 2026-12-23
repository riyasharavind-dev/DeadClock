#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/encodable_value.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>
#include <shellapi.h>

#include <memory>
#include <string>

#include "win32_window.h"

// A window that hosts a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

  void SetPrimaryWindow(FlutterWindow* primary_window);
  void NotifyThemeChanged(const std::string& theme_mode);

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  void OpenSettingsWindow(const std::string& theme_mode);
  void AddTrayIcon();
  void RemoveTrayIcon();
  void ShowTrayContextMenu();
  void ToggleClockVisibility();

  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  // Channel for native desktop window interactions.
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      window_channel_;

  // Secondary Settings window owned by the primary Clock window.
  std::unique_ptr<FlutterWindow> settings_window_;

  // Non-owning pointer back to the primary Clock window from Settings.
  FlutterWindow* primary_window_ = nullptr;

  // Tracks the active theme mode so tray-initiated Settings opens with it.
  std::string current_theme_mode_ = "light";

  // System tray icon state (only used by the primary Clock window).
  NOTIFYICONDATAW tray_icon_data_{};
  bool tray_icon_added_ = false;
  UINT taskbar_created_message_ = 0;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
