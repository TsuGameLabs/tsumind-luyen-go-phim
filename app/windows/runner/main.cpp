#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

namespace {

constexpr const wchar_t kTitle[] = L"Luy\u1EC7n G\u00F5 Ph\u00EDm";

// Bộ cài (packaging/windows/luyen-go-phim.iss) chờ mutex này được nhả rồi mới
// thay tệp: đổi tên ở đây thì đổi cả ở đó.
constexpr const wchar_t kMutexName[] = L"TsuMIND.LuyenGoPhim";

// Đưa cửa sổ đang mở lên trước.
void ActivateRunningInstance() {
  HWND window = ::FindWindow(L"FLUTTER_RUNNER_WIN32_WINDOW", kTitle);
  if (window == nullptr) {
    return;
  }
  if (::IsIconic(window)) {
    ::ShowWindow(window, SW_RESTORE);
  }
  ::SetForegroundWindow(window);
}

}  // namespace

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Mỗi phiên đăng nhập chỉ một cửa sổ, để hai bản không ghi đè tiến độ của
  // nhau. Windows tự nhả mutex khi tiến trình thoát, kể cả khi bị tắt ngang.
  HANDLE mutex = ::CreateMutex(nullptr, FALSE, kMutexName);
  if (mutex != nullptr && ::GetLastError() == ERROR_ALREADY_EXISTS) {
    ActivateRunningInstance();
    ::CloseHandle(mutex);
    return EXIT_SUCCESS;
  }

  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  // Create() tự đặt cửa sổ giữa màn hình chính.
  Win32Window::Point origin(0, 0);
  Win32Window::Size size(1100, 760);
  if (!window.Create(kTitle, origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}
