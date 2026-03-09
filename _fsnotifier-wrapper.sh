#!/usr/bin/env bash

# A wrapper script for fsnotifier to exclude certain directories from being watched

grep -v -F -e '/build/' -e '/install/' -e '/log/' -e '/cmake-build-' -e '/_bazel_' -e '/.git/' | fsnotifier "$@"
