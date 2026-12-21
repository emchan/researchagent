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
