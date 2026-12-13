cmake_minimum_required(VERSION 4.5)

project(CmakeModule LANGUAGES CXX)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(app main.cpp)
target_sources(
  app PUBLIC
  FILE_SET CXX_MODULES FILES
  test.cpp add.cpp
)

target_link_options(app PRIVATE -fuse-ld=lld)
target_link_libraries(app PRIVATE stdc++exp)
