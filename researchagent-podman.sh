#!/usr/bin/env bash
# researchagent-podman.sh
#
# Build a ready-to-use container for this repository and start OpenCode V2 in it.
#
#   ./researchagent-podman.sh              # build (cached) + mount $PWD at /content + open OpenCode
#   ./researchagent-podman.sh --rebuild    # ignore the build cache and rebuild the image
#   ./researchagent-podman.sh --build-only # build the image, do not start anything
#   ./researchagent-podman.sh --shell      # open a bash shell in the container instead of OpenCode
#   ./researchagent-podman.sh -- --help    # arguments after -- are passed to `opencode`
#
# What the image contains (all static-analysis dependencies this repo records as needed):
#   gcc/g++ 13, clang 18 + clang-tidy + clang-tools (clang-check, clang-apply-replacements)
#   + clangd + clang-format,
#   cppcheck, shellcheck, shfmt, cmake/ninja/make/gdb, python3 + pipx with
#   ruff, bandit, mypy, semgrep, pyright, yamllint, node + npm with eslint, typescript,
#   typescript-language-server, rustup with stable (clippy, rustfmt, rust-analyzer) and
#   nightly + miri, git/ripgrep/jq/sqlite3/gzip, and the OpenCode V2 binary.
#
# Deliberately NOT installed (documented in hwaccel/static-analysis/*/tools.md):
#   CUDA toolkit (nvcc) and oneAPI (icpx/dpcpp) - multi-GB, driver-dependent; see notes below.
#   Go toolchain - this repo has zero .go files.
#   GPU execution / compute-sanitizer / rocprof - requires real GPUs.
#
# OpenCode state (provider logins, sessions, cache) is mounted from the host, so you only
# authenticate once:
#   ~/.config/opencode        -> /home/dev/.config/opencode
#   ~/.local/share/opencode   -> /home/dev/.local/share/opencode
#   ~/.cache/opencode         -> /home/dev/.cache/opencode
#
# Build caching: toolchain layers are cached by podman, so repeat runs do not reinstall them.
# On podman >= 4.4 the apt .debs, npm cache and rustup downloads also live in BuildKit-style
# cache mounts, so even `--rebuild` (--no-cache) reuses them instead of redownloading. Disable
# with RESEARCHAGENT_CACHE_MOUNTS=0 (layer cache still applies).
#
# Requirements: podman 4+, network access on first build, and a terminal (the TUI is interactive).
# The container runs as a non-root user whose UID/GID match yours, so files written to /content
# stay owned by you (rootless podman + --userns=keep-id).

set -euo pipefail

# bash reads a script incrementally. If this file is edited while a long build runs (or lives on
# a mount that rewrites it), bash resumes at a stale byte offset and reports nonsense such as
# "line 189: syntax error near unexpected token '|'". Execute a private snapshot instead.
if [ -z "${_RA_SNAPSHOT:-}" ]; then
  _RA_SNAPSHOT="$(mktemp "${TMPDIR:-/tmp}/researchagent-podman.XXXXXX")"
  cat "$0" > "$_RA_SNAPSHOT"
  chmod 700 "$_RA_SNAPSHOT"
  export _RA_SNAPSHOT
  exec bash "$_RA_SNAPSHOT" "$@"
fi

IMAGE="${RESEARCHAGENT_IMAGE:-localhost/researchagent-dev:latest}"
BASE_IMAGE="${RESEARCHAGENT_BASE:-ubuntu:24.04}"
USERNS="${RESEARCHAGENT_USERNS-keep-id}"
OPENCODE_VERSION="${RESEARCHAGENT_OPENCODE_VERSION:-}"

REBUILD=0
BUILD_ONLY=0
RUN_SHELL=0
OPENCODE_ARGS=()

die()  { printf 'error: %s\n' "$*" >&2; exit 1; }
note() { printf '\033[2m%s\033[0m\n' "$*"; }

usage() {
  cat <<'EOF'
Build a container with every dependency this repository needs and run OpenCode V2 in it.

Usage: researchagent-podman.sh [options] [-- opencode-args...]

  (no option)     build (cached) and open OpenCode with $PWD mounted at /content
  --rebuild       rebuild the image without the build cache
  --build-only    build the image and exit
  --shell         open /bin/bash in the container instead of OpenCode
  -h, --help      show this help

Environment:
  RESEARCHAGENT_IMAGE     image tag     (default: localhost/researchagent-dev:latest)
  RESEARCHAGENT_BASE      base image    (default: ubuntu:24.04)
  RESEARCHAGENT_USERNS    podman userns (default: keep-id; set empty to disable)
  RESEARCHAGENT_OPENCODE_VERSION  pin a specific OpenCode V2 version (optional)
  RESEARCHAGENT_CACHE_MOUNTS      1/0: build cache mounts (default: auto, 1 on podman >= 4.4)

Examples:
  ./researchagent-podman.sh
  ./researchagent-podman.sh --rebuild
  ./researchagent-podman.sh --shell
  ./researchagent-podman.sh -- --model anthropic/claude-sonnet-4-5
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help)   usage; exit 0 ;;
    --rebuild)   REBUILD=1; shift ;;
    --build-only) BUILD_ONLY=1; shift ;;
    --shell)     RUN_SHELL=1; shift ;;
    --)          shift; OPENCODE_ARGS+=("$@"); break ;;
    -*)          die "unknown option: $1 (try --help)" ;;
    *)           OPENCODE_ARGS+=("$1"); shift ;;
  esac
