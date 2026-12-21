# Upstream repro cases — one self-contained test per reportable bug

Found during the3-driver Vulkan FA validation (see `../../BUGS.md`, reports
`../../Vulkan-flash-nvidia.md` / `../../vulkan-flash-intel.md`). Each
directory is independently runnable and contains: the test, a `run.sh`, a
README with **expected output** and **ready-to-paste filing text**.

| # | bug | directory | file against |
|---|---|---|---|
| 1 | ggml FA shader OOB write at `hsk=hsv=512, nh=6` (ANV only) | `01-anv-fa-oob/` | ggml-org/llama.cpp **and** Mesa (ANV) |
| 2 | driver crash (SIGSEGV/SIGFPE) in `vkCreateComputePipelines` for modules needing absent extensions | `02-nvidia-pipeline-crash/` | NVIDIA |
| 3 | NVIDIA driver segfaults the CTS `deqp-vk` runner (11 cases) | `03-cts-runner-crash/` | NVIDIA (cc: Khronos CTS) |
| 4 | undersized descriptor pool accepted (`VK_ERROR_OUT_OF_POOL_MEMORY` not returned) | `04-descriptor-pool/` | NVIDIA |
| 5 | `test-backend-ops` reseeds inputs per run (irreproducible failures) | folded into `01-anv-fa-oob/README.md` | ggml-org/llama.cpp |

## Quick start (on a machine with the relevant GPU/driver)

```bash
cd upstream-repro
./01-anv-fa-oob/run.sh        # needs an Intel GPU (ANV); llama.cpp clone+build (~10 min first time)
./02-nvidia-pipeline-crash/run.sh   # works on any driver: NVIDIA crashes, Intel returns errors
./04-descriptor-pool/run.sh         # works on any driver: NVIDIA succeeds (bug), Intel errors (correct)
./03-cts-runner-crash/run.sh /path/to/cts/build/external/vulkancts/modules/vulkan
```

Requirements are stated per-directory; `02` and `04` need only `cc` +
`libvulkan` (headers + loader) and a `.spv` shipped alongside.

## Software-freshness check (2026-12-20, before filing)

| component | validated against | latest at check | verdict |
|---|---|---|---|
| VK-GL-CTS | `6343a79` | `6343a79` = upstream HEAD | **latest** ✓ |
| llama.cpp | `07fd344` (2026-12-20) | `6a72ead`, 3 commits ahead — **none touch** `ggml/src/ggml-vulkan/` or `tests/test-backend-ops/`; the per-run reseed (bug 5) still present at upstream HEAD | **effectively current** ✓ |
| Mesa / ANV | `25.2.8-0ubuntu0.24.04.5` (Ubuntu 24.04 pin) | **26.3.2** (2026-12-09) | **behind** — bug 1 must be re-tested on Mesa 26.3.x before filing against Mesa |
| NVIDIA driver | `595.112.07` kernel / `595.448.448` Vulkan | R595 branch `595.112.13` (Dec 7 security fix); newest production **R620.85.02**; Vulkan beta `621.73.03` | **behind** — bugs 2–4 should be re-tested on ≥ `595.112.13` (ideally R620) before filing |
| glslang | `16.7.0` | n/a | the producer's pinned toolchain that built the shipped `.spv` — intentional, not an update target |

## Duplicate check (2026-12-20, before filing)

Searched: `ggml-org/llama.cpp` issues (gh search, state=all),
`KhronosGroup/VK-GL-CTS` issues, NVIDIA developer forums,
`gitlab.freedesktop.org/mesa/mesa` issues, global GitHub issue search.

**Result: no duplicates found for any of the five bugs.** Nearest relatives
(cite as related when filing, all different root cause):

- **bug 1:** llama.cpp #31892 *test-backend-ops sentinel mismatch on
  MoltenVK* (closed, macOS/MoltenVK — different driver), #29054
  *deterministic GPU hang on Intel Gen9.5 UHD 630 with q8_0 KV cache*
  (closed — same iGPU, different op), #26744 *vulkan FA stale K/V in freed
  cells* (closed — different mechanism). Mesa GitLab: nothing on ANV +
  flash-attention OOB.
- **bug 2:** NVIDIA forums carry a recurring *class* of
  `vkCreateComputePipelines` driver-crash reports (e.g. the 615.71.09
  `libnvidia-gpucomp` regression cluster, SIGILL on specific SPIR-V
  constructs) — all different triggers (shader constructs / version
  regressions); **no report of crashing on a module that requires an absent
  extension**. Ours is on the R595 branch, theirs on R615/R610.
- **bug 3:** VK-GL-CTS #304 (2023, closed — runner core-dumps when a
  *ray-trace* extension is missing) and #663 (renderpass) — different tests,
  different cause. Nothing on `device_group` / `64b_indexing` runner
  segfaults.
- **bug 4:** zero hits anywhere for undersized-descriptor-pool acceptance.
- **bug 5:** zero hits for `test-backend-ops` input reseeding /
  nondeterminism.
