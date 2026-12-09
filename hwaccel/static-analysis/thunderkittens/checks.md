# thunderkittens — checks run (2026-12-09)

- Pinned revision: `67845f5fa48d05343dbbc1ba1403f11061f08d2d` (`git rev-parse HEAD`)
- Tracked files: 513
- License: LICENSE: MIT License

## Commands actually run (exit codes recorded in raw/, logs/)

| Check | Command | Sample size | Outcome |
|---|---|---|---|
| revision pin | `git -C /mnt/f/git-repos/thunderkittens rev-parse HEAD` | 1 | `67845f5fa48d` |
| file inventory | `git ls-files` | all 513 | ran |
| secret pattern grep | `git grep -n -I -E '(password|passwd|api[_-]?key|secret|token)\s*[:=]...'` | capped 300 lines | 31 hits recorded, values REDACTED |
| symbol index grep | `git grep -l -E <12 kernel/accel patterns>` | 12 patterns | ran (see normalized/symbol-index.json) |
| gcc -fsyntax-only | `gcc -fsyntax-only -std=gnu11/gnu++17 -I<inc> <file>` (timeout 30s/file) | 0 sampled | outcomes: n/a (no C/C++ sampleable files) |
| gcc -fanalyzer | `gcc -fanalyzer -c -o /dev/null ...` (timeout 90s/file) | 0 (only files that passed syntax check) | ran on 0 |
| node --check | `node --check <file>` | 0 | not-run (no .js sampled / none present) |
| python compile() | in-memory `compile(src, path, 'exec')` | 4 | ran |
| cargo check | `cargo check --offline --locked` (CARGO_TARGET_DIR outside clone) | nccl contrib/nccl4rust | not-run: no Cargo.toml in this project |

## NOT run (recorded honestly)

clang-tidy, cppcheck, semgrep, CodeQL, shellcheck, go tooling, miri, sanitizers,
nvcc/hipcc/icx (no CUDA/ROCm/SYCL toolchain or GPU in this environment),
full-tree compilation, tests/examples coverage bias noted in unscanned.md.

Tool versions: {"gcc": "gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0", "g++": "g++ (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0", "cargo": "cargo 1.93.1 (083ac5135 2025-12-15)", "rustc": "rustc 1.93.1 (01f6ddf75 2026-02-11)", "node": "v18.19.1", "python3": "Python 3.14.10", "git": "git version 2.43.0"}
