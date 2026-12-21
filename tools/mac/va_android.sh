#!/bin/bash
# Builds libGMVector.so for every Android ABI on a Mac, into AndroidSource/libs/<abi>/ (on Windows: tools/windows/va_android.ps1).
#     ANDROID_NDK_HOME=<NDK folder, r27 or newer> bash tools/mac/va_android.sh [ABIs]
cd "$(dirname "$0")/../../source/GMVector_gml/extensions/GMVector/source" || exit 1
export PATH="$HOME/tools/bin:$PATH"
[ -d "${ANDROID_NDK_HOME:-}" ] || { echo "ANDROID_NDK_HOME is not a folder"; exit 1; }
READELF=$(ls "$ANDROID_NDK_HOME"/toolchains/llvm/prebuilt/*/bin/llvm-readelf | head -1)
for a in ${@:-x86_64 arm64-v8a armeabi-v7a}; do
    echo "== $a"
    { cmake --preset "android-$a-release" && cmake --build --preset "android-$a-release" -j 6; } > "/tmp/gmvector_android_$a.log" 2>&1 \
        || { echo "BUILD FAILED"; grep -E "error|FAILED" "/tmp/gmvector_android_$a.log" | head -20; continue; }
    L=../AndroidSource/libs/$a/libGMVector.so
    ls -l "$L"
    echo "pages: $("$READELF" -lW "$L" | awk '/^ *LOAD/{print $NF}' | sort -u | tr '\n' ' ')"
    echo "private paths: $(strings - "$L" | grep -c '/Users/')"
    rm -rf "out/build/android-$a-release"
done
