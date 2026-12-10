if(NOT CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
    message(FATAL_ERROR "gnu_build_rules.cmake requires GNU C++.")
endif()

set(GNU_CXX_STANDARD 23 CACHE STRING
    "C++ standard selected for the GNU Arm toolchain")
set_property(CACHE GNU_CXX_STANDARD PROPERTY STRINGS 17 20 23)
if(NOT GNU_CXX_STANDARD MATCHES "^(17|20|23)$")
    message(FATAL_ERROR "GNU_CXX_STANDARD must be 17, 20, or 23.")
endif()

set(CMAKE_CXX_STANDARD "${GNU_CXX_STANDARD}")
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_compile_options(
    "$<$<COMPILE_LANGUAGE:C>:-Wall>"
    "$<$<COMPILE_LANGUAGE:CXX>:-Wall>"
    "$<$<COMPILE_LANGUAGE:CXX>:-Wextra>"
    "$<$<COMPILE_LANGUAGE:CXX>:-Wpedantic>"
    "$<$<COMPILE_LANGUAGE:CXX>:-Werror>"
    "$<$<COMPILE_LANGUAGE:CXX>:-fno-exceptions>"
    "$<$<COMPILE_LANGUAGE:CXX>:-fno-rtti>"
    "$<$<COMPILE_LANGUAGE:CXX>:-fno-threadsafe-statics>"
)

# Standard C++ diagnostics
set(_NO_WARNING_EMPTY_BODY "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_EMPTY_BODY>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_EMPTY_BODY}>:-Wempty-body>"
    "$<${_NO_WARNING_EMPTY_BODY}:-Wno-empty-body>"
)

set(_NO_WARNING_CONVERSION "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_CONVERSION>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_CONVERSION}>:-Wconversion>"
    "$<${_NO_WARNING_CONVERSION}:-Wno-conversion>"
)

set(_NO_WARNING_SIGN_CONVERSION "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_SIGN_CONVERSION>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_SIGN_CONVERSION}>:-Wsign-conversion>"
    "$<${_NO_WARNING_SIGN_CONVERSION}:-Wno-sign-conversion>"
)

set(_NO_WARNING_SHADOW "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_SHADOW>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_SHADOW}>:-Wshadow>"
    "$<${_NO_WARNING_SHADOW}:-Wno-shadow>"
)

set(_NO_WARNING_UNDEF "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_UNDEF>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_UNDEF}>:-Wundef>"
    "$<${_NO_WARNING_UNDEF}:-Wno-undef>"
)

set(_NO_WARNING_DOUBLE_PROMOTION "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_DOUBLE_PROMOTION>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_DOUBLE_PROMOTION}>:-Wdouble-promotion>"
    "$<${_NO_WARNING_DOUBLE_PROMOTION}:-Wno-double-promotion>"
)

set(_NO_WARNING_FORMAT "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_FORMAT>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_FORMAT}>:-Wformat=2>"
    "$<${_NO_WARNING_FORMAT}:-Wno-format>"
)

set(_NO_WARNING_FORMAT_SECURITY "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_FORMAT_SECURITY>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_FORMAT_SECURITY}>:-Wformat-security>"
    "$<${_NO_WARNING_FORMAT_SECURITY}:-Wno-format-security>"
)

set(_NO_WARNING_NULL_DEREFERENCE "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_NULL_DEREFERENCE>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_NULL_DEREFERENCE}>:-Wnull-dereference>"
    "$<${_NO_WARNING_NULL_DEREFERENCE}:-Wno-null-dereference>"
)

set(_NO_WARNING_CAST_ALIGN "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_CAST_ALIGN>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_CAST_ALIGN}>:-Wcast-align=strict>"
    "$<${_NO_WARNING_CAST_ALIGN}:-Wno-cast-align>"
)

set(_NO_WARNING_CAST_QUAL "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_CAST_QUAL>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_CAST_QUAL}>:-Wcast-qual>"
    "$<${_NO_WARNING_CAST_QUAL}:-Wno-cast-qual>"
)

set(_NO_WARNING_OLD_STYLE_CAST "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_OLD_STYLE_CAST>>")
add_compile_options(
    "$<$<COMPILE_LANGUAGE:CXX>:$<$<NOT:${_NO_WARNING_OLD_STYLE_CAST}>:-Wold-style-cast>>"
    "$<$<COMPILE_LANGUAGE:CXX>:$<${_NO_WARNING_OLD_STYLE_CAST}:-Wno-old-style-cast>>"
)

set(_NO_WARNING_OVERLOADED_VIRTUAL "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_OVERLOADED_VIRTUAL>>")
add_compile_options(
    "$<$<COMPILE_LANGUAGE:CXX>:$<$<NOT:${_NO_WARNING_OVERLOADED_VIRTUAL}>:-Woverloaded-virtual>>"
    "$<$<COMPILE_LANGUAGE:CXX>:$<${_NO_WARNING_OVERLOADED_VIRTUAL}:-Wno-overloaded-virtual>>"
)

set(_NO_WARNING_NON_VIRTUAL_DTOR "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_NON_VIRTUAL_DTOR>>")
add_compile_options(
    "$<$<COMPILE_LANGUAGE:CXX>:$<$<NOT:${_NO_WARNING_NON_VIRTUAL_DTOR}>:-Wnon-virtual-dtor>>"
    "$<$<COMPILE_LANGUAGE:CXX>:$<${_NO_WARNING_NON_VIRTUAL_DTOR}:-Wno-non-virtual-dtor>>"
)

set(_NO_WARNING_EXTRA_SEMI "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_EXTRA_SEMI>>")
add_compile_options(
    "$<$<COMPILE_LANGUAGE:CXX>:$<$<NOT:${_NO_WARNING_EXTRA_SEMI}>:-Wextra-semi>>"
    "$<$<COMPILE_LANGUAGE:CXX>:$<${_NO_WARNING_EXTRA_SEMI}:-Wno-extra-semi>>"
)

set(_NO_WARNING_SWITCH_ENUM "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_SWITCH_ENUM>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_SWITCH_ENUM}>:-Wswitch-enum>"
    "$<${_NO_WARNING_SWITCH_ENUM}:-Wno-switch-enum>"
)

set(_NO_WARNING_FLOAT_EQUAL "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_FLOAT_EQUAL>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_FLOAT_EQUAL}>:-Wfloat-equal>"
    "$<${_NO_WARNING_FLOAT_EQUAL}:-Wno-float-equal>"
)

set(_NO_WARNING_ZERO_AS_NULL_POINTER_CONSTANT "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_ZERO_AS_NULL_POINTER_CONSTANT>>")
add_compile_options(
    "$<$<COMPILE_LANGUAGE:CXX>:$<$<NOT:${_NO_WARNING_ZERO_AS_NULL_POINTER_CONSTANT}>:-Wzero-as-null-pointer-constant>>"
    "$<$<COMPILE_LANGUAGE:CXX>:$<${_NO_WARNING_ZERO_AS_NULL_POINTER_CONSTANT}:-Wno-zero-as-null-pointer-constant>>"
)

set(_NO_WARNING_ARRAY_BOUNDS "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_ARRAY_BOUNDS>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_ARRAY_BOUNDS}>:-Warray-bounds=2>"
    "$<${_NO_WARNING_ARRAY_BOUNDS}:-Wno-array-bounds>"
)

set(_NO_WARNING_STRINGOP_OVERFLOW "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_STRINGOP_OVERFLOW>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_STRINGOP_OVERFLOW}>:-Wstringop-overflow=2>"
    "$<${_NO_WARNING_STRINGOP_OVERFLOW}:-Wno-stringop-overflow>"
)

set(_NO_WARNING_STRINGOP_OVERREAD "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_STRINGOP_OVERREAD>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_STRINGOP_OVERREAD}>:-Wstringop-overread>"
    "$<${_NO_WARNING_STRINGOP_OVERREAD}:-Wno-stringop-overread>"
)

set(_NO_WARNING_IMPLICIT_FALLTHROUGH "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_IMPLICIT_FALLTHROUGH>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_IMPLICIT_FALLTHROUGH}>:-Wimplicit-fallthrough=5>"
    "$<${_NO_WARNING_IMPLICIT_FALLTHROUGH}:-Wno-implicit-fallthrough>"
)

set(_NO_WARNING_VLA "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_VLA>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_VLA}>:-Wvla>"
    "$<${_NO_WARNING_VLA}:-Wno-vla>"
)

set(_NO_WARNING_WRITE_STRINGS "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_WRITE_STRINGS>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_WRITE_STRINGS}>:-Wwrite-strings>"
    "$<${_NO_WARNING_WRITE_STRINGS}:-Wno-write-strings>"
)

# GNU-specific diagnostics
set(_NO_WARNING_DUPLICATED_COND "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_DUPLICATED_COND>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_DUPLICATED_COND}>:-Wduplicated-cond>"
    "$<${_NO_WARNING_DUPLICATED_COND}:-Wno-duplicated-cond>"
)

set(_NO_WARNING_DUPLICATED_BRANCHES "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_DUPLICATED_BRANCHES>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_DUPLICATED_BRANCHES}>:-Wduplicated-branches>"
    "$<${_NO_WARNING_DUPLICATED_BRANCHES}:-Wno-duplicated-branches>"
)

set(_NO_WARNING_LOGICAL_OP "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_LOGICAL_OP>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_LOGICAL_OP}>:-Wlogical-op>"
    "$<${_NO_WARNING_LOGICAL_OP}:-Wno-logical-op>"
)

set(_NO_WARNING_USELESS_CAST "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_USELESS_CAST>>")
add_compile_options(
    "$<$<COMPILE_LANGUAGE:CXX>:$<$<NOT:${_NO_WARNING_USELESS_CAST}>:-Wuseless-cast>>"
    "$<$<COMPILE_LANGUAGE:CXX>:$<${_NO_WARNING_USELESS_CAST}:-Wno-useless-cast>>"
)

set(_NO_WARNING_ABI "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_ABI>>")
add_compile_options(
    "$<$<COMPILE_LANGUAGE:CXX>:$<$<NOT:${_NO_WARNING_ABI}>:-Wabi=11>>"
    "$<$<COMPILE_LANGUAGE:CXX>:$<${_NO_WARNING_ABI}:-Wno-abi>>"
)

set(_NO_WARNING_ABI_TAG "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_ABI_TAG>>")
add_compile_options(
    "$<$<COMPILE_LANGUAGE:CXX>:$<$<NOT:${_NO_WARNING_ABI_TAG}>:-Wabi-tag>>"
    "$<$<COMPILE_LANGUAGE:CXX>:$<${_NO_WARNING_ABI_TAG}:-Wno-abi-tag>>"
)

set(_NO_WARNING_ALLOCA "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_ALLOCA>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_ALLOCA}>:-Walloca>"
    "$<${_NO_WARNING_ALLOCA}:-Wno-alloca>"
)

set(_NO_WARNING_ALLOC_ZERO "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_ALLOC_ZERO>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_ALLOC_ZERO}>:-Walloc-zero>"
    "$<${_NO_WARNING_ALLOC_ZERO}:-Wno-alloc-zero>"
)

set(_NO_WARNING_CAST_FUNCTION_TYPE "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_CAST_FUNCTION_TYPE>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_CAST_FUNCTION_TYPE}>:-Wcast-function-type>"
    "$<${_NO_WARNING_CAST_FUNCTION_TYPE}:-Wno-cast-function-type>"
)

set(_NO_WARNING_FORMAT_OVERFLOW "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_FORMAT_OVERFLOW>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_FORMAT_OVERFLOW}>:-Wformat-overflow=2>"
    "$<${_NO_WARNING_FORMAT_OVERFLOW}:-Wno-format-overflow>"
)

set(_NO_WARNING_FORMAT_TRUNCATION "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_FORMAT_TRUNCATION>>")
add_compile_options(
    "$<$<NOT:${_NO_WARNING_FORMAT_TRUNCATION}>:-Wformat-truncation=2>"
    "$<${_NO_WARNING_FORMAT_TRUNCATION}:-Wno-format-truncation>"
)

set(_NO_WARNING_MISMATCHED_NEW_DELETE "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_MISMATCHED_NEW_DELETE>>")
add_compile_options(
    "$<$<COMPILE_LANGUAGE:CXX>:$<$<NOT:${_NO_WARNING_MISMATCHED_NEW_DELETE}>:-Wmismatched-new-delete>>"
    "$<$<COMPILE_LANGUAGE:CXX>:$<${_NO_WARNING_MISMATCHED_NEW_DELETE}:-Wno-mismatched-new-delete>>"
)

set(_NO_WARNING_PESSIMIZING_MOVE "$<BOOL:$<TARGET_PROPERTY:NO_WARNING_PESSIMIZING_MOVE>>")
add_compile_options(
    "$<$<COMPILE_LANGUAGE:CXX>:$<$<NOT:${_NO_WARNING_PESSIMIZING_MOVE}>:-Wpessimizing-move>>"
    "$<$<COMPILE_LANGUAGE:CXX>:$<${_NO_WARNING_PESSIMIZING_MOVE}:-Wno-pessimizing-move>>"
)

