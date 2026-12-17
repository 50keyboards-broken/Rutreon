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

zig build-exe RTxeon.zig -L/usr/lib -lSDL3 -lSDL3_ttf -lc -O "$MODE"

if [ "$RUN" -eq 1 ]; then
    ./RTxeon
fi
