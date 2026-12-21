#!/bin/bash
# Makes one object of the static library, in which everything hidden is local: another extension with its own ThorVG or RapidJSON can then be
# in the same game. Called by src/CMakeLists.txt after the library is built:   hide_symbols.sh libGMVector.a
set -e
# CMake quotes the path so that the shell leaves Xcode's variable in it as it is
V='${EFFECTIVE_PLATFORM_NAME}'; LIB="${1/"$V"/$EFFECTIVE_PLATFORM_NAME}"; T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
PARTS=()
for A in $(lipo -archs "$LIB"); do
  lipo "$LIB" -thin "$A" -output "$T/$A.a" 2>/dev/null || cp "$LIB" "$T/$A.a"
  # platform (2 = iOS, 7 = its simulator), lowest system and SDK, as the compiler wrote them into the objects
  read -r P MIN SDK <<< "$(otool -l "$T/$A.a" | awk '/LC_BUILD_VERSION/ {on=1} on && $1=="platform" {p=$2} on && $1=="minos" {m=$2} on && $1=="sdk" {print p, m, $2; exit}')"
  xcrun ld -r -arch "$A" -platform_version "$P" "$MIN" "$SDK" -all_load "$T/$A.a" -o "$T/$A.o"
  PARTS+=("$T/$A.o")
done
xcrun libtool -static -o "$T/new.a" "${PARTS[@]}"
mv "$T/new.a" "$LIB"
