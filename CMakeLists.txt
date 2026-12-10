cmake_minimum_required(VERSION 3.20)

if(NOT DEFINED CMAKE_TOOLCHAIN_FILE)
    set(CMAKE_TOOLCHAIN_FILE "${CMAKE_CURRENT_LIST_DIR}/tool/ti_am243x_tool.cmake")
endif()
project(am2434 LANGUAGES C CXX ASM)

if(NOT CMAKE_C_COMPILER_ID MATCHES "^(Clang|TIClang)$" OR NOT DEFINED TI_ARM_CLANG_ROOT)
    message(FATAL_ERROR "The Hello World target uses the TI Arm Clang SDK libraries and linker script.")
endif()

set(MCU_PLUS_SDK_PATH "$ENV{HOME}/ti/mcu_plus_sdk_am243x_12_01_00_33"
    CACHE PATH "AM243x MCU+ SDK installation")
set(SYSCONFIG_PATH "$ENV{HOME}/ti/sysconfig_1.27.0"
    CACHE PATH "TI SysConfig installation")
find_package(Python3 REQUIRED COMPONENTS Interpreter)
add_subdirectory(hello_world)
