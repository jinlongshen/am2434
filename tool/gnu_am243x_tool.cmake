set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR cortex-r5)
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

set(ARM_GNU_TOOLCHAIN_ROOT "" CACHE PATH "GNU Arm toolchain installation")
list(APPEND CMAKE_TRY_COMPILE_PLATFORM_VARIABLES ARM_GNU_TOOLCHAIN_ROOT)

if(ARM_GNU_TOOLCHAIN_ROOT)
    find_program(CMAKE_C_COMPILER arm-none-eabi-gcc
        PATHS "${ARM_GNU_TOOLCHAIN_ROOT}/bin" NO_DEFAULT_PATH REQUIRED)
else()
    find_program(CMAKE_C_COMPILER arm-none-eabi-gcc REQUIRED)
endif()

get_filename_component(_arm_gnu_bin "${CMAKE_C_COMPILER}" DIRECTORY)
find_program(CMAKE_CXX_COMPILER arm-none-eabi-g++
    PATHS "${_arm_gnu_bin}" NO_DEFAULT_PATH REQUIRED)
set(CMAKE_ASM_COMPILER "${CMAKE_C_COMPILER}" CACHE FILEPATH "GNU Arm assembly driver")

find_program(CMAKE_AR arm-none-eabi-ar PATHS "${_arm_gnu_bin}" NO_DEFAULT_PATH REQUIRED)
find_program(CMAKE_RANLIB arm-none-eabi-ranlib PATHS "${_arm_gnu_bin}" NO_DEFAULT_PATH REQUIRED)
find_program(CMAKE_OBJCOPY arm-none-eabi-objcopy PATHS "${_arm_gnu_bin}" NO_DEFAULT_PATH REQUIRED)
find_program(CMAKE_OBJDUMP arm-none-eabi-objdump PATHS "${_arm_gnu_bin}" NO_DEFAULT_PATH REQUIRED)
find_program(CMAKE_SIZE arm-none-eabi-size PATHS "${_arm_gnu_bin}" NO_DEFAULT_PATH REQUIRED)

# Match the instruction set and floating-point ABI of TI's AM243x R5F example.
set(_am243x_arch_flags "-mcpu=cortex-r5 -mthumb -mfpu=vfpv3-d16 -mfloat-abi=hard")
set(CMAKE_C_FLAGS_INIT "${_am243x_arch_flags}")
set(CMAKE_CXX_FLAGS_INIT "${_am243x_arch_flags}")
set(CMAKE_ASM_FLAGS_INIT "${_am243x_arch_flags}")
