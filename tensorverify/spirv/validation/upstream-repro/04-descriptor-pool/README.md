# Bug 4 — NVIDIA driver accepts an undersized descriptor pool

**Driver:** NVIDIA proprietary `595.448.448` (RTX 3060) · **Contrast:** Intel
ANV correctly returns `VK_ERROR_OUT_OF_POOL_MEMORY`.

## What happens

A descriptor set layout with **7** `STORAGE_BUFFER` bindings (ggml's
flash-attn set) is allocated from a pool whose only pool-size entry is
`{STORAGE_BUFFER, descriptorCount=1}` (`maxSets=1`):

- **Spec:** `descriptorCount` is *the maximum number of descriptors of that
  type that can be allocated from the pool* — allocation of a set needing7
  from a pool holding1 must fail with `VK_ERROR_OUT_OF_POOL_MEMORY`.
- **NVIDIA:** returns `VK_SUCCESS` — the set is allocated anyway.
- **Intel/ANV:** returns `VK_ERROR_OUT_OF_POOL_MEMORY` (correct).

Found while sizing the Route B harness pool (`validation/fa_spv_harness.c`
originally used `descriptorCount=1` for the7-binding set; NVIDIA accepted it,
Intel rejected it — fixed to `descriptorCount=7`).

## Run

```bash
./run.sh nvidia    # expect: BUG — vkAllocateDescriptorSets -> VK_SUCCESS (exit1)
./run.sh intel     # expect: OK  — VK_ERROR_OUT_OF_POOL_MEMORY (exit0)
```

`repro.c` (~90 lines) needs only `cc` and `libvulkan`; no SPIR-V, no buffers.

## Filing text (NVIDIA developer program / forums)

> **Title:** vkAllocateDescriptorSets returns VK_SUCCESS from a pool with
> insufficient descriptor capacity (spec requires VK_ERROR_OUT_OF_POOL_MEMORY)
>
> Driver `595.448.448` (RTX 3060): allocating a descriptor set with7
> `STORAGE_BUFFER` bindings from a `VkDescriptorPool` created with
> `maxSets=1` and a single pool size `{VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,1}`
> returns `VK_SUCCESS`. Per spec the pool's `descriptorCount` is the maximum
> number of descriptors of that type allocatable from it, so this must fail
> with `VK_ERROR_OUT_OF_POOL_MEMORY` — which Intel ANV does. Minimal
> reproducer attached (`repro.c`, single file, no SPIR-V required).
>
> *(Verify the exact VUID against the current spec revision at filing time;
> the return-condition wording is normative for `vkAllocateDescriptorSets`.)*
