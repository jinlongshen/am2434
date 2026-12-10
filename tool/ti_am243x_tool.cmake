set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR cortex-r5)
set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

set(TI_ARM_CLANG_ROOT
    "$ENV{HOME}/ti/ccs2031/ccs/tools/compiler/ti-cgt-armllvm_4.0.4.LTS"
    CACHE PATH "TI Arm Clang installation")
list(APPEND CMAKE_TRY_COMPILE_PLATFORM_VARIABLES TI_ARM_CLANG_ROOT)

set(CMAKE_C_COMPILER "${TI_ARM_CLANG_ROOT}/bin/tiarmclang")
set(CMAKE_CXX_COMPILER "${TI_ARM_CLANG_ROOT}/bin/tiarmclang")
set(CMAKE_ASM_COMPILER "${TI_ARM_CLANG_ROOT}/bin/tiarmclang")
# TI Arm Clang uses Clang's integrated assembler.
set(CMAKE_ASM_COMPILER_ID Clang)

set(_am243x_arch_flags "-mcpu=cortex-r5 -mthumb -mfpu=vfpv3-d16 -mfloat-abi=hard")
set(CMAKE_C_FLAGS_INIT "${_am243x_arch_flags}")
set(CMAKE_CXX_FLAGS_INIT "${_am243x_arch_flags}")
set(CMAKE_ASM_FLAGS_INIT "${_am243x_arch_flags}")

# Use TI's archiver for compiler checks and SDK-compatible static archives.
set(CMAKE_AR "${TI_ARM_CLANG_ROOT}/bin/tiarmar")
foreach(language IN ITEMS C CXX)
    set(CMAKE_${language}_ARCHIVE_CREATE "<CMAKE_AR> qc <TARGET> <LINK_FLAGS> <OBJECTS>")
    set(CMAKE_${language}_ARCHIVE_APPEND "<CMAKE_AR> q <TARGET> <LINK_FLAGS> <OBJECTS>")
    set(CMAKE_${language}_ARCHIVE_FINISH "<CMAKE_AR> s <TARGET>")
endforeach()
