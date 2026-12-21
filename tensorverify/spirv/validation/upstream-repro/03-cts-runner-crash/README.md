# Bug 3 — NVIDIA driver segfaults the CTS `deqp-vk` runner

**Driver:** NVIDIA proprietary `595.448.448` (RTX 3060) · **Contrast:** every
one of these tests runs to completion on the Intel ICD (and on RADV/ACO) with
zero exclusions.

## What happens

Across full `dEQP-VK.compute.*` runs, **11 distinct cases** terminate the
`deqp-vk` **runner process** (exit 139, SIGSEGV) instead of reporting a
result. The crash is **context-dependent**: re-measured standalone
(2026-12-20, `run.sh` output below) **7 of the11 crash even alone** while
the other4 exit0 — and all11 have died inside full-suite runs at some point.
All fall in the `64b_indexing`, `device_group`, `shader_object_binary` and
`shader_object_spirv` groups; all11 ran to completion with0 failures in the
full Intel CTS run (69,638 cases, zero exclusions).

This forced the validation to a chunked runner
(`validation/cts-chunked.sh`: completed chunks are never re-run) and is
recorded as a driver-robustness finding: a conformance runner crashing inside
the driver means those cases cannot be certified on this driver version.

## Run

```bash
./run.sh /path/to/cts/build/external/vulkancts/modules/vulkan nvidia
./run.sh /path/to/cts/build/external/vulkancts/modules/vulkan intel   # expect: all OK
```

Requires a built VK-GL-CTS (`deqp-vk`); `cases.txt` lists the 11 cases.
Output is a `RESULT EXIT CASE` table; the script exits non-zero if any case
crashed the runner.

## Filing text (NVIDIA; cc Khronos CTS issue tracker)

> **Title:** deqp-vk runner terminated by driver SIGSEGV on
> `dEQP-VK.compute.{pipeline,shader_object_*}.{64b_indexing.untyped_pointers,
> device_group.*}` (driver595.448.448, RTX 3060)
>
> Running the attached11 cases (subset of `dEQP-VK.compute.*`) with plain
> `deqp-vk -n <case>` on driver `595.448.448` terminates the runner process
> with SIGSEGV for several of them (**7/11 standalone**, more when run in a
> full suite — context-dependent; e.g. `pipeline.64b_indexing.untyped_pointers`,
> `shader_object_binary.64b_indexing.untyped_pointers`). Expected: a test
> result (`Pass`/`NotSupported`/`Fail`). The same cases all run to completion
> on Intel ANV (Mesa) and RADV with no failures, so this is driver-side.
> Repro: `./run.sh <cts-modules-dir> nvidia` — prints exit codes per case.
