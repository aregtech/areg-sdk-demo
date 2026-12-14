# ###########################################################################
# List of demo projects to build
# ###########################################################################

# Warnings of the MFC and generated sources that the demos do not fix.
if (NOT DEFINED AREG_OPT_DISABLE_WARN_EXAMPLES)
    set(AREG_OPT_DISABLE_WARN_EXAMPLES)
    if (CMAKE_CXX_COMPILER_ID STREQUAL "Clang")
        list(APPEND AREG_OPT_DISABLE_WARN_EXAMPLES
                -Wno-cast-function-type
                -Wno-cast-qual
                -Wno-disabled-macro-expansion
                -Wno-extra-semi-stmt
                -Wno-keyword-macro
                -Wno-sign-conversion
                -Wno-unused-local-typedef
                -Wno-unused-macros
                -Wno-unused-parameter
        )
    endif()
endif()

# Demo projects with specific design must be included one by one.
include(${CMAKE_CURRENT_LIST_DIR}/01_minimalrpc/CMakeLists.txt)
include(${CMAKE_CURRENT_LIST_DIR}/02_minimalipc/CMakeLists.txt)
include(${CMAKE_CURRENT_LIST_DIR}/03_helloservice/CMakeLists.txt)
include(${CMAKE_CURRENT_LIST_DIR}/07_logging/CMakeLists.txt)
include(${CMAKE_CURRENT_LIST_DIR}/08_timer/CMakeLists.txt)
include(${CMAKE_CURRENT_LIST_DIR}/13_locsvc/CMakeLists.txt)
include(${CMAKE_CURRENT_LIST_DIR}/15_pubsvc/CMakeLists.txt)
include(${CMAKE_CURRENT_LIST_DIR}/19_pubfsm/CMakeLists.txt)
include(${CMAKE_CURRENT_LIST_DIR}/22_pubwatchdog/CMakeLists.txt)
include(${CMAKE_CURRENT_LIST_DIR}/24_pubunblock/CMakeLists.txt)
include(${CMAKE_CURRENT_LIST_DIR}/26_pubsubmix/CMakeLists.txt)
include(${CMAKE_CURRENT_LIST_DIR}/28_stlsync/CMakeLists.txt)

if (WIN32)
    # The MFC based demo, built only when MFC is installed.
    find_package(MFC)
    if (MFC_FOUND)
        include(${CMAKE_CURRENT_LIST_DIR}/20_winchat/CMakeLists.txt)
    else()
        message(NOTICE " Areg Demo: >>> MFC is not installed, skipping ${CMAKE_CURRENT_LIST_DIR}/20_winchat")
    endif()
endif()
