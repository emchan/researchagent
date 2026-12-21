# Bug2 — NVIDIA driver crashes inside `vkCreateComputePipelines`

**Driver:** NVIDIA proprietary `595.448.448` (open kernel module `595.112.07`),
RTX 3060 · **Contrast:** Intel ANV returns a clean `VkResult` for the same call.

## What happens

A compute pipeline is created from a SPIR-V module that declares an extension
the device does **not** advertise:

| module | extension declared | device has it? | NVIDIA | Intel/ANV |
|---|---|---|---|---|
| `fa_dot2_f16.spv` | `SPV_VALVE_mixed_float_dot_product` (`VK_VALVE_shader_mixed_float_dot_product`) | no | **SIGSEGV** | clean `VkResult` |
| `fa_cm2_f16.spv` | `SPV_NV_tensor_addressing` (`VK_NV_tensor_addressing`) | no | **SIGFPE** | clean `VkResult` |

The Vulkan spec requires `vkCreateComputePipelines` to fail with an error
(`VK_ERROR_EXTENSION_NOT_PRESENT` / `VK_ERROR_FEATURE_NOT_PRESENT` /
`VK_ERROR_INVALID_SHADER_NV`) when the module's requirements aren't met —
never to terminate the process. ggml itself never triggers this (it gates
both paths off when the extensions are missing); the crash is reachable by
any application that attempts pipeline creation with such a module.

## Run

```bash
./run.sh nvidia     # expect: SIGSEGV (dot2) and SIGFPE (cm2) — exit139/136
./run.sh intel      # expect: clean VkResult errors — exit0 for both
```

`repro.c` is ~150 lines: instance → device (features mirrored from ggml's
harness) →7-binding set layout →128-byte push constant → load `.spv` →
`vkCreateComputePipelines`. The two `.spv` files are shipped in this
directory. Needs only `cc` and `libvulkan`.

## Filing text (NVIDIA developer program / forums)

> **Title:** vkCreateComputePipelines crashes (SIGSEGV/SIGFPE) instead of
> returning VkResult for SPIR-V modules requiring unsupported extensions
>
> Driver595.448.448 (RTX3060): creating a compute pipeline from a SPIR-V
> module that declares `SPV_VALVE_mixed_float_dot_product` (device does not
> expose `VK_VALVE_shader_mixed_float_dot_product`) terminates the process
> with SIGSEGV inside `vkCreateComputePipelines`. A module declaring
> `SPV_NV_tensor_addressing` (device does not expose `VK_NV_tensor_addressing`)
> terminates with SIGFPE. Expected: `VkResult` error per spec. Intel ANV
> returns a clean error for both. Minimal reproducer (single C file + two
> SPIR-V modules, build/run script attached): `repro.c`, `run.sh`.
