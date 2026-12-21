# Vulkan flash-attention validation — NVIDIA

**Date:** 2026-12-20 · **Scope:** the NVIDIA Vulkan path for the ggml
flash-attention `.spv` artifacts, following the same order as the deferred
RADV/ACO runbook (`spirv/radv-validation/runbook.md`): (1) Vulkan CTS
baseline, (2) FA kernel runs — Route A via ggml itself, Route B via the
project's five decoded `.spv` files directly, (3) recording.

Tooling (committed alongside this file, in `spirv/validation/`):
`fa_spv_harness.c` (Route B harness), `cts-run-loop.sh` (CTS runner with
crasher auto-exclusion) and `cts-chunked.sh` (chunked CTS runner — completed
chunks are never re-run; used for the final totals below). Build logs and raw
run logs live on this host under `/home/emchan/vulkan-nvidia-validation/`.

##3. Recording (environment)

| field | value |
|---|---|
| GPU | NVIDIA GeForce RTX 3060 (GA106, vendor `0x10de`, device `0x2504`),12 GB |
| kernel module | NVIDIA **open** kernel module `595.112.07` (`/proc/driver/nvidia/version`) |
| driver (Vulkan `driverVersion`) | `595.448.448` (0x94dc01c0) |
| Vulkan API | instance/device **1.4.329** |
| backend | NVIDIA proprietary Vulkan driver — NVIDIA's internal shader compiler (there is no ACO-equivalent backend knob on this stack; the "backend" variable of the RADV/ACO question does not apply) |
| device extensions **present** | `VK_KHR_shader_integer_dot_product`, `VK_KHR_cooperative_matrix`, `VK_NV_cooperative_matrix2`, `VK_EXT_subgroup_size_control` |
| device extensions **absent** | **`VK_NV_tensor_addressing`**, **`VK_VALVE_shader_mixed_float_dot_product`** |
| features enabled | `storageBuffer16BitAccess`, `shaderFloat16`, `shaderSubgroupExtendedTypes`, `shaderIntegerDotProduct` |
| subgroup size |32 (warp) |

