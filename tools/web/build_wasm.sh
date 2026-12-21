#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMVector.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMVector/source/GMVector_gml/extensions/GMVector/source; O=/tmp/gmvector_wasm; rm -rf $O; mkdir -p $O; cd $O
T=$S/third_party/thorvg; J=$T/src/modules/lottie/jerryscript/jerry-core
INC="-I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/code_gen"
TINC="-I$T -I$T/inc"
for d in common renderer renderer/cpu_engine modules/{svg,raw,sfnt,lottie,png/static,jpg/static,webp/static}; do TINC="$TINC -I$T/src/$d"; done
JINC="-I$J"
for d in api include ecma/base ecma/builtin-objects ecma/builtin-objects/typedarray ecma/operations jcontext jmem jrt lit parser/js parser/regexp vm; do JINC="$JINC -I$J/$d"; done
# setjmp: how a script in a Lottie that never ends is left
F="-DNDEBUG -DTVG_STATIC -fno-exceptions -fvisibility=hidden -ffunction-sections -fdata-sections -ffp-contract=off -ffile-prefix-map=$HOME/=/ -sSUPPORT_LONGJMP=wasm"
export INC TINC JINC F T
# the drawing for speed, the rest (scripts, file formats) small
find $T/src -name '*.cpp' | xargs -P 4 -n 1 sh -c 'O=-Os; case $0 in */renderer/*|*/common/*|*/static/*) O=-O2;; esac; em++ -std=c++17 $O $F -fno-rtti -w -include $T/config.h $TINC $JINC -c $0 -o lib_$(echo $0 | md5 | cut -c1-12).o'
printf '%s\n' $S/src/core/*.cpp $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -n 1 sh -c 'em++ -std=c++17 -O2 $F -Wall -Wextra $INC $(echo $TINC | sed s/-I/-isystem/g) -c $0 -o $(basename $0).o'
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMVectorInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ -O2 $F *.o -o GMVector.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sMAXIMUM_MEMORY=2GB -sINITIAL_MEMORY=16MB -sSTACK_SIZE=4MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMVector.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmvector_wasm/GMVector.wasm _work/web/
ssh macmini 'rm -rf /tmp/gmvector_wasm'
python tools/web/make_web.py _work/web/GMVector.wasm
python tools/web/make_web.py --yy
