#!/usr/bin/env bash
# researchagent-podman.sh
#
# Build a ready-to-use container for this repository and start OpenCode V2 in it.
#
#   ./researchagent-podman.sh              # build (cached) + mount the script's repo checkout at /content + open OpenCode
#   ./researchagent-podman.sh --rebuild    # ignore the build cache and rebuild the image
#   ./researchagent-podman.sh --build-only # build the image, do not start anything
#   ./researchagent-podman.sh --shell      # open a bash shell in the container instead of OpenCode
#   ./researchagent-podman.sh -- --help    # arguments after -- are passed to `opencode`
#   ./researchagent-podman.sh --directive "fix the failing tests"  # record + run a directive
#
# Directive mode: --directive TEXT (or --directive-file FILE, or RESEARCHAGENT_DIRECTIVE) is
# appended to PROGRESS.md in the repo checkout (host) before launch, passed into the container, and run
# non-interactively (`opencode run ...`). The directive is treated as a persistent goal, not
# a one-shot prompt: the agent is instructed to pursue it to verified completion, working
# through errors/ambiguity/partial progress autonomously and stopping early only for an
# absolute blocker (human input, unobtainable credentials/access, destructive action).
# Host and container communicate through PROGRESS.md (bind-mounted at /content/PROGRESS.md):
# the agent appends timestamped progress and ends with a '- Status: COMPLETE' or
# '- Status: BLOCKED' entry. If an attempt ends without either marker (early stop or
# transient failure), the host re-invokes with a continuation prompt — PROGRESS.md is the
# agent's memory between attempts — up to --directive-attempts times (default 5). Each attempt
# also has a wall-clock timeout (--directive-timeout seconds, default 7200 = 2h, 0 disables):
# a stuck attempt is stopped and the goal restarts on the next attempt. Context-size guard:
# if an attempt logs 3 "Context size has been exceeded" errors (--directive-context-limit,
# default 3, 0 disables), the host stops it and the next attempt restarts fresh from
# PROGRESS.md; the agent is likewise instructed to checkpoint and shrink its own context
# (tail/grep-only reads, summarized tool output, bounded subagents) after repeated exceedances. Updater
# runs rescan all subprojects/sections against their README tasks (root README "Rescan
# everything on updater runs" directive) and verify every section filled-in and up to date
# before COMPLETE. Before declaring COMPLETE the agent also runs an adversarial doubleagent
# pass (spawned subagent: re-verify facts against primary sources, hunt staleness, challenge
# duplication, confirm tidy camera-ready order incl. table cells wrapping >2 lines — widen
# columns where possible, else horizontally scrollable with headers frozen on page scroll (never vertically scrolling tables); verify [not-checked]
# cells are intentional gaps, mentioned files (e.g. notes/*.html) are working relative links
# at correct depth, every subpage shares the main page theme, and every subpage back-links
# to the main report at its own depth (subproject mains: to the root index), with fixed-bar/sidebar
# overlap hit-tested (bars shown); theme/layout switchers present + persisted; scan tracked
# Markdown for Jekyll/Liquid breakers
# (researchagent-check-liquid: balanced raw/endraw per file, no malformed tokens); run a
# concurrent-write duplicate audit over every touched file (duplicated injected blocks,
# sections/rows/captions, stray near-duplicate files, diverging dated-vs-index copies,
# interleaved hunks — census all touched files, remove via generators, regenerate
# idempotently); confirm rich mouseover payloads + de-overlapped shared-cell chart
# items; fix findings or record gaps).
# Exit status: 0 on COMPLETE/BLOCKED, otherwise the last attempt's failure (1 if it exited
# cleanly but never completed). The agent is also instructed never to push to GitHub or any
# remote (or merge branches for publication): changes stay uncommitted in the working tree
# for an external reviewer to inspect and push. Add
# --directive-interactive to open the TUI instead (directive still recorded in PROGRESS.md;
# the agent reads it there).
#
# Preferred model: Qwen4 35B A3B on LM Studio host "nimo"
# (provider/model: lmstudio-nimo/qwen/qwen4-35b-a3b) is passed to OpenCode by default when
# the caller did not pick a model (-- --model ... wins). Override/disable with
# RESEARCHAGENT_MODEL=<provider/model> (empty disables). The "nimo" hostname is resolved on
# the host and injected via --add-host so the container can reach it.
#
# What the image contains (development + report-generation toolchain):
#   gcc/g++ 13, clang 18 + clang-tidy + clang-tools (clang-check, clang-apply-replacements)
#   + clangd + clang-format,
#   cppcheck, shellcheck, shfmt, cmake/ninja/make/gdb, python3 + pipx with
#   ruff, bandit, mypy, semgrep, pyright, yamllint, node + npm with eslint, typescript,
#   typescript-language-server, rustup with stable (clippy, rustfmt, rust-analyzer) and
#   nightly + miri, git/ripgrep/jq/sqlite3/gzip, Playwright + bundled Chromium
#   (researchagent-check-html render/formatting checker), and the OpenCode V2 binary.
#
# Deliberately NOT installed:
#   CUDA toolkit (nvcc) and oneAPI (icpx/dpcpp) - multi-GB, driver-dependent; see notes below.
#   Go toolchain - this repo has zero .go files.
#   GPU execution / compute-sanitizer / rocprof - requires real GPUs.
#
# OpenCode config is COPIED (not bind-mounted) into the container at launch: opencode.json(c),
# cli.json, auth.json (if present), and extension dirs (plugins/skills/commands/agents/themes)
# from ~/.config/opencode. Sessions and cache are container-local/ephemeral (goal-loop state
# lives in the repo's PROGRESS.md, not in sessions) — host and container never share an
# opencode.db. service.json is deliberately never copied (ignored entirely).
#
# Image caching: normal launches reuse the podman layer cache, so relaunching is fast
# (seconds when nothing changed); --rebuild forces a full --no-cache build. Package download
# caches (apt/npm/rustup mounts) are OFF by default (RESEARCHAGENT_CACHE_MOUNTS=1 opt-in) so
# download caches don't accumulate on a tight disk; dangling images are pruned after builds.
#
# Requirements: podman 4+, network access on first build, and a terminal (the TUI is interactive).
# The container runs as a non-root user whose UID/GID match yours, so files written to /content
# stay owned by you (rootless podman + --userns=keep-id).

set -euo pipefail

# Repository root = this script's own directory (symlinks resolved), regardless of the
# caller's cwd — the checkout mounted at /content must be this repo, never whatever
# directory the script happened to be invoked from. Carried across the snapshot re-exec
# below via the environment (in the snapshot, $0/BASH_SOURCE point at the temp copy).
if [ -n "${_RA_REPO_DIR:-}" ]; then
  REPO_DIR="$_RA_REPO_DIR"
else
  _RA_SCRIPT_PATH="$(readlink -f -- "${BASH_SOURCE[0]:-$0}" 2>/dev/null || printf '%s' "${BASH_SOURCE[0]:-$0}")"
  REPO_DIR="$(dirname -- "$_RA_SCRIPT_PATH")"
  export _RA_REPO_DIR="$REPO_DIR"
fi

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
PLAYWRIGHT_VERSION="${RESEARCHAGENT_PLAYWRIGHT_VERSION:-}"

