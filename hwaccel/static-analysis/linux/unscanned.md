# linux — NOT scanned / not covered (2026-12-09)

- CUDA/HIP/SYCL/Metal/OpenCL/Vulkan device compilation: not-run (no nvcc/hipcc/icx/metal toolchain, no GPU)
- Full-tree compilation of every source file: not-run (bounded samples only; see checks.md sample sizes)
- Tests/examples/benchmarks: excluded from gcc/node sampling (SKIP_DIR) to bound runtime; inventoried only
- clang-tidy / cppcheck / semgrep / CodeQL / shellcheck / go / miri / sanitizers: unavailable (not installed)
- Runtime/dynamic testing, fuzzing, hardware verification: out of scope for static analysis
- Secret-pattern hits: recorded but NOT manually verified (possible false positives; values redacted)
- linux rust/kernel (568 .rs): not-run — requires kernel build system + nightly; no Cargo.toml (Kbuild+bindgen)
- DRM/accel driver sources classified as DRIVER findings per README, not tensor-kernel findings

`no findings` is NOT claimed for anything above; distinguish no-findings vs not-checked vs failed vs timed-out vs unsupported vs excluded.

- NOTE: `git status` in the linux clone shows 14 modified files + untracked linux_bak/ dated 2026-12-06, i.e. PRE-EXISTING before this 2026-12-09 analysis run. This driver performed only read-only git/gcc/node operations and did not modify the clone; pre-existing dirt left untouched (not reverted, to avoid destroying user work).

- Python sampling: 0 files sampled for this project in this run (kernel-tree .py are build/tooling scripts; excluded to bound scope — recorded, not a clean bill).