done

command -v podman >/dev/null 2>&1 || die \
  "podman not found. Install it first (https://podman.io/docs/installation)."

[ -n "$PWD" ] || die "PWD is empty; run this from the repository root."

# RUN --mount=type=cache needs podman/buildah >= 4.4; fall back to plain layer caching.
case "${RESEARCHAGENT_CACHE_MOUNTS:-auto}" in
  0|no|false|off) CACHE_MOUNTS=0 ;;
  *)              CACHE_MOUNTS=1 ;;
esac
if [ "$CACHE_MOUNTS" -eq 1 ]; then
  pver="$(podman --version 2>/dev/null | awk '{print $NF}')"
  pver="${pver#v}"
  pmaj="${pver%%.*}"
  prest="${pver#*.}"
  pmin="${prest%%.*}"
  if [[ "$pmaj" =~ ^[0-9]+$ && "$pmin" =~ ^[0-9]+$ ]] \
     && { [ "$pmaj" -gt 4 ] || { [ "$pmaj" -eq 4 ] && [ "$pmin" -ge 4 ]; }; }; then
    :
  else
    CACHE_MOUNTS=0
    note "podman ${pver:-unknown}: cache mounts need >= 4.4; using layer cache only."
  fi
fi
if [ "$CACHE_MOUNTS" -eq 1 ]; then
  note "Build cache mounts: enabled (apt archives, npm cache, rustup downloads)."
fi

# ---------------------------------------------------------------------------
# Image definition
# ---------------------------------------------------------------------------
CTX="$(mktemp -d)"
cleanup() { rm -rf "$CTX"; rm -f "${_RA_SNAPSHOT:-}"; }
trap cleanup EXIT

cat > "$CTX/Containerfile" <<'CONTAINERFILE'
ARG BASE_IMAGE=ubuntu:24.04
FROM ${BASE_IMAGE}

ARG UID=1000
ARG GID=1000
ARG OPENCODE_VERSION=""

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    PIPX_HOME=/opt/pipx \
    PIPX_BIN_DIR=/usr/local/bin \
    PIP_NO_CACHE_DIR=1

