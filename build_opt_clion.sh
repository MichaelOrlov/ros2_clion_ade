#!/usr/bin/env bash

set -xe

cd "$(dirname "$(realpath "$0")")"

if [[ -n "$1" ]]; then
    CLION_VERSION="$1"
    shift
else
    CLION_VERSION="2025.3.3"
fi

ARCH=$(uname -m)

if [ ${ARCH} == "aarch64" ]; then
  CLION_VERSION="$CLION_VERSION-aarch64"
fi

if [[ ! -d "_opt_clion" ]]; then
    # Download and install CLion
    curl -LO "https://download.jetbrains.com/cpp/CLion-$CLION_VERSION.tar.gz.sha256"
    curl -LO "https://download.jetbrains.com/cpp/CLion-$CLION_VERSION.tar.gz"
    sha256sum -c "CLion-$CLION_VERSION.tar.gz.sha256"
    tar xfz "CLion-$CLION_VERSION.tar.gz"
    mv  clion* _opt_clion
    rm "CLion-$CLION_VERSION.tar.gz" "CLion-$CLION_VERSION.tar.gz.sha256"
fi

# Environment Setup
cp ros2_clion _opt_clion/bin/
cp _ros2_clion* _opt_clion/bin/
cp env.sh _opt_clion/.env.sh
cp _fsnotifier-wrapper.sh _opt_clion/bin/
cp ros2_idea.properties _opt_clion/bin/
