# thunderkittens — tool availability matrix (2026-12-09)

## Available and used

| Tool | Version | Used for |
|---|---|---|
| gcc | gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0 | inventory/grep/checks |
| g++ | g++ (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0 | inventory/grep/checks |
| cargo | cargo 1.93.1 (083ac5135 2025-12-15) | inventory/grep/checks |
| rustc | rustc 1.93.1 (01f6ddf75 2026-02-11) | inventory/grep/checks |
| node | v18.19.1 | inventory/grep/checks |
| python3 | Python 3.14.10 | inventory/grep/checks |
| git | git version 2.43.0 | inventory/grep/checks |

## NOT available (recorded, not faked)

| Tool | Status |
|---|---|
| clang-tidy | not installed |
| clang / clang-check / scan-build | not installed (no clang in PATH) |
| cppcheck | not installed |
| semgrep | not installed |
| codeql | not installed |
| shellcheck | not installed |
| go | not installed (no Go toolchain) |
| miri | not installed (rustup component absent) |
| cargo-clippy | clippy 0.1.93 (01f6ddf758 2026-02-11) |
| nvcc (CUDA) | not installed; no NVIDIA GPU/driver in this environment |
| hipcc (ROCm) | not installed; no AMD GPU in this environment |
| icx/dpcpp/icpx (SYCL) | not installed; no Intel GPU in this environment |
| sanitizers (ASAN/UBSAN/TSAN/MSAN/LSAN) builds | not run: requires full build + hardware for GPU targets; gcc built-in sanitizers untested here |
| GPU hardware compilation/execution | unsupported in this environment (no GPUs) |

Note: `cargo clippy --version` => clippy 0.1.93 (01f6ddf758 2026-02-11)