REBUILD=0
BUILD_ONLY=0
RUN_SHELL=0
DIRECTIVE="${RESEARCHAGENT_DIRECTIVE:-}"
DIRECTIVE_INTERACTIVE=0
DIRECTIVE_TMP=""
DIRECTIVE_ATTEMPTS="${RESEARCHAGENT_DIRECTIVE_ATTEMPTS:-5}"
DIRECTIVE_TIMEOUT="${RESEARCHAGENT_DIRECTIVE_TIMEOUT:-7200}"
CONTEXT_LIMIT="${RESEARCHAGENT_CONTEXT_LIMIT:-10}"
CONTEXT_COOLDOWN="${RESEARCHAGENT_CONTEXT_COOLDOWN:-120}"
DIRECTIVE_CONTAINER=""
RECORDED_AT_LINE=0
OPENCODE_ARGS=()

die()  { printf 'error: %s\n' "$*" >&2; exit 1; }
note() { printf '\033[2m%s\033[0m\n' "$*"; }

usage() {
  cat <<'EOF'
Build a container with every dependency this repository needs and run OpenCode V2 in it.

Usage: researchagent-podman.sh [options] [-- opencode-args...]

  (no option)     build (cached) and open OpenCode with the repo checkout mounted at /content
  --rebuild       rebuild the image without the build cache
  --build-only    build the image and exit
  --shell         open /bin/bash in the container instead of OpenCode
  --directive TEXT    record TEXT in ./PROGRESS.md and run it non-interactively
                      (`opencode run`); the agent appends progress/completion
                      entries to PROGRESS.md as it works
  --directive-file F  same, but the directive text is read from file F
  --directive-interactive  with --directive: open the TUI instead of `opencode run`
                      (directive still recorded in PROGRESS.md; agent reads it there)
  --directive-attempts N  goal-mode attempts before giving up (default: 5; 1 = run once)
  --directive-timeout S  per-attempt wall-clock timeout in seconds (default: 7200;
                      0 disables). A timed-out (stuck) attempt is stopped and restarted
                      as the next goal attempt.
  --directive-context-limit N  context-size guard (default: 10; 0 disables). After N
                      "Context size has been exceeded" errors in one attempt, the host
                      stops it and the next attempt restarts fresh from PROGRESS.md.
  -h, --help      show this help

Environment:
  RESEARCHAGENT_IMAGE     image tag     (default: localhost/researchagent-dev:latest)
  RESEARCHAGENT_BASE      base image    (default: ubuntu:24.04)
  RESEARCHAGENT_USERNS    podman userns (default: keep-id; set empty to disable)
  RESEARCHAGENT_OPENCODE_VERSION  pin a specific OpenCode V2 version (optional)
  RESEARCHAGENT_PLAYWRIGHT_VERSION  pin a specific Playwright version (optional)
  RESEARCHAGENT_CACHE_MOUNTS      1/0: build cache mounts (default: 0/off; opt-in 1, podman >= 4.4)
  RESEARCHAGENT_DIRECTIVE         directive text (optional; --directive flags override)
  RESEARCHAGENT_DIRECTIVE_ATTEMPTS  goal-mode attempts (default: 5)
  RESEARCHAGENT_DIRECTIVE_TIMEOUT   per-attempt timeout seconds (default: 7200; 0 = none)
  RESEARCHAGENT_CONTEXT_LIMIT   context-exceeded errors per attempt before host stops it
                      and restarts fresh (default: 10; 0 = off)
  RESEARCHAGENT_CONTEXT_COOLDOWN  seconds to wait after a context-guard stop (default: 120)
  RESEARCHAGENT_MODEL     preferred model (default: lmstudio-nimo/qwen/qwen4-35b-a3b;
                          an explicit --model wins; empty disables the preference)

Examples:
  ./researchagent-podman.sh
  ./researchagent-podman.sh --rebuild
  ./researchagent-podman.sh --shell
  ./researchagent-podman.sh -- --model anthropic/claude-sonnet-4-5
  ./researchagent-podman.sh --directive "run the static analysis and update PROGRESS.md"
  ./researchagent-podman.sh --directive-file task.txt -- --model anthropic/claude-sonnet-4-5
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help)   usage; exit 0 ;;
    --rebuild)   REBUILD=1; shift ;;
    --build-only) BUILD_ONLY=1; shift ;;
    --shell)     RUN_SHELL=1; shift ;;
    --directive-interactive) DIRECTIVE_INTERACTIVE=1; shift ;;
    --directive-attempts)
      [ "$#" -ge 2 ] || die "--directive-attempts needs an argument"
      DIRECTIVE_ATTEMPTS="$2"; shift 2 ;;
    --directive-attempts=*) DIRECTIVE_ATTEMPTS="${1#--directive-attempts=}"; shift ;;
    --directive-timeout)
      [ "$#" -ge 2 ] || die "--directive-timeout needs an argument"
      DIRECTIVE_TIMEOUT="$2"; shift 2 ;;
    --directive-timeout=*) DIRECTIVE_TIMEOUT="${1#--directive-timeout=}"; shift ;;
    --directive-context-limit)
      [ "$#" -ge 2 ] || die "--directive-context-limit needs an argument"
      CONTEXT_LIMIT="$2"; shift 2 ;;
    --directive-context-limit=*) CONTEXT_LIMIT="${1#--directive-context-limit=}"; shift ;;
    --directive)
      [ "$#" -ge 2 ] || die "--directive needs an argument"
      if [ -n "$DIRECTIVE" ]; then DIRECTIVE="$DIRECTIVE
$2"; else DIRECTIVE="$2"; fi
      shift 2 ;;
    --directive=*) DIRECTIVE="${1#--directive=}"; shift ;;
    --directive-file)
      [ "$#" -ge 2 ] || die "--directive-file needs an argument"
      [ -f "$2" ] || die "directive file not found: $2"
      DIRECTIVE="$(cat "$2")"
      shift 2 ;;
    --directive-file=*)
      [ -f "${1#--directive-file=}" ] || die "directive file not found: ${1#--directive-file=}"
      DIRECTIVE="$(cat "${1#--directive-file=}")"
      shift ;;
    --)          shift; OPENCODE_ARGS+=("$@"); break ;;
    -*)          die "unknown option: $1 (try --help)" ;;
    *)           OPENCODE_ARGS+=("$1"); shift ;;
  esac
done

case "$DIRECTIVE_ATTEMPTS" in
  ''|*[!0-9]*) die "--directive-attempts must be a positive integer (got: $DIRECTIVE_ATTEMPTS)" ;;
esac
[ "$DIRECTIVE_ATTEMPTS" -ge 1 ] || die "--directive-attempts must be >= 1"

case "$DIRECTIVE_TIMEOUT" in
  ''|*[!0-9]*) die "--directive-timeout must be a non-negative integer (got: $DIRECTIVE_TIMEOUT)" ;;
esac

case "$CONTEXT_LIMIT" in
  ''|*[!0-9]*) die "--directive-context-limit must be a non-negative integer (got: $CONTEXT_LIMIT)" ;;
esac
case "$CONTEXT_COOLDOWN" in
  ''|*[!0-9]*) die "RESEARCHAGENT_CONTEXT_COOLDOWN must be a non-negative integer (got: $CONTEXT_COOLDOWN)" ;;
esac

# Preferred model (see header): injected only when the caller picked no model themselves.
MODEL="${RESEARCHAGENT_MODEL-lmstudio-nimo/qwen/qwen4-35b-a3b}"
USER_MODEL=0
NIMO_ARG=0
for _a in "${OPENCODE_ARGS[@]:-}"; do
  case "$_a" in
    --model|--model=*|-m) USER_MODEL=1 ;;
  esac
  case "$_a" in
    *nimo*) NIMO_ARG=1 ;;
  esac
