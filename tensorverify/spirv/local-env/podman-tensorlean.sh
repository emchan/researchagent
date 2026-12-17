#!/usr/bin/env bash
# podman-tensorlean.sh -- CPU-only Lean proof-checking environment for TensorLean.
#
# Builds a CPU-only Podman image with elan and the pinned Lean toolchain, then
# runs the proof checking (lake build for lean/ and specs/), logging all output
# under logs/.
#
# Usage:
#   ./podman-tensorlean.sh build        Build the container image
#   ./podman-tensorlean.sh check        Run Lean proof checking (default)
#   ./podman-tensorlean.sh shell        Open an interactive shell in the container
#   ./podman-tensorlean.sh run CMD...   Run CMD inside the container
#
# Environment:
#   IMAGE          Image name (default: tensorlean-lean:4.34.1)
#   CONTAINERFILE  Containerfile path (default: containers/Containerfile)
#   BASE_IMAGE     Base image (default: docker.io/library/ubuntu:24.04)

set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
IMAGE=${IMAGE:-tensorlean-lean:4.34.1}
CONTAINERFILE=${CONTAINERFILE:-"$ROOT_DIR/containers/Containerfile"}
BASE_IMAGE=${BASE_IMAGE:-docker.io/library/ubuntu:24.04}
LOG_DIR="$ROOT_DIR/logs"

usage() {
  cat <<'USAGE'
Usage:
  ./podman-tensorlean.sh build        Build the container image
  ./podman-tensorlean.sh check        Run Lean proof checking (default)
  ./podman-tensorlean.sh shell        Open an interactive shell in the container
  ./podman-tensorlean.sh run CMD...   Run CMD inside the container

Environment:
  IMAGE          Image name (default: tensorlean-lean:4.34.1)
  CONTAINERFILE  Containerfile path (default: containers/Containerfile)
  BASE_IMAGE     Base image (default: docker.io/library/ubuntu:24.04)
USAGE
  exit "${1:-0}"
}

log() { printf '==> %s\n' "$*" >&2; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

# Common podman run flags: repo mounted at /workspace, stdin for heredocs.
# The mathlib cache markers are persisted on the host so that `lake exe cache
# get` does not re-download the ~8 GB of oleans on every container run.
run_flags() {
  mkdir -p "$ROOT_DIR/.cache/mathlib"
  RUN_FLAGS=(--rm -i
    -v "$ROOT_DIR:/workspace"
    -v "$ROOT_DIR/.cache/mathlib:/root/.cache/mathlib"
    -w /workspace)
  if [ -t 0 ] && [ -t 1 ]; then
    RUN_FLAGS+=(-t)
  fi
}

cmd_build() {
  log "Building $IMAGE from $CONTAINERFILE"
  podman build --build-arg "BASE_IMAGE=$BASE_IMAGE" \
    -f "$CONTAINERFILE" -t "$IMAGE" "$ROOT_DIR"
}

cmd_check() {
  run_flags
  mkdir -p "$LOG_DIR"

  log "Running Lean proof checking in $IMAGE; logs in $LOG_DIR"

  podman run "${RUN_FLAGS[@]}" "$IMAGE" bash -s <<'EOF'
set -uo pipefail

mkdir -p /workspace/logs
status=0

# 1. Fetch dependencies and the prebuilt mathlib oleans. Without the cache the
#    build would compile all of mathlib from source (hours), so the builds are
#    skipped if it fails. The cache server sometimes drops a few of the ~9000
#    files, so retry: a rerun only fetches what is still missing.
echo "### Stage 1/3: fetch dependencies + mathlib cache (lean/)"
attempt=0
until (cd /workspace/lean && lake exe cache get) 2>&1 | tee /workspace/logs/01-mathlib-cache.log; do
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 3 ]; then
    echo "### Stage 1 FAILED after $attempt attempts -- skipping builds (see logs/01-mathlib-cache.log)"
    exit 1
  fi
  echo "### Stage 1 attempt $attempt failed; retrying (missing files only)"
done
echo "### Stage 1 OK"

# 2. Proof-check the PtxSem libraries (semantics, frontend, symbolic, reconstruct, ...).
echo "### Stage 2/3: lake build (lean/)"
if (cd /workspace/lean && lake build) 2>&1 | tee /workspace/logs/02-lean-build.log; then
  echo "### Stage 2 OK"
else
  echo "### Stage 2 FAILED (see logs/02-lean-build.log)"
  status=1
fi

# 3. Proof-check the kernel specifications against the built PtxSem libraries.
echo "### Stage 3/3: lake build (specs/)"
if (cd /workspace/specs && lake build) 2>&1 | tee /workspace/logs/03-specs-build.log; then
  echo "### Stage 3 OK"
else
  echo "### Stage 3 FAILED (see logs/03-specs-build.log)"
  status=1
fi

echo "### Done (status=$status)"
exit "$status"
EOF
}

cmd_shell() {
  run_flags
  log "Opening shell in $IMAGE (exit to leave)"
  podman run "${RUN_FLAGS[@]}" --entrypoint bash "$IMAGE"
}

cmd_run() {
  [ $# -gt 0 ] || die "run: missing command (e.g. ./podman-tensorlean.sh run lake env lean --version)"
  run_flags
  log "Running in $IMAGE: $*"
  podman run "${RUN_FLAGS[@]}" "$IMAGE" "$@"
}

# ---------------------------------------------------------------------------

[ $# -gt 0 ] || set -- check
sub=$1
shift

case "$sub" in
  build)         cmd_build "$@" ;;
  check|test)    cmd_check "$@" ;;
  shell)         cmd_shell "$@" ;;
  run)           cmd_run "$@" ;;
  -h|--help|help) usage 0 ;;
  *)             usage 1 ;;
esac
