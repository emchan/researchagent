#!/usr/bin/env bash
# Run each known runner-crashing CTS case standalone and report exit codes.
# Usage: ./run.sh /path/to/cts/build/external/vulkancts/modules/vulkan [nvidia|intel]
# A correct run exits0 for every case. On NVIDIA (595.448.448) several cases
# kill the deqp-vk process itself (exit139 = SIGSEGV) instead of reporting a
# result — the same tests exit0 on the Intel ICD.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE"
VULKAN_DIR="${1:?usage: run.sh /path/to/cts/.../modules/vulkan [nvidia|intel]}"
ICD="${2:-nvidia}"
case "$ICD" in
  nvidia) export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/nvidia_icd.json ;;
  intel)  export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_icd.json ;;
esac
DEQP="$VULKAN_DIR/deqp-vk"
[ -x "$DEQP" ] || { echo "no deqp-vk at $DEQP"; exit 2; }
cd "$VULKAN_DIR"
printf "%-8s %-6s %s\n" RESULT EXIT CASE
ncrash=0; n=0
while read -r c; do
  [ -n "$c" ] || continue
  n=$((n+1))
  set +e
  ./deqp-vk -n "$c" > /tmp/cts-one-$$.log 2>&1
  rc=$?
  set -e
  if grep -q "Test run totals" /tmp/cts-one-$$.log && [ $rc -eq 0 ]; then
    printf "%-8s %-6s %s\n" OK "$rc" "$c"
  elif [ $rc -ge 128 ]; then
    printf "%-8s %-6s %s\n" CRASH "$rc" "$c"; ncrash=$((ncrash+1))
  else
    # exit0 but no totals, or nonzero <128: inspect
    res=$(grep -E "^  (Fail|InternalError|ResourceError) \(" /tmp/cts-one-$$.log | head -1 || true)
    if [ -n "$res" ]; then printf "%-8s %-6s %s\n" FAIL "$rc" "$c"
    else printf "%-8s %-6s %s\n" NO-TOTALS "$rc" "$c"; fi
  fi
done < "$HERE/cases.txt"
rm -f /tmp/cts-one-$$.log
echo "---- $n cases: $ncrash crashed the runner (exit>=128) ----"
[ "$ncrash" -eq 0 ] && echo "OK: no runner crashes on this driver" || exit 1