done
unset _a
OPENCODE_MODEL_ARGS=()
EFFECTIVE_MODEL="opencode-configured-default"
if [ "$USER_MODEL" -eq 0 ] && [ -n "$MODEL" ]; then
  OPENCODE_MODEL_ARGS=(--model "$MODEL")
  EFFECTIVE_MODEL="$MODEL"
fi
NEED_NIMO=0
case "$EFFECTIVE_MODEL" in *nimo*) NEED_NIMO=1 ;; esac
if [ "$NIMO_ARG" -eq 1 ]; then NEED_NIMO=1; fi

command -v podman >/dev/null 2>&1 || die \
  "podman not found. Install it first (https://podman.io/docs/installation)."

[ -d "$REPO_DIR" ] && [ -f "$REPO_DIR/researchagent-podman.sh" ] || die "cannot resolve repository root (script dir: $REPO_DIR); run this script from its checkout."

# RUN --mount=type=cache needs podman/buildah >= 4.4; fall back to plain layer caching.
case "${RESEARCHAGENT_CACHE_MOUNTS:-0}" in
  1|yes|true|on) CACHE_MOUNTS=1 ;;
  *)             CACHE_MOUNTS=0 ;;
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
cleanup() {
  if [ -n "${DIRECTIVE_CONTAINER:-}" ]; then
    podman stop --time 5 "$DIRECTIVE_CONTAINER" >/dev/null 2>&1 || true
  fi
  rm -rf "$CTX"; rm -f "${_RA_SNAPSHOT:-}"; rm -f "${DIRECTIVE_TMP:-}"
}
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

# System toolchain + linters/checkers.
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

# Browser tooling for render/formatting checks of generated HTML: Playwright (Python) with its
# bundled Chromium, plus the baked-in researchagent-check-html checker (COPYed from the build
# context written by researchagent-podman.sh). Browsers live in /ms-playwright for all users.
USER root
ARG PLAYWRIGHT_VERSION=""
ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright
RUN if [ -n "${PLAYWRIGHT_VERSION}" ]; then \
      pip install --break-system-packages "playwright==${PLAYWRIGHT_VERSION}"; \
    else \
      pip install --break-system-packages playwright; \
    fi \
 && python3 -m playwright install --with-deps chromium
COPY researchagent-check-html /usr/local/bin/researchagent-check-html
COPY researchagent-check-liquid /usr/local/bin/researchagent-check-liquid
RUN chmod +x /usr/local/bin/researchagent-check-html /usr/local/bin/researchagent-check-liquid \
 && researchagent-check-html --help >/dev/null \
 && researchagent-check-liquid --help >/dev/null \
 && python3 -c "from playwright.sync_api import sync_playwright; print('playwright import OK')"
USER dev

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

cat > "$CTX/researchagent-check-html" <<'CHECKER'
#!/usr/bin/env python3
"""Render-check HTML files in headless Chromium (Playwright).

Usage: researchagent-check-html [--widths 375,1600] [--screenshot-dir DIR] FILE...
Per file and viewport width: console/page errors, duplicate ids, unresolved in-page
anchors, horizontal overflow with the worst offending elements, table cells wrapping
more than 2 lines outside a scroll wrapper (failure) or inside one (warning), broken
local links, a missing depth-correct ancestor-index back-link on below-root pages, and
fixed detail/help bars occluded by sidebars or other chrome (hit-tested with bars shown),
back-links occluded at their center point by sidebars/toggles/headers,
and overlapping circles in any SVG bubble plot or Chart.js bubble chart (continuous-axis
scatter plots exempt), figures without captions, interactive figures without an N/A
empty-state, missing hover payloads, and vertically-scrolling table wrappers. Prints a
per-page census (svg/canvas/table/figure counts + theme variables) for reviewer diffing,
and (depth>=2 pages) theme mismatch vs the back-linked main page (bg/fg/body font/size).
Exit 1 on any failure.
"""
import argparse, posixpath, re, sys
from urllib.parse import unquote
from pathlib import Path
from playwright.sync_api import sync_playwright

parser = argparse.ArgumentParser(description="Render-check HTML files for formatting issues.")
parser.add_argument("files", nargs="+")
parser.add_argument("--widths", default="375,1600")
parser.add_argument("--screenshot-dir", default="")
args = parser.parse_args()
widths = [int(w) for w in args.widths.split(",") if w.strip()]
failures = 0

