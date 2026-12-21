#!/usr/bin/env bash
# Build and run the undersized-descriptor-pool repro on a chosen driver.
# Usage: ./run.sh [nvidia|intel|<path-to-icd.json>] [device_index]
set -euo pipefail
cd "$(dirname "$0")"
ICD="${1:-nvidia}"
case "$ICD" in
  nvidia) ICD=/usr/share/vulkan/icd.d/nvidia_icd.json ;;
  intel)  ICD=/usr/share/vulkan/icd.d/intel_icd.json ;;
esac
export VK_ICD_FILENAMES="$ICD"
cc -O2 -Wall -o repro repro.c -lvulkan
echo "=== driver: $ICD ==="
set +e
./repro "${2:-0}"; rc=$?
set -e
if   [ $rc -eq 0 ]; then echo ">>> OK: returned VK_ERROR_OUT_OF_POOL_MEMORY (correct)"
elif [ $rc -eq 1 ]; then echo ">>> BUG: driver accepted an insufficient pool"
else echo ">>> setup/other failure (exit=$rc)"; fi
exit $rc
