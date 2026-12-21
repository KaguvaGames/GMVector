#!/bin/bash
# Copies the repo's sources (no build outputs) from this laptop to the Ubuntu VM (~/Github/GMVector).
# sync.sh core copies only the C++ sources and the tests.
set -e
cd "$(dirname "$0")/../../.."
FROM=GMVector
[ "$1" = core ] && FROM="GMVector/tests GMVector/source/GMVector_gml/extensions/GMVector/source/src GMVector/source/GMVector_gml/extensions/GMVector/source/third_party"
tar cf - --exclude=out --exclude='_work*' --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' \
  --exclude='*.xcframework' --exclude='*.wasm' --exclude=.git $FROM | ssh ubuntuvm 'mkdir -p ~/Github && cd ~/Github && tar xf -' 2>/dev/null
