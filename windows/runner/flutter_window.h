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

  void SetSettingsMode(bool is_settings);
  void NotifyThemeChanged(const std::string& theme_mode);
  void NotifyCountdownConfigChanged(const std::string& json_config);
  void NotifyStartupBehaviorChanged(const std::string& json_config);
  void NotifyWidgetConfigChanged(const std::string& json_config,
                                 bool reposition);

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  void OpenSettingsWindow(const std::string& theme_mode);
  void SendIpcToPrimary(ULONG_PTR message_type, const std::string& payload);
  void AddTrayIcon();
  void RemoveTrayIcon();
  void ShowTrayContextMenu();
  void ToggleClockVisibility();
  void RestoreClockVisibility();
  void ApplyBehaviorConfig(const flutter::EncodableMap& args);
  void ApplyWidgetConfig(const flutter::EncodableMap& args);
  bool SetLaunchAtStartup(bool enabled, std::string* error_out);

  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  // Channel for native desktop window interactions.
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      window_channel_;

  // True when this process hosts the Settings window rather than the Clock.
  bool is_settings_window_ = false;

  // Tracks the active theme mode so tray-initiated Settings opens with it.
  std::string current_theme_mode_ = "light";

  // System tray icon state (only used by the primary Clock window).
  NOTIFYICONDATAW tray_icon_data_{};
  bool tray_icon_added_ = false;
  UINT taskbar_created_message_ = 0;

  // Startup & Behavior flags.
  bool close_to_tray_ = true;
  bool minimize_to_tray_ = true;
  bool remember_widget_position_ = true;
  bool initial_behavior_applied_ = false;
  bool allow_manual_resizing_ = false;
  bool initial_widget_applied_ = false;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