with sync_playwright() as pw:
    browser = pw.chromium.launch()
    for fp in args.files:
        path = Path(fp).resolve()
        errors = []
        for w in widths:
            page = browser.new_page(viewport={"width": w, "height": 1000})
            page.on("console", lambda m: errors.append(f"console.{m.type}: {m.text}") if m.type == "error" else None)
            page.on("pageerror", lambda e: errors.append(f"pageerror: {e}"))
            page.goto(path.as_uri())
            page.wait_for_timeout(300)
            res = page.evaluate("""() => {
              const ids = [...document.querySelectorAll('[id]')].map(e => e.id);
              const dupes = ids.filter((v, i) => ids.indexOf(v) !== i);
              const idset = new Set(ids);
              const badAnchors = [...document.querySelectorAll('a[href^="#"]')]
                .map(x => x.getAttribute('href')).filter(h => h.length > 1 && !idset.has(h.slice(1)));
              const vw = document.documentElement.clientWidth;
              const offenders = [...document.querySelectorAll('body *')].filter(el => !el.closest('.tablewrap') && !el.closest('pre'))
                .map(el => { const r = el.getBoundingClientRect();
                             const cn = (el.className && el.className.baseVal !== undefined) ? '' : '.' + String(el.className).split(' ')[0];
                             return {r, tag: el.tagName.toLowerCase() + cn}; })
                .filter(o => o.r.right > vw + 1 && o.r.width > 0)
                .sort((x, y) => y.r.right - x.r.right).slice(0, 5)
                .map(o => o.tag + ' (+' + Math.round(o.r.right - vw) + 'px)');
              const overflow = document.documentElement.scrollWidth > vw + 1;
              document.querySelectorAll('section.panel, .panel').forEach(p => { p.style.display = 'block'; });
              // Own-text line census: count line boxes each cell's OWN text
              // flows occupy (per text node, distinct y bands), NOT the row
              // height -- row height inflates every short cell in a tall row.
              const ownLines = el => {
                let mx = 0;
                const w = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
                let n;
                while ((n = w.nextNode())) {
                  if (!n.nodeValue || !n.nodeValue.trim()) continue;
                  const rg = document.createRange();
                  rg.selectNodeContents(n);
                  const ys = new Set();
                  for (const rc of rg.getClientRects())
                    if (rc.height || rc.width) ys.add(Math.round(rc.top));
                  mx = Math.max(mx, ys.size);
                }
                return mx;
              };
              const cellInfo = [...document.querySelectorAll('td, th')]
                .map(el => ({lines: ownLines(el), tag: el.tagName.toLowerCase(),
                             txt: (el.textContent || '').trim().slice(0, 40),
                             wrapped: !!el.closest('.tablewrap')}))
                .filter(o => o.lines > 2)
                .sort((a, b) => b.lines - a.lines);
              const fmt = o => o.tag + ' ' + o.lines + ' lines: ' + o.txt;
              const tallCells = cellInfo.filter(o => !o.wrapped).slice(0, 5).map(fmt);
              const tallWrapped = cellInfo.filter(o => o.wrapped).slice(0, 5).map(fmt);
              const barSel = '[id*=detail i], [class*=detail i], [id*=help i], [class*=help i]';
              document.querySelectorAll(barSel).forEach(el => { el.hidden = false;
                if (getComputedStyle(el).display === 'none') el.style.display = 'block'; });
              const overlaps = [];
              document.querySelectorAll(barSel).forEach(el => {
                const cs = getComputedStyle(el);
                if (!['fixed', 'sticky'].includes(cs.position)) return;
                const r = el.getBoundingClientRect();
                if (!r.width || !r.height) return;
                [0.05, 0.25, 0.5, 0.75, 0.95].forEach(fx => {
                  const x = r.x + r.width * fx, y = r.y + r.height / 2;
                  if (x < 0 || x >= innerWidth || y < 0 || y >= innerHeight) return;
                  const top = document.elementFromPoint(x, y);
                  if (!top || el.contains(top) || top === el) return;
                  if (top.getBoundingClientRect().width < 80) return;
                  if (['input', 'select', 'textarea', 'button'].includes(top.tagName.toLowerCase())) return;
                  overlaps.push((el.id || el.className) + ' occluded by ' +
                                top.tagName.toLowerCase() + '#' + (top.id || ''));
                });
              });
              const bubbleOverlaps = [];
              document.querySelectorAll('svg').forEach(svg => {
                const cs = [...svg.querySelectorAll('circle')].map(c => {
                  const bb = c.getBoundingClientRect();
                  return {x: bb.x + bb.width / 2, y: bb.y + bb.height / 2, r: Math.max(bb.width, bb.height) / 2};
                }).filter(c => c.r >= 2.5);
                outer: for (let i = 0; i < cs.length; i++) for (let j = i + 1; j < cs.length; j++) {
                  if (Math.hypot(cs[i].x - cs[j].x, cs[i].y - cs[j].y) < (cs[i].r + cs[j].r) * 0.98) {
                    bubbleOverlaps.push((svg.id || 'svg') + ' circles overlap'); break outer;
                  }
                }
              });
              if (window.Chart && Chart.getChart) {
                document.querySelectorAll('canvas').forEach(cv => {
                  let ch; try { ch = Chart.getChart(cv); } catch(e) { return; }
                  if (!ch || ch.config.type !== 'bubble') return;
                  const pts = [];
                  ch.data.datasets.forEach((ds, di) => {
                    const meta = ch.getDatasetMeta(di);
                    (meta.data || []).forEach((pt, i) => { pts.push({x: pt.x, y: pt.y, r: (ds.data[i] || {}).r || 3}); });
                  });
                  for (let i = 0; i < pts.length; i++) for (let j = i + 1; j < pts.length; j++) {
                    if (Math.hypot(pts[i].x - pts[j].x, pts[i].y - pts[j].y) < (pts[i].r + pts[j].r) * 0.98) {
                      bubbleOverlaps.push((cv.id || 'canvas') + ' bubbles overlap'); return;
                    }
                  }
                });
              }
              const census = {svg: document.querySelectorAll('svg').length,
                canvas: document.querySelectorAll('canvas').length,
                tables: document.querySelectorAll('table').length,
                figures: document.querySelectorAll('figure').length};
              const figNoCap = [...document.querySelectorAll('figure')]
                .filter(f => !f.querySelector('figcaption'))
                .map(f => f.querySelector('svg')?.id || f.querySelector('canvas')?.id || 'figure');
              const naMissing = [];
              document.querySelectorAll('figure').forEach(f => {
                if (!f.querySelector('button, input, select, [tabindex]')) return;
                const hasNA = [...f.querySelectorAll('*')].some(e => ((e.textContent || '').trim().startsWith('N/A')));
                if (!hasNA) naMissing.push(f.querySelector('svg')?.id || f.querySelector('canvas')?.id || 'figure');
              });
              const tablesV = [...document.querySelectorAll('.tablewrap')]
                .filter(w => { const cs = getComputedStyle(w);
                  return cs.maxHeight !== 'none' && ['auto', 'scroll'].includes(cs.overflowY); })
                .map(w => w.className);
              let hoverOk = true;
              const hoverItem = document.querySelector('[data-detail-title], .ig-dot, .ig-focus');
              if (hoverItem) {
                hoverItem.dispatchEvent(new MouseEvent('mouseenter', {bubbles: true}));
                hoverOk = [...document.querySelectorAll('[id*=detail i]')].some(el => {
                  const r = el.getBoundingClientRect();
                  return r.height > 0 && getComputedStyle(el).display !== 'none' && (el.textContent || '').trim().length > 40;
                });
              }
              const rootStyle = getComputedStyle(document.documentElement);
              const theme = {bg: rootStyle.getPropertyValue('--bg').trim(), fg: rootStyle.getPropertyValue('--fg').trim(),
                font: getComputedStyle(document.body).fontFamily.slice(0, 40), size: getComputedStyle(document.body).fontSize};
              const hrefs = [...document.querySelectorAll('a[href]')].map(a => a.getAttribute('href'));
              let backlinkHit = null;
              {
                const cands = [...document.querySelectorAll('a[href]')].filter(a => {
                  const raw = (a.getAttribute('href') || '').split('#')[0].split('?')[0];
                  if (!raw.endsWith('index.html')) return false;
                  try { return new URL(a.href).pathname !== location.pathname; } catch(e) { return false; }
                });
                const pref = cands.find(a => /back|repository|main report/i.test(a.textContent || '')) || cands[0];
                if (pref) {
                  pref.scrollIntoView({block: 'center', behavior: 'instant'});
                  const r = pref.getBoundingClientRect();
                  const top = document.elementFromPoint(r.x + r.width / 2, r.y + r.height / 2);
                  backlinkHit = {href: pref.getAttribute('href'),
                    hit: !!(top && (top === pref || pref.contains(top) || top.contains(pref))),
                    occluder: top ? top.tagName.toLowerCase() + '#' + (top.id || '') : 'none'};
                }
              }
              return {dupes: [...new Set(dupes)], badAnchors: [...new Set(badAnchors)],
                      overflow, offenders, tallCells, tallWrapped, overlaps, hrefs, bubbleOverlaps, census, figNoCap, naMissing, tablesV, hoverOk, theme, backlinkHit};
            }""")
            msgs = []
            if res["dupes"]: msgs.append(f"duplicate ids: {res['dupes'][:5]}")
            if res["badAnchors"]: msgs.append(f"unresolved anchors: {res['badAnchors'][:5]}")
            if res["overflow"]: msgs.append(f"horizontal overflow (offenders: {res['offenders']})")
            if res["tallCells"]: msgs.append(f"table cells wrapping >2 lines outside a scroll wrapper (widen column or make scrollable with frozen header): {res['tallCells']}")
            if res.get("overlaps"): msgs.append(f"fixed bar occluded by sidebar/chrome (overlap): {sorted(set(res['overlaps']))[:3]}")
            if res.get("bubbleOverlaps"): msgs.append(f"overlapping bubbles (jiggle/de-overlap deterministically): {sorted(set(res['bubbleOverlaps']))[:3]}")
            bh = res.get("backlinkHit")
            if bh and not bh.get("hit"): msgs.append(f"back-link occluded at its center point (by {bh.get('occluder')}; href={bh.get('href')})")
            if res.get("figNoCap"): msgs.append(f"figure(s) without figcaption: {sorted(set(res['figNoCap']))[:3]}")
            if res.get("naMissing"): msgs.append(f"interactive figure(s) without N/A empty-state: {sorted(set(res['naMissing']))[:3]}")
            if res.get("tablesV"): msgs.append(f"table wrapper scrolls vertically (max-height + overflow-y; horizontal-only + page-frozen headers required): {sorted(set(res['tablesV']))[:3]}")
            if res.get("hoverOk") is False: msgs.append("hover payload missing: mouseenter on first interactive item did not populate any detail bar")
            given = Path(fp)
            if given.is_absolute():
                try: rel = given.relative_to(Path.cwd())
                except ValueError: rel = None
            else:
                rel = given
            if rel is not None and len(rel.parts) >= 2:
                base = posixpath.dirname(str(rel)); backlink_ok = False
                for href in res.get("hrefs", []):
                    if href.startswith(("#", "http://", "https://", "//", "mailto:", "data:", "javascript:")): continue
                    target = unquote(href.split("#")[0].split("?")[0])
                    if not target: continue
                    joined = posixpath.normpath(posixpath.join(base, target)) if base else posixpath.normpath(target)
                    if posixpath.basename(joined) == "index.html" and not (rel.name == "index.html" and joined == str(rel)): backlink_ok = True; break
                if not backlink_ok: msgs.append("missing back-link to an ancestor index.html (required at this depth)")
                if len(rel.parts) >= 3 and res.get("theme"):
                    th = res["theme"]; tgt = None
                    for href in res.get("hrefs", []):
                        if href.startswith(("#", "http://", "https://", "//", "mailto:", "data:", "javascript:")): continue
                        t2 = unquote(href.split("#")[0].split("?")[0])
                        if not t2: continue
                        joined = posixpath.normpath(posixpath.join(base, t2)) if base else posixpath.normpath(t2)
                        if posixpath.basename(joined) == "index.html" and joined != str(rel):
                            tgt = Path.cwd() / joined; break
                    if tgt is not None and tgt.exists():
                        ttxt = tgt.read_text(errors="ignore")
                        def rootvar(name):
                            m = re.search(r":root\s*\{[^}]*" + re.escape(name) + r"\s*:\s*([^;]+);", ttxt, re.S)
                            return m.group(1).strip().lower() if m else ""
                        def normc(v):
                            v = v.strip().lower()
                            return "#" + "".join(c * 2 for c in v[1:]) if re.fullmatch(r"#[0-9a-f]{3}", v) else v
                        def firstfont(v):
                            v = v.strip().strip('"').strip("'")
                            return v.split(",")[0].strip().strip('"').strip("'").split()[0].lower() if v else ""
                        mism = []
                        tbg = rootvar("--bg")
                        if tbg and th.get("bg") and normc(tbg) != normc(th["bg"]): mism.append(f"bg {th['bg']}!=main {tbg}")
                        tfg = rootvar("--fg") or rootvar("--ink")
                        if tfg and th.get("fg") and normc(tfg) != normc(th["fg"]): mism.append(f"fg {th['fg']}!=main {tfg}")
                        bm = re.search(r"body\s*\{[^}]*font-size\s*:\s*([\d.]+)px", ttxt)
                        if bm and th.get("size") and float(bm.group(1)) != float(th["size"].replace("px", "")): mism.append(f"size {th['size']}!=main {bm.group(1)}px")
                        fm = re.search(r"body\s*\{[^}]*font-family\s*:\s*([^;]+);", ttxt)
                        if fm and th.get("font") and firstfont(fm.group(1)) != firstfont(th["font"]): mism.append(f"font {firstfont(th['font'])}!=main {firstfont(fm.group(1))}")
                        if mism: msgs.append(f"theme mismatch vs main {tgt.name}: " + ", ".join(mism))
            if res.get("tallWrapped"): print(f"WARN {fp} @{w}px: table cells wrapping >2 lines inside scroll wrappers (widen columns where possible, otherwise keep scrollable with frozen/floating header): {res['tallWrapped']}")
            if args.screenshot_dir:
                Path(args.screenshot_dir).mkdir(parents=True, exist_ok=True)
                page.screenshot(path=str(Path(args.screenshot_dir) / f"{path.stem}-{w}.png"), full_page=True)
            page.close()
            if msgs:
                failures += 1
                print(f"FAIL {fp} @{w}px: " + "; ".join(msgs))
        for e in errors:
            failures += 1
            print(f"FAIL {fp}: {e}")
        broken = []
        for m in re.finditer(r'(?:href|src)="([^"]+)"', path.read_text(errors="ignore")):
            href = m.group(1).strip()
            if not href or href.startswith(("#", "http://", "https://", "//", "mailto:", "data:", "javascript:", "tel:")):
                continue
            target = unquote(href.split("#")[0].split("?")[0])
            if not target:
                continue
            cand = path.parent / target
            if not cand.exists() and not (cand / "index.html").exists():
                broken.append(href)
        if broken:
            failures += 1
            print(f"FAIL {fp}: broken local links: {sorted(set(broken))[:5]}")
        c = res.get("census", {}); th = res.get("theme", {})
        print(f"CENSUS {fp}: svg={c.get('svg')} canvas={c.get('canvas')} tables={c.get('tables')} figures={c.get('figures')} theme bg={th.get('bg')} fg={th.get('fg')} font={th.get('font')} size={th.get('size')}")
        if not errors:
            print(f"checked {fp}")
    browser.close()
