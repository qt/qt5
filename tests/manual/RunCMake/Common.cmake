# Copyright (C) 2024 The Qt Company Ltd.
# SPDX-License-Identifier: BSD-3-Clause

set(top_repo_dir_path "${CMAKE_CURRENT_LIST_DIR}/../../..")
get_filename_component(top_repo_dir_path "${top_repo_dir_path}" ABSOLUTE)
set(qtbase_path "${top_repo_dir_path}/qtbase")
set(run_cmake_path "${qtbase_path}/src/testinternal/3rdparty/cmake")
if(NOT IS_DIRECTORY "${qtbase_path}")
    message(FATAL_ERROR
        "qtbase submodule is not initialized.\n"
        " Cannot run these tests without them."
    )
endif()
if(NOT IS_DIRECTORY "${run_cmake_path}")
    message(FATAL_ERROR
        "qtbase submodule is missing the QtRunCMakeTestHelpers at ${run_cmake_path}.\n"
        " Cannot run these tests without them."
    )
endif()

macro(qt_ir_setup_test_include_paths)
    set(ir_script_path "${top_repo_dir_path}/cmake")
    list(APPEND CMAKE_MODULE_PATH
        "${ir_script_path}"
        "${run_cmake_path}"
    )
    include(QtIRHelpers)
    qt_ir_include_all_helpers()
    # RunCMakeTestHelpers from qtbase/src/testinternal/3rdparty/cmake
    include(QtRunCMakeTestHelpers)
endmacro()
qt_ir_setup_test_include_paths()

# Used by add_RunCMake_test
set(CMAKE_CMAKE_COMMAND "${CMAKE_COMMAND}")
set(_isMultiConfig FALSE)

# Makes commit `CI_REF` available in `REPO_DIR`, fetching it from the first of `REMOTE_URLS` that
# has it. Multiple urls are attempted because some repos might not be accessible (e.g. anonyomous
# Gerrit access missing).
function(qt_run_cmake_tests_fetch_ci_ref)
    cmake_parse_arguments(PARSE_ARGV 0 arg "" "REPO_DIR;CI_REF" "REMOTE_URLS")
    foreach(required_arg IN ITEMS REPO_DIR CI_REF REMOTE_URLS)
        if(NOT arg_${required_arg})
            message(FATAL_ERROR "qt_run_cmake_tests_fetch_ci_ref: ${required_arg} is required.")
        endif()
    endforeach()
    set(repo_dir "${arg_REPO_DIR}")
    set(ci_ref "${arg_CI_REF}")

    # Skip fetching if the repo already contains the commit.
    execute_process(
        COMMAND git cat-file -e "${ci_ref}^{commit}"
        WORKING_DIRECTORY "${repo_dir}"
        RESULT_VARIABLE result
        OUTPUT_QUIET
        ERROR_QUIET
    )
    if(result EQUAL 0)
        message(STATUS "Commit ${ci_ref} is already present in '${repo_dir}', not fetching it.")
        return()
    endif()

    # Try remotes in order.
    # GIT_TERMINAL_PROMPT=0 is passed to block any requests for credential input.
    # A failed fetch shouldn't fail the test, so we capture the stderr.
    set(errors "")
    foreach(remote_url IN LISTS arg_REMOTE_URLS)
        message(STATUS "Fetching ${ci_ref} from ${remote_url} in dir: '${repo_dir}'")
        execute_process(
            COMMAND "${CMAKE_COMMAND}" -E env GIT_TERMINAL_PROMPT=0
                git fetch "${remote_url}" "${ci_ref}" --quiet
            WORKING_DIRECTORY "${repo_dir}"
            RESULT_VARIABLE result
            OUTPUT_VARIABLE output
            ERROR_VARIABLE output
        )
        if(result EQUAL 0)
            return()
        endif()
        string(APPEND errors "\n  ${remote_url}: exit code ${result}\n${output}")
    endforeach()

    # No remote had the commit, report what each one returned.
    message(FATAL_ERROR "Failed to fetch commit ${ci_ref} from any of the remotes:${errors}")
endfunction()
