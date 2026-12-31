cmake_minimum_required(VERSION 3.16)
project(GodaiMobile LANGUAGES CXX)
add_library(godai_sdk_mobile SHARED jni.cpp ../mobile/bridge.cpp ../mobile/models.cpp
    ../src/session.cpp ../src/tools.cpp ../src/resolve.cpp)
target_compile_features(godai_sdk_mobile PRIVATE cxx_std_17)
target_include_directories(godai_sdk_mobile PRIVATE ../mobile/include ../include ../vendor ../vendor/rules)
set_target_properties(godai_sdk_mobile PROPERTIES CXX_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN YES)
target_link_libraries(godai_sdk_mobile PRIVATE dl)
# Keep temporary build paths out of the ELF build ID in release AARs.
target_compile_options(godai_sdk_mobile PRIVATE
    "-ffile-prefix-map=${CMAKE_CURRENT_SOURCE_DIR}/..=godai-sdk"
    "-fdebug-compilation-dir=godai-sdk"
    "$<$<CONFIG:RelWithDebInfo>:-g0>")
