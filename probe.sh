#!/bin/sh
set -eu
: "${BUILD:?}"
python3 -B probe.py instrument
"${CXX:-c++}" -O3 -fno-fast-math -ffp-contract=off -std=c++17 -I"$BUILD" -shared -fPIC "$BUILD/probe.cpp" -o "$BUILD/probe.so"