Toolchain versions: VK-GL-CTS `6343a79` (built from source, cmake4.5.1),
llama.cpp `07fd344` (2026-12-20, Vulkan backend + its bundled shaderc),
glslang `16.7.0` (the producer's pinned toolchain that built the five `.spv`).

##1. Task1 — Vulkan CTS baseline (compute subset)

```bash
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/nvidia_icd.json \
  deqp-vk -n 'dEQP-VK.compute.*'        # run from the dir containing ./vulkan/amber
```

- Scope: **69,638 test cases** in the `dEQP-VK.compute.*` tree.
- **Full-run totals (final, chunked runner):**

  | result | count |
  |---|---|
  | **Pass** | **30,030** |
  | **Fail** | **0** |
  | NotSupported | 39,603 |
  | runner-crash exclusions (no result possible) | 5 |
  | **total** | **69,638** |

  **Zero test failures.** Every case that could produce a result passed or
  was correctly not-supported on this driver (compare: Intel4,624 pass /
  0 fail /65,014 not-supported; RADV16,589 /0 /53,049 — NVIDIA's much larger
  pass count reflects its support for cooperative-matrix / shader-object /
  64-bit-indexing groups the iGPUs lack).
- **Driver-robustness finding — the NVIDIA driver segfaults the `deqp-vk`
  runner itself.** Across all attempts, **11 distinct cases** crash the
  runner process (exit139) instead of reporting a result; the5 that crashed
  in the final chunked run are:
  - `dEQP-VK.compute.pipeline.64b_indexing.untyped_pointers`
  - `dEQP-VK.compute.pipeline.device_group.device_index`
  - `dEQP-VK.compute.shader_object_binary.64b_indexing.untyped_pointers`
  - `dEQP-VK.compute.shader_object_spirv.64b_indexing.untyped_pointers`
  - `dEQP-VK.compute.shader_object_spirv.device_group.device_index`

  (6 of the11 — all `device_group.dispatch_base*` / `device_group.device_index`
  variants — *completed* when re-run in smaller batches, so the crash is
  context-dependent, not strictly per-test; all11 are listed in
  `cts-runs-nvidia-chunks/excluded.txt` on this host.) Each crash is a runner
  process death, **not** a test failure: on the Intel ICD every one of these
  tests runs to completion with0 failures (see `vulkan-flash-intel.md`), so
  the crash is a runner-vs-NVIDIA-driver interaction, recorded rather than
  hidden. (Exclusions must be passed comma-joined in a single `-e` —
  `deqp-vk` rejects the option "specified multiple times"; the first
  restart-loop wasted9 rounds re-running the whole suite after each new
  crasher, so the final totals come from `cts-chunked.sh`, which partitions
  the case list once and never re-runs a completed chunk.)

##2. Task2 — FA kernel runs

### Route A — ggml's own dispatch path (`test-backend-ops`)

```bash
test-backend-ops -b Vulkan1 -o FLASH_ATTN_EXT      # Vulkan1 = NVIDIA (Vulkan0 = Intel iGPU)
```

- **6355 /6355 tests passed** — `Backend Vulkan1: OK`.
- Covers the full `GGML_OP_FLASH_ATTN_EXT` matrix: `hsk/hsv` ∈ {64,128,256},
  K/V types ∈ {f16, bf16, q8_0, q4_0, q4_1}, masks, sinks, `max_bias`,
  `logit_softcap`, GQA/head-padding/kv-view permutations — each compared
  against ggml's CPU backend.
- Cross-reference: the `hsk=hsv=512, nh=6` configurations that **fail on
  Intel with an out-of-bounds write** all pass here — including when this
  GPU is forced to Intel's exact FA spec constants, which is what pins that
  bug to the Intel driver (full analysis in `vulkan-flash-intel.md`,
  "Bug found").

### Route B — the project's five `.spv` files, dispatched directly

`fa_spv_harness.c` mirrors `ggml-vulkan.cpp`'s `ggml_vk_flash_attn`
conventions exactly: spec constants from `get_fa_tuning_params_scalar`
(`WorkGroupSize=128, Br=4, Bc=32, D_split=8, row_split=1, SubGroupSize=32,
SHMEM_STAGING=1` on NVIDIA), the128-byte `vk_flash_attn_push_constants`
(including dst's swapped coordinates, see below), descriptor bindings
`{Q,K,V,M,S,O,MO} = bindings0..6` (M/S/MO dummy-bound to Q when unused), and
dispatch `CEIL_DIV({neq1,neq2,neq3}, {Br,1,1}) = (256,8,1)`.
Shapes: `HSK=HSV=64, N=1024, KV=128, heads=8, batch=1`, no mask/sinks/split-k.
Reference: double-precision CPU FA over *exactly the values the shader sees*
(f16-rounded inputs; Q8_0-dequantized K/V; for mmq, the shader's own int8
Q-quantization replicated).

| `.spv` | K/V mode | result | max abs err (tolerance) |
|---|---|---|---|
| `fa_scalar_fp32.spv` | f32 | **PASS** —0/524,288 off-tolerance | **8.35e-07** (1e-4) |
| `fa_scalar_f16.spv` | f16 | **PASS** —0/524,288 | **3.45e-03** (0.15) |
| `fa_mmq_int8.spv` | Q8_0 | **PASS** —0/524,288 | **1.08e-01** (0.15) |
| `fa_dot2_f16.spv` | f16 | **UNSUPPORTED — driver crash** | SIGSEGV *inside* `vkCreateComputePipelines` |
| `fa_cm2_f16.spv` | f16 | **UNSUPPORTED — driver crash** | SIGFPE *inside* `vkCreateComputePipelines` |

Notes:

- **`fa_dot2_f16`** declares `SPV_VALVE_mixed_float_dot_product`; the driver
  does not advertise `VK_VALVE_shader_mixed_float_dot_product`
  (`VALVE_mixed_float_dot=0` above). ggml gates this path off
  (`device->dot2_f16 = ext && feature` → false here), so ggml never attempts
  it — but *forcing* the module makes the driver **segfault instead of
  returning a `VkResult`**. Driver-robustness finding.
- **`fa_cm2_f16`** requires `VK_NV_tensor_addressing` (absent — though
  `VK_NV_cooperative_matrix2` *is* present) → **SIGFPE** at pipeline creation.
  Same robustness finding. The Intel driver returns a clean error for both
  (contrast recorded in `vulkan-flash-intel.md`).
- Residual-error attribution: f32 ≈ pure f32-vs-double rounding (8e-7);
  f16 ≈ the shader's f16 `Pf` (softmax weight) storage (3.4e-3); mmq ≈ the
  shader's documented int8 `block_b_cache` Q quantization plus f16 rounding,
  replicated in the reference to within its own f16 arithmetic (0.108).

### Findings from getting the numbers right (why they're trustworthy)

- **dst coordinate swap:** ggml's `GGML_ASSERT(ne2 == N)` and the shader's
  *"O and Q have swapped coord 1,2"* comment fix dst = `[HSV, n_head, N,
  batch]`, i.e. push `ne1 = n_head`, `ne2 = tokens`. An initial harness
  reading of `ne1 = tokens` produced99.8 % failures **with row0 exact** —
  the (0,0)-coincidence localized the swap immediately.
- **Q8_0 layout:** ggml blocks are `{f16 d; int8 qs[32]}` =34 bytes over
  consecutive dim0 elements; host `k_stride = nbk1/type_size` (f32 further
  `/4`), `k_offset = (ik2·nb12 + ik3·nb13)/FaBlockBytesK`.
- **mmq Q-quantization** (replicated bit-for-bit in the reference): per
  32-element block, `qd = f16(amax/127)`, `qd_inv = f16(1/qd)`,
  `qs = round_even(f16(q·qd_inv))`, score `= Σ(qd·qs)·(kd·kq)`.
- **Descriptor-pool sizing** (`descriptorCount` per binding, not per set) —
  NVIDIA's driver accepted an undersized pool (capacity1 for a7-binding set,
  where the spec requires `VK_ERROR_OUT_OF_POOL_MEMORY`) where Intel's
  rejected it; fixed in the harness for both.

## Status against the runbook

| runbook task | status |
|---|---|
|1. CTS compute baseline | **complete** —30,030 pass /0 fail /39,603 not-supported /5 runner-crash exclusions of69,638 |
|2. FA kernels (Route A + Route B) | **complete** — A:6355/6355; B:3/5 PASS +2 unsupported-with-driver-crash |
|3. Recording | this document |
