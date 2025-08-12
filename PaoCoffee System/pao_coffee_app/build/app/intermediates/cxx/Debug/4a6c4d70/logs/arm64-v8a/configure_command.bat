@echo off
"C:\\Users\\LENOVO\\AppData\\Local\\Android\\sdk\\cmake\\3.22.1\\bin\\cmake.exe" ^
  "-HC:\\Users\\LENOVO\\Downloads\\devflutter\\flutter\\packages\\flutter_tools\\gradle\\src\\main\\groovy" ^
  "-DCMAKE_SYSTEM_NAME=Android" ^
  "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON" ^
  "-DCMAKE_SYSTEM_VERSION=21" ^
  "-DANDROID_PLATFORM=android-21" ^
  "-DANDROID_ABI=arm64-v8a" ^
  "-DCMAKE_ANDROID_ARCH_ABI=arm64-v8a" ^
  "-DANDROID_NDK=C:\\Users\\LENOVO\\AppData\\Local\\Android\\sdk\\ndk\\26.3.11579264" ^
  "-DCMAKE_ANDROID_NDK=C:\\Users\\LENOVO\\AppData\\Local\\Android\\sdk\\ndk\\26.3.11579264" ^
  "-DCMAKE_TOOLCHAIN_FILE=C:\\Users\\LENOVO\\AppData\\Local\\Android\\sdk\\ndk\\26.3.11579264\\build\\cmake\\android.toolchain.cmake" ^
  "-DCMAKE_MAKE_PROGRAM=C:\\Users\\LENOVO\\AppData\\Local\\Android\\sdk\\cmake\\3.22.1\\bin\\ninja.exe" ^
  "-DCMAKE_LIBRARY_OUTPUT_DIRECTORY=D:\\Workspace\\VS code\\Thesis\\11218417_NguyenHanhPhuong_XaydungungdungquanlycuahangcaphePaoCoffee\\PaoCoffee System\\pao_coffee_app\\build\\app\\intermediates\\cxx\\Debug\\4a6c4d70\\obj\\arm64-v8a" ^
  "-DCMAKE_RUNTIME_OUTPUT_DIRECTORY=D:\\Workspace\\VS code\\Thesis\\11218417_NguyenHanhPhuong_XaydungungdungquanlycuahangcaphePaoCoffee\\PaoCoffee System\\pao_coffee_app\\build\\app\\intermediates\\cxx\\Debug\\4a6c4d70\\obj\\arm64-v8a" ^
  "-DCMAKE_BUILD_TYPE=Debug" ^
  "-BD:\\Workspace\\VS code\\Thesis\\11218417_NguyenHanhPhuong_XaydungungdungquanlycuahangcaphePaoCoffee\\PaoCoffee System\\pao_coffee_app\\android\\app\\.cxx\\Debug\\4a6c4d70\\arm64-v8a" ^
  -GNinja ^
  -Wno-dev ^
  --no-warn-unused-cli
