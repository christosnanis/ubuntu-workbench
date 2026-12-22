if(NOT DEFINED CMAKE_PREF_VER)
    message(FATAL_ERROR "CMAKE_PREF_VER must be specified!")
elseif(NOT DEFINED CMAKE_PREF_DIR)
    message(FATAL_ERROR "CMAKE_PREF_DIR must be specified!")
elseif(NOT DEFINED CMAKE_ASAN_ENABLED)
    message(FATAL_ERROR "CMAKE_ASAN_ENABLED must be specified.")
elseif(NOT DEFINED CMAKE_UBSAN_ENABLED)
    message(FATAL_ERROR "CMAKE_UBSAN_ENABLED must be specified.")
elseif(NOT DEFINED CMAKE_TSAN_ENABLED)
    message(FATAL_ERROR "CMAKE_TSAN_ENABLED must be specified.")
elseif(NOT DEFINED CMAKE_CSTANDARD_VER)
    message(FATAL_ERROR "CMAKE_CSTANDARD_VER must be specified.")
elseif(NOT DEFINED CMAKE_CXXSTANDARD_VER)
    message(FATAL_ERROR "CMAKE_CXXSTANDARD_VER must be specified.")
elseif(NOT DEFINED CMAKE_CXXSTANDARD_REQUIRED)
    message(FATAL_ERROR "CMAKE_CXXSTANDARD_REQUIRED must be specified.")
elseif(NOT DEFINED CMAKE_CPP_LINK_LIBS)
    message(FATAL_ERROR "CMAKE_CPP_LINK_LIBS must be specified")
elseif(NOT DEFINED CMAKE_APPMAIN)
    message(FATAL_ERROR "CMAKE_APPMAIN must be specified (e.g. main.cpp)")
endif()

message(STATUS "CMake Build Type:            ${CMAKE_BUILD_TYPE}          ")
message(STATUS "CMake Build Version:         ${CMAKE_PREF_VER}            ")
message(STATUS "CMake Working Directory:     ${CMAKE_PREF_DIR}            ")
message(STATUS "CMake ASAN  Enabled:         ${CMAKE_ASAN_ENABLED}        ")
message(STATUS "CMake UBSAN Enabled:         ${CMAKE_UBSAN_ENABLED}       ")
message(STATUS "CMake TSAN  Enabled:         ${CMAKE_TSAN_ENABLED}        ")
message(STATUS "CMake C Standard:            ${CMAKE_CSTANDARD_VER}       ")
message(STATUS "CMake CXX Standard:          ${CMAKE_CXXSTANDARD_VER}     ")
message(STATUS "CMake CXX Standard Required: ${CMAKE_CXXSTANDARD_REQUIRED}")
message(STATUS "CMake CXX Libs to Link:      ${CMAKE_CPP_LINK_LIBS}       ")
message(STATUS "CMake App Main:              ${CMAKE_APPMAIN}             ")

cmake_minimum_required(VERSION ${CMAKE_PREF_VER})
project(project LANGUAGES C CXX)

# include code sources and test sources
include(${CMAKE_PREF_DIR}/utils/cmake/Standards.cmake)
set_standards(${CMAKE_CSTANDARD_VER}
              ${CMAKE_CXXSTANDARD_VER}
              ${CMAKE_CXXSTANDARD_REQUIRED})

# but you can either config ASAN + UBSAN or TSAN, if any at all
# arguments are in the order given above, values can be "OFF" or "ON"
include(${CMAKE_PREF_DIR}/utils/cmake/Sanitizers.cmake)
config_sanitizers(${CMAKE_ASAN_ENABLED}
                  ${CMAKE_UBSAN_ENABLED}
                  ${CMAKE_TSAN_ENABLED})

# Google Test
enable_testing()
find_package(GTest REQUIRED)
include_directories(${GTEST_INCLUDE_DIRS})
aux_source_directory(test TEST_SOURCES)

# C++ system packages
if (DEFINED CMAKE_CPP_SYS_DEPS)
    foreach(cpp_sys_dep IN LISTS CMAKE_CPP_SYS_DEPS)
        find_package(${cpp_sys_dep} REQUIRED)
    endforeach()
endif()

# C++ boost components
if (DEFINED CMAKE_CPP_BOOST_DEPS)
    find_package(Boost REQUIRED COMPONENTS ${CMAKE_CPP_BOOST_DEPS})
    include_directories(${Boost_INCLUDE_DIRS})
endif()

set(CODE_SOURCES)
file(GLOB SOURCE_DIRS LIST_DIRECTORIES true "${CMAKE_CURRENT_SOURCE_DIR}/src/*")
foreach(SOURCE_DIR ${SOURCE_DIRS})
    file(GLOB_RECURSE SOURCE_DIR_SOURCES CONFIGURE_DEPENDS "${SOURCE_DIR}/*")
    list(APPEND CODE_SOURCES ${SOURCE_DIR_SOURCES})
endforeach()

# app-side linkage and executable (no testing)
add_executable(app ${CODE_SOURCES} ${CMAKE_APPMAIN})
target_compile_features(app PRIVATE "cxx_std_${CMAKE_CXXSTANDARD_VER}")
set_target_properties(app PROPERTIES CXX_EXTENSIONS ${CMAKE_CXXSTANDARD_REQUIRED})
target_link_libraries(app PRIVATE ${CMAKE_CPP_LINK_LIBS})
target_link_sanitizers(app)

# test-side linkage and executable
add_executable(testing ${CODE_SOURCES} ${TEST_SOURCES})
target_compile_features(testing PRIVATE "cxx_std_${CMAKE_CXXSTANDARD_VER}")
set_target_properties(testing PROPERTIES CXX_EXTENSIONS ${CMAKE_CXXSTANDARD_REQUIRED})
target_link_libraries(testing PRIVATE ${CMAKE_CPP_LINK_LIBS} "GTest::gtest" "GTest::gtest_main")
target_link_sanitizers(testing)
add_test(AllTests testing)