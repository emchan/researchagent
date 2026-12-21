#!/bin/bash
# Chunked dEQP-VK.compute runner: split once into fixed chunks; a completed
# chunk is never re-run. A runner segfault excludes just that test and
# retries only its own chunk. Results summed across completed chunk logs.
set -u
ICD=${1:-/usr/share/vulkan/icd.d/nvidia_icd.json}
TAG=${2:-nvidia}
export VK_ICD_FILENAMES=$ICD
DEQP=$PWD/cts/build/external/vulkancts/modules/vulkan/deqp-vk
SRC=cts-runs-$TAG
OUT=cts-runs-$TAG-chunks; mkdir -p "$OUT"
cp -f "$SRC/excluded.txt" "$OUT/excluded.txt" 2>/dev/null || : > "$OUT/excluded.txt"
CHUNK=500
grep -vxF -f "$OUT/excluded.txt" "$SRC/all-cases.txt" | sed -n 's/^TEST: //p' > "$OUT/initial-pending.txt"
rm -f "$OUT"/chunk.* "$OUT"/chunk.*.log "$OUT"/chunk.*.done "$OUT/stopped"
echo "pending=$(wc -l < "$OUT/initial-pending.txt") chunks=$(ls "$OUT"/chunk.* | wc -l) excluded=$(wc -l < "$OUT/excluded.txt")"
split -l "$CHUNK" "$OUT/initial-pending.txt" "$OUT/chunk."
for round in $(seq 1 100); do
  done_all=1
  for cf in "$OUT"/chunk.*; do
    case "$cf" in *.log|*.done|*.tmp) continue;; esac   # never treat our own outputs as chunks
    [ -f "$cf.done" ] && continue
    [ -s "$cf" ] || { touch "$cf.done"; continue; }
    done_all=0
    names=$(paste -sd, "$cf")
    log="$cf.log"
    ( cd cts/build/external/vulkancts/modules/vulkan && "$DEQP" -n "$names" ) > "$log" 2>&1
    rc=$?
    if [ $rc -lt 128 ]; then
      touch "$cf.done"; echo "round$round $(basename "$cf"): done rc=$rc"
    else
      crashed=$(grep "^Test case 'dEQP" "$log" | tail -1 | sed -E "s/^Test case '(.*)'\.\.$/\1/")
      if [ -n "$crashed" ] && [ "${crashed#dEQP-}" != "$crashed" ]; then
        echo "$crashed" >> "$OUT/excluded.txt"
        echo "$crashed" >> "$OUT/crashers.txt"
        grep -vxF "$crashed" "$cf" > "$cf.tmp" && mv "$cf.tmp" "$cf"
        rm -f "$log"
        echo "round$round $(basename "$cf"): CRASHER $crashed (excluded, retrying chunk)"
      else
        echo "round$round $(basename "$cf"): signal death rc=$rc, no identifiable test — stopping"
        : > "$OUT/stopped"
        break
      fi
    fi
  done
  [ -f "$OUT/stopped" ] && break
  [ "$done_all" -eq1 ] && break
done
p=$(cat "$OUT"/chunk.*.log 2>/dev/null | grep -c "^  Pass (")
f=$(cat "$OUT"/chunk.*.log 2>/dev/null | grep -c "^  Fail (")
ns=$(cat "$OUT"/chunk.*.log 2>/dev/null | grep -c "^  NotSupported (")
echo "=== SUMMARY ($TAG) ==="
echo "Pass=$p Fail=$f NotSupported=$ns excluded=$(wc -l < "$OUT/excluded.txt")"
echo "runners' crashers:"; sort -u "$OUT/excluded.txt"
