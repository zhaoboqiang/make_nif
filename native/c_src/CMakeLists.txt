cmake_minimum_required(VERSION 3.10)
project(c_nif)

# Find Erlang/OTP
find_path(ERL_INCLUDE_DIR erl_nif.h
    PATHS
    ${ERL_EI_INCLUDE_DIR}
    /usr/local/lib/erlang/usr/include
    /usr/lib/erlang/usr/include
    /opt/homebrew/lib/erlang/usr/include
    ${ERL_ROOT_DIR}/usr/include
    DOC "Path to erl_nif.h"
)

if(NOT ERL_INCLUDE_DIR)
    # Try to find via erts
    execute_process(
        COMMAND erl -eval "io:format(\"~s~n\", [code:root_dir()]), halt()." -noshell
        OUTPUT_VARIABLE ERL_ROOT_DIR
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )

    execute_process(
        COMMAND erl -eval "io:format(\"~s~n\", [erlang:system_info(version)]), halt()." -noshell
        OUTPUT_VARIABLE ERTS_VERSION
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )

    find_path(ERL_INCLUDE_DIR erl_nif.h
        PATHS ${ERL_ROOT_DIR}/erts-${ERTS_VERSION}/include
        DOC "Path to erl_nif.h"
    )
endif()

if(NOT ERL_INCLUDE_DIR)
    message(FATAL_ERROR "Could not find erl_nif.h")
endif()

message(STATUS "Found Erlang include directory: ${ERL_INCLUDE_DIR}")

# Set C standard
set(CMAKE_C_STANDARD 99)

# Add the library
add_library(c_nif SHARED c_nif.c)

# Include directories
target_include_directories(c_nif PRIVATE ${ERL_INCLUDE_DIR})

# Compiler-specific flags
if(WIN32)
    target_compile_definitions(c_nif PRIVATE WIN32_LEAN_AND_MEAN)
    # Remove lib prefix on Windows
    set_target_properties(c_nif PROPERTIES PREFIX "")
endif()

# Set output name and properties
set_target_properties(c_nif PROPERTIES
    OUTPUT_NAME "c_nif"
    POSITION_INDEPENDENT_CODE ON
)

# Link libraries (if needed)
if(UNIX AND NOT APPLE)
    target_link_libraries(c_nif PRIVATE m)
endif()
