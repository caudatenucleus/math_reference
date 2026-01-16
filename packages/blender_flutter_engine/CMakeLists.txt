cmake_minimum_required(VERSION 3.10)
project(blender_core VERSION 0.1.0 LANGUAGES CXX C)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

# ---------------------------------------------------------------------------
# Dependencies: Blender Source & SymEngine
# ---------------------------------------------------------------------------
set(BLENDER_SRC_DIR "${CMAKE_SOURCE_DIR}/external/blender")
set(SYMENGINE_DIR "${CMAKE_SOURCE_DIR}/external/symengine")

# ---------------------------------------------------------------------------
# Sources
# ---------------------------------------------------------------------------
file(GLOB_RECURSE SOURCES "src/*.cpp" "src/*.c")

# ---------------------------------------------------------------------------
# Library Target
# ---------------------------------------------------------------------------
add_library(blender_core SHARED ${SOURCES})

target_include_directories(blender_core PUBLIC
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
    $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src>
    $<INSTALL_INTERFACE:include>
)
target_include_directories(blender_core PRIVATE
    ${BLENDER_SRC_DIR}/source
    ${SYMENGINE_DIR}/include
)

# ---------------------------------------------------------------------------
# Definitions
# ---------------------------------------------------------------------------
# Export logic is handled in blender_types.h for now

# ---------------------------------------------------------------------------
# Testing (GoogleTest)
# ---------------------------------------------------------------------------
include(FetchContent)
FetchContent_Declare(
  googletest
  URL https://github.com/google/googletest/archive/refs/tags/v1.14.0.zip
)
# Prevent overriding the parent project's compiler/linker settings on Windows
set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
FetchContent_MakeAvailable(googletest)

enable_testing()

add_executable(blender_core_test test/blender_core_test.cc)
target_link_libraries(blender_core_test PRIVATE blender_core gtest_main)
# Ensure the test can find the shared library
target_include_directories(blender_core_test PRIVATE include)
