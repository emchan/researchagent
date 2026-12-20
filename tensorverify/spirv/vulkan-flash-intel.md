# Vulkan flash-attention validation — Intel (UHD Graphics 630)

**Date:** 2026-12-20 · **Scope:** the Intel (Mesa ANV) Vulkan path for the
ggml flash-attention `.spv` artifacts, same order as
`spirv/radv-validation/runbook.md` and its NVIDIA sibling
(`Vulkan-flash-nvidia.md`): (1) CTS baseline, (2) FA kernel runs, (3) recording.

Tooling: same `fa_spv_harness.c` / `cts-run-loop.sh` (committed under
`spirv/validation/`), invoked with `intel` / the `intel_icd.json` ICD.
Raw logs on this host: `/home/emchan/vulkan-nvidia-validation/run-intel-*.log`,
`cts-runs-intel/`, `fa-testbackendops-intel.log`.

##3. Recording (environment)

| field | value |
|---|---|
| GPU | Intel(R) UHD Graphics 630 (CFL GT2, vendor `0x8086`, device `0x3e98`) — Gen9.5, UMA |
| driver | **Mesa25.2.8** ANV, "Intel open-source Mesa driver" (Vulkan `driverVersion` 0x06402008) |
| Vulkan API | instance/device **1.4.318** |
| device extensions **present** | `VK_KHR_shader_integer_dot_product`, `VK_EXT_subgroup_size_control` |
| device extensions **absent** | `VK_KHR_cooperative_matrix`, `VK_NV_cooperative_matrix2`, `VK_NV_tensor_addressing`, `VK_VALVE_shader_mixed_float_dot_product` |
| features enabled | `storageBuffer16BitAccess`, `shaderFloat16`, `shaderSubgroupExtendedTypes`, `shaderIntegerDotProduct` |
| subgroup size |32 (reported); ggml's Intel tuning **disables subgroup ops for FA** (`SubGroupSize=0` spec → the shader's shmem-reduction path, `SHMEM_STAGING=0`) |

Toolchain: identical to the NVIDIA run (VK-GL-CTS `6343a79`, llama.cpp
`07fd344`, glslang `16.7.0`).

##1. Task1 — Vulkan CTS baseline (compute subset)

```bash
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_icd.json \
  deqp-vk -n 'dEQP-VK.compute.*'
```

**Result — clean pass, no exclusions:**

| total | Passed | Failed | NotSupported | Warnings | runner |
|---|---|---|---|---|---|
|69,638 | **4,624** | **0** |65,014 |0 | exit0, `DONE!` |

- Notably, **the test that deterministically segfaults the runner on the
  NVIDIA driver (`…64b_indexing.untyped_pointers`) runs and completes here**
  — the NVIDIA runner crash is therefore a driver-specific interaction, not a
  CTS bug.
- The93.4 % NotSupported rate is the Gen9.5 device correctly self-skipping
  cases whose features it lacks (cooperative-matrix, extended subgroup types,
  64-bit indexing, …); every test that *did* run passed.

##2. Task2 — FA kernel runs

### Route A — ggml's own dispatch path (`test-backend-ops`)

```bash
test-backend-ops -b Vulkan0 -o FLASH_ATTN_EXT      # Vulkan0 = Intel iGPU
```

- **6352 /6355 passed (99.95 %)** — `Backend Vulkan0: FAIL` overall because of
  the3 failures below.
- **All three failures are the same edge shape: `hsk = hsv =512, nh =6`**
  (with `kv=1024`, f16 K/V) — and they are **a verified bug**, isolated and
  minimized (see the dedicated section below).

### Bug found (verified): FA shader out-of-bounds write at `hsk=512, nh=6`

Reproducer: `spirv/validation/repro-fa-hsk512.sh` (`build` → `run` →
`run-intel-spec` → `revert`).

- **Root cause — an out-of-bounds GPU write.** The case
  `FLASH_ATTN_EXT(hsk=512,hsv=512,nh=6,nr23=[4,1],kv=1024,nb=1024,mask=1,…)`
  fails with `sentinel mismatch: sent_0 … sent_4`. ggml's sentinels are
  separate no-op *tensors* allocated adjacent to the real ones and compared
  backend-vs-backend after the run — they were overwritten, i.e. **the shader
  wrote outside the destination tensor**. It reproduces standalone (`0/1`,
  every run); `nr23=[8,1],nb=1024` also OOBs when run alone.