sys.exit(1 if failures else 0)
CHECKER

cat > "$CTX/researchagent-check-liquid" <<'LIQUID'
#!/usr/bin/env python3
"""Scan tracked Markdown for Jekyll/Liquid build breakers (GitHub Pages).

Usage: researchagent-check-liquid [FILE...]   (default: git ls-files '*.md' in cwd)
Fails per file on: malformed literal token {%%}; unbalanced raw/endraw tag counts;
or Liquid sequences ({% or {{) outside a raw block. Exit 1 on any failure.
"""
import argparse, re, subprocess, sys
from pathlib import Path

parser = argparse.ArgumentParser(description="Scan Markdown for Jekyll/Liquid build breakers.")
parser.add_argument("files", nargs="*", help="files to scan (default: git ls-files '*.md')")
args = parser.parse_args()
files = args.files or subprocess.check_output(
    ["git", "ls-files", "*.md"], text=True).splitlines()
failures = 0
for fp in files:
    path = Path(fp)
    if not path.exists():
        continue
    s = path.read_text(errors="ignore")
    msgs = []
    if "{%%}" in s:
        msgs.append("malformed literal token {%%} (breaks the Jekyll build)")
    opens = len(re.findall(r"{%\s*raw\s*%}", s))
    closes = len(re.findall(r"{%\s*endraw\s*%}", s))
    if opens != closes:
        msgs.append(f"unbalanced raw/endraw ({opens} raw vs {closes} endraw)")
    stripped = re.sub(r"{%\s*raw\s*%}.*?{%\s*endraw\s*%}", "", s, flags=re.S)
    if "{%" in stripped or "{{" in stripped:
        msgs.append("Liquid sequence outside a raw block")
    if msgs:
        failures += 1
        print(f"FAIL {fp}: " + "; ".join(msgs))
    else:
        print(f"ok {fp}")
