# SPIR-V port mirror (`tensorverify/spirv/`)

Mirror of every file the SPIR-V port changes in the TensorLean repo
(`/home/emchan/TensorLean`, branch `spirv-port-attempt`, base: local `main` at
`d83b242`; nothing is ever pushed). Kept in sync by
`sync-from-tensorlean.sh` — run it after each landed TensorLean increment, then
commit the result here.

## Layout

| Path | What it is |
|---|---|
| `SPIRV_PORT.md` | Port plan, trust boundaries, §7 gap list (source of truth for "finished") |
| `lean/PtxSem/Spirv/*.lean` | The port's new modules: `Syntax`, `Semantics`, `Workgroup`, `Symbolic`, `Theory`, `Bridge`, `Vulkan`, `SymArray` (in progress) |
| `lean/PtxSem/Symbolic/SymRegs.lean`, `SymTerm.lean` | Full copies of the two *upstream* files the port touches |
| `upstream-changes.patch` | Exact diff of those two upstream files vs. the branch point — attribute-only (`@[expose]`) additions, no logic changes |
| `local-env/` | Environment plumbing modified but uncommitted in TensorLean (`.gitignore`, `README-tensorlean.md`, `podman-tensorlean.sh`: mathlib-cache persistence for the container build); not part of the proof footprint |

## Sync

```sh
./sync-from-tensorlean.sh        # copies current state from /home/emchan/TensorLean
cd /home/emchan/researchagent && git commit -am "sync spirv mirror"
```

Override the source checkout with `TENSORLEAN_SRC=/path/to/TensorLean`.

## Verification standard (per increment, recorded in `../PROGRESS.md`)

- `LAKE_JOBS=2 lake -d lean build` in container `localhost/tensorlean-lean:4.34.1` → exit 0
- `grep -R "sorry\|admit" lean/PtxSem/Spirv/` → no matches
- `#print axioms` on new theorems → no `sorryAx`
