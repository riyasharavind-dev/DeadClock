#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include <algorithm>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();
  const bool is_settings_mode =
      std::find(command_line_arguments.begin(), command_line_arguments.end(),
                "--settings") != command_line_arguments.end();

  // Ensure only one instance of the respective window (Clock or Settings) runs.
  const wchar_t* mutex_name = is_settings_mode
                                  ? L"Local\\DEADclock_Settings_Mutex"
                                  : L"Local\\DEADclock_SingleInstance_Mutex";
  HANDLE instance_mutex = ::CreateMutexW(nullptr, TRUE, mutex_name);
  if (instance_mutex != nullptr &&
      ::GetLastError() == ERROR_ALREADY_EXISTS) {
    if (is_settings_mode) {
      HWND existing = ::FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW",
                                    L"DEADclock - Settings");
      if (existing != nullptr) {
        ::ShowWindow(existing, SW_RESTORE);
        ::SetForegroundWindow(existing);
      }
    }
    ::CloseHandle(instance_mutex);
    return EXIT_SUCCESS;
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");
  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);

  if (is_settings_mode) {
    window.SetFloatingWidget(false);
    window.SetSettingsMode(true);
    Win32Window::Point origin(120, 120);
    Win32Window::Size size(500, 400);
    if (!window.Create(L"DEADclock - Settings", origin, size)) {
      ::CoUninitialize();
      if (instance_mutex != nullptr) {
        ::ReleaseMutex(instance_mutex);
        ::CloseHandle(instance_mutex);
      }
      return EXIT_FAILURE;
    }
  } else {
    const int widget_width = 420;
    const int widget_height = 130;
    const int screen_margin = 24;

    RECT work_area{};
    int origin_x = 40;
    int origin_y = 40;
    if (::SystemParametersInfo(SPI_GETWORKAREA, 0, &work_area, 0)) {
      UINT dpi = ::GetDpiForSystem();
      double scale = dpi / 96.0;
      int scaled_width = static_cast<int>(widget_width * scale);
      int scaled_margin = static_cast<int>(screen_margin * scale);
      origin_x = static_cast<int>(
          (work_area.right - scaled_width - scaled_margin) / scale);
      origin_y = static_cast<int>((work_area.top + scaled_margin) / scale);
    }

    Win32Window::Point origin(origin_x, origin_y);
    Win32Window::Size size(widget_width, widget_height);
    if (!window.Create(L"DEADclock", origin, size)) {
      ::CoUninitialize();
      if (instance_mutex != nullptr) {
        ::ReleaseMutex(instance_mutex);
        ::CloseHandle(instance_mutex);
      }
      return EXIT_FAILURE;
    }
  }

  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  if (instance_mutex != nullptr) {
    ::ReleaseMutex(instance_mutex);
    ::CloseHandle(instance_mutex);
  }
  return EXIT_SUCCESS;
}