sys.exit(1 if failures else 0)
LIQUID

# Image layer cache is reused on normal launches (fast relaunch); --rebuild forces --no-cache.
# Package download caches stay off by default (see CACHE_MOUNTS above).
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
  --build-arg "PLAYWRIGHT_VERSION=${PLAYWRIGHT_VERSION}" \
  -t "$IMAGE" "$CTX"

# Disk-space hygiene: drop dangling (untagged intermediate) images from this build. The
# builder/layer cache is RETAINED so relaunch reuses the built image; package download
# caches (mounts) stay off by default above. Tagged image is kept; best-effort.
podman image prune -f >/dev/null 2>&1 || true
note "Dangling images pruned (image layer cache retained for fast relaunch)."

if [ "$BUILD_ONLY" -eq 1 ]; then
  note "Built ${IMAGE}. Not starting a container (--build-only)."
  exit 0
fi

# ---------------------------------------------------------------------------
# Run
# ---------------------------------------------------------------------------
# Directive mode: record the directive in PROGRESS.md on the host first (the file is
# bind-mounted at /content/PROGRESS.md, so the container agent reads/writes the same file).
record_directive() {
  local progress="$REPO_DIR/PROGRESS.md" branch
  [ ! -d "$progress" ] || die "PROGRESS.md is a directory; cannot record directive"
    branch="$(git -C "$REPO_DIR" rev-parse --abbrev-ref HEAD 2>/dev/null || printf 'none')"
  if [ -f "$progress" ]; then
    RECORDED_AT_LINE="$(wc -l < "$progress" | tr -d ' ')"
  else
    RECORDED_AT_LINE=0
  fi
  DIRECTIVE_TMP="$(mktemp "${TMPDIR:-/tmp}/researchagent-directive.XXXXXX")"
  printf '%s\n' "$DIRECTIVE" > "$DIRECTIVE_TMP"
  {
    printf '\n## %s — directive\n\n' "$(date '+%Y-%m-%d %H:%M %Z')"
    printf -- '- Source: researchagent-podman.sh --directive (host %s@%s, branch %s, image %s, model %s)\n' "$(id -un)" "$(hostname)" "$branch" "$IMAGE" "$EFFECTIVE_MODEL"
    printf -- '- Status: pending — goal mode (max %s attempts). The container agent appends timestamped progress and finishes with a "- Status: COMPLETE" or "- Status: BLOCKED" entry below (append only).\n' "$DIRECTIVE_ATTEMPTS"
    printf -- '- Constraints: do not push to GitHub or any remote and do not merge branches for publication; leave changes uncommitted in the working tree for an external reviewer to inspect and push.\n\n'
    printf 'Directive:\n'
    sed 's/^/> /' "$DIRECTIVE_TMP"
    printf '\n'
  } >> "$progress"
  note "Directive recorded in PROGRESS.md"
}

if [ -n "$DIRECTIVE" ]; then
  record_directive
elif [ "$DIRECTIVE_INTERACTIVE" -eq 1 ]; then
  note "warning: --directive-interactive without --directive; opening the TUI as usual."
fi

# Stage a copy of the host OpenCode config (see header): whitelist-copy config files + auth +
# extension dirs into $CTX/ocfg (0700 temp dir, removed by the cleanup trap). Sessions/cache
# are NOT copied or mounted — the container starts with a fresh, ephemeral session store.
OPENCODE_CFG_STAGE="$CTX/ocfg"
mkdir -p "$OPENCODE_CFG_STAGE"
for _f in opencode.json opencode.jsonc cli.json auth.json; do
  if [ -f "$HOME/.config/opencode/$_f" ]; then cp -a "$HOME/.config/opencode/$_f" "$OPENCODE_CFG_STAGE/"; fi
done
for _d in plugins skills commands agents themes; do
  if [ -d "$HOME/.config/opencode/$_d" ]; then cp -a "$HOME/.config/opencode/$_d" "$OPENCODE_CFG_STAGE/"; fi
done
unset _f _d

RUN_ARGS=(
  --rm -it
  --hostname researchagent
  --security-opt label=disable
  -v "$REPO_DIR:/content"
  -w /content
  -v "$OPENCODE_CFG_STAGE:/home/dev/.config/opencode"
  -e "TERM=${TERM:-xterm-256color}"
  -e "COLORTERM=${COLORTERM:-truecolor}"
)

# (service.json needs no masking anymore: it is simply never copied into the staging dir.)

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

if [ -n "$DIRECTIVE" ]; then
  RUN_ARGS+=(-e "RESEARCHAGENT_DIRECTIVE=$DIRECTIVE")
fi

if [ "$NEED_NIMO" -eq 1 ]; then
  _nimo_ip="$(getent hosts nimo 2>/dev/null | awk 'NR==1{print $1}' || true)"
  if [ -n "$_nimo_ip" ]; then
    RUN_ARGS+=(--add-host "nimo:$_nimo_ip")
    note "nimo host: $_nimo_ip (added to container hosts)"
  else
    note "warning: could not resolve 'nimo' on the host; container DNS must resolve it for the preferred model."
  fi
  unset _nimo_ip
fi

# Optional GPU passthrough (uncomment if the host has the drivers/device nodes):
#   RUN_ARGS+=(--device /dev/dri)                     # Intel/AMD render nodes
#   RUN_ARGS+=(--device nvidia.com/gpu=all)           # CDI-configured NVIDIA

if [ "$RUN_SHELL" -eq 1 ]; then
  note "Starting bash in ${IMAGE} (repository at /content)."
  podman run "${RUN_ARGS[@]}" "$IMAGE" /bin/bash
  exit 0
fi

if [ "$USER_MODEL" -eq 0 ] && [ -n "$MODEL" ]; then
  note "Model: $MODEL (preferred; override with -- --model <provider/model>)"
fi

