#!/usr/bin/env bash
# Build and run the pipeline-creation crash repro on a chosen driver.
# Usage: ./run.sh [nvidia|intel|<path-to-icd.json>] [device_index]
set -euo pipefail
cd "$(dirname "$0")"
ICD="${1:-nvidia}"
case "$ICD" in
  nvidia) ICD=/usr/share/vulkan/icd.d/nvidia_icd.json ;;
  intel)  ICD=/usr/share/vulkan/icd.d/intel_icd.json ;;
esac
DEV="${2:-0}"
export VK_ICD_FILENAMES="$ICD"
cc -O2 -Wall -o repro repro.c -lvulkan
echo "=== driver: $ICD device $DEV ==="
for m in fa_dot2_f16.spv fa_cm2_f16.spv; do
  echo "--- $m ---"
  set +e
  ./repro "$m" "$DEV"
  rc=$?
  set -e
  if   [ $rc -eq 139 ]; then echo ">>> BUG: driver CRASHED (SIGSEGV) inside vkCreateComputePipelines"
  elif [ $rc -eq 136 ]; then echo ">>> BUG: driver CRASHED (SIGFPE) inside vkCreateComputePipelines"
  elif [ $rc -eq 0 ];   then echo ">>> OK: clean VkResult error (spec-conformant)"
  elif [ $rc -eq 1 ];   then echo ">>> UNEXPECTED: pipeline created despite missing extension"
  else echo ">>> exit=$rc (see output above)"; fi
done
