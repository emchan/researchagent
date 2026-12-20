# RADV + ACO validation runbook

**Status: BLOCKED — the validation machine has no AMD GPU.** RADV (the
driver) is installed and loadable, but it sees zero physical devices, so
none of the three validation steps (CTS baseline → kernel runs → record)
can execute here. This runbook fixes the order, the exact commands and the
recording template so the deferred validation is turnkey the moment an AMD
machine (or remote access to one) is available.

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

# compute-subset baseline (deqp-vk -n accepts wildcards):
deqp-vk -n 'dEQP-VK.compute.*' | tee cts-compute-radv-aco.log
grep -cE '^Fail' cts-compute-radv-aco.log     # expect0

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
