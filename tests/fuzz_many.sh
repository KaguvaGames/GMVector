#!/bin/bash
# Fuzzes in three processes and goes on after each crash: fuzz_many.sh <folder with samples> [seconds]. Build first: SAN=address,undefined bash run.sh
# Prints each place of a crash once, with a seed: fuzz <folder> <out> 0.001 <seed> repeats it
B=${BUILD:-$HOME/gmvector_tests/build_san}; S=$1; T=${2:-60}; O=$B/found; rm -rf "$O"; mkdir -p "$O"
export ASAN_OPTIONS=detect_stack_use_after_return=0:allocator_may_return_null=1:max_allocation_size_mb=3000 UBSAN_OPTIONS=print_stacktrace=0
END=$(($(date +%s) + T))
one() {
  local seed=$1 D=$O/$1; mkdir -p "$D"
  [ -x "$B/fuzz" ] || return
  while [ "$(date +%s)" -lt $END ]; do
    # the program says each seed only when it ends well: so in steps
    "$B/fuzz" "$S" "$D" 5 $seed > "$D/log" 2>&1; R=$?
    if [ $R -eq 0 ]; then seed=$(sed -n 's/.*next seed is //p' "$D/log"); grep slow "$D/log" >> "$O/slow"; continue; fi
    W=$(grep -E "^ +#[0-9]+ " "$D/log" | grep -v "libsystem\|libclang\|dyld" | head -4 | sed 's/.* in //; s/(.*) / /' | tr '\n' '|' | cut -c1-400)
    [ $R -eq 142 ] && W="hang $(grep -E "^[0-9]+ +fuzz" "$D/log" | c++filt -_ | awk '{print $4}' | sed 's/(.*//' | grep -v "hang\|^main" | sed -n '1,60p' | head -7 | tr '\n' '|' | cut -c1-400)"
    N=$(md5 -q "$D/last.bin"); cp "$D/last.bin" "$O/crash_$N.bin"
    echo "exit $R $(grep -m1 -oE "AddressSanitizer: [a-z-]*|stack-overflow" "$D/log") $W crash_$N.bin" >> "$O/crashes"
    seed=$((seed + 100003))
  done
}
one 1 & one 20000000 & one 40000000 & wait
sort "$O/crashes" 2>/dev/null | awk '{k=$0; sub(/crash_.*/,"",k); if(!s[k]++) print} END{print NR " crashes"}'
echo "slow: $(sort -u "$O/slow" 2>/dev/null | head -5)"
grep -h "files, " "$O"/*/log | tail -3
