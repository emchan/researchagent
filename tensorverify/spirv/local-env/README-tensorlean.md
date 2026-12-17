# TensorLean setup notes

Practical notes for cloning this repository and running its checks, based on a
full build in this checkout (Lean 4.34.1, December 2026).

## Cloning

```bash
git clone --recurse-submodules https://github.com/TensorLean/TensorLean.git
cd TensorLean
```

- `proofs/` is a git submodule (`TensorLean/TensorLean.proof`) holding the
  exported proofs. If you cloned without `--recurse-submodules`:

  ```bash
  git submodule update --init --recursive
  ```

  Without it the README's `python3 proofs/tools/verify.py --build` step cannot
  run, since `proofs/` stays empty.
- The Lean toolchain is pinned by the `lean-toolchain` files to
  `leanprover/lean4:v4.34.1`. Install it with elan if you have no Lean on the
  machine:

  ```bash
  curl -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh | sh
  lean --version   # should report 4.34.1 inside the repo
  ```

## Tests run

There is no separate test runner: for a Lean project, **`lake build` is the
test suite** — it elaborates every file and kernel-checks every definition and
proof. The two Lake packages are `lean/` (the PtxSem proof-checking core) and
`specs/` (the kernel specifications).

On the host:

```bash
lake -d lean exe cache get   # fetch deps + prebuilt mathlib oleans (~8 GB)
lake -d lean build          # proof-check the core (PtxSem, Frontend, Spec, Reconstruct, ...)
lake -d specs build         # proof-check the kernel specs (FA2, FA3, FA4, DeepGEMM)
```

Or in a CPU-only Podman container (no GPU needed):

```bash
./podman-tensorlean.sh build
./podman-tensorlean.sh check   # same steps; per-stage logs in logs/
```

Results in this checkout:

| Stage | Command | Result |
|---|---|---|
| 1 | `lake exe cache get` (in `lean/`) | 8,908 mathlib oleans, ~7.8 GB |
| 2 | `lake build` (in `lean/`) | **4,020 jobs, success** (final target `ProofCore`) |
| 3 | `lake build` (in `specs/`) | **2,690 jobs, success** |

- No `sorry` warnings in either build log: the proofs are complete.
- 3,065 linter warnings (unused `simp` args, deprecated lemmas, unused
  variables), 0 errors.
- The `proofs/tools/verify.py` step from the README was not run because the
  `proofs/` submodule is empty in this checkout.

## Lessons learned

1. **Nothing in this repo runs on a GPU.** The GPU kernels are modelled and
   verified (PTX operational semantics, symbolic execution, certificates), never
   executed. A GPU is not needed to build or test the repo; the RTX 3060 on this
   machine is irrelevant to it (and it is sm_86, so it could not even run the
   SM90/SM100 kernels that are specified here). The GPU container was removed.
2. **The mathlib cache is mandatory in practice.** Without
   `lake exe cache get`, first builds compile all of mathlib from source
   (hours). With it, only the repo's own files are elaborated.
3. **The mathlib cache server is flaky and the cache is re-fetched per run.**
   It dropped 5 of 8,908 files (curl partial-transfer). Re-running
   `cache get` only fetches the missing files, so a retry loop in the fetch
   step is worth it. The cache markers live under `$HOME/.cache/mathlib`
   inside the container, which is ephemeral by default; `podman-tensorlean.sh`
   mounts a host directory (`.cache/mathlib`) there so later runs skip the
   ~8 GB re-download.
4. **Container prerequisites for the build** (beyond Lean itself):
   - `unzip` — the cvc5 dependency unpacks a prebuilt solver zip;
   - `gcc` + `libc6-dev` + `libgomp1` — Lean compiles C code for
     `@[implemented_by]` functions and `native_decide`;
   - `git`, `curl`, `python3`.
5. **Lake can mark a failed target as up-to-date.** After the cvc5 extraction
   failed once, a later run skipped it even though its output directory did not
   exist. Fix: extract the zip manually
   (`unzip -d lean/.lake/packages/cvc5 lean/.lake/packages/cvc5/cvc5-Linux-x86_64-static.zip`)
   and rebuild.
6. **Build `lean/` before `specs/`.** `specs/lakefile.toml` sets
   `packagesDir = "../lean/.lake/packages"`, so the specs package reuses the
   dependencies materialized by the core package.
7. **Budget disk and time.** The build tree reaches ~11 GB (`lean/.lake`,
   mostly mathlib oleans). The slowest single elaborations were
   `Reconstruct.CertTactic` (454 s) in the core and FlashAttention-3's
   `flash_fwd_kernel_sm90` (452 s) in the specs.
8. **Incremental builds pay off.** Reruns after a failure replay finished
   modules instead of rechecking them, so fixing one missing tool only costs
   the remaining work.
