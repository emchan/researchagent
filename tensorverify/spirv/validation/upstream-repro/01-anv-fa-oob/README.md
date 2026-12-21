# Bug 1 (+5) — ggml flash-attention out-of-bounds write at `hsk=hsv=512, nh=6`

**Failing driver:** Intel/ANV (UHD 630, Gen9.5) · **Passing under identical
shader + spec + inputs:** NVIDIA `595.448.448`, RADV/ACO (Radeon 780M) —
three-driver attribution, see `../../vulkan-flash-intel.md` § "Bug found
(verified)" and `../../BUGS.md`.

## Symptom

```
test-backend-ops -b Vulkan0 -o FLASH_ATTN_EXT -p 'hsk=512,hsv=512,nh=6'
```

fails on Intel, deterministically (with the seed pinned, bug 5):

| case | result |
|---|---|
| `nr23=[4,1],kv=1024,nb=1024` | **FAIL `sentinel mismatch: sent_0 … sent_4`** — root cause |
| `nr23=[8,1],kv=1024,nb=1024` | **FAIL (sentinel)** when run alone — also OOB |
| `nr23=[8,1],kv=1024,nb=75` | passes alone; fails **after** an OOB case (`CPU=nan`) — cascade |
| (4th of the4) | passes |

Expected on a correct driver: **4/4 OK** (NVIDIA: 4/4 with *Intel's exact
FA spec constants forced*, same inputs; RADV: the same four configs OK).

Every Intel run exercising these cases also logs
`ggml_vulkan: device lost on Vulkan0` — never seen in any NVIDIA run of the
same tests — i.e. the corruption escalates to device loss around the failing
cases (exact timing not isolated from teardown behavior).

## Root cause (established)

- The sentinel case fails standalone every run: ggml's sentinels are
  separate no-op tensors allocated **adjacent** to the real ones and
  compared backend-vs-backend after the run → they were overwritten, i.e.
  **the shader wrote outside the destination tensor**.
- The `CPU=nan` cases are a **cascade**: upstream reseeds inputs from
  `std::random_device` per run (bug 5); with a fixed seed the case passes
  alone but fails after an OOB case corrupts the pooled buffer the next test
  draws its tensors from.
- Attribution: same shader + same spec constants (`SubGroupSize=0`, `Br=8`)
  + same fixed inputs → **NVIDIA 4/4 vs Intel 1/4**; RADV Route A shows the
  same four configs OK (6,188/6,188). The defect does not reproduce on any
  second driver → specific to ANV's compilation/execution of this shader.

## Run

```bash
./run.sh            # clone+patch+build llama.cpp, run on Intel, revert (~10 min first time)
./run.sh run        # re-run only (after build)
./run.sh run-intel-spec   # attribution: NVIDIA with Intel's FA spec forced — expect 4/4 OK
./run.sh revert     # restore pristine llama.cpp sources
```

Requirements: an Intel GPU with ANV; `cmake`, C++ toolchain; network for the
one-time `git clone` of `ggml-org/llama.cpp`. The script (`../../repro-fa-hsk512.sh`)
is self-contained: it embeds both diagnostic patches (P1 fixed seed, P2
Intel-spec), keeps `.orig` backups, and reverts to pristine sources.

---

## Bug 5 — upstream test nondeterminism (same filing target)

`tests/test-backend-ops/common.cpp` reseeds tensor inputs from
`std::random_device` on **every run** (`thread_local std::default_random_engine
gen(std::random_device{}());`), so:

- any failure is **irreproducible run-to-run** (inputs differ each time);
- in-process cross-test corruption (bug 1's cascade) is invisible — a test
  fails only if it happens to run after a corrupting case with unlucky inputs.

**Repro:** run the bug-1 filter twice on Intel without patch P1 → the set of
failing cases differs between runs; with P1 (`gen(12345u)`) it is stable
(1/4, same cases) across arbitrarily many runs.

**Suggested fix:** seed from a fixed value unless `--random-seed` (or an env
var) is passed; CI failures then become reproducible.

---

## Filing text — ggml-org/llama.cpp

> **Title:** [Vulkan] flash-attention shader writes out of bounds at
> `hsk=hsv=512, nh=6` on Intel/ANV (sentinel corruption; cascade NaNs)
>
> `test-backend-ops -b <Intel Vulkan> -o FLASH_ATTN_EXT -p
> 'hsk=512,hsv=512,nh=6'` fails deterministically (seed pinned):
> `nr23=[4,1],kv=1024,nb=1024` reports `sentinel mismatch` — ggml's adjacent
> canary tensors are overwritten, i.e. the FA shader writes outside the
> destination tensor. The `CPU=nan` failures are a cascade: the OOB corrupts
> the pooled buffer later tests draw their inputs from (and upstream reseeds
> inputs from `std::random_device` per run, making failures irreproducible —
> a fixed seed would help CI).
>
> The same shader with the same spec constants and inputs passes on NVIDIA
> (with Intel's exact tuning forced)4/4 and on RADV/ACO (6,188/6,188 Route A,
> the same four configs OK) → specific to ANV's compilation/execution, but a
> latent shader UB worth auditing at `hsk=512` (row/tile arithmetic at very
> large head size). Scope: only `hsk=hsv=512, nh=6` (137/140 other hsk512
> cases pass on Intel).
>
> Self-contained reproducer attached: `run.sh` (clones llama.cpp, pins the
> seed, builds, runs the exact filters, reverts).

## Filing text — Mesa (gitlab.freedesktop.org/mesa/mesa, ANV)

> **Title:** ANV: out-of-bounds write executing ggml's flash-attention
> compute shader at `hsk=512, nh=6`
>
> ggml's flash-attention shader (SPIR-V compiled by ANV) writes outside its
> destination buffer for `hsk=hsv=512, nh=6, kv=1024` — detected as
> corruption of ggml's adjacent sentinel tensors (repro: ggml
> `test-backend-ops -b Vulkan -o FLASH_ATTN_EXT -p 'hsk=512,hsv=512,nh=6'`,
> root case `nr23=[4,1],kv=1024,nb=1024`, deterministic with a fixed input
> seed). The identical SPIR-V + spec constants + inputs pass on NVIDIA
> (595.448.448) and RADV/ACO (Mesa25.2.8, Route A6188/6188) → ANV-specific
> codegen/execution for this shader configuration. Suspect the shmem-reduction
> path taken with `SubGroupSize=0` spec (Intel tuning) at very large head
> size. Reproducer script attached.
