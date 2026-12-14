# ##################################################################
# Areg SDK demo: a CMake project that integrates Areg SDK.
#
# Areg SDK is taken from the first that applies:
#   1. a local source tree:  -DFETCHCONTENT_SOURCE_DIR_AREG=<path to areg-sdk>
#   2. an installed package: find_package(areg CONFIG), for example from vcpkg
#      or 'cmake --install', with -DCMAKE_PREFIX_PATH=<prefix> if needed;
#   3. the Git repository:   AREG_SDK_GIT_REPO at AREG_SDK_GIT_TAG.
# ##################################################################

cmake_minimum_required(VERSION 3.25)

project(areg-sdk-demo VERSION 2.0.0 LANGUAGES C CXX)

set(AREG_SDK_GIT_REPO "https://github.com/aregtech/areg-sdk.git" CACHE STRING "Git repository to fetch Areg SDK from")
set(AREG_SDK_GIT_TAG  "master" CACHE STRING "Branch or tag of Areg SDK to fetch, for example 'master' or 'v2.0.0'")

# All demo executables, Areg shared libraries and tools go to one folder.
if (NOT CMAKE_RUNTIME_OUTPUT_DIRECTORY)
    set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
endif()

include(FetchContent)
FetchContent_Declare(areg
    GIT_REPOSITORY  "${AREG_SDK_GIT_REPO}"
    GIT_TAG         "${AREG_SDK_GIT_TAG}"
    GIT_SHALLOW     TRUE
    FIND_PACKAGE_ARGS CONFIG
)
FetchContent_MakeAvailable(areg)

if (areg_FOUND)
    message(STATUS "Demo: >>> Using the installed Areg SDK package from '${areg_DIR}'")
else()
    message(STATUS "Demo: >>> Using Areg SDK sources from '${areg_SOURCE_DIR}'")
endif()

include("${CMAKE_CURRENT_LIST_DIR}/demo/CMakeLists.txt")
