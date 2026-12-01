#!/bin/sh
set -e

zig build-exe RTxeon.zig -L/usr/lib -lSDL3 -lSDL3_ttf -lc -O Debug

if [ "$1" = "r" ]; then
    ./RTxeon
fi
