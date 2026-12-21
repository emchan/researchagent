# Bugs found during Vulkan flash-attention validation

**Date:** 2026-12-20 · **Scope:** bugs discovered while validating the ggml
flash-attention Vulkan path across three drivers (NVIDIA proprietary, Intel
ANV, RADV/ACO), following the RADV/ACO runbook order (CTS baseline → FA
kernel runs → recording). Full evidence and reports:

| driver | report |
|---|---|
| NVIDIA (RTX 3060, driver `595.448.448`) | `Vulkan-flash-nvidia.md` |
| Intel (Gen9.5 iGPU, ANV) | `vulkan-flash-intel.md` |
| AMD (Radeon 780M, RADV/ACO) | `radv-validation/runbook.md` (EXECUTED) |

Test cases / tooling: `validation/` (`repro-fa-hsk512.sh`,
`fa_spv_harness.c`, `cts-run-loop.sh`, `cts-chunked.sh`).

**Self-contained upstream repro cases** (one per reportable bug, each with
`run.sh`, expected output, and ready-to-paste filing text — verified on this
host2026-12-20): `validation/upstream-repro/`

**Pre-filing checks (2026-12-20):** software freshness verified against
upstream (CTS at HEAD; llama.cpp current —3 commits behind, none touching
the FA/Vulkan or test code; **Mesa 25.2.8 vs latest 26.3.2 and NVIDIA
595.112.07 vs 595.112.13/R620.85.02 are behind → re-test bugs1 and2–4 on
current Mesa/NVIDIA before filing**) and **duplicate search across
llama.cpp, VK-GL-CTS, Mesa GitLab, NVIDIA forums and global GitHub found no
duplicates** for any of the five (nearest relatives listed in
`validation/upstream-repro/README.md`).

| bug | directory | verified result |
|---|---|---|
| 1 (+5) ANV FA OOB / test nondeterminism | `01-anv-fa-oob/` | Intel1/4 FAIL vs NVIDIA4/4 (attribution mode) |
| 2 pipeline-creation crashes | `02-nvidia-pipeline-crash/` | NVIDIA SIGSEGV+SIGFPE · Intel clean `VkResult` |
| 3 CTS runner segfaults | `03-cts-runner-crash/` | NVIDIA7/11 crash standalone · Intel11/11 OK |
| 4 undersized descriptor pool | `04-descriptor-pool/` | NVIDIA `VK_SUCCESS` (bug) · Intel `OUT_OF_POOL_MEMORY` (correct) |

---

## 1. ggml FA shader out-of-bounds write at `hsk=hsv=512, nh=6` — Intel/ANV only

**Severity: high (silent memory corruption) · Status: verified, reproducible ·
Attribution: Intel driver specific (triangulated across three drivers)**

- **Symptom.** `test-backend-ops -b Vulkan0 -o FLASH_ATTN_EXT` on Intel fails
  3/6355 cases, all with the shape `hsk = hsv =512, nh =6` (kv=1024, f16 K/V,
  mask on): one reports `sentinel mismatch: sent_0 … sent_4`, two report
  `NaN at index0 (Vulkan0=… CPU=-nan)`. Every Intel run exercising these
  cases also logs `ggml_vulkan: device lost on Vulkan0` (0 occurrences in any
  NVIDIA run of the same tests) — the OOB appears to escalate to device loss
  around the failing tests; exact timing not isolated from Intel teardown
  behavior.
- **Root cause — an out-of-bounds GPU write.** The sentinel case fails
  standalone (`0/1`, every run). ggml's sentinels are separate no-op *tensors*
  allocated adjacent to the real ones and compared backend-vs-backend after
  the run — they were overwritten, i.e. **the shader wrote outside the
  destination tensor**. `nr23=[8,1],nb=1024` also OOBs when run alone.
