# Include after project() and before declaring firmware targets.
add_compile_definitions(SOC_AM243X)
add_compile_options(
    "$<$<COMPILE_LANGUAGE:C,CXX>:-ffunction-sections;-fdata-sections>"
    "$<$<COMPILE_LANGUAGE:CXX>:-fno-exceptions>"
    "$<$<COMPILE_LANGUAGE:CXX>:-fno-rtti>"
)
add_link_options(LINKER:--gc-sections)

# Provide the startup sources, GNU linker script, and SDK libraries on the
# firmware target. Compile TI and Beckhoff sources in their own targets.
