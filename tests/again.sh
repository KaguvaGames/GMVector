#!/bin/bash
# Runs the files on which fuzz_many.sh stopped once more, as they are: again.sh [folder with crash_*.bin] [lines of each report]
B=${BUILD:-$HOME/gmvector_tests/build_san}; D=${1:-$B/found}; O=$B/again; rm -rf "$O"; mkdir -p "$O"
export ASAN_OPTIONS=detect_stack_use_after_return=0:allocator_may_return_null=1:max_allocation_size_mb=3000 B O
one() {
  f=$1; n=$(basename "$f" .bin); m=$O/$n; mkdir -p "$m/in"; x=svg
  case $(head -c 1 "$f") in '{') x=json;; P) x=lottie;; esac
  cp "$f" "$m/in/a.$x"
  RAW=1 "$B/fuzz" "$m/in" "$m" 0.01 1 > "$m/log" 2>&1; echo "$? $n.$x $(tail -1 "$m/log" | cut -c1-200)"
}
export -f one
ls "$D"/crash_*.bin | xargs -P 3 -n 1 bash -c 'one "$0"' | sort > "$O/list"
grep -v "^0 " "$O/list" || true; echo "$(grep -c "^0 " "$O/list") are well now, $(grep -vc "^0 " "$O/list") not"
[ -n "$2" ] && for l in "$O"/*/log; do grep -q ERROR "$l" && { echo "== $l"; grep -A9 "ERROR\|located in\|freed by" "$l" | cut -c1-170 | head -$2; }; done; true
