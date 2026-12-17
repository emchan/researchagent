#!/usr/bin/env bash
# Mirror the SPIR-V port files from the TensorLean working tree into this folder.
#
# Source of truth: /home/emchan/TensorLean, branch `spirv-port-attempt`
# (base: merge-base with origin/main; nothing is ever pushed).
#
# Run this after every landed TensorLean increment so the mirror stays in sync,
# then commit the result in researchagent.
set -euo pipefail

SRC=${TENSORLEAN_SRC:-/home/emchan/TensorLean}
DST="$(cd "$(dirname "$0")" && pwd)"

if [ ! -d "$SRC/.git" ]; then
  echo "error: TensorLean checkout not found at $SRC (set TENSORLEAN_SRC)" >&2
  exit 1
fi

# 1. Port plan / trust-boundary document.
cp "$SRC/SPIRV_PORT.md" "$DST/SPIRV_PORT.md"

# 2. All SPIR-V port modules (new files created by the port).
mkdir -p "$DST/lean/PtxSem/Spirv"
cp "$SRC"/lean/PtxSem/Spirv/*.lean "$DST/lean/PtxSem/Spirv/"

# 3. The two upstream files the port touches (attribute-only `@[expose]`
#    additions so the bridge can see upstream definitions).
mkdir -p "$DST/lean/PtxSem/Symbolic"
cp "$SRC/lean/PtxSem/Symbolic/SymRegs.lean" "$DST/lean/PtxSem/Symbolic/SymRegs.lean"
cp "$SRC/lean/PtxSem/Symbolic/SymTerm.lean" "$DST/lean/PtxSem/Symbolic/SymTerm.lean"

# 4. Exact diff of the upstream files against the branch point, for the record.
#    Prefer the local `main` branch point: the port was branched from local main,
#    which can be ahead of origin/main (e.g. d83b242, an unpushed container-setup
#    commit). Fall back to origin/main if local main is missing.
MB=$(git -C "$SRC" merge-base main spirv-port-attempt 2>/dev/null \
     || git -C "$SRC" merge-base origin/main spirv-port-attempt)
git -C "$SRC" diff "$MB" -- \
  lean/PtxSem/Symbolic/SymRegs.lean lean/PtxSem/Symbolic/SymTerm.lean \
  > "$DST/upstream-changes.patch"

# 5. Environment plumbing (container build workflow), uncommitted in TensorLean
#    and deliberately not part of the proof footprint; mirrored for completeness.
mkdir -p "$DST/local-env"
cp "$SRC/.gitignore" "$SRC/README-tensorlean.md" "$SRC/podman-tensorlean.sh" \
   "$DST/local-env/"

echo "synced from $SRC (merge-base $MB)"
echo "port modules: $(ls "$DST/lean/PtxSem/Spirv" | tr '\n' ' ')"
