# linux — checks run (2026-12-09)

- Pinned revision: `292ac9b693fa0ccb541abb54c60a8507507ce364` (`git rev-parse HEAD`)
- Tracked files: 97399
- License: COPYING: The Linux Kernel is provided under:

## Commands actually run (exit codes recorded in raw/, logs/)

| Check | Command | Sample size | Outcome |
|---|---|---|---|
| revision pin | `git -C /mnt/f/git-repos/linux rev-parse HEAD` | 1 | `292ac9b693fa` |
| file inventory | `git ls-files` | all 97399 | ran |
| secret pattern grep | `git grep -n -I -E '(password|passwd|api[_-]?key|secret|token)\s*[:=]...'` | capped 300 lines | 300 hits recorded, values REDACTED |
| symbol index grep | `git grep -l -E <12 kernel/accel patterns>` | 12 patterns | ran (see normalized/symbol-index.json) |
| gcc -fsyntax-only | `gcc -fsyntax-only -std=gnu11/gnu++17 -I<inc> <file>` (timeout 30s/file) | 6 sampled | outcomes: {'failed': 2, 'pass': 4} |
| gcc -fanalyzer | `gcc -fanalyzer -c -o /dev/null ...` (timeout 90s/file) | 4 (only files that passed syntax check) | ran on 4 |
| node --check | `node --check <file>` | 0 | not-run (no .js sampled / none present) |
| python compile() | in-memory `compile(src, path, 'exec')` | 0 | not-run |
| cargo check | `cargo check --offline --locked` (CARGO_TARGET_DIR outside clone) | nccl contrib/nccl4rust | not-run: no Cargo.toml in this project |

## NOT run (recorded honestly)

clang-tidy, cppcheck, semgrep, CodeQL, shellcheck, go tooling, miri, sanitizers,
nvcc/hipcc/icx (no CUDA/ROCm/SYCL toolchain or GPU in this environment),
full-tree compilation, tests/examples coverage bias noted in unscanned.md.

Tool versions: {"gcc": "gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0", "g++": "g++ (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0", "cargo": "cargo 1.93.1 (083ac5135 2025-12-15)", "rustc": "rustc 1.93.1 (01f6ddf75 2026-02-11)", "node": "v18.19.1", "python3": "Python 3.14.10", "git": "git version 2.43.0"}