# System toolchain + every checker the repo's static-analysis matrix asks for.
RUN @MOUNT_APT@apt-get update \
 && apt-get install -y --no-install-recommends \
      build-essential gcc g++ make cmake ninja-build pkg-config gdb \
      clang clang-tidy clang-tools clang-format clangd lld \
      cppcheck shellcheck shfmt \
      python3 python3-dev python3-venv python3-pip pipx \
      nodejs npm \
      git curl wget ca-certificates openssh-client \
      xz-utils unzip zip tar gzip zstd jq less file sqlite3 \
      ripgrep vim-tiny libgomp1 \
 && rm -rf /var/lib/apt/lists/*

# Python checkers (pipx keeps each tool in its own venv).
RUN pipx install ruff \
 && pipx install bandit \
 && pipx install mypy \
 && pipx install semgrep \
 && pipx install pyright \
 && pipx install yamllint

# JS/TS checkers and language server (opencode LSP for JS/TS).
RUN @MOUNT_NPM@npm install -g typescript typescript-language-server eslint

# Non-root user matching the host UID/GID so files in /content are not root-owned.
RUN userdel -r ubuntu 2>/dev/null || true; \
    groupdel ubuntu 2>/dev/null || true; \
    groupadd -o -g "${GID}" dev || true; \
    useradd -m -o -u "${UID}" -g "${GID}" -s /bin/bash dev

# Rust: installed system-wide (root-owned) so the cache mount below is writable, then chowned
# so the dev user can add components/toolchains later.
ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:/usr/local/bin:/usr/bin:/bin
RUN @MOUNT_RUST@curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | \
      sh -s -- -y --profile minimal --default-toolchain stable --no-modify-path \
 && rustup component add clippy rustfmt rust-analyzer \
 && rustup toolchain install nightly --profile minimal \
 && rustup +nightly component add miri rust-src \
 && chown -R dev:dev /usr/local/rustup /usr/local/cargo

USER dev
WORKDIR /home/dev
ENV HOME=/home/dev \
    SHELL=/bin/bash \
    PATH=/usr/local/cargo/bin:/home/dev/.opencode/bin:/usr/local/bin:/usr/bin:/bin

# OpenCode V2 (native binary; no Node runtime needed at run time).
RUN if [ -n "${OPENCODE_VERSION}" ]; then \
      curl -fsSL https://opencode.ai/v2/install | \
        bash -s -- --no-modify-path --version "${OPENCODE_VERSION}"; \
    else \
      curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path; \
    fi

# Pre-create the XDG dirs as dev. Podman creates missing bind-mount targets as root inside the
# container, so mounting ~/.local/share/opencode over a non-existent path left /home/dev/.local
# root-owned; OpenCode then failed with EACCES on mkdir /home/dev/.local/state.
RUN mkdir -p \
      /home/dev/.config/opencode \
      /home/dev/.local/share/opencode \
      /home/dev/.local/state \
      /home/dev/.cache/opencode

WORKDIR /content
CMD ["opencode"]
CONTAINERFILE

# ---------------------------------------------------------------------------
# Build
# ---------------------------------------------------------------------------
if [ "$CACHE_MOUNTS" -eq 1 ]; then
  sed -i \
    -e 's|@MOUNT_APT@|--mount=type=cache,target=/var/cache/apt,sharing=locked |' \
    -e 's|@MOUNT_NPM@|--mount=type=cache,target=/root/.npm |' \
    -e 's|@MOUNT_RUST@|--mount=type=cache,target=/usr/local/rustup/downloads |' \
    "$CTX/Containerfile"
else
  sed -i -e 's|@MOUNT_APT@||' -e 's|@MOUNT_NPM@||' -e 's|@MOUNT_RUST@||' \
    "$CTX/Containerfile"
fi

BUILD_FLAGS=()
if [ "$REBUILD" -eq 1 ]; then
  BUILD_FLAGS+=(--no-cache)
fi

note "Building ${IMAGE} (base: ${BASE_IMAGE}, uid/gid: $(id -u)/$(id -g))..."
note "First build downloads the toolchain; later runs reuse the cache."
podman build \
  "${BUILD_FLAGS[@]}" \
  --build-arg "BASE_IMAGE=${BASE_IMAGE}" \
  --build-arg "UID=$(id -u)" \
  --build-arg "GID=$(id -g)" \
  --build-arg "OPENCODE_VERSION=${OPENCODE_VERSION}" \
  -t "$IMAGE" "$CTX"

if [ "$BUILD_ONLY" -eq 1 ]; then
  note "Built ${IMAGE}. Not starting a container (--build-only)."
  exit 0
fi

# ---------------------------------------------------------------------------
# Run
# ---------------------------------------------------------------------------
mkdir -p \
  "$HOME/.config/opencode" \
  "$HOME/.local/share/opencode" \
  "$HOME/.cache/opencode"

for d in "$HOME/.config/opencode" "$HOME/.local/share/opencode" "$HOME/.cache/opencode"; do
  if [ ! -w "$d" ]; then
    note "warning: $d is not writable; OpenCode cannot save state there (fix its ownership)."
  fi
done

RUN_ARGS=(
  --rm -it
  --hostname researchagent
  --security-opt label=disable
  -v "$PWD:/content"
  -w /content
  -v "$HOME/.config/opencode:/home/dev/.config/opencode"
  -v "$HOME/.local/share/opencode:/home/dev/.local/share/opencode"
  -v "$HOME/.cache/opencode:/home/dev/.cache/opencode"
  -e "TERM=${TERM:-xterm-256color}"
  -e "COLORTERM=${COLORTERM:-truecolor}"
)

# --userns=keep-id maps your host UID/GID inside the container. It is unavailable to
# rootful podman, and running as root would make /content files root-owned anyway.
if [ "$(id -u)" -eq 0 ]; then
  note "warning: running as root; files written to /content will be root-owned."
  note "         run as your normal user for matching ownership."
  USERNS=""
fi
if [ -n "$USERNS" ]; then
  RUN_ARGS+=(--userns="$USERNS")
fi

if [ -f "$HOME/.gitconfig" ]; then
  RUN_ARGS+=(-v "$HOME/.gitconfig:/home/dev/.gitconfig:ro")
fi

# Optional GPU passthrough (uncomment if the host has the drivers/device nodes):
#   RUN_ARGS+=(--device /dev/dri)                     # Intel/AMD render nodes
#   RUN_ARGS+=(--device nvidia.com/gpu=all)           # CDI-configured NVIDIA

if [ "$RUN_SHELL" -eq 1 ]; then
  note "Starting bash in ${IMAGE} (repository at /content)."
  podman run "${RUN_ARGS[@]}" "$IMAGE" /bin/bash
  exit 0
fi

note "Starting OpenCode V2 in ${IMAGE} (repository at /content)."
podman run "${RUN_ARGS[@]}" "$IMAGE" opencode "${OPENCODE_ARGS[@]}"