- **The two `CPU=nan` failures are a cascade, not an independent bug.**
  Upstream reseeds tensor inputs from `std::random_device` on every run; with
  a fixed seed (patch P1 in the script) the `nr23=[8,1],nb=75` case **passes
  in isolation but fails when it runs after an OOB case in the same process**
  — the OOB corrupts the pooled buffer the next test draws its tensors from,
  so the CPU reference computes on garbage inputs and reports `CPU=nan`.
  Under the fixed seed everything (including the cascade) is deterministic.
- **Attribution — Intel-driver-specific, triangulated across three drivers.**
  With the RNG fixed *and* ggml's Intel FA tuning forced onto the NVIDIA GPU
  (patch P2: `SubGroupSize=0` spec → the shader's shmem-reduction path,
  `reduce_block_rows` → `Br=8`; `get_subgroup_size` returns0 for both vendors
  so the pipeline flags are identical as well), the **same shader with the
  same spec constants and the same inputs passes4/4 on NVIDIA while Intel
  fails1/4** — including the root case. Independently, the RADV/ACO
  increment's Route A (ggml `1b7fc2e`, `logs/route-a-test-backend-ops.log`
  in `radv-validation/`) shows the **same four `hsk=512,nh=6` configs OK on
  RADV/ACO** (6,188/6,188,0 fail). The defect therefore reproduces on no
  second driver under matched conditions: it is specific to ANV's
  compilation/execution of this shader. (A latent shader UB that only ANV
  materializes cannot be excluded without SPIR-V-level analysis — but no
  shader-logic error reproduces elsewhere.)
- **Scope:** only `hsk=hsv=512` —137/140 other `hsk=512` cases and every
  `hsk≤256` case pass on Intel — and nothing here changes this validation's
  Route B verdicts (the project's `.spv` use `HSK=HSV=64`).

### Route B — the project's five `.spv` files, dispatched directly

Same harness/conventions as the NVIDIA run; on Intel the harness mirrors
ggml's Intel-specific tuning: `SubGroupSize=0` (subgroup ops disabled →
shmem-reduction path), `SHMEM_STAGING=0`, and `Clamp=1` for the mmq variant
(`k_stride=2` is not8-aligned, so ggml marks the pipeline unaligned).

| `.spv` | K/V mode | result | max abs err (tolerance) |
|---|---|---|---|
| `fa_scalar_fp32.spv` | f32 | **PASS** —0/524,288 | **7.15e-07** (1e-4) |
| `fa_scalar_f16.spv` | f16 | **PASS** —0/524,288 | **4.07e-03** (0.15) |
| `fa_mmq_int8.spv` | Q8_0 | **PASS** —0/524,288 | **5.99e-02** (0.15) |
| `fa_dot2_f16.spv` | f16 | **UNSUPPORTED — clean `VkResult` error** | `vkCreateComputePipelines` fails (no `VK_VALVE_shader_mixed_float_dot_product`) |
| `fa_cm2_f16.spv` | f16 | **UNSUPPORTED — clean `VkResult` error** | `vkCreateComputePipelines` fails (no cooperative-matrix / tensor-addressing) |

- **Driver-robustness contrast:** where the NVIDIA driver *crashes*
  (SIGSEGV/SIGFPE) on the two unsupported-extension modules, the Intel driver
  **returns a normal error** — the harness exits with a reported `VkResult`.
  Both drivers are "unsupported" for dot2/cm2; only NVIDIA's failure mode is
  unsafe.

## Status against the runbook

| runbook task | status |
|---|---|
|1. CTS compute baseline | **complete** —69,638 cases,0 failures, no exclusions |
|2. FA kernels (Route A + Route B) | **complete** — A:6352/6355 (3× `hsk=512` edge failures, documented); B:3/5 PASS +2 unsupported (clean errors) |
|3. Recording | this document |

## Cross-driver summary (with `Vulkan-flash-nvidia.md`)

| check | NVIDIA RTX 3060 (595.448) | Intel UHD 630 (Mesa25.2.8) |
|---|---|---|
| CTS compute | run in progress* | **0 failures** /4,624 passed |
| Route A `FLASH_ATTN_EXT` | **6355/6355** |6352/6355 (3× hsk512 edge) |
| Route B scalar f32 | PASS (8.3e-7) | PASS (7.2e-7) |
| Route B scalar f16 | PASS (3.4e-3) | PASS (4.1e-3) |
| Route B mmq Q8_0 | PASS (0.108) | PASS (0.060) |
| Route B dot2 (VALVE ext) | **driver SIGSEGV** | clean error |
| Route B cm2 (tensor addr) | **driver SIGFPE** | clean error |
| runner `…untyped_pointers` and `…device_group.device_index` | **both segfault deqp-vk** | both run fine |

\* patched into `Vulkan-flash-nvidia.md` when complete.
