# GrowSync-patched flutter_blue_plus_winrt for VS2019:
# Official package forces C++20 which breaks older Windows SDK cppwinrt.
# Compile as C++17 with /await so WinRT coroutines work on VS2019 Build Tools.
cmake_minimum_required(VERSION 3.14)

set(PROJECT_NAME "flutter_blue_plus_winrt")
project(${PROJECT_NAME} LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

cmake_policy(VERSION 3.14...3.25)

set(PLUGIN_NAME "flutter_blue_plus_winrt_plugin")

list(APPEND PLUGIN_SOURCES
  "flutter_blue_plus_winrt_plugin.cpp"
  "flutter_blue_plus_winrt_plugin.h"
)

add_library(${PLUGIN_NAME} SHARED
  "include/flutter_blue_plus_winrt/flutter_blue_plus_plugin.h"
  "flutter_blue_plus_winrt_plugin_c_api.cpp"
  ${PLUGIN_SOURCES}
)

apply_standard_settings(${PLUGIN_NAME})

set_target_properties(${PLUGIN_NAME} PROPERTIES
  CXX_VISIBILITY_PRESET hidden
  CXX_STANDARD 17
  CXX_STANDARD_REQUIRED ON)

target_compile_definitions(${PLUGIN_NAME} PRIVATE FLUTTER_PLUGIN_IMPL)
target_compile_features(${PLUGIN_NAME} PUBLIC cxx_std_17)

# Enable legacy MSVC coroutine support required by Windows SDK cppwinrt headers.
target_compile_options(${PLUGIN_NAME} PRIVATE /await /bigobj)

target_include_directories(${PLUGIN_NAME} INTERFACE
  "${CMAKE_CURRENT_SOURCE_DIR}/include")

target_link_libraries(${PLUGIN_NAME} PRIVATE
  flutter
  flutter_wrapper_plugin
  runtimeobject
  ole32
  windowsapp
)

set(flutter_blue_plus_winrt_bundled_libraries
  ""
  PARENT_SCOPE
)
