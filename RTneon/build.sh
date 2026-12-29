#!/bin/sh
set -e

MODE="Debug"
RUN=0

while [ "$#" -gt 0 ]; do
    case "$1" in
        -r|--run)
            RUN=1
            ;;
        -rf|--release-fast)
            MODE="ReleaseFast"
            ;;
        -rs|--release-safe)
            MODE="ReleaseSafe"
            ;;
        -small|--release-small)
            MODE="ReleaseSmall"
            ;;
        *)
        echo "Unknown argument: $1"
        exit 1
        ;;
    esac
    shift
done

zig build-exe RTneon.zig Assets/libraylib.so.600 -lc -O "$MODE" -rpath '$ORIGIN/Assets'

if [ "$RUN" -eq 1 ]; then
    ./RTneon
fi
