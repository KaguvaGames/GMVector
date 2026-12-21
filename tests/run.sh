#!/bin/bash
# Builds and runs the tests of the C++ side. SAN=address,undefined for the sanitizers
set -e
cd "$(dirname "$0")"
export PATH="$(ls -d "$HOME"/tools/cmake-*/CMake.app/Contents/bin 2>/dev/null | head -1):$PATH"
B=${BUILD:-$HOME/gmvector_tests/build${SAN:+_san}}
F=""; [ -n "$SAN" ] && F="-fsanitize=$SAN -g -fno-omit-frame-pointer -fno-sanitize=enum"
cmake -S . -B "$B" -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_FLAGS="$F" >/dev/null
cmake --build "$B" --parallel 4 2>&1 | grep -E "(error|warning): " -A3 | head -60 || true
mkdir -p "$B/out"
export ASAN_OPTIONS=detect_stack_use_after_return=0
perl -e 'alarm shift; exec @ARGV' "${LIMIT:-60}" "$B/${1:-core_test}" "${2:-../source/GMVector_gml/datafiles/vectorart_demo}" "$B/out" ${3:-}