- **The `CPU=nan` failures are a cascade, not an independent bug.** Upstream
  reseeds tensor inputs from `std::random_device` on every run; with a fixed
  seed (patch P1 in the repro script) the `nr23=[8,1],nb=75` case **passes in
  isolation but fails when it runs after an OOB case in the same process** —
  the OOB corrupts the pooled buffer the next test draws its tensors from, so
  the CPU reference computes on garbage. Under the fixed seed everything
  (including the cascade) is deterministic.
- **Attribution — Intel-driver-specific, triangulated across three drivers.**
  With the RNG fixed *and* ggml's Intel FA tuning forced onto the NVIDIA GPU
  (patch P2: `SubGroupSize=0` spec → the shader's shmem-reduction path,
  `reduce_block_rows` → `Br=8`; `get_subgroup_size` returns0 for both vendors
  so the pipeline flags are identical as well), the **same shader with the
  same spec constants and the same inputs passes4/4 on NVIDIA while Intel
  fails1/4** — including the root case. Independently, the RADV/ACO
  increment's Route A (ggml `1b7fc2e`, `radv-validation/logs/route-a-test-backend-ops.log`)
  shows the **same four `hsk=512,nh=6` configs OK on RADV/ACO** (6,188/6,188,
  0 fail). The defect therefore reproduces on no second driver under matched
  conditions: it is specific to ANV's compilation/execution of this shader.
  (A latent shader UB that only ANV materializes cannot be excluded without
  SPIR-V-level analysis — but no shader-logic error reproduces elsewhere.)
