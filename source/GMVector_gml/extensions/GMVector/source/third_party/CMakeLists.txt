cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: ThorVG 1.1.4 (MIT licence) with the libraries it holds: see LICENSE-THIRD-PARTY.txt. tools/vendor.py puts it here,
# writes thorvg/config.h and says what is changed.
#  - An OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb the static
#    libraries they link.
#  - tvgSwRasterSimd.cpp is the only file built for AVX2. ThorVG asks the processor before it calls it.
# =============================================================================

add_library(ext_third_party INTERFACE)

set(TVG "${CMAKE_CURRENT_LIST_DIR}/thorvg")
set(TVG_JS "${TVG}/src/modules/lottie/jerryscript")
file(GLOB_RECURSE TVG_FILES "${TVG}/src/*.cpp")
add_library(tp_thorvg OBJECT ${TVG_FILES})
set_target_properties(tp_thorvg PROPERTIES POSITION_INDEPENDENT_CODE ON CXX_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN ON CXX_STANDARD 17)

set(TVG_DEFINES TVG_STATIC)
if(WIN32)
  list(APPEND TVG_DEFINES NOMINMAX WIN32_LEAN_AND_MEAN _CRT_SECURE_NO_WARNINGS _USE_MATH_DEFINES)
endif()
set(TVG_INCLUDES "${TVG}" "${TVG}/inc" "${TVG}/src/common" "${TVG}/src/renderer" "${TVG}/src/renderer/cpu_engine")
foreach(_m svg raw sfnt lottie png/static jpg/static webp/static)
  list(APPEND TVG_INCLUDES "${TVG}/src/modules/${_m}")
endforeach()
set(_JS "${TVG_JS}/jerry-core")
set(TVG_JS_INCLUDES "${_JS}" "${_JS}/api" "${_JS}/include" "${_JS}/ecma/base" "${_JS}/ecma/builtin-objects" "${_JS}/ecma/builtin-objects/typedarray" "${_JS}/ecma/operations"
    "${_JS}/jcontext" "${_JS}/jmem" "${_JS}/jrt" "${_JS}/lit" "${_JS}/parser/js" "${_JS}/parser/regexp" "${_JS}/vm")

target_compile_definitions(tp_thorvg PRIVATE ${TVG_DEFINES} $<$<NOT:$<CONFIG:Debug>>:NDEBUG>)
target_include_directories(tp_thorvg PRIVATE ${TVG_INCLUDES} ${TVG_JS_INCLUDES})
if(MSVC)
  target_compile_options(tp_thorvg PRIVATE /W0 /O2 /fp:precise /utf-8 "/FI${TVG}/config.h")
  set_source_files_properties("${TVG}/src/renderer/cpu_engine/tvgSwRasterSimd.cpp" PROPERTIES COMPILE_OPTIONS "/arch:AVX2")
else()
  target_compile_options(tp_thorvg PRIVATE -w -O3 -fno-math-errno -fno-rtti -ffp-contract=off "-ffile-prefix-map=${CMAKE_SOURCE_DIR}=." -include "${TVG}/config.h")
  if(APPLE)
    set(_simd "-Xarch_x86_64 -mavx2")
  elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "x86_64|AMD64" AND NOT EMSCRIPTEN)
    set(_simd "-mavx2")
  endif()
  if(_simd)
    set_source_files_properties("${TVG}/src/renderer/cpu_engine/tvgSwRasterSimd.cpp" PROPERTIES COMPILE_FLAGS "${_simd}")
  endif()
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_thorvg>)
# SYSTEM: our strict build must not see warnings from the headers. The core also uses some of ThorVG's own headers.
target_include_directories(ext_third_party SYSTEM INTERFACE ${TVG_INCLUDES})
target_compile_definitions(ext_third_party INTERFACE ${TVG_DEFINES})
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread dl)
endif()
