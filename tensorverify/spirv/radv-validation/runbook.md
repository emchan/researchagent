# RADV + ACO validation runbook

**Status: EXECUTED — 2026-12-20, on an AMD GPU host. Results in
[Results (2026-12-20)](#results-2026-12-20) below; all three tasks are done
(1 CTS baseline: 0 Fail; 2 kernel runs: Route A pass, Route B 3/3 + 2 recorded
extension gaps; 3 recorded).** The BLOCKED note that follows is the history of
the first attempt (same date, previous machine, no AMD GPU) and is kept for the
record; the procedure below proved turnkey on the AMD machine, with three
small corrections noted inline (ICD pinning, the Fail-grep pattern, CTS data
path).

## Evidence of the blocker (collected 2026-12-20)

```
$ lspci -nn | grep -i "1002:" || echo "NO AMD (0x1002) DEVICES"
NO AMD (0x1002) DEVICES

$ lspci -nn | grep -iE "vga|3d|display"
00:02.0 VGA compatible controller: Intel Corporation CoffeeLake-S GT2 [UHD Graphics 630]
01:00.0 VGA compatible controller: NVIDIA Corporation GA106 [GeForce RTX 3060 LHR]

$ for d in /sys/class/drm/card*/device/vendor; do echo "$d: $(cat $d)"; done
/sys/class/drm/card1/device/vendor: 0x8086   (Intel)
/sys/class/drm/card2/device/vendor: 0x10de   (NVIDIA)

$ lsmod | grep amdgpu            → (not loaded; no AMD PCI device to bind)

# RADV driver present but device-less (vkenum.c, see sibling file):
$ vkenum                        # all ICDs
physical devices: 3
  [0] NVIDIA GeForce RTX 3060 (vendor 0x10de, device 0x2504)
  [1] Intel(R) UHD Graphics 630 (CFL GT2) (vendor 0x8086, device 0x3e98)
  [2] llvmpipe (LLVM 20.1.2, 256 bits) (vendor 0x10005, device 0x0000)
$ vkenum /usr/share/vulkan/icd.d/radeon_icd.json
physical devices: 0
```

RADV itself is installed and current (`libvulkan_radeon.so`,
`radeon_icd.json`, Mesa `25.2.8`) — **only the AMD GPU is missing**. No
remote GPU host is configured on this machine (`~/.ssh` has no config,
`/etc/hosts` is localhost-only).

## Prerequisites (on the AMD machine)

- AMD GPU bound to the `amdgpu` kernel driver (`lspci -k` → `Kernel driver in use: amdgpu`).
- `mesa-vulkan-drivers` providing RADV (`ls /usr/lib/*/libvulkan_radeon.so`).
- `vulkan-tools` (`vulkaninfo`) and a built `deqp-vk`
  (KhronosGroup/vk-gl-cts — see `external/vulkancts/README.md`).
- ggml built with the Vulkan backend (`test-backend-ops` binary).
- ACO has been RADV's default backend since Mesa 20.2 — no flag needed;
  the LLVM fallback is `RADV_DEBUG=llvm` (**Mesa docs: debug builds only**).

## Task 1 — baseline the stack with Vulkan CTS (compute subsets)

Establish that the driver stack itself is correct before trusting any
model-vs-hardware comparison (otherwise a driver bug gets misattributed
to the model).

```bash
# sanity: RADV sees the AMD device (the vkenum.c probe above, or:)
vulkaninfo --summary | grep -iE "driverName|deviceName"   # expect AMD + driverName=radv

# pin the RADV ICD when several drivers are installed (correction: makes the
# run unambiguously RADV — required on hosts with more than one ICD)
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/radeon_icd.json

# compute-subset baseline (deqp-vk -n accepts wildcards). Correction: build
# deqp-vk in-tree (this CTS revision vendors external/vulkancts; there is no
# deqp submodule) and run it from vk-gl-cts/external/vulkancts/data so data
# files resolve.
deqp-vk -n 'dEQP-VK.compute.*' | tee cts-compute-radv-aco.log
# correction: results print indented ("  Fail (Fail)"), so '^Fail' matches
# nothing either way — check the totals line and:
grep -cE '^  Fail \(Fail\)' cts-compute-radv-aco.log   # expect 0

# optional but stronger: the whole suite before trusting driver-level results
deqp-vk -n 'dEQP-VK.*' | tee cts-full-radv-aco.log
```

Verdict for this task: **0 Fail** on `dEQP-VK.compute.*` (ideally on the
full suite) with the recording block below filled in. Re-run once with
`RADV_DEBUG=llvm` if the Mesa build supports it (differential check —
ACO and LLVM agreeing strengthens the baseline; divergence is a finding
in its own right).

## Task 2 — run the FA kernels, compare outputs

Two routes, in order of preference:

**Route A (recommended first): ggml's own CPU-reference comparison.**
ggml fills every dispatch convention itself (spec constants, push
constants, descriptor bindings), so this exercises the exact
deployment path with a built-in oracle:

```bash
./bin/test-backend-ops -b Vulkan          # see --help for your build's
                                          # op-filter flag; the FA cases are
                                          # GGML_OP_FLASH_ATTN_EXT
```

Pass = Vulkan results match ggml's CPU reference on every FA case.

**Route B (standalone, for the five decoded `.spv` files):** a small
harness that loads each `producer/spv/fa_*.spv` directly. Interface facts
(already extracted from `producer/src`, so the harness is mostly
mechanical):

- **Specialization constants** (`flash_attn_base.glsl`): `0 WorkGroupSize,
  1 Br, 2 Bc, 3 HSK, 4 HSV, 5 Clamp, 6 D_split, 7 row_split,
  8 SubGroupSize, 9 SHMEM_STAGING, 10 Flags, 11 LIMIT_OCCUPANCY_SHMEM,
  12 FaTypeK, 13 FaTypeV, 14 FaBlockBytesK, 15 FaBlockBytesV` — override at
  pipeline creation (the `.spv` defaults are not ggml's dispatch values).
- **Push-constant block** `parameter` (`flash_attn_base.glsl:34`): `N, KV,
  ne1..ne3, neq2/3, nek2/3, nev2/3, nem1..nem3, nb01..nb23, …` — the
  shape/stride block ggml's FA task struct mirrors.
- **`Flags` (spec id 10) bit meanings** (`flash_attn_base.glsl:23-26`, matches
  ggml's `get_fa_pipeline_state`, `ggml-vulkan.cpp:1556`): bit0
  `USE_MASK_OPT`, bit1 `MASK_ENABLE`, bit2 `LOGIT_SOFTCAP`, bit3
  `OLD_AMD_WINDOWS`. **A harness that omits bit2 when `logit_softcap ≠ 0`
  silently skips the shader's tanh** — caught by the `cap_alibi` sweep config
  (2026-12-20, see Results).
- **`scale` pre-division convention**: ggml pushes `scale / logit_softcap`
  when the softcap is active (`ggml-vulkan.cpp:10262`), because the shader
  computes `cap * tanh(Sf)` with **no division of its own**. Pushing the raw
  scale makes the shader compute `cap*tanh(scale·qk)` instead of
  `cap*tanh(scale·qk/cap)` — caught by the same sweep (0.9-level output
  errors on every variant).
- **SSBO bindings**: `0 Q,1 K,2 V,3 M,4 S,5 O,6 MO`.
- Compare `O` (binding 5) against a CPU flash-attention reference over the
  same inputs.

**What the model contributes to the comparison:**

- *Proven, slice level* — `decodeLinked_fa_correspondence`
  (`Correspondence.lean`): for a decoded module agreeing with `faSlice` on
  instructions `0..37`, `exec` puts `2.0` in output cell `.workgroup 30`
  and read-back register `62`, equal to the reference slice's run
  (conditional on the window-agreement and `floatBin`/`glslApp` hypotheses).
- *Full kernels* — the correspondence's window-agreement discharge for the
  complete ggml binaries is a **recorded gap** (the preamble occupies the
  early instructions; ggml's register allocation differs from `faSlice`'s),
  so for the five real kernels the practical oracle is Route A's CPU
  reference, not the model. Closing that gap is the model-side follow-up.

## Task 3 — record (fill in on the AMD machine)

| field | value |
|---|---|
| date | |
| GPU (`lspci -nn \| grep -i amd`) | |
| kernel driver + amdgpu version (`lspci -k`, `modinfo amdgpu \| head -3`) | |
| Mesa/RADV version (`dpkg -l mesa-vulkan-drivers`, or `git describe` for source builds) | |
| backend (ACO default; note `RADV_DEBUG=llvm` differential if run) | |
| CTS result (`dEQP-VK.compute.*` Fail count) | |
| kernel-run result (Route A pass/fail; Route B values vs reference) | |
| logs committed (paths) | |

Reproduce the device-visibility probe with the sibling `vkenum.c`
(`gcc -o vkenum vkenum.c -lvulkan`) — on the AMD machine run 2 must
report ≥1 device with `vendor 0x1002`.

## Results (2026-12-20)

Host: AMD Radeon 780M Graphics (RADV PHOENIX) `[1002:1900]` (Phoenix3, UMA),
kernel `7.0.0-31-generic` + amdgpu, Mesa/RADV `25.2.8-0ubuntu0.24.04.2`,
ACO default backend. All evidence committed under `logs/`.

### Task 1 — CTS compute baseline: PASS

`logs/cts-compute-radv-aco.log` — `dEQP-VK.compute.*`, 69,638 cases:

- **`Failed: 0/69638 (0.0%)`** ← the runbook's verdict criterion, met
- `Passed: 16589 (23.8%)`; `Not supported: 53049 (76.2%)`
- Not-supported breakdown (optional-feature gaps of this iGPU, not failures):
  38,502 `VK_NV_cooperative_matrix2`; 6,165 `VK_EXT_cooperative_matrix_maintenance1`;
  5,643 cooperative-matrix combination not supported; 2,022
  `VkPhysicalDeviceCooperativeMatrixFeaturesNV`; 648 `shaderSplitBarrier`;
  36 `VK_KHR_device_address_commands`; remainder small.
- ACO/LLVM differential: `RADV_DEBUG=llvm` **is supported by this Mesa build**
  (device then reports `RADV PHOENIX (LLVM 20.1.2)`); the Route B harness was
  re-run under it (Task 2) and agrees. The whole-suite run (`dEQP-VK.*`) was
  left unrun — optional per this runbook.
- Dev note: there is no `dEQP-VK.compute.info.*` subgroup (that smoke filter
  matches 0 cases); the smoke subgroup used was
  `dEQP-VK.compute.pipeline.basic.*` (86/86 Pass, 0.7 s).

### Task 2 — FA kernel runs: PASS (Route A) + PASS with recorded gaps (Route B)

**Route A** (ggml's CPU-reference oracle) — `logs/route-a-test-backend-ops.log`:
ggml `1b7fc2e` built `-DGGML_VULKAN=ON`, then
`test-backend-ops test -o FLASH_ATTN_EXT -b Vulkan0`:

- **6,188/6,188 `FLASH_ATTN_EXT` cases OK, 0 Fail, `2/2 backends passed`,
  EXIT=0** — every FA case (masks, sinks, GQA, quant K/V, split-KV, permutes)
  matches ggml's CPU reference on RADV+ACO.

**Route B** (standalone harness `fa_spv_harness.c`) —
`logs/route-b-harness-aco.log`: loads each of the five `producer/spv/fa_*.spv`
directly (no ggml). Config: HSK=HSV=64, N=16, KV=64, heads=2, batch=1,
Br=8, Bc=32, WG=256, Dsplit=8, row_split=1, scale=1/8, no mask/sinks/bias/
softcap; local size `(256,1,1)`, dispatch `(ceil(N/Br), heads, batch) = (2,2,1)`;
spec ids 0–15; 128-byte `vk_flash_attn_push_constants`; subgroup size forced
to 64 via the core `VkPipelineShaderStageRequiredSubgroupSizeCreateInfo`.

| variant | result | max abs err vs CPU ref |
|---|---|---|
| `fa_scalar_fp32` | **PASS** | 4.47e-08 |
| `fa_scalar_f16` | **PASS** | 2.93e-04 |
| `fa_dot2_f16` | **EXT_SKIP** | module needs `VK_VALVE_mixed_float_dot_product` — not exposed by RADV |
| `fa_mmq_int8` (Q8_0 K, F16 V) | **PASS** | 4.00e-04 |
| `fa_cm2_f16` | **EXT_SKIP** | module needs `VK_NV_cooperative_matrix2`, `VK_NV_cooperative_matrix_decode_vector`, `VK_NV_tensor_addressing` — NVIDIA-family, not exposed by RADV |

`summary: 5 run, 3 pass, 0 fail, 2 skipped` — EXIT=0.

**ACO/LLVM differential** (`logs/route-b-harness-llvm.log`, `RADV_DEBUG=llvm`):
same 3 PASS — 2.98e-08 / 2.54e-04 / 4.89e-04; ACO and LLVM agree within
tolerance on every runnable variant. (Side observation: under `llvm`, RADV
stops exposing `VK_KHR_cooperative_matrix` as well.)

**Config sweep (2026-12-20, `logs/route-b-sweep.log`):** the harness was
extended from one fixed config to eight — `base`, `unaligned` (N=20, KV=48,
`Clamp=1`), `tiling` (Br=16/Bc=64/Dsplit=16, HSK=128/HSV=64 non-square,
4 heads), `mask` (causal, binding 3), `sinks` (SINK bit + binding 4),
`cap_alibi` (softcap+ALiBi), plus `alibi_only` / `cap_only` isolations —
each × the three runnable variants: **24/24 PASS** (max abs 4.5e-8
… 1.4e-3). The sweep found **two real interface bugs in the harness's
understanding of the contract** (both fixed, both recorded above in the
Route B facts): the missing `Flags` bit2, and the missing
`scale /= logit_softcap` pre-division. The isolation configs pinpointed
softcap vs ALiBi in one run each; the mask, sink, bounds (`Clamp`) and
tiling paths all agreed with the reference on first try.

**Findings (honest):**

1. **Extension gaps, not model gaps.** `fa_dot2_f16.spv` declares
   `SPV_VALVE_mixed_float_dot_product` (capability 6912) and `fa_cm2_f16.spv`
   declares the `SPV_NV_cooperative_matrix2` /
   `SPV_NV_cooperative_matrix_decode_vector` / `SPV_NV_tensor_addressing`
   family. Mesa RADV 25.2.8 exposes none of these device extensions, so the
   two artifacts cannot execute on this stack. The CTS agrees independently:
   38,502 of the 53,049 not-supported compute cases are
   `VK_NV_cooperative_matrix2`.
2. **Driver bug observed:** calling `vkCreateComputePipelines` on
   `fa_dot2_f16.spv` (i.e. not pre-flighting the module's `OpExtension`s)
   **segfaults inside `libvulkan_radeon.so`** (Mesa 25.2.8) instead of
   returning `VK_ERROR_EXTENSION_NOT_PRESENT` / invalid-shader — reproduced
   with and without `VK_LAYER_KHRONOS_validation`. The harness therefore
   pre-flights module extensions against the device's extension list and
   reports `EXT_SKIP`. Supporting evidence: system `spirv-val` (2025.1-rc1)
   rejects the module with `Invalid capability operand: 6912`, and the
   validation layer reports `SPV_VALVE_mixed_float_dot_product ... not
   supported by Vulkan`.
3. **Unchanged model-side gap:** the correspondence's window-agreement
   discharge for the full ggml binaries remains open (Route A's CPU oracle
   covers the full kernels; the Lean correspondence stays slice-level —
   `decodeLinked_fa_correspondence`). The mmQ Q8_0 block layout and the
   push-constant/dispatch contract used by the harness are validated end-to-end
   by the 3 PASS results above.

### Task 3 — record (filled)

| field | value |
|---|---|
| date | 2026-12-20 |
| GPU (`lspci -nn \| grep -i amd`) | AMD Radeon 780M Graphics (RADV PHOENIX) `[1002:1900]` (Phoenix3) |
| kernel driver + amdgpu version | `amdgpu` in use, kernel `7.0.0-31-generic` (`logs/system-info.log`) |
| Mesa/RADV version | `25.2.8-0ubuntu0.24.04.2` (`mesa-vulkan-drivers`) |
| backend (ACO default; `RADV_DEBUG=llvm` differential) | ACO; LLVM differential **run and passing** (supported by this build) |
| CTS result (`dEQP-VK.compute.*` Fail count) | **0** (`Failed: 0/69638`; 16,589 Passed; 53,049 Not supported, breakdown above) |
| kernel-run result (Route A pass/fail; Route B values vs reference) | Route A: 6,188 OK / 0 Fail. Route B: 3/3 runnable PASS (max abs 4.47e-08, 2.93e-04, 4.00e-04); 2 EXT_SKIP (extension gaps, findings 1–2) |
| logs committed (paths) | `logs/cts-compute-radv-aco.log`, `logs/route-a-test-backend-ops.log`, `logs/route-b-harness-aco.log`, `logs/route-b-harness-llvm.log`, `logs/route-b-sweep.log`, `logs/vkenum-probe.log`, `logs/system-info.log` |

Reproduce Route B: `gcc -O2 -Wall -o fa_spv_harness fa_spv_harness.c -lvulkan -lm`,
then `VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/radeon_icd.json ./fa_spv_harness ../producer/spv`
(add `RADV_DEBUG=llvm` for the differential). The probe from the handoff works:
`gcc -o vkenum vkenum.c -lvulkan && ./vkenum` reports `vendor 0x1002` on run 2.

**Protocol:** researchagent commit → push main. No TensorLean change (no
proof/code touched).