- **Scope.** Only `hsk=hsv=512` — 137/140 other `hsk=512` cases and every
  `hsk≤256` case pass on Intel — and nothing here changes the Route B verdicts
  (the project's `.spv` use `HSK=HSV=64`).
- **Reproducer.** `spirv/validation/upstream-repro/01-anv-fa-oob/`
  (wraps `spirv/validation/repro-fa-hsk512.sh`: `build` → `run` →
  `run-intel-spec` → `revert`; embeds both diagnostic patches, exact filters,
  expected outcomes, and filing text for ggml + Mesa):
  ```bash
  test-backend-ops -b Vulkan0 -o FLASH_ATTN_EXT -p 'hsk=512,hsv=512,nh=6'
  # →1/4 with fixed seed (sentinel FAIL +2 cascade NaN); NVIDIA with P2 →4/4
  ```
- **Upstream footgun (same investigation).** `tests/test-backend-ops/common.cpp`
  reseeds inputs from `std::random_device` **per run**, so failures are
  irreproducible run-to-run; the repro script's P1 patch pins the seed
  (`12345u`). Worth reporting upstream together with this bug.

## 2. NVIDIA driver crashes instead of returning an error at `vkCreateComputePipelines`

**Severity: medium (driver robustness / spec compliance) · Status: reproducible
· Attribution: NVIDIA driver**

- Forcing `.spv` modules that require **absent** extensions into pipeline
  creation makes the NVIDIA driver **die inside the call** instead of
  returning a `VkResult` (the spec requires an error code, not a crash):

  | module | required extension (absent) | NVIDIA | Intel |
  |---|---|---|---|
  | `fa_dot2_f16.spv` | `VK_VALVE_shader_mixed_float_dot_product` | **SIGSEGV** | clean `VkResult` |
  | `fa_cm2_f16.spv` | `VK_NV_tensor_addressing` | **SIGFPE** | clean `VkResult` |

- ggml itself never hits this (it gates both paths off when the extension is
  missing), so this is a robustness finding, not a functional ggml failure.
- **Reproducer (verified):** `validation/upstream-repro/02-nvidia-pipeline-crash/`
  — single C file + the two `.spv`, `./run.sh nvidia|intel`.
- Contrast recorded in `Vulkan-flash-nvidia.md` (Route B notes) and
  `vulkan-flash-intel.md`.

## 3. NVIDIA driver segfaults the CTS runner (`deqp-vk`)

**Severity: medium (test-infrastructure impact) · Status:11 distinct cases
recorded · Attribution: NVIDIA driver (context-dependent)**

- Across all attempts, **11 distinct `dEQP-VK.compute.*` cases** crash the
  `deqp-vk` **runner process** (exit 139) instead of reporting a result — all
  in the `64b_indexing` / `device_group` / `shader_object_binary` /
  `shader_object_spirv` groups (full list in
  `cts-runs-nvidia-chunks/excluded.txt` on the validation host; the5 that
  crashed in the final run are listed in `Vulkan-flash-nvidia.md` Task1).
- **Context-dependent:** 6 of the 11 (`device_group.dispatch_base*` /
  `device_group.device_index` variants) completed when re-run in smaller
  batches — the crash depends on neighbours, not only the individual test.
- **Every one of these tests runs to completion on the Intel ICD with0
  failures**, and the Intel/RADR CTS runs needed **zero exclusions** — so this
  is a runner-vs-NVIDIA-driver interaction, recorded rather than hidden.
- **Reproducer (verified):** `validation/upstream-repro/03-cts-runner-crash/`
  — `cases.txt` (the11 cases) + `run.sh <cts-modules-dir> nvidia|intel`;
  standalone re-measurement: **NVIDIA7/11 SIGSEGV, Intel11/11 OK**.
- Operational note: `deqp-vk` accepts `-e` only **once** (comma-join), and a
  restart-based exclusion loop wastes full re-runs after each new crasher —
  `validation/cts-chunked.sh` partitions the case list once and never re-runs
  a completed chunk.

## 4. NVIDIA driver accepts an undersized descriptor pool

**Severity: low (spec compliance) · Status: observed once · Attribution:
NVIDIA driver**

- A descriptor pool with `descriptorCount` capacity **1 for a7-binding set**
  was **accepted** where the Vulkan spec requires
  `VK_ERROR_OUT_OF_POOL_MEMORY`; Intel correctly rejected it.
- Found while sizing the Route B harness pool (per-binding, not per-set,
  accounting — fixed in `fa_spv_harness.c` for both drivers). Recorded in
  `Vulkan-flash-nvidia.md`, "Findings from getting the numbers right".
- **Reproducer (verified):** `validation/upstream-repro/04-descriptor-pool/`
  — single C file, no SPIR-V, `./run.sh nvidia|intel`.

## 5. Upstream test nondeterminism (footgun, not a driver bug)

- `tests/test-backend-ops/common.cpp` reseeds tensor inputs from
  `std::random_device` on **every run**, so any failure is irreproducible
  run-to-run and in-process cross-test corruption (bug 1's cascade) is
  invisible. The repro script's P1 patch pins the seed. Not upstreamed yet.

---

## 6. Intermittent GPU hang (amdgpu ring timeout → hard reset) under ggml `CONV_3D` — RADV, backend-independent

**Severity: high (GPU wedge + forced reset; in-flight work destroyed) ·
Status: verified, intermittently reproducible (~50% of isolated runs) ·
Attribution: RADV-common / amdgpu / GPU stack — *not* ACO-specific (the
LLVM backend reproduces it), not a specific test case**

- **Symptom.** The full `test-backend-ops -b Vulkan0` run wedged after
  4,708 OK / 0 Fail (`ggml_vulkan: device lost on Vulkan0`, process aborts
  with `vk::DeviceLostError`). Kernel log: `radv/amdgpu: The CS has been
  cancelled because the context is lost. This context is guilty of a hard
  recovery` / `ring comp_1.1.0 timeout … device wedged, but recovered
  through reset`.
- **Intermittent and position-independent.** `-o CONV_3D` (312 cases):
  run1 hung at OK=299; a re-run passed312/312; a5× loop hung3/5 times at
  **OK=2,155,292 — three different tests**; hangs hit **different compute
  rings** (`comp_1.1.0` and `comp_1.2.0`). No test-specific trigger: the
  same cases pass in isolation (`ID=65` giant-conv candidate passes alone).
- **Not ACO-specific.** The identical loop under `RADV_DEBUG=llvm`
  (RADV's LLVM backend) also hung1/3 runs (OK=222) with a fresh ring
  timeout — so the defect sits in code common to both RADV backends, the
  amdgpu scheduler/firmware, or the GPU itself; a timing-dependent race is
  the signature.
- **Not CPU-contention, not thermal.** Hangs reproduced while no other
  workload ran (the concurrent Lean build had finished); GPU temperature
  59 °C (no throttling).
- **Not out of memory — ruled out on every level.** (a) The failure is a
  *dispatch-progress* watchdog event (`ring … timeout` → reset), not an
  allocation failure; (b) the persistent journal for the whole boot
  containing all five events has **zero** matches for
  `out of memory|oom|TTM error|Failed to pin|allocation failed|vkAllocate`;
  (c) no ggml-side Vulkan memory error in any test log
  (`ERROR_OUT_OF|failed to allocate` → none); (d) the RADV device heap
  (61,440 MB, UMA) still showed **~21.5 GB free at the start of each
  crashing run** (`loop-2/4.log`, `llvm-loop-1.log`:21538/21537/20474 MB)
  while the `CONV_3D` workloads allocate megabytes (largest: input
  256×256×65×2×f32 ≈ 34 MB); (e) no OOM-killer events system-wide, and
  no kernel `oops/panic/BUG/Call Trace` anywhere in the boot (the two grep
  hits are `drm panic` feature-registration messages). The reboot that
  ended that boot was an orderly `systemd-shutdown`, not crash-driven.
- **Scope.** Observed with the `CONV_3D` workload class on this device;
  every FA-path check stayed green throughout (Route A6,188/6,188,
  Route B24/24 +24/24, CTS `0/69,638`) — no FA correctness claim is
  affected. ggml and RADV versions below; upstream issue-worthy against
  Mesa/amdgpu with the run matrix attached.
- **Environment.** ggml `1b7fc2e` (ggml1.3.0), Mesa/RADV
  `25.2.8-0ubuntu0.24.04.2`, kernel `7.0.0-31-generic`, AMD Radeon 780M
  (Phoenix3, RDNA3.5, UMA), `radv/amdgpu` messages from the kernel log.
- **Reproducer / evidence** (`spirv/port-evidence/`):
  ```bash
  cd <ggml-build> && for i in 1 2 3 4 5; do
    ./build/bin/test-backend-ops test -o 'CONV_3D' -b Vulkan0 > loop-$i.log 2>&1; done
  # expected: ~3/5 exit134 (vk::DeviceLostError); dmesg shows ring timeout + reset
  ```
  `loop-1..5.log`, `llvm-loop-1..3.log`, `repro-conv3d*.log`,
  `opsuite-vulkan.log`, `hang-dmesg.log`.

## Not bugs (ruled out during validation)

- **Route B `dot2`/`cm2` "UNSUPPORTED" verdicts** — the extensions are
  genuinely absent on both test GPUs; ggml gates those paths off correctly.
- **Residual errors in Route B** — all within tolerance: f32 ≈ pure
  f32-vs-double rounding (8.3e-7 NVIDIA / 7.2e-7 Intel), f16 ≈ the shader's
  f16 softmax-weight storage (3.4e-3 / 4.1e-3), mmq ≈ the shader's documented
  int8 Q quantization (0.108 / 0.060).
- **CTS "NotSupported" volumes** — correct feature gating on each device
  (65,014 on Gen9.5,53,049 on the RADV iGPU,39,603 on NVIDIA).

## Cross-driver scorecard

| check | NVIDIA | Intel (ANV) | AMD (RADV/ACO) |
|---|---|---|---|
| CTS `dEQP-VK.compute.*` | **0 fail** of69,638 (5 runner-crash excl.) | **0 fail** of69,638 (0 excl.) | **0 fail** of69,638 (0 excl.) |
| Route A `FLASH_ATTN_EXT` | **6355/6355** | **6352/6355** (bug 1) | **6188/6188** |
| Route B scalar fp32 / f16 / mmq | PASS/PASS/PASS | PASS/PASS/PASS | PASS/PASS/PASS |
| Route B dot2 / cm2 | **crash** (bug 2) | clean error | clean error / not-supported |