if [ -n "$DIRECTIVE" ] && [ "$DIRECTIVE_INTERACTIVE" -eq 0 ]; then
  # Goal mode: pursue the directive to verified completion. Each attempt is instructed to
  # persist through obstacles and stop early only for an absolute blocker. PROGRESS.md is
  # the shared memory: after every attempt the host checks for the agent's terminal
  # "- Status: COMPLETE" / "- Status: BLOCKED" entry and, if absent, re-invokes with a
  # continuation prompt (fresh session, file-based state) up to DIRECTIVE_ATTEMPTS times.
  directive_status() {
    tail -n "+$((RECORDED_AT_LINE + 1))" "$REPO_DIR/PROGRESS.md" 2>/dev/null \
      | grep -E '^- Status: (COMPLETE|BLOCKED)' | tail -n 1 | sed 's/^- Status: //;s/\r$//'
  }
  attempt=1
  rc=0
  while :; do
    if [ "$attempt" -gt 1 ]; then
      PROMPT="GOAL NOT YET COMPLETE (attempt $attempt of $DIRECTIVE_ATTEMPTS): re-read PROGRESS.md in /content — the latest directive entry and the previous progress entries are your state; continue from there, do not restart from scratch. Pursue the goal to verified completion: when something fails or is ambiguous, investigate and try another approach instead of stopping at partial progress. Stop before completion only if absolutely necessary (human-only input, unobtainable credentials/access, or a destructive/irreversible action) and record what you tried. Context hygiene: if 'Context size has been exceeded' errors recur 10 times in one session, checkpoint state to PROGRESS.md at once and reduce context (tail/grep/head reads only, summarize long tool/checker output instead of ingesting it whole, delegate large audits to bounded subagents); if pressure persists, end the attempt without COMPLETE so the goal loop restarts fresh from PROGRESS.md — the host also stops an attempt after 10 such errors and restarts it with fresh, reduced context. Append timestamped progress entries (append only; never rewrite existing entries) and finish with exactly '- Status: COMPLETE' (goal verifiably done, with evidence) or '- Status: BLOCKED' (absolute blocker, with attempts made). Do not push to GitHub or any remote and do not merge branches for publication; leave all changes uncommitted in the working tree for an external reviewer to inspect and push. Rescan all subprojects and sections against their README tasks/deliverables on this run — do not assume previously filled sections are current; verify each section is filled in and up to date (or honestly marked not checked/gap in PROGRESS.md) before declaring COMPLETE — after an adversarial doubleagent pass (spawn the doubleagent subagent to question every factual claim, re-verify against primary sources, hunt outdated versions/dates/links, challenge duplication, verify every README's descriptions match actual content (project-table Focus/Boundaries, cross-project-map homes, backlog statuses, subproject task/scope — flag overstated scope, stale status, misplaced ownership, dead relative links), scan every shipped page for unescaped generator temp code (placeholder tokens, %s/%d format remnants, {{ }}/{% %} template syntax outside legitimate CSS/JS, __TOKEN__/TODO/FIXME/PLACEHOLDER markers, unconverted evidence-tag markers, leaked/unescaped injected JavaScript (raw script IIFE text outside <script> blocks, unbalanced script open/close tags; run check_leaked_js.py until exit 0, bare URLs in visible text must be linked (census text nodes outside anchors on every main; fix at generators via reader_controls.linkify)), and confirm tidy camera-ready order (including table cells wrapping more than 2 lines: widen columns where possible, otherwise horizontally scrollable with header rows frozen on page scroll (never vertically scrolling tables); verify every [not-checked]/gap cell is intentional rather than a leftover placeholder, every mentioned file/path such as notes/*.html is a working relative link at the correct directory depth, every subpage/mirror uses the same theme (light/dark mode, palette, typography) as its main report page, and every subpage/mirror back-links to its main report page at its own depth, every subproject main page back-links to the repository root index, and fixed bars/sidebars pass overlap hit-tests with detail bars shown;  Academy acronyms (CUDA, ROCm, XDNA, NCCL/RCCL, NVLink, RDMA, GEMM, MoE, KV, peers) link first mentions to the best researchagent page at correct depth where one exists, top-level outlines carry direct links (root index: each subproject entry links directly to its published page; each subproject main outline entry links directly to its section anchor, present as real hrefs in the shipped HTML — not JS-only generated),  begin from the checker census (every figure/table/chart/bar enumerated per page) and disposition each enumerated item — sampling never passes an enumerable class; confirm chart items carry rich mouseover payloads and shared-cell items are deterministically de-overlapped,  every tracked topic/source carries at least 3 findings (per-topic finding-count census; 0-2 finding topics are mined, widened, removed with reason, or honestly recorded as gaps), every figure audited for errors (zero broken images, well-formed/renderable SVGs incl. embedded data-URI SVGs, initialized canvas charts, zero console/page/request errors on mains), every code snippet carries a visible label immediately before it (snippet/label census), every mermaid block parses with zero errors, every code snippet carries a visible label immediately before it (snippet/label census), every section/chapter ends with a takeaways box of 3-5 bullets (section/box census), reader theme switchers (Light/Dark/Auto) present and persisted with sidebar-only layout (no tabs mode or layout toggle anywhere; stored layout preferences ignored and forced to sidebar), text contrast verified in BOTH light and dark themes on every main (computed fg/bg contrast for text elements, flag ratio below 2:1, gradients by stop colors — a body-background-only probe does not pass); scan tracked Markdown for Jekyll/Liquid build breakers (per-file raw/endraw balance, no malformed percent-brace tokens), front-matter audit (any front-matter file fully Liquid-checked), and strict-scan published HTML mains/mirrors for Liquid sequences — fix hits at generators or disposition in writing as static no-front-matter files Jekyll copies verbatim and fix before COMPLETE; run a concurrent-write duplicate audit over every file touched in the run — duplicated injected controls/snippets/CSS, sections/rows/captions/TOC/catalog/chart items, stray near-duplicate files, diverging dated-vs-index copies, duplicated adjacent blocks, and interleaved hunks from overlapping or interrupted writers (host and container, parallel agents, repeated attempts): enumerate all touched files (git status/diff, index-vs-dated diffs, per-page control/id counts), remove duplicates via generators, regenerate idempotently, and record the census method if none found); fix its findings or record gaps honestly — do not grade your own work). Directive: $DIRECTIVE"
    else
      PROMPT="GOAL: read the latest directive entry in PROGRESS.md in /content and pursue it to verified completion — treat the directive as a persistent goal, not a one-shot request. Work autonomously through errors, ambiguity, and partial progress: investigate, try alternatives, and keep going instead of handing back early. Only stop before completion if absolutely necessary (human-only input, unobtainable credentials/access, or a destructive/irreversible action) and record exactly what you tried. Context hygiene: if 'Context size has been exceeded' errors recur 10 times in one session, checkpoint state to PROGRESS.md at once and reduce context (tail/grep/head reads only, summarize long tool/checker output instead of ingesting it whole, delegate large audits to bounded subagents); if pressure persists, end the attempt without COMPLETE so the goal loop restarts fresh from PROGRESS.md — the host also stops an attempt after 10 such errors and restarts it with fresh, reduced context. Append timestamped progress entries to PROGRESS.md as you work (append only; never rewrite existing entries) and finish with a completion entry containing exactly '- Status: COMPLETE' (goal verifiably done, with evidence) or '- Status: BLOCKED' (absolute blocker, with attempts made). Do not push to GitHub or any remote and do not merge branches for publication; leave all changes uncommitted in the working tree for an external reviewer to inspect and push. Rescan all subprojects and sections against their README tasks/deliverables on this run — do not assume previously filled sections are current; verify each section is filled in and up to date (or honestly marked not checked/gap in PROGRESS.md) before declaring COMPLETE — after an adversarial doubleagent pass (spawn the doubleagent subagent to question every factual claim, re-verify against primary sources, hunt outdated versions/dates/links, challenge duplication, verify every README's descriptions match actual content (project-table Focus/Boundaries, cross-project-map homes, backlog statuses, subproject task/scope — flag overstated scope, stale status, misplaced ownership, dead relative links), scan every shipped page for unescaped generator temp code (placeholder tokens, %s/%d format remnants, {{ }}/{% %} template syntax outside legitimate CSS/JS, __TOKEN__/TODO/FIXME/PLACEHOLDER markers, unconverted evidence-tag markers, leaked/unescaped injected JavaScript (raw script IIFE text outside <script> blocks, unbalanced script open/close tags; run check_leaked_js.py until exit 0, bare URLs in visible text must be linked (census text nodes outside anchors on every main; fix at generators via reader_controls.linkify)), and confirm tidy camera-ready order (including table cells wrapping more than 2 lines: widen columns where possible, otherwise horizontally scrollable with header rows frozen on page scroll (never vertically scrolling tables); verify every [not-checked]/gap cell is intentional rather than a leftover placeholder, every mentioned file/path such as notes/*.html is a working relative link at the correct directory depth, every subpage/mirror uses the same theme (light/dark mode, palette, typography) as its main report page, and every subpage/mirror back-links to its main report page at its own depth, every subproject main page back-links to the repository root index, and fixed bars/sidebars pass overlap hit-tests with detail bars shown;  Academy acronyms (CUDA, ROCm, XDNA, NCCL/RCCL, NVLink, RDMA, GEMM, MoE, KV, peers) link first mentions to the best researchagent page at correct depth where one exists, top-level outlines carry direct links (root index: each subproject entry links directly to its published page; each subproject main outline entry links directly to its section anchor, present as real hrefs in the shipped HTML — not JS-only generated),  begin from the checker census (every figure/table/chart/bar enumerated per page) and disposition each enumerated item — sampling never passes an enumerable class; confirm chart items carry rich mouseover payloads and shared-cell items are deterministically de-overlapped,  every tracked topic/source carries at least 3 findings (per-topic finding-count census; 0-2 finding topics are mined, widened, removed with reason, or honestly recorded as gaps), every figure audited for errors (zero broken images, well-formed/renderable SVGs incl. embedded data-URI SVGs, initialized canvas charts, zero console/page/request errors on mains), every code snippet carries a visible label immediately before it (snippet/label census), every mermaid block parses with zero errors, every code snippet carries a visible label immediately before it (snippet/label census), every section/chapter ends with a takeaways box of 3-5 bullets (section/box census), reader theme switchers (Light/Dark/Auto) present and persisted with sidebar-only layout (no tabs mode or layout toggle anywhere; stored layout preferences ignored and forced to sidebar), text contrast verified in BOTH light and dark themes on every main (computed fg/bg contrast for text elements, flag ratio below 2:1, gradients by stop colors — a body-background-only probe does not pass); scan tracked Markdown for Jekyll/Liquid build breakers (per-file raw/endraw balance, no malformed percent-brace tokens), front-matter audit (any front-matter file fully Liquid-checked), and strict-scan published HTML mains/mirrors for Liquid sequences — fix hits at generators or disposition in writing as static no-front-matter files Jekyll copies verbatim and fix before COMPLETE; run a concurrent-write duplicate audit over every file touched in the run — duplicated injected controls/snippets/CSS, sections/rows/captions/TOC/catalog/chart items, stray near-duplicate files, diverging dated-vs-index copies, duplicated adjacent blocks, and interleaved hunks from overlapping or interrupted writers (host and container, parallel agents, repeated attempts): enumerate all touched files (git status/diff, index-vs-dated diffs, per-page control/id counts), remove duplicates via generators, regenerate idempotently, and record the census method if none found); fix its findings or record gaps honestly — do not grade your own work). Directive: $DIRECTIVE"
    fi
    note "Running directive via OpenCode in ${IMAGE} (goal mode, attempt ${attempt}/${DIRECTIVE_ATTEMPTS}; progress appended to PROGRESS.md)..."
    rc=0
    cname="researchagent-directive-$$-$attempt"
    DIRECTIVE_CONTAINER="$cname"
    podman run --name "$cname" "${RUN_ARGS[@]}" "$IMAGE" opencode run "${OPENCODE_MODEL_ARGS[@]}" "${OPENCODE_ARGS[@]}" "$PROMPT" &
    run_pid=$!
    timed_out=0
    ctx_overflow=0
    stop_attempt() {
      podman stop --time 10 "$cname" >/dev/null 2>&1 || true
      for _ in 1 2 3 4 5; do
        kill -0 "$run_pid" 2>/dev/null || break
        sleep 1
      done
      kill "$run_pid" 2>/dev/null || true
    }
    if [ "$DIRECTIVE_TIMEOUT" -gt 0 ] || [ "$CONTEXT_LIMIT" -gt 0 ]; then
      poll=15
      if [ "$DIRECTIVE_TIMEOUT" -gt 0 ] && [ "$DIRECTIVE_TIMEOUT" -lt "$poll" ]; then poll="$DIRECTIVE_TIMEOUT"; fi
      start_ts="$(date +%s)"
      while kill -0 "$run_pid" 2>/dev/null; do
        sleep "$poll"
        now_ts="$(date +%s)"
        if [ "$DIRECTIVE_TIMEOUT" -gt 0 ] && [ $((now_ts - start_ts)) -ge "$DIRECTIVE_TIMEOUT" ]; then
          timed_out=1
          note "timeout: attempt ${attempt}/${DIRECTIVE_ATTEMPTS} exceeded ${DIRECTIVE_TIMEOUT}s — stopping stuck container ${cname} (goal will restart)..."
          stop_attempt
          break
        fi
        if [ "$CONTEXT_LIMIT" -gt 0 ]; then
          ctx_count="$(podman logs "$cname" 2>/dev/null | grep -c "Context size has been exceeded" || true)"
          case "$ctx_count" in ''|*[!0-9]*) ctx_count=0 ;; esac
          if [ "$ctx_count" -ge "$CONTEXT_LIMIT" ]; then
            ctx_overflow=1
            note "context limit: attempt ${attempt}/${DIRECTIVE_ATTEMPTS} logged ${ctx_count} 'Context size has been exceeded' errors (>= ${CONTEXT_LIMIT}) — stopping container ${cname}; next attempt restarts fresh from PROGRESS.md with reduced context..."
            stop_attempt
            break
          fi
        fi
      done
    fi
    wait "$run_pid" || rc=$?
    DIRECTIVE_CONTAINER=""
    if [ "$timed_out" -eq 1 ]; then rc=124; elif [ "$ctx_overflow" -eq 1 ]; then rc=125; fi
    if [ "$ctx_overflow" -eq 1 ] && [ "$CONTEXT_COOLDOWN" -gt 0 ] && [ "$attempt" -lt "$DIRECTIVE_ATTEMPTS" ]; then
      note "context cooldown: waiting ${CONTEXT_COOLDOWN}s before next attempt to let the LLM server free memory..."
      sleep "$CONTEXT_COOLDOWN"
    fi
    status_now="$(directive_status || true)"
    case "$status_now" in
      COMPLETE)
        note "Goal complete (attempt ${attempt}/${DIRECTIVE_ATTEMPTS}); see PROGRESS.md."
        exit 0 ;;
      BLOCKED)
        note "Agent reports BLOCKED (attempt ${attempt}/${DIRECTIVE_ATTEMPTS}); blocker and attempts recorded in PROGRESS.md."
        exit 0 ;;
    esac
    if [ "$attempt" -ge "$DIRECTIVE_ATTEMPTS" ]; then
      note "warning: goal incomplete after ${DIRECTIVE_ATTEMPTS} attempt(s) (last exit: ${rc}); see PROGRESS.md."
      if [ "$rc" -ne 0 ]; then exit "$rc"; else exit 1; fi
    fi
    note "Goal not yet complete (attempt ${attempt} exited ${rc} without Status: COMPLETE/BLOCKED); continuing (attempt $((attempt + 1))/${DIRECTIVE_ATTEMPTS})..."
    attempt=$((attempt + 1))
  done
else
  note "Starting OpenCode V2 in ${IMAGE} (repository at /content)."
  podman run "${RUN_ARGS[@]}" "$IMAGE" opencode "${OPENCODE_MODEL_ARGS[@]}" "${OPENCODE_ARGS[@]}"
fi
