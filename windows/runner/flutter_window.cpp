#include "flutter_window.h"

#include <flutter/event_channel.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>

#include <optional>

#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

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

  // Method Channel Setup
  flutter::MethodChannel<> channel(
      flutter_controller_->engine()->messenger(), "com.example.aura_wallpaper/wallpaper",
      &flutter::StandardMethodCodec::GetInstance());

  channel.SetMethodCallHandler(
      [](const flutter::MethodCall<>& call,
         std::unique_ptr<flutter::MethodResult<>> result) {
        if (call.method_name() == "setWallpaper") {
          const auto* arguments = std::get_if<flutter::EncodableMap>(call.arguments());
          if (arguments) {
            auto it = arguments->find(flutter::EncodableValue("filePath"));
            if (it != arguments->end() && std::holds_alternative<std::string>(it->second)) {
              std::string file_path = std::get<std::string>(it->second);
              
              // Convert std::string to std::wstring for Windows API
              int size_needed = MultiByteToWideChar(CP_UTF8, 0, &file_path[0], (int)file_path.size(), NULL, 0);
              std::wstring wstrTo(size_needed, 0);
              MultiByteToWideChar(CP_UTF8, 0, &file_path[0], (int)file_path.size(), &wstrTo[0], size_needed);

              bool success = SystemParametersInfoW(SPI_SETDESKWALLPAPER, 0, (void*)wstrTo.c_str(), SPIF_UPDATEINIFILE | SPIF_SENDCHANGE);
              if (success) {
                 result->Success(flutter::EncodableValue(true));
              } else {
                 result->Error("WINDOWS_ERROR", "Failed to set wallpaper");
              }
            } else {
               result->Error("INVALID_ARGUMENT", "File path is missing or invalid");
            }
          } else {
             result->Error("INVALID_ARGUMENT", "Arguments missing");
          }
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
