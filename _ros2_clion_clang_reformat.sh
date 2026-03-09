#!/usr/bin/env bash

# A script to run ament_clang_format on a given file or directory
# Optionally, a path to a local .clang-format file can be provided
# If no local config is provided, the default ament_clang_format config is used
# Usage: _ros2_clion_clang_reformat.sh [<file-or-directory>] [<path-to-clang-format-config>]
# Example: _ros2_clion_clang_reformat.sh src/my_package/src my_package/.clang-format
# Example: _ros2_clion_clang_reformat.sh src/my_package/src

if [[ -n "$1" ]]; then
    FILE_PATH="$1"
    shift
fi

if [[ -n "$1" ]]; then
    CLANG_CONFIG="$1/../.clang-format"
    shift
fi

if [ -n "$CLANG_CONFIG" ] && [ -f $CLANG_CONFIG ]; then
    set -ex
    ament_clang_format $FILE_PATH --config $CLANG_CONFIG --reformat
else
    echo "Local config for clang format  $CLANG_CONFIG not found."
    echo "Using default configuration for ament_clang_format."
    set -ex
    ament_clang_format $FILE_PATH --reformat
fi