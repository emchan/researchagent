#!/usr/bin/env bash
# Reproducer for the ggml flash-attention out-of-bounds-write bug found by the
# Vulkan validation (see ../vulkan-flash-intel.md, "Bug found: FA shader OOB
# write at hsk=512, nh=6").
#
# Bug summary
#   test-backend-ops -b <Intel GPU> -o FLASH_ATTN_EXT -p 'hsk=512,hsv=512,nh=6'
#   fails deterministically:
#     * 'nr23=[4,1],nb=1024'  -> "sentinel mismatch"  (shader wrote outside the
#       destination tensor into ggml's canary tensors) — the ROOT-CAUSE case
#     * 'nr23=[8,1],nb=1024'  -> also OOB (sentinel) when run alone
#     * 'nr23=[8,1],nb=75'    -> passes alone; fails in-process AFTER an OOB
#       case ("CPU=nan") — cascade: the OOB corrupts the shared/pooled buffer
#   On NVIDIA the SAME shader with the SAME spec constants passes every case.
#
# Two diagnostic patches make the comparison rigorous (both are reverted by
# this script's --revert; each is marked "DIAGNOSTIC" in the source):
#   P1  tests/test-backend-ops/common.cpp  — fixed RNG seed, so inputs are
#       identical across runs (upstream reseeds from std::random_device per run)
#   P2  ggml/src/ggml-vulkan/ggml-vulkan.cpp — force Intel's FA tuning on every
#       vendor (disable_subgroups -> SubGroupSize=0 spec; reduce_block_rows ->
#       Br=8), so NVIDIA runs the exact configuration Intel fails on.
#       (get_subgroup_size returns0 for both Intel and NVIDIA archs, so the
#       pipeline flags are identical too — the only remaining difference is
#       the driver.)
#
# Usage:
#   ./repro-fa-hsk512.sh build          # clone+patch+build llama.cpp (once)
#   ./repro-fa-hsk512.sh run            # Intel: expect FAIL; NVIDIA: expect OK
#   ./repro-fa-hsk512.sh run-intel-spec # NVIDIA with Intel's FA spec: expect OK
#   ./repro-fa-hsk512.sh revert          # restore pristine llama.cpp sources
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="${REPRO_WORK:-$HOME/vulkan-nvidia-validation}"
LLAMA="$WORK/llama.cpp"
BIN="$LLAMA/build/bin/test-backend-ops"
FILTER='hsk=512,hsv=512,nh=6'
ROOTCASE='hsk=512,hsv=512,nh=6,nr23=\[4,1\],kv=1024,nb=1024'

GGV="$LLAMA/ggml/src/ggml-vulkan/ggml-vulkan.cpp"
COMMON="$LLAMA/tests/test-backend-ops/common.cpp"

patch_seed() {  # P1
  grep -q 'DIAGNOSTIC: fixed seed' "$COMMON" && return 0
  python3 - "$COMMON" <<'EOF'
import sys
p = sys.argv[1]; s = open(p).read()
old = "            thread_local std::default_random_engine gen(std::random_device{}());"
new = "            thread_local std::default_random_engine gen(12345u);  // DIAGNOSTIC: fixed seed for cross-run determinism"
assert s.count(old) ==1, s.count(old)
open(p, "w").write(s.replace(old, new,1))
EOF
}
patch_intel_spec() {  # P2
  grep -q 'DIAGNOSTIC: force Intel-like FA spec' "$GGV" && return 0
  python3 - "$GGV" <<'EOF'
import sys
p = sys.argv[1]; s = open(p).read()
o1 = "    const bool reduce_block_rows = D & 8 || n_kv < 1024 || device->vendor_id == VK_VENDOR_ID_INTEL;"
n1 = "    const bool reduce_block_rows = true;  // DIAGNOSTIC: force Intel-like Br for cross-driver attribution"
assert s.count(o1) ==1
s = s.replace(o1, n1,1)
o2 = """    } else {
        result.subgroup_size = device->subgroup_size;
    }

    // Row split splits the workgroup"""
n2 = """    } else {
        result.subgroup_size = device->subgroup_size;
    }
    result.disable_subgroups = true;  // DIAGNOSTIC: force Intel-like FA spec (SubGroupSize=0)

    // Row split splits the workgroup"""
assert s.count(o2) ==1, s.count(o2)
open(p, "w").write(s.replace(o2, n2,1))
EOF
}
revert() {
  [ -f "$GGV.orig" ] && cp "$GGV.orig" "$GGV"
  [ -f "$COMMON.orig" ] && cp "$COMMON.orig" "$COMMON"
  echo "reverted to pristine sources"
}
build() {
  export PATH="$WORK/venv/bin:$PATH"
  cmake --build "$LLAMA/build" --target test-backend-ops -j"$(nproc)"
}

case "${1:-}" in
  build)
    if [ ! -d "$LLAMA" ]; then
      git clone --depth1 https://github.com/ggml-org/llama.cpp.git "$LLAMA"
    fi
    # keep pristine copies for --revert
    [ -f "$GGV.orig" ] || cp "$GGV" "$GGV.orig"
    [ -f "$COMMON.orig" ] || cp "$COMMON" "$COMMON.orig"
    patch_seed
    build
    ;;
  run)
    # unpatched-spec control on both GPUs (P1 seed patch applied for determinism)
    [ -f "$GGV.orig" ] && cp "$GGV.orig" "$GGV" # ensure unpatched spec
    [ -f "$COMMON.orig" ] && cp "$COMMON.orig" "$COMMON"; patch_seed
    build
    # NB: FAILs here are EXPECTED on Intel (the bug) — `|| true` keeps pipefail
    # from aborting before the remaining checks and the caller's revert.
    echo "== Intel (expect: root-case sentinel FAIL + cascade NaN FAILs,1/4) =="
    VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_icd.json \
      "$BIN" -b Vulkan0 -o FLASH_ATTN_EXT -p "$FILTER" | sed 's/\x1b\[[0-9;]*m//g' || true
    echo "== Intel root case alone (expect: sentinel FAIL,0/1) =="
    VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_icd.json \
      "$BIN" -b Vulkan0 -o FLASH_ATTN_EXT -p "$ROOTCASE" | sed 's/\x1b\[[0-9;]*m//g' || true
    echo "== NVIDIA (expect:4/4 OK — same shader, vendor tuning) =="
    "$BIN" -b Vulkan1 -o FLASH_ATTN_EXT -p "$FILTER" | sed 's/\x1b\[[0-9;]*m//g' || true
    ;;
  run-intel-spec)
    # attribution: NVIDIA forced to Intel's exact FA spec (P2) — expect4/4 OK
    [ -f "$GGV.orig" ] || cp "$GGV" "$GGV.orig"
    [ -f "$COMMON.orig" ] || cp "$COMMON.orig" "$COMMON"; patch_seed
    patch_intel_spec
    build
    echo "== NVIDIA with Intel's FA spec (expect:4/4 OK -> Intel-driver-specific) =="
    "$BIN" -b Vulkan1 -o FLASH_ATTN_EXT -p "$FILTER" | sed 's/\x1b\[[0-9;]*m//g' || true
    revert; build
    ;;
  revert) revert; build ;;
  *) echo "usage: $0 {build|run|run-intel-spec|revert}"; exit 2 ;;
esac
