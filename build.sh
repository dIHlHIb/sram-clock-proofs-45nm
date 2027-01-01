#!/bin/sh
set -eu
: "${BUILD:?private build directory}"
python3 -B identity.py
python3 -B errors.py
for target in "$@"; do
    case "$target" in
        oracle|plan|sim|second) ;;
        *) exit 1;;
    esac
    "${CXX:-c++}" -std=c++17 -O3 -fno-fast-math -ffp-contract=off -fPIC -shared -I"$BUILD" -I. "$target.cpp" -o "$BUILD/$target.so"
done
