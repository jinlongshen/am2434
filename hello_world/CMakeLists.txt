set(sdk "${MCU_PLUS_SDK_PATH}")
set(config_dir "${CMAKE_CURRENT_SOURCE_DIR}/config")
set(sysconfig_input "${config_dir}/example.syscfg")
set(generated "${CMAKE_CURRENT_BINARY_DIR}/generated")
set(sysconfig_node "${SYSCONFIG_PATH}/nodejs/node")
set(sysconfig_cli "${SYSCONFIG_PATH}/dist/cli.js")
set(sysconfig_product "${sdk}/.metadata/product.json")

foreach(required_file IN ITEMS "${sysconfig_node}" "${sysconfig_cli}"
        "${sysconfig_product}")
    if(NOT EXISTS "${required_file}")
        message(FATAL_ERROR "Missing ${required_file}. Check MCU_PLUS_SDK_PATH and SYSCONFIG_PATH.")
    endif()
endforeach()

set(generated_sources
    "${generated}/ti_drivers_config.c"
    "${generated}/ti_drivers_open_close.c"
    "${generated}/ti_board_config.c"
    "${generated}/ti_board_open_close.c"
    "${generated}/ti_dpl_config.c"
    "${generated}/ti_pinmux_config.c"
    "${generated}/ti_power_clock_config.c"
)
set(generated_headers
    "${generated}/ti_drivers_config.h"
    "${generated}/ti_drivers_open_close.h"
    "${generated}/ti_board_config.h"
    "${generated}/ti_board_open_close.h"
    "${generated}/ti_dpl_config.h"
)
set(linker_script "${config_dir}/linker.cmd")

add_custom_command(
    OUTPUT ${generated_sources} ${generated_headers}
    COMMAND "${CMAKE_COMMAND}" -E make_directory "${generated}"
    COMMAND "${sysconfig_node}" "${sysconfig_cli}"
        --product "${sysconfig_product}" --context r5fss0-0 --part ALX --package ALX
        --output "${generated}" "${sysconfig_input}"
    DEPENDS "${sysconfig_input}" "${sysconfig_product}" "${sysconfig_cli}"
    VERBATIM
)

add_executable(hello_world
    src/FaultReport.cpp
    src/LifeCycleDemo.cpp
    src/main.cpp
    startup/boot_armv7r.c
    startup/boot_armv7r_asm.S
    startup/HwiP_armv7r_vectors_freertos_asm.S
    ${generated_sources}
    ${generated_headers}
    "${linker_script}"
)
set_target_properties(hello_world PROPERTIES OUTPUT_NAME hello_world SUFFIX ".out" LINKER_LANGUAGE C)
# Relink whenever the repository-owned memory map changes.
set_property(TARGET hello_world APPEND PROPERTY LINK_DEPENDS "${linker_script}")
target_include_directories(hello_world PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/inc")
target_include_directories(hello_world SYSTEM PRIVATE
    "${generated}"
    "${sdk}/source"
    "${sdk}/source/kernel/freertos/FreeRTOS-Kernel/include"
    "${sdk}/source/kernel/freertos/portable/TI_ARM_CLANG/ARM_CR5F"
    "${sdk}/source/kernel/freertos/config/am243x/r5f"
)
target_compile_definitions(hello_world PRIVATE SOC_AM243X OS_FREERTOS)
target_compile_features(hello_world PRIVATE cxx_std_17)
target_compile_options(hello_world PRIVATE
    -g -Os
    "$<$<COMPILE_LANGUAGE:CXX>:-Wall;-Wextra;-Werror;-fno-exceptions;-fno-rtti>"
)
target_link_options(hello_world PRIVATE
    LINKER:--diag_suppress=10063
    LINKER:--ram_model
    LINKER:--reread_libs
    "LINKER:-m=${CMAKE_CURRENT_BINARY_DIR}/hello_world.map"
    "${linker_script}"
)
target_link_libraries(hello_world PRIVATE
    "${sdk}/source/kernel/freertos/lib/freertos.am243x.r5f.ti-arm-clang.release.lib"
    "${sdk}/source/drivers/lib/drivers.am243x.r5f.ti-arm-clang.freertos.release.lib"
    "${sdk}/source/board/lib/board.am243x.r5f.ti-arm-clang.freertos.release.lib"
    "${TI_ARM_CLANG_ROOT}/lib/libc.a"
    "${TI_ARM_CLANG_ROOT}/lib/libsysbm.a"
)

set(image_generator "${sdk}/tools/boot/multicore-elf/genimage_am64x.py")
set(signing_script "${PROJECT_SOURCE_DIR}/tool/signing/appimage_x509_cert_gen.py")
set(HS_FS_SIGNING_KEY
    "${sdk}/source/security/security_common/tools/boot/signing/app_degenerateKey.pem"
    CACHE FILEPATH "Signing key for the HS-FS application image")
set(split_data_script "${PROJECT_SOURCE_DIR}/tool/split_flash_data.py")
set(flash_data_offset "0x100000")
math(EXPR flash_data_address "0x60000000 + ${flash_data_offset}" OUTPUT_FORMAT HEXADECIMAL)
set(flash_data "${CMAKE_CURRENT_BINARY_DIR}/hello_world.data.bin")
set(boot_elf "${CMAKE_CURRENT_BINARY_DIR}/hello_world.boot.out")
set(raw_image "${CMAKE_CURRENT_BINARY_DIR}/hello_world.mcelf")
set(flash_image "${raw_image}.hs_fs")
# SDK boot-image ID 4 corresponds to r5fss0-0. The linker map runs this program from RAM.
add_custom_command(
    OUTPUT "${flash_image}" "${flash_data}"
    BYPRODUCTS "${raw_image}" "${boot_elf}"
    COMMAND "${Python3_EXECUTABLE}" "${split_data_script}"
        "$<TARGET_FILE:hello_world>" "${boot_elf}" "${flash_data}" "${flash_data_address}"
    COMMAND "${Python3_EXECUTABLE}" "${image_generator}"
        "--core-img=4:${boot_elf}" "--output=${raw_image}"
    COMMAND "${Python3_EXECUTABLE}" "${signing_script}" --bin "${raw_image}"
        --authtype 1 --key "${HS_FS_SIGNING_KEY}" --output "${flash_image}"
    DEPENDS hello_world "${split_data_script}" "${image_generator}" "${signing_script}" "${HS_FS_SIGNING_KEY}"
    VERBATIM
)
add_custom_target(hello_world_image ALL DEPENDS "${flash_image}" "${flash_data}")

configure_file("${config_dir}/flash.cfg.in" flash.cfg @ONLY)
