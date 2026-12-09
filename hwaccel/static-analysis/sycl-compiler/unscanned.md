# sycl-compiler — NOT scanned / not covered (2026-12-09)

- CUDA/HIP/SYCL/Metal/OpenCL/Vulkan device compilation: not-run (no nvcc/hipcc/icx/metal toolchain, no GPU)
- Full-tree compilation of every source file: not-run (bounded samples only; see checks.md sample sizes)
- Tests/examples/benchmarks: excluded from gcc/node sampling (SKIP_DIR) to bound runtime; inventoried only
- clang-tidy / cppcheck / semgrep / CodeQL / shellcheck / go / miri / sanitizers: unavailable (not installed)
- Runtime/dynamic testing, fuzzing, hardware verification: out of scope for static analysis
- Secret-pattern hits: recorded but NOT manually verified (possible false positives; values redacted)
- sycl-compiler is a massive LLVM fork (198k tracked files); sampling is a tiny fraction

`no findings` is NOT claimed for anything above; distinguish no-findings vs not-checked vs failed vs timed-out vs unsupported vs excluded.
