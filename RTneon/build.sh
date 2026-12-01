#!/bin/sh
set -e

zig build-exe RTneon.zig -LAssets -lraylib -lc -O ReleaseFast

if [ "$1" = "r" ]; then
    ./RTneon
fi
