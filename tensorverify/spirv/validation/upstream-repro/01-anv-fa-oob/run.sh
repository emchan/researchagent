#!/usr/bin/env bash
# Self-contained entry point for bug #1 (+ #5): delegates to the committed
# reproducer ../../repro-fa-hsk512.sh, which clones llama.cpp if needed,
# applies its two diagnostic patches, builds, runs, and reverts.
# Usage: ./run.sh [all|build|run|run-intel-spec|revert]   (default: all)
set -euo pipefail
cd "$(dirname "$0")"
MODE="${1:-all}"
REPRO="$(cd ../.. && pwd)/repro-fa-hsk512.sh"
case "$MODE" in
  all)
    "$REPRO" build
    "$REPRO" run
    "$REPRO" revert
    ;;
  build|run|run-intel-spec|revert)
    "$REPRO" "$MODE"
    ;;
  *) echo "usage: $0 [all|build|run|run-intel-spec|revert]"; exit 2 ;;
esac
