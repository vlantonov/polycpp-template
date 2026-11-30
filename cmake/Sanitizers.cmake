include_guard(GLOBAL)

set(_polycpp_debug_build OFF)
if(NOT CMAKE_CONFIGURATION_TYPES)
  string(TOUPPER "${CMAKE_BUILD_TYPE}" _polycpp_build_type_upper)
  if(_polycpp_build_type_upper STREQUAL "DEBUG")
    set(_polycpp_debug_build ON)
  endif()
endif()

if(_polycpp_debug_build AND NOT POLYCPP_ENABLE_TSAN AND NOT POLYCPP_ENABLE_ASAN AND NOT POLYCPP_ENABLE_UBSAN)
  message(STATUS "polycpp: Debug build detected with TSan OFF — enabling ASan and UBSan by default")
  set(POLYCPP_ENABLE_ASAN ON)
  set(POLYCPP_ENABLE_UBSAN ON)
endif()

if(POLYCPP_ENABLE_ASAN AND POLYCPP_ENABLE_TSAN)
  message(FATAL_ERROR "ASan and TSan are mutually exclusive")
endif()

function(polycpp_apply_sanitizers target)
  set(_polycpp_any_sanitizer OFF)
  set(_polycpp_sanitizer_flags)

  if(POLYCPP_ENABLE_ASAN)
    set(_polycpp_any_sanitizer ON)
    list(APPEND _polycpp_sanitizer_flags -fsanitize=address)
  endif()

  if(POLYCPP_ENABLE_UBSAN)
    set(_polycpp_any_sanitizer ON)
    list(APPEND _polycpp_sanitizer_flags -fsanitize=undefined -fno-sanitize-recover=undefined)
  endif()

  if(POLYCPP_ENABLE_TSAN)
    set(_polycpp_any_sanitizer ON)
    list(APPEND _polycpp_sanitizer_flags -fsanitize=thread)
  endif()

  if(NOT _polycpp_any_sanitizer)
    return()
  endif()

  if(MSVC)
    message(WARNING "Sanitizers not supported on MSVC in this template — skipping")
    return()
  endif()

  list(APPEND _polycpp_sanitizer_flags -fno-omit-frame-pointer -fno-optimize-sibling-calls)

  target_compile_options(${target} PRIVATE ${_polycpp_sanitizer_flags})
  target_link_options(${target} PRIVATE ${_polycpp_sanitizer_flags})
endfunction()
