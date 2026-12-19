function(set_standards c_standard cxx_standard cxx_required)
    if(NOT ((${cxx_required} STREQUAL "ON") OR (${cxx_required} STREQUAL "OFF")))
        message(FATAL_ERROR "Invalid cxx_required value (can only be ON or OFF)")
    endif()

    set(CMAKE_C_STANDARD ${c_standard})
    set(CMAKE_CXX_STANDARD ${cxx_standard})
    set(CMAKE_CXX_STANDARD_REQUIRED ${cxx_required})
endfunction()