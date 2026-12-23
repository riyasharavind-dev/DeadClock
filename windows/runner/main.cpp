#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Ensure only one DEADclock process and tray icon exists.
  HANDLE instance_mutex =
      ::CreateMutexW(nullptr, TRUE, L"Local\\DEADclock_SingleInstance_Mutex");
  if (instance_mutex != nullptr &&
      ::GetLastError() == ERROR_ALREADY_EXISTS) {
    ::CloseHandle(instance_mutex);
    return EXIT_SUCCESS;
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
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
    return EXIT_FAILURE;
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
