{% raw %}
# Changelog

Generated 2026-12-24 from the working tree on branch `main` (674 commits). Commit hashes link to https://github.com/emchan/researchagent/commit/<hash>; working-tree entries link by relative path. Published site: https://emchan.github.io/researchagent/.

## Working tree (uncommitted)

### PROGRESS.md

- `modified` [PROGRESS.md](PROGRESS.md)

### README.md

- `modified` [README.md](README.md)

### academy

- `modified` [academy/README.md](academy/README.md)
- `modified` [academy/academy-qwen4-35B-A3B-2026-12-23.html](academy/academy-qwen4-35B-A3B-2026-12-23.html)
- `modified` [academy/helpers/make_academy_html.py](academy/helpers/make_academy_html.py)
- `modified` [academy/index.html](academy/index.html)
- `modified` [academy/sources/00-anatomy-of-an-agent.md](academy/sources/00-anatomy-of-an-agent.md)
- `modified` [academy/sources/02-parallelism-and-gpus.md](academy/sources/02-parallelism-and-gpus.md)
- `deleted` [academy/sources/07-quantum-computing.md](academy/sources/07-quantum-computing.md)
- `deleted` [academy/sources/08-networking-and-collectives.md](academy/sources/08-networking-and-collectives.md)
- `deleted` [academy/sources/09-textbook-cpus-mips-riscv.md](academy/sources/09-textbook-cpus-mips-riscv.md)
- `deleted` [academy/sources/10-open-source-gpu-vortex.md](academy/sources/10-open-source-gpu-vortex.md)
- `deleted` [academy/sources/11-pytorch-gemm-dispatch-to-doorbell.md](academy/sources/11-pytorch-gemm-dispatch-to-doorbell.md)
- `deleted` [academy/sources/12-gvisor-vs-user-mode-linux.md](academy/sources/12-gvisor-vs-user-mode-linux.md)
- `deleted` [academy/sources/13-agent-harnesses-subagents-swarms.md](academy/sources/13-agent-harnesses-subagents-swarms.md)
- `deleted` [academy/sources/14-network-topologies-fat-tree-dragonfly-torus.md](academy/sources/14-network-topologies-fat-tree-dragonfly-torus.md)
- `deleted` [academy/sources/15-compilers-optimization-fusion.md](academy/sources/15-compilers-optimization-fusion.md)
- `deleted` [academy/sources/16-agent-crash-dumps-replay-recovery.md](academy/sources/16-agent-crash-dumps-replay-recovery.md)
- `deleted` [academy/sources/17-rust-vs-cpp-agent-bug-finding.md](academy/sources/17-rust-vs-cpp-agent-bug-finding.md)
- `deleted` [academy/sources/18-cpu-roles-taxonomy.md](academy/sources/18-cpu-roles-taxonomy.md)
- `deleted` [academy/sources/19-cpu-features-containers-and-rust.md](academy/sources/19-cpu-features-containers-and-rust.md)
- `new` [academy/academy-qwen4-35B-A3B-2026-12-24.html](academy/academy-qwen4-35B-A3B-2026-12-24.html)
- `new` [academy/anatomy-of-an-agent-figure.html](academy/anatomy-of-an-agent-figure.html)
- `new` [academy/helpers/make_anatomy_figure.py](academy/helpers/make_anatomy_figure.py)
- `new` [academy/helpers/make_tensor_parallel_anim.py](academy/helpers/make_tensor_parallel_anim.py)
- `new` [academy/sources/07-compilers-optimization-fusion.md](academy/sources/07-compilers-optimization-fusion.md)
- `new` [academy/sources/08-pytorch-gemm-dispatch-to-doorbell.md](academy/sources/08-pytorch-gemm-dispatch-to-doorbell.md)
- `new` [academy/sources/09-networking-and-collectives.md](academy/sources/09-networking-and-collectives.md)
- `new` [academy/sources/10-network-topologies-fat-tree-dragonfly-torus.md](academy/sources/10-network-topologies-fat-tree-dragonfly-torus.md)
- `new` [academy/sources/11-gvisor-vs-user-mode-linux.md](academy/sources/11-gvisor-vs-user-mode-linux.md)
- `new` [academy/sources/12-cpu-features-containers-and-rust.md](academy/sources/12-cpu-features-containers-and-rust.md)
- `new` [academy/sources/13-cpu-roles-taxonomy.md](academy/sources/13-cpu-roles-taxonomy.md)
- `new` [academy/sources/14-textbook-cpus-mips-riscv.md](academy/sources/14-textbook-cpus-mips-riscv.md)
- `new` [academy/sources/15-open-source-gpu-vortex.md](academy/sources/15-open-source-gpu-vortex.md)
- `new` [academy/sources/16-quantum-computing.md](academy/sources/16-quantum-computing.md)
- `new` [academy/sources/17-agent-harnesses-subagents-swarms.md](academy/sources/17-agent-harnesses-subagents-swarms.md)
- `new` [academy/sources/18-agent-crash-dumps-replay-recovery.md](academy/sources/18-agent-crash-dumps-replay-recovery.md)
- `new` [academy/sources/19-rust-vs-cpp-agent-bug-finding.md](academy/sources/19-rust-vs-cpp-agent-bug-finding.md)
- `new` [academy/tensor-parallel-animation.html](academy/tensor-parallel-animation.html)

### build_index.py

- `modified` [build_index.py](build_index.py)

### changelog.md

- `modified` [changelog.md](changelog.md)

### index.html

- `modified` [index.html](index.html)

## Committed history

### 2026-12-23 (12 commits)

- [a7df4c4](https://github.com/emchan/researchagent/commit/a7df4c4) disruptive source 25: security-bug market size + CPU requirements for finding/backporting/verifying
- [cb1ebde](https://github.com/emchan/researchagent/commit/cb1ebde) academy ch19: CPU features for containers vs Rust
- [94ae891](https://github.com/emchan/researchagent/commit/94ae891) academy ch18: the many roles of the CPU (taxonomy + customer segments)
- [083f6e4](https://github.com/emchan/researchagent/commit/083f6e4) academy ch17: does Rust change how agents search for bugs vs C/C++
- [91fb134](https://github.com/emchan/researchagent/commit/91fb134) academy ch16: agent crash dumps, record-and-replay, and state recovery
- [2d73ffd](https://github.com/emchan/researchagent/commit/2d73ffd) add pre-commit Jekyll/Liquid breaker hook (check_jekyll.py + .githooks/pre-commit)
- [b166029](https://github.com/emchan/researchagent/commit/b166029) fix Jekyll breaker: wrap changelog.md in a Liquid raw block; generator emits the wrapper (stray tag-open braces in commit subjects had aborted the build)
- [33e74f2](https://github.com/emchan/researchagent/commit/33e74f2) host wave: root index interactive project map (academy-centered hub-and-ring); README networking row + end-of-wave publication policy; academy ch15 + disruptive src23 indexes regenerated; podman goal-mode doubleagent directive
- [6346839](https://github.com/emchan/researchagent/commit/6346839) host wave: academy ch13-14, disruptive src20-22, hwaccel training-collapse; Jekyll build clean
- [23b7618](https://github.com/emchan/researchagent/commit/23b7618) changelog: regenerate post-merge (664 reachable commits incl. draft lineage)
- [81e357e](https://github.com/emchan/researchagent/commit/81e357e) merge draft (stale unrelated-history lineage; main tree kept, draft tip preserved via backup branch)
- [19ae4ff](https://github.com/emchan/researchagent/commit/19ae4ff) host wave: hwaccel doc panels (hw-bugs/agent-discovery, container-agent-path, dpu-ipu-nic + Vera/BlueField agent protection, containerization problems, network isolation), academy ch11-12 (GEMM dispatch-to-doorbell, gVisor vs UML), llm numerics note, disruptive 19 trusted foundry/packaging, agentomics subproject + TCO calculator, evolution, tensorverify SPIR-V increments, changelog generator, root search/outline/date fixes, gate race fix

### 2026-12-22 (3 commits)

- [4adf7c1](https://github.com/emchan/researchagent/commit/4adf7c1) aihw: neural branch predictor section; agentic Ch20: harness container-lifecycle census
- [e5fa232](https://github.com/emchan/researchagent/commit/e5fa232) merge origin/draft: tensorverify spirv/ extraction (tensorlean-spirv)
- [6ab9251](https://github.com/emchan/researchagent/commit/6ab9251) host wave: repo-wide bare-URL linking, isagent row/caption fixes, aihw highlighting, Vera neural-BP research, Artificial Analysis follow, doubleagent gates

### 2026-12-21 (18 commits)

- [fb30ee7](https://github.com/emchan/researchagent/commit/fb30ee7) tensorverify: extract spirv/ to its own repo (tensorlean-spirv)
- [230e958](https://github.com/emchan/researchagent/commit/230e958) docs: fix references left stale by the Academy extraction (8839fec)
- [8c32639](https://github.com/emchan/researchagent/commit/8c32639) tensorverify: retire references/cdna5-isa.pdf -> articles.db
- [1d03d6e](https://github.com/emchan/researchagent/commit/1d03d6e) hwaccel: remove static analysis entirely (wasn't useful)
- [4d51025](https://github.com/emchan/researchagent/commit/4d51025) merge origin/main: tensorverify BUGS.md#6 (memory ruled out at every level)
- [b66f887](https://github.com/emchan/researchagent/commit/b66f887) Token ledger refresh (18 waves; input 752.4M / output 5.9M / thinking 7.7M) + academy asm/c syntax highlighting (MIPS, RISC-V, Vortex/OpenCL token classes)
- [18af160](https://github.com/emchan/researchagent/commit/18af160) Token ledger refresh (18 waves; input 752.4M / output 5.9M / thinking 7.7M) + academy asm/c syntax highlighting (MIPS, RISC-V, Vortex/OpenCL token classes)
- [6bcaf4e](https://github.com/emchan/researchagent/commit/6bcaf4e) tensorverify: BUGS.md#6 — ruled out memory on every level (journal/heap/logs/OOM-killer); watchdog-progress failure, ~21.5GB heap free at every crash
- [1328a50](https://github.com/emchan/researchagent/commit/1328a50) Regenerate stale subproject indexes: academy +2 chapters (MIPS/RISC-V, Vortex GPU), isagent/evolution/root date+style sync; gate 0 FAIL
- [aa15898](https://github.com/emchan/researchagent/commit/aa15898) Regenerate stale subproject indexes: academy +2 chapters (MIPS/RISC-V, Vortex GPU), isagent/evolution/root date+style sync; gate 0 FAIL
- [9cdd2f4](https://github.com/emchan/researchagent/commit/9cdd2f4) merge origin/main: tensorverify ggml-shader corpus decoder fixes (900faee)
- [b861cf4](https://github.com/emchan/researchagent/commit/b861cf4) merge origin/main: tensorverify ggml-shader corpus decoder fixes (d9d2485)
- [e757260](https://github.com/emchan/researchagent/commit/e757260) disruptive template link-depth fix: ../../ in template + generator normalization (gate 0 FAIL)
- [d99cfb7](https://github.com/emchan/researchagent/commit/d99cfb7) disruptive template link-depth fix: ../../ in template + generator normalization (gate 0 FAIL)
- [b8ee8bd](https://github.com/emchan/researchagent/commit/b8ee8bd) merge origin/main: tensorverify SPIR-V validation wave (15 commits) into main
- [93cb0c9](https://github.com/emchan/researchagent/commit/93cb0c9) merge origin/main: tensorverify SPIR-V validation wave (15 commits) into main
- [8451684](https://github.com/emchan/researchagent/commit/8451684) disruptive deep-dive wave: 16 new topics (sources 03-18) + template/anchor fixes
- [e8fd7fe](https://github.com/emchan/researchagent/commit/e8fd7fe) disruptive deep-dive wave: 16 new topics (sources 03-18) + template/anchor fixes

### 2026-12-20 (37 commits)

- [900faee](https://github.com/emchan/researchagent/commit/900faee) tensorverify: model vs ggml's1791-shader corpus —5 decoder/model fixes (typeMatrix, CopyLogical, SRem/SMod semantics, non-clustered group ops), decode374→638, spirv-val cross-check (no shipping SPIR-V structural bugs), GPU hang finding BUGS.md#6 (intermittent, backend-independent)
- [d9d2485](https://github.com/emchan/researchagent/commit/d9d2485) tensorverify: model vs ggml's1791-shader corpus —5 decoder/model fixes (typeMatrix, CopyLogical, SRem/SMod semantics, non-clustered group ops), decode374→638, spirv-val cross-check (no shipping SPIR-V structural bugs), GPU hang finding BUGS.md#6 (intermittent, backend-independent)
- [3beb993](https://github.com/emchan/researchagent/commit/3beb993) tensorverify: Khronos SPIR-V grammar files (spirv.core.grammar.json1.6rev9, extinst.glsl.std.450) for the producer
- [7c96b4a](https://github.com/emchan/researchagent/commit/7c96b4a) tensorverify: pre-filing checks — software freshness vs upstream (CTS/llama.cpp current; Mesa & NVIDIA behind) and duplicate search across llama.cpp/CTS/Mesa/NVIDIA trackers (no duplicates)
- [0190815](https://github.com/emchan/researchagent/commit/0190815) tensorverify: self-contained upstream repro cases for all five validation bugs (verified on NVIDIA+Intel) + repro script fixes
- [ca32bd7](https://github.com/emchan/researchagent/commit/ca32bd7) tensorverify: self-contained upstream repro cases for all five validation bugs (verified on NVIDIA+Intel) + repro script fixes
- [9d7ad9b](https://github.com/emchan/researchagent/commit/9d7ad9b) tensorverify: prefix-discharge step — fixed spec-constant skip, fits-bool, multi-index accessChain lowering; proved the exec boundary (collective at pc9803 blocks all FA windows); window cascade re-proved at 9933
- [42c432f](https://github.com/emchan/researchagent/commit/42c432f) tensorverify: prefix-discharge step — fixed spec-constant skip, fits-bool, multi-index accessChain lowering; proved the exec boundary (collective at pc9803 blocks all FA windows); window cascade re-proved at 9933
- [5af41f3](https://github.com/emchan/researchagent/commit/5af41f3) tensorverify: BUGS.md — five findings from the3-driver Vulkan FA validation (ANV OOB-write bug, NVIDIA pipeline-creation crashes, CTS runner segfaults, descriptor-pool spec gap, test nondeterminism)
- [1a761f2](https://github.com/emchan/researchagent/commit/1a761f2) tensorverify: NVIDIA CTS baseline final — 30030 pass / 0 fail / 39603 not-supported of 69638 (5 runner-crash exclusions); chunked runner committed
- [1c93b2b](https://github.com/emchan/researchagent/commit/1c93b2b) tensorverify: NVIDIA CTS baseline final — 30030 pass / 0 fail / 39603 not-supported of 69638 (5 runner-crash exclusions); chunked runner committed
- [fa817e5](https://github.com/emchan/researchagent/commit/fa817e5) Academy ch09/10 (MIPS/RISC-V + Vortex GPU) + evolution subproject + GDP articles.db tooling
- [b194982](https://github.com/emchan/researchagent/commit/b194982) Academy ch09/10 (MIPS/RISC-V + Vortex GPU) + evolution subproject + GDP articles.db tooling
- [c226d28](https://github.com/emchan/researchagent/commit/c226d28) tensorverify: concrete FA-region instance (floatBin/glslApp facts discharged by native evaluation) + RADV/ACO trust statement resolved in SPIRV_PORT.md Q9
- [660bf97](https://github.com/emchan/researchagent/commit/660bf97) tensorverify: concrete FA-region instance (floatBin/glslApp facts discharged by native evaluation) + RADV/ACO trust statement resolved in SPIRV_PORT.md Q9
- [7f25fb8](https://github.com/emchan/researchagent/commit/7f25fb8) tensorverify: generalized window theorem for the real FA region (faRegion_exec, standard axioms) + fixed Decode.lean OpExtInst field-swap bug found by executing the decoded module
- [31473e8](https://github.com/emchan/researchagent/commit/31473e8) tensorverify: generalized window theorem for the real FA region (faRegion_exec, standard axioms) + fixed Decode.lean OpExtInst field-swap bug found by executing the decoded module
- [a43b29b](https://github.com/emchan/researchagent/commit/a43b29b) tensorverify: reconstructed SPIR-V port build + first concrete theorems on real fa_scalar_fp32.spv (decodeLinked ok, cfResolved, noExactWindow) + Route B sweep bugs (Flags bit2, scale pre-division)
- [3ae4af4](https://github.com/emchan/researchagent/commit/3ae4af4) tensorverify: reconstructed SPIR-V port build + first concrete theorems on real fa_scalar_fp32.spv (decodeLinked ok, cfResolved, noExactWindow) + Route B sweep bugs (Flags bit2, scale pre-division)
- [417aea5](https://github.com/emchan/researchagent/commit/417aea5) tensorverify: Vulkan validation on NVIDIA+Intel — reports, tooling, and a verified ggml/ANV OOB-write bug (hsk=512 nh=6)
- [b103e56](https://github.com/emchan/researchagent/commit/b103e56) tensorverify: Vulkan validation on NVIDIA+Intel — reports, tooling, and a verified ggml/ANV OOB-write bug (hsk=512 nh=6)
- [abd8af6](https://github.com/emchan/researchagent/commit/abd8af6) tensorverify: RADV/ACO validation executed on AMD GPU — CTS 0/69638 Fail, Route A 6188 OK, Route B 3/3 PASS + 2 recorded extension gaps
- [9ef8c70](https://github.com/emchan/researchagent/commit/9ef8c70) tensorverify: RADV/ACO validation executed on AMD GPU — CTS 0/69638 Fail, Route A 6188 OK, Route B 3/3 PASS + 2 recorded extension gaps
- [024a9e0](https://github.com/emchan/researchagent/commit/024a9e0) tensorverify: RADV/ACO validation handoff — restart on AMD GPU machine, runbook is the starting point
- [b922d92](https://github.com/emchan/researchagent/commit/b922d92) tensorverify: RADV/ACO validation handoff — restart on AMD GPU machine, runbook is the starting point
- [9f62bd7](https://github.com/emchan/researchagent/commit/9f62bd7) tensorverify: RADV/ACO validation attempted — blocked on missing AMD GPU; runbook + device probe prepared
- [076a721](https://github.com/emchan/researchagent/commit/076a721) tensorverify: RADV/ACO validation attempted — blocked on missing AMD GPU; runbook + device probe prepared
- [669c239](https://github.com/emchan/researchagent/commit/669c239) tensorverify: increment #16 — all five ggml modules decode; correspondence = cfResolved ∧ FA state ∧ readback
- [979d60e](https://github.com/emchan/researchagent/commit/979d60e) tensorverify: increment #16 — all five ggml modules decode; correspondence = cfResolved ∧ FA state ∧ readback
- [bb23751](https://github.com/emchan/researchagent/commit/bb23751) tensorverify: correspondence theorem — decoded module's exec reaches the FA reference state
- [51c6df1](https://github.com/emchan/researchagent/commit/51c6df1) tensorverify: correspondence theorem — decoded module's exec reaches the FA reference state
- [5590e30](https://github.com/emchan/researchagent/commit/5590e30) tensorverify: add SPIR-V-port-summary link; retire per-article references/ HTML -> articles.db
- [c3519f3](https://github.com/emchan/researchagent/commit/c3519f3) tensorverify: add SPIR-V-port-summary link; retire per-article references/ HTML -> articles.db
- [3e12e49](https://github.com/emchan/researchagent/commit/3e12e49) tensorverify: correspondence preparation — link internals exposed (no theorem yet)
- [f0139ca](https://github.com/emchan/researchagent/commit/f0139ca) tensorverify: correspondence preparation — link internals exposed (no theorem yet)
- [311852f](https://github.com/emchan/researchagent/commit/311852f) tensorverify: increment #15 — SPIR-V decoder end-to-end on the scalar path
- [47a55f1](https://github.com/emchan/researchagent/commit/47a55f1) tensorverify: increment #15 — SPIR-V decoder end-to-end on the scalar path

### 2026-12-19 (73 commits)

- [3bb6790](https://github.com/emchan/researchagent/commit/3bb6790) tensorverify: increment #14 — SPIR-V structural normalisation (part 1: inliner)
- [f104d50](https://github.com/emchan/researchagent/commit/f104d50) tensorverify: increment #14 — SPIR-V structural normalisation (part 1: inliner)
- [f81e526](https://github.com/emchan/researchagent/commit/f81e526) tensorverify: increment #13 — SPIR-V opcode completion (decl-skip, type resolution)
- [1567342](https://github.com/emchan/researchagent/commit/1567342) tensorverify: increment #13 — SPIR-V opcode completion (decl-skip, type resolution)
- [c484ed6](https://github.com/emchan/researchagent/commit/c484ed6) tensorverify: increment #12 — SPIR-V opcode → Op mapping (decodeOp)
- [f0f2a1e](https://github.com/emchan/researchagent/commit/f0f2a1e) tensorverify: increment #12 — SPIR-V opcode → Op mapping (decodeOp)
- [2136b0b](https://github.com/emchan/researchagent/commit/2136b0b) tensorverify: increment #11 — SPIR-V binary decoder foundation
- [a10ade1](https://github.com/emchan/researchagent/commit/a10ade1) tensorverify: increment #11 — SPIR-V binary decoder foundation
- [d491c68](https://github.com/emchan/researchagent/commit/d491c68) tensorverify: complete Vulkan flash-attention fix strategy (Bugs #1–#5)
- [566c300](https://github.com/emchan/researchagent/commit/566c300) tensorverify: complete Vulkan flash-attention fix strategy (Bugs #1–#5)
- [27cd3be](https://github.com/emchan/researchagent/commit/27cd3be) tensorverify: document GGML Vulkan flash attention lowering to SPIR-V
- [7f5f794](https://github.com/emchan/researchagent/commit/7f5f794) tensorverify: complete fix strategy Phase 4 — implement glslCore interval functions
- [39c2b48](https://github.com/emchan/researchagent/commit/39c2b48) tensorverify: complete fix strategy for Bugs #3 and #4
- [b4afe29](https://github.com/emchan/researchagent/commit/b4afe29) tensorverify: fix Bug #2 — add NEG_FLT_MAX_OVER_2 constants
- [e979faa](https://github.com/emchan/researchagent/commit/e979faa) tensorverify: partial fix for Bug #3 — interval arithmetic for tanh
- [1e97b28](https://github.com/emchan/researchagent/commit/1e97b28) tensorverify: partial fix for Bug #4 — interval arithmetic for exp
- [7dcef14](https://github.com/emchan/researchagent/commit/7dcef14) tensorverify: fix Bug #5 — model fused multiply-add in formal proof
- [0b684ca](https://github.com/emchan/researchagent/commit/0b684ca) tensorverify: coverage classification — all GAPS opcodes moved to MODELLED
- [e03e8a3](https://github.com/emchan/researchagent/commit/e03e8a3) tensorverify: vulkan flash attention proof findings — 5 bugs found
- [a971738](https://github.com/emchan/researchagent/commit/a971738) tensorverify: GLSL std.450 tail increment #9 (fext2/ffma/iumin, FAbs/Round vector)
- [0c53310](https://github.com/emchan/researchagent/commit/0c53310) tensorverify: GLSL std.450 tail increment #9 (fext2/ffma/iumin, FAbs/Round vector)
- [807a082](https://github.com/emchan/researchagent/commit/807a082) Honest table-wrap census + hwaccel swot column fix
- [9fd6183](https://github.com/emchan/researchagent/commit/9fd6183) Honest table-wrap census + hwaccel swot column fix
- [a919eee](https://github.com/emchan/researchagent/commit/a919eee) merge origin/main: subgroup tail increment #8 + GLSL std.450 tail increment #9
- [d2a3632](https://github.com/emchan/researchagent/commit/d2a3632) merge origin/main: subgroup tail increment #8 + GLSL std.450 tail increment #9
- [c064c26](https://github.com/emchan/researchagent/commit/c064c26) merge draft into main (tree-identical: 331d083 == ed97ff3)
- [296b447](https://github.com/emchan/researchagent/commit/296b447) merge draft into main (tree-identical: 541395e == 84b41c3)
- [6e10786](https://github.com/emchan/researchagent/commit/6e10786) isagent chapter-6 label rename + host verification entry
- [a23c477](https://github.com/emchan/researchagent/commit/a23c477) isagent chapter-6 label rename + host verification entry
- [d36cddf](https://github.com/emchan/researchagent/commit/d36cddf) merge draft: subgroup tail increment #8 (TensorLean 5c81c02)
- [1a4db08](https://github.com/emchan/researchagent/commit/1a4db08) merge draft: subgroup tail increment #8 (TensorLean 5c81c02)
- [5ee43ba](https://github.com/emchan/researchagent/commit/5ee43ba) tensorverify: subgroup tail increment #8 (5c81c02) — PROGRESS entry + synced modules
- [fa1d8b9](https://github.com/emchan/researchagent/commit/fa1d8b9) tensorverify: subgroup tail increment #8 (5c81c02) — PROGRESS entry + synced modules
- [3059459](https://github.com/emchan/researchagent/commit/3059459) merge draft: GLSL std.450 tail increment #9 (TensorLean 1d6b404)
- [c61d621](https://github.com/emchan/researchagent/commit/c61d621) merge draft: GLSL std.450 tail increment #9 (TensorLean 1d6b404)
- [217d985](https://github.com/emchan/researchagent/commit/217d985) merge origin/draft: sidebar banner fixes (331d083) with gap-9 increment (0af7e51)
- [a89e2a2](https://github.com/emchan/researchagent/commit/a89e2a2) merge origin/draft: sidebar banner fixes (541395e) with gap-9 increment (71a64a8)
- [0af7e51](https://github.com/emchan/researchagent/commit/0af7e51) tensorverify: GLSL std.450 tail increment #9 (1d6b404) — PROGRESS entry + synced modules + coverage note
- [71a64a8](https://github.com/emchan/researchagent/commit/71a64a8) tensorverify: GLSL std.450 tail increment #9 (1d6b404) — PROGRESS entry + synced modules + coverage note
- [331d083](https://github.com/emchan/researchagent/commit/331d083) Align banner column with content on sidebar pages
- [541395e](https://github.com/emchan/researchagent/commit/541395e) Align banner column with content on sidebar pages
- [ed97ff3](https://github.com/emchan/researchagent/commit/ed97ff3) Align banner column with content on sidebar pages
- [84b41c3](https://github.com/emchan/researchagent/commit/84b41c3) Align banner column with content on sidebar pages
- [0f97e4a](https://github.com/emchan/researchagent/commit/0f97e4a) merge draft: float family increment #7 (TensorLean a6a9542)
- [ec20580](https://github.com/emchan/researchagent/commit/ec20580) merge draft: float family increment #7 (TensorLean a6a9542)
- [578359f](https://github.com/emchan/researchagent/commit/578359f) tensorverify: float family increment #7 (a6a9542) — PROGRESS entry + synced modules + regenerated coverage
- [ffa4ce9](https://github.com/emchan/researchagent/commit/ffa4ce9) tensorverify: float family increment #7 (a6a9542) — PROGRESS entry + synced modules + regenerated coverage
- [ffbbc2a](https://github.com/emchan/researchagent/commit/ffbbc2a) merge draft: flash attention study COMPLETE (capstone document)
- [1902c8d](https://github.com/emchan/researchagent/commit/1902c8d) merge draft: flash attention study COMPLETE (capstone document)
- [1214402](https://github.com/emchan/researchagent/commit/1214402) tensorverify: flash attention study COMPLETE — capstone document closing the 2026-12-15 queued note
- [dc9de45](https://github.com/emchan/researchagent/commit/dc9de45) tensorverify: flash attention study COMPLETE — capstone document closing the 2026-12-15 queued note
- [3f054b5](https://github.com/emchan/researchagent/commit/3f054b5) merge draft: SPIR-V producer decision (glslang) + ggml FA coverage evidence
- [5a962b1](https://github.com/emchan/researchagent/commit/5a962b1) merge draft: SPIR-V producer decision (glslang) + ggml FA coverage evidence
- [61f1426](https://github.com/emchan/researchagent/commit/61f1426) merge origin/draft: table-wrapper fixes (ab7f659) with producer decision (d21da71)
- [49b9a17](https://github.com/emchan/researchagent/commit/49b9a17) merge origin/draft: table-wrapper fixes (70cbac5) with producer decision (822eb48)
- [d21da71](https://github.com/emchan/researchagent/commit/d21da71) tensorverify: SPIR-V producer decision (glslang) + ggml FA coverage evidence
- [822eb48](https://github.com/emchan/researchagent/commit/822eb48) tensorverify: SPIR-V producer decision (glslang) + ggml FA coverage evidence
- [34376b6](https://github.com/emchan/researchagent/commit/34376b6) Merge branch 'draft' of https://github.com/emchan/researchagent into draft
- [bd5084c](https://github.com/emchan/researchagent/commit/bd5084c) Merge branch 'draft' of https://github.com/emchan/researchagent into draft
- [ab7f659](https://github.com/emchan/researchagent/commit/ab7f659) Table-wrapper fixes: dedupe agentic scripts, wrap remaining tables
- [70cbac5](https://github.com/emchan/researchagent/commit/70cbac5) Table-wrapper fixes: dedupe agentic scripts, wrap remaining tables
- [ceaf278](https://github.com/emchan/researchagent/commit/ceaf278) merge draft: OpExtInst Clamp / Op.fclamp (TensorLean 45b540e)
- [53dbf6b](https://github.com/emchan/researchagent/commit/53dbf6b) merge draft: OpExtInst Clamp / Op.fclamp (TensorLean 45b540e)
- [0dae818](https://github.com/emchan/researchagent/commit/0dae818) tensorverify: OpExtInst Clamp increment (45b540e) — PROGRESS entry + synced modules
- [2bb74bb](https://github.com/emchan/researchagent/commit/2bb74bb) tensorverify: OpExtInst Clamp increment (45b540e) — PROGRESS entry + synced modules
- [03e292b](https://github.com/emchan/researchagent/commit/03e292b) merge draft: GroupNonUniformAll/Any/Reduce concrete model (TensorLean 3dbbdff)
- [4b88149](https://github.com/emchan/researchagent/commit/4b88149) merge draft: GroupNonUniformAll/Any/Reduce concrete model (TensorLean 3dbbdff)
- [9542b73](https://github.com/emchan/researchagent/commit/9542b73) tensorverify: GroupNonUniformAll/Any/Reduce increment (3dbbdff) — PROGRESS entry + synced modules
- [e889fe6](https://github.com/emchan/researchagent/commit/e889fe6) tensorverify: GroupNonUniformAll/Any/Reduce increment (3dbbdff) — PROGRESS entry + synced modules
- [10186f5](https://github.com/emchan/researchagent/commit/10186f5) merge draft: packed dot mirror increment (TensorLean 26245f9)
- [2403fc4](https://github.com/emchan/researchagent/commit/2403fc4) merge draft: packed dot mirror increment (TensorLean 26245f9)
- [cf11b65](https://github.com/emchan/researchagent/commit/cf11b65) tensorverify: packed dot mirror increment (26245f9) — PROGRESS entry + synced modules
- [90c9dc2](https://github.com/emchan/researchagent/commit/90c9dc2) tensorverify: packed dot mirror increment (26245f9) — PROGRESS entry + synced modules

### 2026-12-18 (44 commits)

- [b941055](https://github.com/emchan/researchagent/commit/b941055) Merge origin/draft (six-increment audit: census/item-6/staleness fixes + audit entry)
- [9acbc6a](https://github.com/emchan/researchagent/commit/9acbc6a) Merge origin/draft (six-increment audit: census/item-6/staleness fixes + audit entry)
- [5e7ea1a](https://github.com/emchan/researchagent/commit/5e7ea1a) tensorverify: audit of six SPIR-V increments — census wording fixes, item-6 marker narrowing, staleness corrections + audit PROGRESS entry
- [de227c5](https://github.com/emchan/researchagent/commit/de227c5) tensorverify: audit of six SPIR-V increments — census wording fixes, item-6 marker narrowing, staleness corrections + audit PROGRESS entry
- [7bf8d68](https://github.com/emchan/researchagent/commit/7bf8d68) Merge origin/draft (FA tile slice: first bounded FA-tile proof, FASlice 1883e01, SPIRV_PORT audit fixes)
- [a04484c](https://github.com/emchan/researchagent/commit/a04484c) Merge origin/draft (FA tile slice: first bounded FA-tile proof, FASlice 1883e01, SPIRV_PORT audit fixes)
- [7f8a777](https://github.com/emchan/researchagent/commit/7f8a777) tensorverify: FA tile slice increment (1883e01) — PROGRESS entry + synced modules
- [1046466](https://github.com/emchan/researchagent/commit/1046466) tensorverify: FA tile slice increment (1883e01) — PROGRESS entry + synced modules
- [32a8d19](https://github.com/emchan/researchagent/commit/32a8d19) Merge origin/draft (ggml-FA path items 1-6: access chains, float ops, subgroup shuffles, exp/tanh, loops, integer dot + quantization)
- [c2d97a3](https://github.com/emchan/researchagent/commit/c2d97a3) Merge origin/draft (ggml-FA path items 1-6: access chains, float ops, subgroup shuffles, exp/tanh, loops, integer dot + quantization)
- [4b69cda](https://github.com/emchan/researchagent/commit/4b69cda) tensorverify: integer-dot + quantization increment (17bec90) — PROGRESS entry + synced modules
- [5cdcacc](https://github.com/emchan/researchagent/commit/5cdcacc) tensorverify: integer-dot + quantization increment (17bec90) — PROGRESS entry + synced modules
- [e7fe989](https://github.com/emchan/researchagent/commit/e7fe989) Merge draft into main (overflow fix, academy links, HBM wafer-area tax)
- [1fa0546](https://github.com/emchan/researchagent/commit/1fa0546) Merge draft into main (overflow fix, academy links, HBM wafer-area tax)
- [214ac88](https://github.com/emchan/researchagent/commit/214ac88) Narrow-viewport overflow fix, academy link repair, aihw HBM wafer-area tax
- [14c7e99](https://github.com/emchan/researchagent/commit/14c7e99) Narrow-viewport overflow fix, academy link repair, aihw HBM wafer-area tax
- [12f0307](https://github.com/emchan/researchagent/commit/12f0307) Merge draft (open-item fixes: narrow menus, table floor)
- [2ad112e](https://github.com/emchan/researchagent/commit/2ad112e) Merge draft (open-item fixes: narrow menus, table floor)
- [0ad22a4](https://github.com/emchan/researchagent/commit/0ad22a4) Open-item fixes: narrow-viewport menus visible; table cell floor 7em
- [d38c0bc](https://github.com/emchan/researchagent/commit/d38c0bc) Open-item fixes: narrow-viewport menus visible; table cell floor 7em
- [697997c](https://github.com/emchan/researchagent/commit/697997c) Merge draft (tensorverify loop-discipline increment)
- [3723a7d](https://github.com/emchan/researchagent/commit/3723a7d) Merge draft (tensorverify loop-discipline increment)
- [cbbdf8a](https://github.com/emchan/researchagent/commit/cbbdf8a) tensorverify: loop-discipline increment (4692a32) — PROGRESS entry + synced modules
- [ae8b79a](https://github.com/emchan/researchagent/commit/ae8b79a) tensorverify: loop-discipline increment (4692a32) — PROGRESS entry + synced modules
- [4d4f93d](https://github.com/emchan/researchagent/commit/4d4f93d) tensorverify: OpExtInst increment (4b3acf2) — PROGRESS entry + synced modules
- [4a91703](https://github.com/emchan/researchagent/commit/4a91703) tensorverify: OpExtInst increment (4b3acf2) — PROGRESS entry + synced modules
- [daaeb80](https://github.com/emchan/researchagent/commit/daaeb80) Merge draft (theme unification + tracked follows + wave content)
- [08bd4e3](https://github.com/emchan/researchagent/commit/08bd4e3) Merge draft (theme unification + tracked follows + wave content)
- [0cb4b2f](https://github.com/emchan/researchagent/commit/0cb4b2f) Merge branch 'draft' of https://github.com/emchan/researchagent into draft
- [2dcb1f0](https://github.com/emchan/researchagent/commit/2dcb1f0) Merge branch 'draft' of https://github.com/emchan/researchagent into draft
- [9122454](https://github.com/emchan/researchagent/commit/9122454) Unify page themes to root palette; tracked follow: Nidhi Chappell
- [ec12e5c](https://github.com/emchan/researchagent/commit/ec12e5c) Unify page themes to root palette; tracked follow: Nidhi Chappell
- [a7a66a3](https://github.com/emchan/researchagent/commit/a7a66a3) tensorverify: subgroup-collectives increment (f4096e6) — PROGRESS entry + synced modules
- [6dc64a3](https://github.com/emchan/researchagent/commit/6dc64a3) tensorverify: subgroup-collectives increment (f4096e6) — PROGRESS entry + synced modules
- [00c7b5d](https://github.com/emchan/researchagent/commit/00c7b5d) tensorverify: fsub/fmul increment (82892d4) — PROGRESS entry + synced modules
- [a13e3a5](https://github.com/emchan/researchagent/commit/a13e3a5) tensorverify: fsub/fmul increment (82892d4) — PROGRESS entry + synced modules
- [ad5636f](https://github.com/emchan/researchagent/commit/ad5636f) tensorverify: OpAccessChain increment (b8d1b58) — PROGRESS entry + synced modules
- [11187b2](https://github.com/emchan/researchagent/commit/11187b2) tensorverify: OpAccessChain increment (b8d1b58) — PROGRESS entry + synced modules
- [9d62e89](https://github.com/emchan/researchagent/commit/9d62e89) Merge origin/main (spirv wave merge commit)
- [4178ef6](https://github.com/emchan/researchagent/commit/4178ef6) Merge origin/main (spirv wave merge commit)
- [0f70fea](https://github.com/emchan/researchagent/commit/0f70fea) Merge origin/draft (spirv vector families + PROGRESS.md liquid fix)
- [fdb0e36](https://github.com/emchan/researchagent/commit/fdb0e36) Merge origin/draft (spirv vector families + PROGRESS.md liquid fix)
- [85372e6](https://github.com/emchan/researchagent/commit/85372e6) Table-cell min-width floor + all-pages audit
- [e42d5b8](https://github.com/emchan/researchagent/commit/e42d5b8) Table-cell min-width floor + all-pages audit

### 2026-12-17 (96 commits)

- [678e2be](https://github.com/emchan/researchagent/commit/678e2be) Merge origin/draft (fix: Liquid double-brace in PROGRESS.md breaking Pages build) into main
- [b5107f5](https://github.com/emchan/researchagent/commit/b5107f5) Merge origin/draft (fix: Liquid double-brace in PROGRESS.md breaking Pages build) into main
- [e7e1270](https://github.com/emchan/researchagent/commit/e7e1270) fix: escape unterminated double-brace in PROGRESS.md (broke GitHub Pages build)
- [8408d38](https://github.com/emchan/researchagent/commit/8408d38) fix: escape unterminated double-brace in PROGRESS.md (broke GitHub Pages build)
- [4f3df14](https://github.com/emchan/researchagent/commit/4f3df14) Merge origin/draft (SPIR-V dominance validation + vector families + queued tasks wave) into main
- [484f1e5](https://github.com/emchan/researchagent/commit/484f1e5) Merge origin/draft (SPIR-V dominance validation + vector families + queued tasks wave) into main
- [3ff6597](https://github.com/emchan/researchagent/commit/3ff6597) spirv: expand SPIR-V-port-summary.html - SPIRV_PORT detail + PTX-vs-SPIR-V proof appendix
- [187b99a](https://github.com/emchan/researchagent/commit/187b99a) spirv: expand SPIR-V-port-summary.html - SPIRV_PORT detail + PTX-vs-SPIR-V proof appendix
- [8b776ff](https://github.com/emchan/researchagent/commit/8b776ff) spirv: queued task done - SPIR-V-port-summary.html (Feynman-style explainer)
- [fdc60f8](https://github.com/emchan/researchagent/commit/fdc60f8) spirv: queued task done - SPIR-V-port-summary.html (Feynman-style explainer)
- [b5427ca](https://github.com/emchan/researchagent/commit/b5427ca) spirv: queued note done - ggml Vulkan flash attention investigation findings
- [154eaa3](https://github.com/emchan/researchagent/commit/154eaa3) spirv: queued note done - ggml Vulkan flash attention investigation findings
- [4415bb4](https://github.com/emchan/researchagent/commit/4415bb4) spirv: queued task done - SPIR-V to PTX mapping (section 3.1 + validation witness)
- [da2d011](https://github.com/emchan/researchagent/commit/da2d011) spirv: queued task done - SPIR-V to PTX mapping (section 3.1 + validation witness)
- [00d46d4](https://github.com/emchan/researchagent/commit/00d46d4) spirv: SPIRV_PORT dominance-remaining consistency fix
- [4318a9a](https://github.com/emchan/researchagent/commit/4318a9a) spirv: SPIRV_PORT dominance-remaining consistency fix
- [83d8655](https://github.com/emchan/researchagent/commit/83d8655) spirv: dominance validation complete (dominates_entry)
- [7958392](https://github.com/emchan/researchagent/commit/7958392) spirv: dominance validation complete (dominates_entry)
- [309cca5](https://github.com/emchan/researchagent/commit/309cca5) spirv: vector float arithmetic (componentwise fbin add/div)
- [84740d0](https://github.com/emchan/researchagent/commit/84740d0) spirv: vector float arithmetic (componentwise fbin add/div)
- [573ac98](https://github.com/emchan/researchagent/commit/573ac98) spirv: vector integer comparisons (componentwise icmp)
- [c992e4e](https://github.com/emchan/researchagent/commit/c992e4e) spirv: vector integer comparisons (componentwise icmp)
- [f053146](https://github.com/emchan/researchagent/commit/f053146) spirv: vector logical not (componentwise xor-with-one)
- [f179a33](https://github.com/emchan/researchagent/commit/f179a33) spirv: vector logical not (componentwise xor-with-one)
- [b6ad5d2](https://github.com/emchan/researchagent/commit/b6ad5d2) spirv: vector logical and/or (width-free component pairs)
- [4e42939](https://github.com/emchan/researchagent/commit/4e42939) spirv: vector logical and/or (width-free component pairs)
- [b6434ec](https://github.com/emchan/researchagent/commit/b6434ec) spirv: bounded dominance discipline (mergesDominate)
- [aa1fc82](https://github.com/emchan/researchagent/commit/aa1fc82) spirv: bounded dominance discipline (mergesDominate)
- [b1601c2](https://github.com/emchan/researchagent/commit/b1601c2) Merge origin/draft (spirv vector/composite waves) into draft
- [333ad2b](https://github.com/emchan/researchagent/commit/333ad2b) Merge origin/draft (spirv vector/composite waves) into draft
- [9d4d8ec](https://github.com/emchan/researchagent/commit/9d4d8ec) Token ledger (root page + README) + wave content updates
- [fdfbdfc](https://github.com/emchan/researchagent/commit/fdfbdfc) Token ledger (root page + README) + wave content updates
- [ecb63b7](https://github.com/emchan/researchagent/commit/ecb63b7) spirv: vector integer arithmetic for all twelve IOps
- [b183342](https://github.com/emchan/researchagent/commit/b183342) spirv: vector integer arithmetic for all twelve IOps
- [a77bd1c](https://github.com/emchan/researchagent/commit/a77bd1c) spirv: bounded nesting discipline (Module.blocksNest)
- [8c63c9d](https://github.com/emchan/researchagent/commit/8c63c9d) spirv: bounded nesting discipline (Module.blocksNest)
- [b4ae7e3](https://github.com/emchan/researchagent/commit/b4ae7e3) spirv: vector integer arithmetic (componentwise ibin)
- [603d500](https://github.com/emchan/researchagent/commit/603d500) spirv: vector integer arithmetic (componentwise ibin)
- [c956510](https://github.com/emchan/researchagent/commit/c956510) spirv: value-level composites (Val.vec, OpComposite*)
- [733a578](https://github.com/emchan/researchagent/commit/733a578) spirv: value-level composites (Val.vec, OpComposite*)
- [2c20c93](https://github.com/emchan/researchagent/commit/2c20c93) Merge main (queue directives: spirv links, compiler notes, evolution illustrations, notes popover, superintelligence section) into draft
- [e9f9ff3](https://github.com/emchan/researchagent/commit/e9f9ff3) Merge main (queue directives: spirv links, compiler notes, evolution illustrations, notes popover, superintelligence section) into draft
- [f00625b](https://github.com/emchan/researchagent/commit/f00625b) Merge origin/draft (tensorverify gap-4 + spirv discipline wave) into draft
- [099e817](https://github.com/emchan/researchagent/commit/099e817) Merge origin/draft (tensorverify gap-4 + spirv discipline wave) into draft
- [ee812b3](https://github.com/emchan/researchagent/commit/ee812b3) Queue directives: spirv links, compiler notes, evolution illustrations, notes popover, superintelligence section
- [63ab4cb](https://github.com/emchan/researchagent/commit/63ab4cb) Queue directives: spirv links, compiler notes, evolution illustrations, notes popover, superintelligence section
- [8e26cba](https://github.com/emchan/researchagent/commit/8e26cba) spirv: back-edge discipline (Module.branchesForward) + cfDiscipline bundle
- [0ecff0d](https://github.com/emchan/researchagent/commit/0ecff0d) spirv: back-edge discipline (Module.branchesForward) + cfDiscipline bundle
- [338e27d](https://github.com/emchan/researchagent/commit/338e27d) spirv: forward-merge discipline (Module.mergesForward) + branchConditional instances
- [2e6a238](https://github.com/emchan/researchagent/commit/2e6a238) spirv: forward-merge discipline (Module.mergesForward) + branchConditional instances
- [c90a01f](https://github.com/emchan/researchagent/commit/c90a01f) tensorverify: gap 4 shape types (TensorLean 946c625)
- [0e1211b](https://github.com/emchan/researchagent/commit/0e1211b) tensorverify: gap 4 shape types (TensorLean 946c625)
- [9ad199f](https://github.com/emchan/researchagent/commit/9ad199f) tensorverify: gap 4 bounded merge validation (TensorLean 35ee37b)
- [d2d288e](https://github.com/emchan/researchagent/commit/d2d288e) tensorverify: gap 4 bounded merge validation (TensorLean 35ee37b)
- [8a47a4e](https://github.com/emchan/researchagent/commit/8a47a4e) tensorverify: gap 4 structured-CF merges + label resolution (TensorLean 01d346a)
- [12fea71](https://github.com/emchan/researchagent/commit/12fea71) tensorverify: gap 4 structured-CF merges + label resolution (TensorLean 01d346a)
- [bac7403](https://github.com/emchan/researchagent/commit/bac7403) tensorverify: gap 4 control flow bounded (TensorLean abfc5ce)
- [fe12897](https://github.com/emchan/researchagent/commit/fe12897) tensorverify: gap 4 control flow bounded (TensorLean abfc5ce)
- [14fbf3d](https://github.com/emchan/researchagent/commit/14fbf3d) tensorverify: gap 4 logical operations (TensorLean 4500cd5)
- [7227e19](https://github.com/emchan/researchagent/commit/7227e19) tensorverify: gap 4 logical operations (TensorLean 4500cd5)
- [c1482ae](https://github.com/emchan/researchagent/commit/c1482ae) tensorverify: gap 4 OpBitcast family (TensorLean 37c50c4)
- [b138a92](https://github.com/emchan/researchagent/commit/b138a92) tensorverify: gap 4 OpBitcast family (TensorLean 37c50c4)
- [99c243e](https://github.com/emchan/researchagent/commit/99c243e) tensorverify: gap 4 integer comparison family (TensorLean 5b2295b)
- [506ef2b](https://github.com/emchan/researchagent/commit/506ef2b) tensorverify: gap 4 integer comparison family (TensorLean 5b2295b)
- [72746d8](https://github.com/emchan/researchagent/commit/72746d8) tensorverify: gap 4 shl/shr symbolic coverage, IOp boundary closed (TensorLean d487403)
- [3be272f](https://github.com/emchan/researchagent/commit/3be272f) tensorverify: gap 4 shl/shr symbolic coverage, IOp boundary closed (TensorLean d487403)
- [101409b](https://github.com/emchan/researchagent/commit/101409b) Merge origin/draft (tensorverify gap-4 div/mod symbolic coverage wave, TensorLean 09d29d8) into main
- [2f29893](https://github.com/emchan/researchagent/commit/2f29893) Merge origin/draft (tensorverify gap-4 div/mod symbolic coverage wave, TensorLean 09d29d8) into main
- [5ab881f](https://github.com/emchan/researchagent/commit/5ab881f) tensorverify: gap 4 div/mod symbolic coverage (TensorLean 09d29d8)
- [cc4834c](https://github.com/emchan/researchagent/commit/cc4834c) tensorverify: gap 4 div/mod symbolic coverage (TensorLean 09d29d8)
- [de2f9fa](https://github.com/emchan/researchagent/commit/de2f9fa) Merge origin/draft (tensorverify gap-3 commuting structure equality + original-rf recovery wave) into main
- [a082d85](https://github.com/emchan/researchagent/commit/a082d85) Merge origin/draft (tensorverify gap-3 commuting structure equality + original-rf recovery wave) into main
- [1252212](https://github.com/emchan/researchagent/commit/1252212) Disruptive: ATE paper reference + survey-paper tracking directive
- [671ec1b](https://github.com/emchan/researchagent/commit/671ec1b) Disruptive: ATE paper reference + survey-paper tracking directive
- [af15da3](https://github.com/emchan/researchagent/commit/af15da3) tensorverify: gap 3 commuting structure equality + original-rf recovery (TensorLean 8d99b48)
- [8944e14](https://github.com/emchan/researchagent/commit/8944e14) tensorverify: gap 3 commuting structure equality + original-rf recovery (TensorLean 8d99b48)
- [3fdb310](https://github.com/emchan/researchagent/commit/3fdb310) tensorverify: shader-call-related + shader-call-order clauses (TensorLean 850e36d)
- [3456f01](https://github.com/emchan/researchagent/commit/3456f01) tensorverify: shader-call-related + shader-call-order clauses (TensorLean 850e36d)
- [2f0247c](https://github.com/emchan/researchagent/commit/2f0247c) tensorverify: inter-thread-HB<SC> + host-HB integration (TensorLean bef843c)
- [8d8e807](https://github.com/emchan/researchagent/commit/8d8e807) tensorverify: inter-thread-HB<SC> + host-HB integration (TensorLean bef843c)
- [9b49071](https://github.com/emchan/researchagent/commit/9b49071) tensorverify: queue SPIR-V-port-summary.html (Feynman-style port explainer)
- [40c155a](https://github.com/emchan/researchagent/commit/40c155a) tensorverify: queue SPIR-V-port-summary.html (Feynman-style port explainer)
- [81546cd](https://github.com/emchan/researchagent/commit/81546cd) tensorverify: API system-sync enumeration clauses (TensorLean 8de14d3)
- [e2c005b](https://github.com/emchan/researchagent/commit/e2c005b) tensorverify: API system-sync enumeration clauses (TensorLean 8de14d3)
- [33e1a69](https://github.com/emchan/researchagent/commit/33e1a69) tensorverify: av/vis semantics + per-instruction av/vis clauses (TensorLean cc617ab)
- [054c705](https://github.com/emchan/researchagent/commit/054c705) tensorverify: av/vis semantics + per-instruction av/vis clauses (TensorLean cc617ab)
- [1d25973](https://github.com/emchan/researchagent/commit/1d25973) Doubleagent directive: scan for unescaped generator temp code
- [4946c83](https://github.com/emchan/researchagent/commit/4946c83) Doubleagent directive: scan for unescaped generator temp code
- [ff37a1a](https://github.com/emchan/researchagent/commit/ff37a1a) Merge draft (isagent objdump/LLVM wave + tensorverify clause sync) into main
- [946f3e2](https://github.com/emchan/researchagent/commit/946f3e2) Merge draft (isagent objdump/LLVM wave + tensorverify clause sync) into main
- [58dd783](https://github.com/emchan/researchagent/commit/58dd783) Merge origin/draft (tensorverify TensorLean clause sync)
- [73df7e6](https://github.com/emchan/researchagent/commit/73df7e6) Merge origin/draft (tensorverify TensorLean clause sync)
- [1dcd0ce](https://github.com/emchan/researchagent/commit/1dcd0ce) Merge draft (isagent objdump/LLVM wave) into main
- [39f0546](https://github.com/emchan/researchagent/commit/39f0546) Merge draft (isagent objdump/LLVM wave) into main
- [7b98435](https://github.com/emchan/researchagent/commit/7b98435) isagent: objdump/LLVM disassembler & assembly-generation sources + opcode-encoding bitfields
- [ff840f5](https://github.com/emchan/researchagent/commit/ff840f5) isagent: objdump/LLVM disassembler & assembly-generation sources + opcode-encoding bitfields

### 2026-12-16 (66 commits)

- [62e5dbe](https://github.com/emchan/researchagent/commit/62e5dbe) tensorverify: image layout transition clauses (TensorLean c0450fb)
- [de36948](https://github.com/emchan/researchagent/commit/de36948) tensorverify: image layout transition clauses (TensorLean c0450fb)
- [dc9a56f](https://github.com/emchan/researchagent/commit/dc9a56f) tensorverify: note verification protocol in spirv/SPIRV_PORT.md (TensorLean d8cd0de)
- [c43cb24](https://github.com/emchan/researchagent/commit/c43cb24) tensorverify: record verification protocol (build/grep/axiom census)
- [90c2e1e](https://github.com/emchan/researchagent/commit/90c2e1e) tensorverify: record verification protocol (build/grep/axiom census)
- [1725824](https://github.com/emchan/researchagent/commit/1725824) tensorverify: sync cooperative matrix clauses + memory-model coverage milestone (TensorLean 4e3f269)
- [c2d2283](https://github.com/emchan/researchagent/commit/c2d2283) tensorverify: sync cooperative matrix clauses + memory-model coverage milestone (TensorLean 4e3f269)
- [dcd6fa9](https://github.com/emchan/researchagent/commit/dcd6fa9) tensorverify: sync tessellation output ordering clauses (TensorLean 7064c62)
- [c73311e](https://github.com/emchan/researchagent/commit/c73311e) tensorverify: sync tessellation output ordering clauses (TensorLean 7064c62)
- [7590398](https://github.com/emchan/researchagent/commit/7590398) tensorverify: sync full shader-I/O + deallocation clauses (TensorLean 563c87e)
- [edf1de0](https://github.com/emchan/researchagent/commit/edf1de0) tensorverify: sync full shader-I/O + deallocation clauses (TensorLean 563c87e)
- [e4c8b6f](https://github.com/emchan/researchagent/commit/e4c8b6f) tensorverify: sync reference clause group (TensorLean 469c666)
- [a480508](https://github.com/emchan/researchagent/commit/a480508) tensorverify: sync reference clause group (TensorLean 469c666)
- [b733175](https://github.com/emchan/researchagent/commit/b733175) Merge draft (reader-control wave close-out) into main
- [ddb7140](https://github.com/emchan/researchagent/commit/ddb7140) Merge draft (reader-control wave close-out) into main
- [b76a1aa](https://github.com/emchan/researchagent/commit/b76a1aa) Reader-control wave close-out: tensorverify restore, isagent exec summary, layout/theme fixes
- [1465bcb](https://github.com/emchan/researchagent/commit/1465bcb) Reader-control wave close-out: tensorverify restore, isagent exec summary, layout/theme fixes
- [8062de5](https://github.com/emchan/researchagent/commit/8062de5) Reader-control wave close-out: tensorverify restore, isagent exec summary, layout/theme fixes
- [a3eacd8](https://github.com/emchan/researchagent/commit/a3eacd8) Reader-control wave close-out: tensorverify restore, isagent exec summary, layout/theme fixes
- [e039411](https://github.com/emchan/researchagent/commit/e039411) tensorverify: sync allocation clause group (TensorLean b610099)
- [da4cfd1](https://github.com/emchan/researchagent/commit/da4cfd1) tensorverify: sync allocation clause group (TensorLean b610099)
- [39a012e](https://github.com/emchan/researchagent/commit/39a012e) tensorverify: sync image/texel clause group (TensorLean 03ba01a)
- [219f784](https://github.com/emchan/researchagent/commit/219f784) tensorverify: sync image/texel clause group (TensorLean 03ba01a)
- [64214d7](https://github.com/emchan/researchagent/commit/64214d7) Sync scheduler-completeness best-effort (3 attempts) + findings
- [0eb5610](https://github.com/emchan/researchagent/commit/0eb5610) Sync scheduler-completeness best-effort (3 attempts) + findings
- [bf98ca9](https://github.com/emchan/researchagent/commit/bf98ca9) Sync VulkanSpec private/non-private access clauses
- [41cf204](https://github.com/emchan/researchagent/commit/41cf204) Sync VulkanSpec shader-call-order/avvis domain clauses
- [f0955ed](https://github.com/emchan/researchagent/commit/f0955ed) Sync VulkanSpec API/host-HB integration clauses
- [bdaa509](https://github.com/emchan/researchagent/commit/bdaa509) Sync VulkanSpec domain/private-storage clause semantics
- [bb9b3c2](https://github.com/emchan/researchagent/commit/bb9b3c2) Record canonical MCMem wstep refactor and sync mirror
- [41b6777](https://github.com/emchan/researchagent/commit/41b6777) Record canonical MCMem wstep refactor and sync mirror
- [8e2473f](https://github.com/emchan/researchagent/commit/8e2473f) Sync Vulkan trace-level MC execution equivalence
- [d0d801a](https://github.com/emchan/researchagent/commit/d0d801a) Sync VulkanSpec API sync enumeration
- [f40de28](https://github.com/emchan/researchagent/commit/f40de28) Sync VulkanSpec shader-I/O/deallocation theorem semantics
- [9a72be5](https://github.com/emchan/researchagent/commit/9a72be5) Sync Vulkan MC bisimulation-layer update
- [279d659](https://github.com/emchan/researchagent/commit/279d659) Sync VulkanSpec theorem-level clause semantics
- [92c9ff8](https://github.com/emchan/researchagent/commit/92c9ff8) Sync VulkanSpec remaining clause groups
- [a21d937](https://github.com/emchan/researchagent/commit/a21d937) Sync VulkanSpec extension
- [648e9a1](https://github.com/emchan/researchagent/commit/648e9a1) Sync VulkanSpec clause-mapping mirror
- [8fb3399](https://github.com/emchan/researchagent/commit/8fb3399) Sync Vulkan scope note
- [af6fddb](https://github.com/emchan/researchagent/commit/af6fddb) Record Vulkan simulation/fairness and sync mirror
- [b58d8fb](https://github.com/emchan/researchagent/commit/b58d8fb) Record Vulkan simulation/fairness and sync mirror
- [e962681](https://github.com/emchan/researchagent/commit/e962681) Record Vulkan MC memory/fairness and sync mirror
- [08d6517](https://github.com/emchan/researchagent/commit/08d6517) Record Vulkan MC memory/fairness and sync mirror
- [580a68f](https://github.com/emchan/researchagent/commit/580a68f) Record Vulkan cwstep/liveness wiring and sync mirror
- [b80719f](https://github.com/emchan/researchagent/commit/b80719f) Record Vulkan cwstep/liveness wiring and sync mirror
- [7ad3514](https://github.com/emchan/researchagent/commit/7ad3514) Record Vulkan cache/liveness tightening and sync mirror
- [8978d92](https://github.com/emchan/researchagent/commit/8978d92) Record Vulkan cache/liveness tightening and sync mirror
- [0b8e430](https://github.com/emchan/researchagent/commit/0b8e430) Record Vulkan thin-air/VisState tightening and sync mirror
- [44d79f9](https://github.com/emchan/researchagent/commit/44d79f9) Record Vulkan thin-air/VisState tightening and sync mirror
- [7204ad0](https://github.com/emchan/researchagent/commit/7204ad0) Record Vulkan memory-model layer and sync spirv mirror
- [639abda](https://github.com/emchan/researchagent/commit/639abda) Record Vulkan memory-model layer and sync spirv mirror
- [9abd82d](https://github.com/emchan/researchagent/commit/9abd82d) Record SymArray increment and sync spirv mirror
- [05a47af](https://github.com/emchan/researchagent/commit/05a47af) Record SymArray increment and sync spirv mirror
- [684a086](https://github.com/emchan/researchagent/commit/684a086) Add tensorverify/spirv mirror of TensorLean SPIR-V port
- [ab6ce4b](https://github.com/emchan/researchagent/commit/ab6ce4b) Add tensorverify/spirv mirror of TensorLean SPIR-V port
- [020e94f](https://github.com/emchan/researchagent/commit/020e94f) Update tensorverify progress with TensorLean SPIR-V mock-up status
- [55cb09e](https://github.com/emchan/researchagent/commit/55cb09e) Update tensorverify progress with TensorLean SPIR-V mock-up status
- [79531b5](https://github.com/emchan/researchagent/commit/79531b5) Agentic-ecosystem README: add session-memory, SMT, cascading-latency, spot, watch-list artifacts
- [53c4216](https://github.com/emchan/researchagent/commit/53c4216) Agentic-ecosystem README: add session-memory, SMT, cascading-latency, spot, watch-list artifacts
- [65a20e2](https://github.com/emchan/researchagent/commit/65a20e2) Fix broken Academy figure; require figure audits in doubleagent
- [eb1d0ec](https://github.com/emchan/researchagent/commit/eb1d0ec) Fix broken Academy figure; require figure audits in doubleagent
- [c8e40e7](https://github.com/emchan/researchagent/commit/c8e40e7) Fix Ch.13 agent-step mermaid syntax error
- [5fb8164](https://github.com/emchan/researchagent/commit/5fb8164) Fix Ch.13 agent-step mermaid syntax error
- [7a14c55](https://github.com/emchan/researchagent/commit/7a14c55) Sidebar-only layout, academy contrast fix, llm PyTorch example fix
- [a6cb8d7](https://github.com/emchan/researchagent/commit/a6cb8d7) Sidebar-only layout, academy contrast fix, llm PyTorch example fix

### 2026-12-15 (14 commits)

- [cc7d014](https://github.com/emchan/researchagent/commit/cc7d014) Jekyll safety: liquid-clean PROGRESS, mirror encoding, doubleagent clause
- [b3c1359](https://github.com/emchan/researchagent/commit/b3c1359) Jekyll safety: liquid-clean PROGRESS, mirror encoding, doubleagent clause
- [426c2c5](https://github.com/emchan/researchagent/commit/426c2c5) Adopt ISAgent look as canonical style on all pages
- [f043718](https://github.com/emchan/researchagent/commit/f043718) Adopt ISAgent look as canonical style on all pages
- [42b16c7](https://github.com/emchan/researchagent/commit/42b16c7) Polish: table-wrap calibration, AI-notice uniformity, graphviz title
- [12a45bf](https://github.com/emchan/researchagent/commit/12a45bf) Polish: table-wrap calibration, AI-notice uniformity, graphviz title
- [02c4573](https://github.com/emchan/researchagent/commit/02c4573) Doubleagent polish fixes: liquid-safe HTML, dead link, SVG labels
- [9c4c322](https://github.com/emchan/researchagent/commit/9c4c322) Doubleagent polish fixes: liquid-safe HTML, dead link, SVG labels
- [e2c21e5](https://github.com/emchan/researchagent/commit/e2c21e5) Master-template rebuild: regenerate all reports to applications shell
- [118ea4c](https://github.com/emchan/researchagent/commit/118ea4c) Master-template rebuild: regenerate all reports to applications shell
- [c7f1ed8](https://github.com/emchan/researchagent/commit/c7f1ed8) Add Google Agent Substrate research note
- [382a5c8](https://github.com/emchan/researchagent/commit/382a5c8) Add Google Agent Substrate research note
- [aa204d0](https://github.com/emchan/researchagent/commit/aa204d0) Add tensorlean tests
- [bbab285](https://github.com/emchan/researchagent/commit/bbab285) Add tensorlean tests

### 2026-12-14 (12 commits)

- [99a1d4d](https://github.com/emchan/researchagent/commit/99a1d4d) Reorganize isagent chapters and align subproject themes
- [2ee4eb7](https://github.com/emchan/researchagent/commit/2ee4eb7) Reorganize isagent chapters and align subproject themes
- [d232ace](https://github.com/emchan/researchagent/commit/d232ace) Add SPIR-V/Vulkan coverage to ISAgent and tensorverify
- [7c01146](https://github.com/emchan/researchagent/commit/7c01146) Add SPIR-V/Vulkan coverage to ISAgent and tensorverify
- [8579301](https://github.com/emchan/researchagent/commit/8579301) Rename ISA Sage to ISAgent and rebuild
- [e456d49](https://github.com/emchan/researchagent/commit/e456d49) Rename ISA Sage to ISAgent and rebuild
- [d98e8eb](https://github.com/emchan/researchagent/commit/d98e8eb) Fix mobile menu hiding, theme consistency, and sidebar nav issues
- [1d1e401](https://github.com/emchan/researchagent/commit/1d1e401) Fix mobile menu hiding, theme consistency, and sidebar nav issues
- [94bcc19](https://github.com/emchan/researchagent/commit/94bcc19) Fix aihw/llm control placement and hwaccel sidebar overlap
- [964f789](https://github.com/emchan/researchagent/commit/964f789) Fix aihw/llm control placement and hwaccel sidebar overlap
- [345e5e0](https://github.com/emchan/researchagent/commit/345e5e0) Theme switchers wave + academy networking/figures
- [ad1f224](https://github.com/emchan/researchagent/commit/ad1f224) Theme switchers wave + academy networking/figures

### 2026-12-13 (50 commits)

- [42a0a69](https://github.com/emchan/researchagent/commit/42a0a69) Fix prompt quoting: inner double quotes broke PROMPT assignment
- [03f46bb](https://github.com/emchan/researchagent/commit/03f46bb) Fix prompt quoting: inner double quotes broke PROMPT assignment
- [8839fec](https://github.com/emchan/researchagent/commit/8839fec) Extract Academy into crosscutting foundation subproject (first section)
- [84c5aed](https://github.com/emchan/researchagent/commit/84c5aed) Extract Academy into crosscutting foundation subproject (first section)
- [a26afc6](https://github.com/emchan/researchagent/commit/a26afc6) Isa-sage 9.6/9.7: Apple + Adreno scheduling counterparts
- [238cd52](https://github.com/emchan/researchagent/commit/238cd52) Isa-sage 9.6/9.7: Apple + Adreno scheduling counterparts
- [d40d91e](https://github.com/emchan/researchagent/commit/d40d91e) Isa-sage 9.5: Intel scheduling = command streamers + GuC firmware
- [65c395a](https://github.com/emchan/researchagent/commit/65c395a) Isa-sage 9.5: Intel scheduling = command streamers + GuC firmware
- [5dce8db](https://github.com/emchan/researchagent/commit/5dce8db) Isa-sage 7.6: NVIDIA GigaThread Engine has no dedicated public spec
- [539df3f](https://github.com/emchan/researchagent/commit/539df3f) Isa-sage 7.6: NVIDIA GigaThread Engine has no dedicated public spec
- [d6aec62](https://github.com/emchan/researchagent/commit/d6aec62) Add AMD RDNA 3 MES architecture doc (GPUOpen, May 2024)
- [6f6d513](https://github.com/emchan/researchagent/commit/6f6d513) Add AMD RDNA 3 MES architecture doc (GPUOpen, May 2024)
- [2c93fb4](https://github.com/emchan/researchagent/commit/2c93fb4) Doubleagent: concurrent-write duplicate audit + 3-strike context guard
- [679a30e](https://github.com/emchan/researchagent/commit/679a30e) Doubleagent: concurrent-write duplicate audit + 3-strike context guard
- [1ba62d3](https://github.com/emchan/researchagent/commit/1ba62d3) Cache the image on launch, not packages
- [ab96de6](https://github.com/emchan/researchagent/commit/ab96de6) Cache the image on launch, not packages
- [4a785c1](https://github.com/emchan/researchagent/commit/4a785c1) Uncached builds by default (disk-space priority)
- [3c89759](https://github.com/emchan/researchagent/commit/3c89759) Uncached builds by default (disk-space priority)
- [680a73c](https://github.com/emchan/researchagent/commit/680a73c) Copy OpenCode config instead of bind-mounting state dirs
- [a09bbcd](https://github.com/emchan/researchagent/commit/a09bbcd) Copy OpenCode config instead of bind-mounting state dirs
- [2a6c25e](https://github.com/emchan/researchagent/commit/2a6c25e) Mount the script's repo checkout at /content regardless of caller cwd
- [1032594](https://github.com/emchan/researchagent/commit/1032594) Mount the script's repo checkout at /content regardless of caller cwd
- [f50e79e](https://github.com/emchan/researchagent/commit/f50e79e) Record reader theme/layout switcher queue; full regeneration verified idempotent
- [4cf0dd3](https://github.com/emchan/researchagent/commit/4cf0dd3) Record reader theme/layout switcher queue; full regeneration verified idempotent
- [5df6dc8](https://github.com/emchan/researchagent/commit/5df6dc8) Theme-pairing gate + subpage size alignment; reader theme/layout directives
- [caf3ae3](https://github.com/emchan/researchagent/commit/caf3ae3) Theme-pairing gate + subpage size alignment; reader theme/layout directives
- [9623f1d](https://github.com/emchan/researchagent/commit/9623f1d) Final in-flow back-link placements (aihw + disruptive generator)
- [b7fc54a](https://github.com/emchan/researchagent/commit/b7fc54a) Final in-flow back-link placements (aihw + disruptive generator)
- [e6626aa](https://github.com/emchan/researchagent/commit/e6626aa) Host recheck fixes: visible back-links on all mains/dated copies; checker backlink-hit gate
- [cdf744b](https://github.com/emchan/researchagent/commit/cdf744b) Host recheck fixes: visible back-links on all mains/dated copies; checker backlink-hit gate
- [1c9f741](https://github.com/emchan/researchagent/commit/1c9f741) Host recheck fixes: aihw style/logic-gates/counter catalog; isa-sage autolink + Ch.14 cheat-sheet index
- [e225526](https://github.com/emchan/researchagent/commit/e225526) Host recheck fixes: aihw style/logic-gates/counter catalog; isa-sage autolink + Ch.14 cheat-sheet index
- [3800f00](https://github.com/emchan/researchagent/commit/3800f00) Census-first doubleagent assurance: checker gates for captions/N/A/hover/table-scroll
- [53961c2](https://github.com/emchan/researchagent/commit/53961c2) Census-first doubleagent assurance: checker gates for captions/N/A/hover/table-scroll
- [18581db](https://github.com/emchan/researchagent/commit/18581db) De-overlap tf-chart/id-chart bubbles; checker bubble-overlap gate
- [c5c30b1](https://github.com/emchan/researchagent/commit/c5c30b1) De-overlap tf-chart/id-chart bubbles; checker bubble-overlap gate
- [9dd5e57](https://github.com/emchan/researchagent/commit/9dd5e57) Disruptive deepening: Rohan/Raschka/Anthropic mining, venue trends, funding, Table 1 breakout, figure fixes
- [1c40f16](https://github.com/emchan/researchagent/commit/1c40f16) Disruptive deepening: Rohan/Raschka/Anthropic mining, venue trends, funding, Table 1 breakout, figure fixes
- [dc728ea](https://github.com/emchan/researchagent/commit/dc728ea) Cover AMD Radeon 8060S (gfx1151, RDNA 3.5 Strix Halo) in ISA Sage + aihw
- [2bb05f1](https://github.com/emchan/researchagent/commit/2bb05f1) Cover AMD Radeon 8060S (gfx1151, RDNA 3.5 Strix Halo) in ISA Sage + aihw
- [95f74b9](https://github.com/emchan/researchagent/commit/95f74b9) ISA Sage: cover neighbouring gfx target names (gfx908/90a/1030/1100/1101/1200/1201)
- [5fd59a4](https://github.com/emchan/researchagent/commit/5fd59a4) ISA Sage: cover neighbouring gfx target names (gfx908/90a/1030/1100/1101/1200/1201)
- [19e60b9](https://github.com/emchan/researchagent/commit/19e60b9) ISA Sage: cover gfx1103 (RDNA3 Phoenix/Hawk Point iGPU)
- [15e0821](https://github.com/emchan/researchagent/commit/15e0821) ISA Sage: cover gfx1103 (RDNA3 Phoenix/Hawk Point iGPU)
- [a3f1332](https://github.com/emchan/researchagent/commit/a3f1332) Default to 5 directive attempts per launch
- [504d32b](https://github.com/emchan/researchagent/commit/504d32b) Default to 5 directive attempts per launch
- [97f7b37](https://github.com/emchan/researchagent/commit/97f7b37) Fix service.json mask: empty JSON object instead of /dev/null
- [c917cba](https://github.com/emchan/researchagent/commit/c917cba) Fix service.json mask: empty JSON object instead of /dev/null
- [80b5193](https://github.com/emchan/researchagent/commit/80b5193) Ignore host service.json inside the container
- [dcdeec5](https://github.com/emchan/researchagent/commit/dcdeec5) Ignore host service.json inside the container

### 2026-12-12 (8 commits)

- [bcb723c](https://github.com/emchan/researchagent/commit/bcb723c) Catch Jekyll/Liquid build breakers before push (check-liquid gate)
- [e2d6e59](https://github.com/emchan/researchagent/commit/e2d6e59) Catch Jekyll/Liquid build breakers before push (check-liquid gate)
- [4efbf95](https://github.com/emchan/researchagent/commit/4efbf95) Fix Jekyll Liquid build break in PROGRESS.md
- [fe41b3c](https://github.com/emchan/researchagent/commit/fe41b3c) Fix Jekyll Liquid build break in PROGRESS.md
- [fe257f7](https://github.com/emchan/researchagent/commit/fe257f7) Deferred doubleagent follow-ups + queued sources + disruptive rewrite (host close-out)
- [e5abe1f](https://github.com/emchan/researchagent/commit/e5abe1f) Deferred doubleagent follow-ups + queued sources + disruptive rewrite (host close-out)
- [8289257](https://github.com/emchan/researchagent/commit/8289257) Updater rescan complete: tensorverify markup/anchor/overflow fixes; isa-sage report; directive hardening
- [0805b12](https://github.com/emchan/researchagent/commit/0805b12) Updater rescan complete: tensorverify markup/anchor/overflow fixes; isa-sage report; directive hardening

### 2026-12-11 (14 commits)

- [ec73766](https://github.com/emchan/researchagent/commit/ec73766) Relative top-level TOC links; back-links tested everywhere; book assemble rebasing
- [8bd02fe](https://github.com/emchan/researchagent/commit/8bd02fe) Relative top-level TOC links; back-links tested everywhere; book assemble rebasing
- [7cd451b](https://github.com/emchan/researchagent/commit/7cd451b) Top-level links to published Pages; SA back-links + overflow fixes (container README re-execution)
- [1d5b90f](https://github.com/emchan/researchagent/commit/1d5b90f) Top-level links to published Pages; SA back-links + overflow fixes (container README re-execution)
- [ca73e14](https://github.com/emchan/researchagent/commit/ca73e14) MoE SSD-streaming notes (disruptive/llm/hwaccel); UVM/HMM memory-management coverage
- [144684f](https://github.com/emchan/researchagent/commit/144684f) MoE SSD-streaming notes (disruptive/llm/hwaccel); UVM/HMM memory-management coverage
- [ccec46e](https://github.com/emchan/researchagent/commit/ccec46e) Podman directive goal-mode (no-push) + top-level executive summary with GitHub project links
- [a6c24f0](https://github.com/emchan/researchagent/commit/a6c24f0) Podman directive goal-mode (no-push) + top-level executive summary with GitHub project links
- [ed44f88](https://github.com/emchan/researchagent/commit/ed44f88) hwaccel dispatch §9.9 collective variants; new isa-sage subproject; subpage back-link directive
- [9bd3ba7](https://github.com/emchan/researchagent/commit/9bd3ba7) hwaccel dispatch §9.9 collective variants; new isa-sage subproject; subpage back-link directive
- [1c69c09](https://github.com/emchan/researchagent/commit/1c69c09) Root README review fixes; HTML link/render audit clean; Playwright checker in container
- [2159d7a](https://github.com/emchan/researchagent/commit/2159d7a) Root README review fixes; HTML link/render audit clean; Playwright checker in container
- [b1448a8](https://github.com/emchan/researchagent/commit/b1448a8) podman: --directive mode via PROGRESS.md + prefer Qwen4 on nimo
- [c46582d](https://github.com/emchan/researchagent/commit/c46582d) podman: --directive mode via PROGRESS.md + prefer Qwen4 on nimo

### 2026-12-10 (43 commits)

- [fa5c822](https://github.com/emchan/researchagent/commit/fa5c822) hwaccel swimlane: natural-size flow rendering + explicit N/A for undefined combinations; global N/A directive
- [b754f68](https://github.com/emchan/researchagent/commit/b754f68) hwaccel swimlane: natural-size flow rendering + explicit N/A for undefined combinations; global N/A directive
- [c9ca1ef](https://github.com/emchan/researchagent/commit/c9ca1ef) disruptive: add Odyssey world-model inference on EC2 P6-B200 source
- [0a55a98](https://github.com/emchan/researchagent/commit/0a55a98) disruptive: add Odyssey world-model inference on EC2 P6-B200 source
- [540e982](https://github.com/emchan/researchagent/commit/540e982) hwaccel: dispatch §9 NCCL/RCCL analysis — clones pinned, every citation verified
- [f37fc9c](https://github.com/emchan/researchagent/commit/f37fc9c) hwaccel: dispatch §9 NCCL/RCCL analysis — clones pinned, every citation verified
- [d8cf0af](https://github.com/emchan/researchagent/commit/d8cf0af) hwaccel: Infographics tab lists every infographic; root README notes figure directive
- [e99f415](https://github.com/emchan/researchagent/commit/e99f415) hwaccel: Infographics tab lists every infographic; root README notes figure directive
- [8ce9904](https://github.com/emchan/researchagent/commit/8ce9904) hwaccel: NCCL/RCCL cross-machine dispatch trace (§9) + swimlane collectives; responsive section-numbered figures
- [b43afdd](https://github.com/emchan/researchagent/commit/b43afdd) hwaccel: NCCL/RCCL cross-machine dispatch trace (§9) + swimlane collectives; responsive section-numbered figures
- [63dbf74](https://github.com/emchan/researchagent/commit/63dbf74) hwaccel: step 16 — record per-stage dispatch findings in findings.db
- [6e9cc50](https://github.com/emchan/researchagent/commit/6e9cc50) hwaccel: step 16 — record per-stage dispatch findings in findings.db
- [e3d49ae](https://github.com/emchan/researchagent/commit/e3d49ae) hwaccel: step 16 — end-to-end accelerator dispatch path traced and published
- [376ce8f](https://github.com/emchan/researchagent/commit/376ce8f) hwaccel: step 16 — end-to-end accelerator dispatch path traced and published
- [cdcf3b8](https://github.com/emchan/researchagent/commit/cdcf3b8) hwaccel highlighting + PTX/AMD ISA refs; tensorverify isa.db task (step 9)
- [7a8a3f1](https://github.com/emchan/researchagent/commit/7a8a3f1) hwaccel highlighting + PTX/AMD ISA refs; tensorverify isa.db task (step 9)
- [48ee98e](https://github.com/emchan/researchagent/commit/48ee98e) regenerate root index.html: add checked-in output links for 5 subprojects
- [23a6367](https://github.com/emchan/researchagent/commit/23a6367) regenerate root index.html: add checked-in output links for 5 subprojects
- [fffa407](https://github.com/emchan/researchagent/commit/fffa407) hwaccel: add step 16 — end-to-end accelerator dispatch path
- [1d15832](https://github.com/emchan/researchagent/commit/1d15832) hwaccel: add step 16 — end-to-end accelerator dispatch path
- [2bf67ec](https://github.com/emchan/researchagent/commit/2bf67ec) podman: pre-create XDG dirs as dev so OpenCode can mkdir ~/.local/state
- [1c12751](https://github.com/emchan/researchagent/commit/1c12751) podman: pre-create XDG dirs as dev so OpenCode can mkdir ~/.local/state
- [7d330f6](https://github.com/emchan/researchagent/commit/7d330f6) publish per-project index.html; README index rule; harden podman script
- [8e99620](https://github.com/emchan/researchagent/commit/8e99620) publish per-project index.html; README index rule; harden podman script
- [9001f25](https://github.com/emchan/researchagent/commit/9001f25) add researchagent-podman.sh: containerized dev env + OpenCode V2
- [210c901](https://github.com/emchan/researchagent/commit/210c901) add researchagent-podman.sh: containerized dev env + OpenCode V2
- [889518e](https://github.com/emchan/researchagent/commit/889518e) fix second Liquid build error: wrap hwaccel/PROGRESS.md note quoting '{%' operands
- [a08a2c0](https://github.com/emchan/researchagent/commit/a08a2c0) fix second Liquid build error: wrap hwaccel/PROGRESS.md note quoting '{%' operands
- [2fbe45b](https://github.com/emchan/researchagent/commit/2fbe45b) README: add GitHub Pages / Jekyll publishing task
- [0765bb4](https://github.com/emchan/researchagent/commit/0765bb4) README: add GitHub Pages / Jekyll publishing task
- [33b0f17](https://github.com/emchan/researchagent/commit/33b0f17) fix GitHub Pages Liquid error in hwaccel/docs/snippets.md
- [1563d20](https://github.com/emchan/researchagent/commit/1563d20) fix GitHub Pages Liquid error in hwaccel/docs/snippets.md
- [a95d08b](https://github.com/emchan/researchagent/commit/a95d08b) llm: track findings.db notes (legacy plain-text verification checklist for llm-research-LLM-Trends-2026.html)
- [c508385](https://github.com/emchan/researchagent/commit/c508385) llm: track findings.db notes (legacy plain-text verification checklist for llm-research-LLM-Trends-2026.html)
- [4d7329e](https://github.com/emchan/researchagent/commit/4d7329e) add .gitignore: editor/OS junk, python bytecode, session transcripts, environment-specific clone symlink
- [fa6352f](https://github.com/emchan/researchagent/commit/fa6352f) add .gitignore: editor/OS junk, python bytecode, session transcripts, environment-specific clone symlink
- [86d905d](https://github.com/emchan/researchagent/commit/86d905d) aihw/README.md: user's reference additions (Linux HMM internals, ROCm HIP unified memory management)
- [0f0034d](https://github.com/emchan/researchagent/commit/0f0034d) aihw/README.md: user's reference additions (Linux HMM internals, ROCm HIP unified memory management)
- [9123d52](https://github.com/emchan/researchagent/commit/9123d52) hwaccel/PROGRESS.md: record docs/static-analysis.html deletion deviation (append had been skipped by a failed && chain)
- [2d0a8e7](https://github.com/emchan/researchagent/commit/2d0a8e7) hwaccel/PROGRESS.md: record docs/static-analysis.html deletion deviation (append had been skipped by a failed && chain)
- [41406af](https://github.com/emchan/researchagent/commit/41406af) hwaccel: remove orphaned 32MB docs/static-analysis.html per user decision (option 1)
- [467c1b8](https://github.com/emchan/researchagent/commit/467c1b8) tensorverify/aihw: CDNA5 facts corrected vs official ISA doc — WMMA not MFMA, wave32-only
- [04dc2d8](https://github.com/emchan/researchagent/commit/04dc2d8) tensorverify/aihw: CDNA5 facts corrected vs official ISA doc — WMMA not MFMA, wave32-only

### 2026-12-09 (10 commits)

- [8e050d4](https://github.com/emchan/researchagent/commit/8e050d4) hwaccel steps 13-15 complete: snippet atlas, fused kernels, static analysis (31 projects, 143,761 rows)
- [8ec8f55](https://github.com/emchan/researchagent/commit/8ec8f55) hwaccel steps 13-15 complete: snippet atlas, fused kernels, static analysis (31 projects, 143,761 rows)
- [1eb431a](https://github.com/emchan/researchagent/commit/1eb431a) hwaccel step 15: static-analysis trees (C/C++/Rust complete: 17 projects, 1,955 rows; Python/JS raw outputs gzipped for GitHub size limits) + per-project index.html renderer + generator Snippets/Static-analysis tabs
- [fcc1e7d](https://github.com/emchan/researchagent/commit/fcc1e7d) hwaccel step 15: static-analysis trees (C/C++/Rust complete: 17 projects, 1,955 rows; Python/JS raw outputs gzipped for GitHub size limits) + per-project index.html renderer + generator Snippets/Static-analysis tabs
- [a839813](https://github.com/emchan/researchagent/commit/a839813) agentic-ecosystem Ch 9: optimization-targets analysis + table (user task 73874ef); hwaccel PROGRESS checkpoint
- [561d966](https://github.com/emchan/researchagent/commit/561d966) agentic-ecosystem Ch 9: optimization-targets analysis + table (user task b41f0ae); hwaccel PROGRESS checkpoint
- [9182714](https://github.com/emchan/researchagent/commit/9182714) merge origin/draft (73874ef): user-added research analysis tasks
- [7dcb1f0](https://github.com/emchan/researchagent/commit/7dcb1f0) merge origin/draft (b41f0ae): user-added research analysis tasks
- [818fe25](https://github.com/emchan/researchagent/commit/818fe25) execute root README: generate the four missing subproject deliverables; repair llm report; regenerate root index
- [aa11600](https://github.com/emchan/researchagent/commit/aa11600) execute root README: generate the four missing subproject deliverables; repair llm report; regenerate root index

### 2026-12-08 (4 commits)

- [73874ef](https://github.com/emchan/researchagent/commit/73874ef) docs: add research analysis tasks
- [b41f0ae](https://github.com/emchan/researchagent/commit/b41f0ae) docs: add research analysis tasks
- [b4820f2](https://github.com/emchan/researchagent/commit/b4820f2) tensorverify: reviewer-checklist sign-off — arXiv PDF links for all cited papers (10 ids, HEAD-checked 200); remove TTS requirement from shared REPORTING.md per user directive; checklist sign-off recorded in PROGRESS.md
- [00be561](https://github.com/emchan/researchagent/commit/00be561) tensorverify: reviewer-checklist sign-off — arXiv PDF links for all cited papers (10 ids, HEAD-checked 200); remove TTS requirement from shared REPORTING.md per user directive; checklist sign-off recorded in PROGRESS.md

### 2026-12-07 (66 commits)

- [cdbbeb7](https://github.com/emchan/researchagent/commit/cdbbeb7) tensorverify: render-check fixes — wrap wide bug table in scroll container (no page overflow), eager-load embedded images (all 14 decode); Playwright 16/16 checks pass
- [9dde6ea](https://github.com/emchan/researchagent/commit/9dde6ea) tensorverify: render-check fixes — wrap wide bug table in scroll container (no page overflow), eager-load embedded images (all 14 decode); Playwright 16/16 checks pass
- [334b6f8](https://github.com/emchan/researchagent/commit/334b6f8) tensorverify: REPORTING.md compliance — section-based infographic numbering, live search box, syntax highlighting, plain-English paragraph before every code sample
- [f0eba3e](https://github.com/emchan/researchagent/commit/f0eba3e) tensorverify: REPORTING.md compliance — section-based infographic numbering, live search box, syntax highlighting, plain-English paragraph before every code sample
- [f7fc9d0](https://github.com/emchan/researchagent/commit/f7fc9d0) tensorverify: section-based artifact numbering (tables 2.1/3.1/.../7.1, figures 9.1-9.14), YYYY-MM-DD attribution date; preserve cross-paper table refs
- [f365c78](https://github.com/emchan/researchagent/commit/f365c78) tensorverify: section-based artifact numbering (tables 2.1/3.1/.../7.1, figures 9.1-9.14), YYYY-MM-DD attribution date; preserve cross-paper table refs
- [7dc9f56](https://github.com/emchan/researchagent/commit/7dc9f56) Merge remote-tracking branch 'origin/draft' into draft
- [d3c6660](https://github.com/emchan/researchagent/commit/d3c6660) Merge remote-tracking branch 'origin/draft' into draft
- [da27197](https://github.com/emchan/researchagent/commit/da27197) Merge branch 'draft'
- [bd02836](https://github.com/emchan/researchagent/commit/bd02836) Merge branch 'draft'
- [4d7b679](https://github.com/emchan/researchagent/commit/4d7b679) docs: add disruptive trends project
- [ad49541](https://github.com/emchan/researchagent/commit/ad49541) docs: add disruptive trends project
- [7b5b8b4](https://github.com/emchan/researchagent/commit/7b5b8b4) docs: add openai terraform provider
- [7e4fe9f](https://github.com/emchan/researchagent/commit/7e4fe9f) docs: add openai terraform provider
- [fa1ed96](https://github.com/emchan/researchagent/commit/fa1ed96) findings: review fixes — §3 subsection order, table/figure renumbering to document order, sticky table headers, outline filter for inlined subpages, stale counts
- [87788d5](https://github.com/emchan/researchagent/commit/87788d5) findings: review fixes — §3 subsection order, table/figure renumbering to document order, sticky table headers, outline filter for inlined subpages, stale counts
- [aa69e1b](https://github.com/emchan/researchagent/commit/aa69e1b) docs: add mcpfs reference
- [6094d4b](https://github.com/emchan/researchagent/commit/6094d4b) docs: add mcpfs reference
- [6b72894](https://github.com/emchan/researchagent/commit/6b72894) docs: add codex security reference
- [ab245b2](https://github.com/emchan/researchagent/commit/ab245b2) docs: add codex security reference
- [8556e98](https://github.com/emchan/researchagent/commit/8556e98) docs: add oss scanner reference
- [1b2d6e1](https://github.com/emchan/researchagent/commit/1b2d6e1) docs: add oss scanner reference
- [878c550](https://github.com/emchan/researchagent/commit/878c550) docs: add claude code action reference
- [b910445](https://github.com/emchan/researchagent/commit/b910445) docs: add claude code action reference
- [43c6fdb](https://github.com/emchan/researchagent/commit/43c6fdb) docs: add defending code blog post
- [b3a73a9](https://github.com/emchan/researchagent/commit/b3a73a9) docs: add defending code blog post
- [8913480](https://github.com/emchan/researchagent/commit/8913480) docs: reference defending code harness
- [f34125f](https://github.com/emchan/researchagent/commit/f34125f) docs: reference defending code harness
- [7b187c6](https://github.com/emchan/researchagent/commit/7b187c6) docs: add applications project and reporting scaffolding
- [9873fb0](https://github.com/emchan/researchagent/commit/9873fb0) docs: add applications project and reporting scaffolding
- [09c9e63](https://github.com/emchan/researchagent/commit/09c9e63) docs: add searchable repository index
- [c1b9be6](https://github.com/emchan/researchagent/commit/c1b9be6) docs: add searchable repository index
- [c4d36e0](https://github.com/emchan/researchagent/commit/c4d36e0) docs: require section-based artifact numbering
- [d6d5a8e](https://github.com/emchan/researchagent/commit/d6d5a8e) docs: require section-based artifact numbering
- [d6c2b76](https://github.com/emchan/researchagent/commit/d6c2b76) docs: share report scaffolding across projects
- [48100e8](https://github.com/emchan/researchagent/commit/48100e8) docs: share report scaffolding across projects
- [4075462](https://github.com/emchan/researchagent/commit/4075462) Merge remote-tracking branch 'origin/main'
- [55cb783](https://github.com/emchan/researchagent/commit/55cb783) Merge remote-tracking branch 'origin/main'
- [f48f64a](https://github.com/emchan/researchagent/commit/f48f64a) aihw: add performance counters memory and logic cell analysis
- [983dd9c](https://github.com/emchan/researchagent/commit/983dd9c) aihw: add performance counters memory and logic cell analysis
- [611a209](https://github.com/emchan/researchagent/commit/611a209) Add agentic-ecosystem research artifacts and llm trends report + playwright tests
- [17ee886](https://github.com/emchan/researchagent/commit/17ee886) Add agentic-ecosystem research artifacts and llm trends report + playwright tests
- [2a6a09d](https://github.com/emchan/researchagent/commit/2a6a09d) Merge branch 'main' of https://github.com/emchan/researchagent
- [dbf4f1b](https://github.com/emchan/researchagent/commit/dbf4f1b) Merge branch 'main' of https://github.com/emchan/researchagent
- [22ca760](https://github.com/emchan/researchagent/commit/22ca760) aihw: add AI hardware research track
- [6c75649](https://github.com/emchan/researchagent/commit/6c75649) aihw: add AI hardware research track
- [318c451](https://github.com/emchan/researchagent/commit/318c451) Add ROCm and RCCL documentation links
- [a86cb42](https://github.com/emchan/researchagent/commit/a86cb42) Add ROCm and RCCL documentation links
- [008fc81](https://github.com/emchan/researchagent/commit/008fc81) Add kernel HMM and AMD Instinct documentation links
- [677bfd7](https://github.com/emchan/researchagent/commit/677bfd7) Add kernel HMM and AMD Instinct documentation links
- [69a8918](https://github.com/emchan/researchagent/commit/69a8918) tensorverify: linkable # section headings — ids on all h2/h3 + visible # permalink anchors
- [2157711](https://github.com/emchan/researchagent/commit/2157711) tensorverify: linkable # section headings — ids on all h2/h3 + visible # permalink anchors
- [5b1558e](https://github.com/emchan/researchagent/commit/5b1558e) tensorverify: move AI disclaimer to lower right, mention generating model (Qwen4 35B A3B); sync index.html; README/PROGRESS updated
- [326c2fe](https://github.com/emchan/researchagent/commit/326c2fe) tensorverify: move AI disclaimer to lower right, mention generating model (Qwen4 35B A3B); sync index.html; README/PROGRESS updated
- [5ddb993](https://github.com/emchan/researchagent/commit/5ddb993) tensorverify: Lean summary infographic (lean-lang.org §1.9) + ISA-challenges exec tab; LeanPDE + FPLean references (notes/refs/§9/bibliography); §3.8 cross-language examples; §3.9 Lean cheat sheet; index.html copy
- [f88100c](https://github.com/emchan/researchagent/commit/f88100c) tensorverify: Lean summary infographic (lean-lang.org §1.9) + ISA-challenges exec tab; LeanPDE + FPLean references (notes/refs/§9/bibliography); §3.8 cross-language examples; §3.9 Lean cheat sheet; index.html copy
- [b3f3fa4](https://github.com/emchan/researchagent/commit/b3f3fa4) tensorverify: add Table 5 — ISA verification challenges ranked by difficulty (§7.4); README directive
- [cfe232c](https://github.com/emchan/researchagent/commit/cfe232c) tensorverify: add Table 5 — ISA verification challenges ranked by difficulty (§7.4); README directive
- [2eda621](https://github.com/emchan/researchagent/commit/2eda621) tensorverify: COMPLETE — 54/54 notes (abstract+contributions), 54/54 full-text references, findings HTML final
- [92d93b9](https://github.com/emchan/researchagent/commit/92d93b9) tensorverify: COMPLETE — 54/54 notes (abstract+contributions), 54/54 full-text references, findings HTML final
- [14efc21](https://github.com/emchan/researchagent/commit/14efc21) tensorverify: notes 52/54 (fix arm-sme pseudo-tag escaping; AMD ISA abstracts from PDF intros); partial-results commit
- [a26491c](https://github.com/emchan/researchagent/commit/a26491c) tensorverify: notes 52/54 (fix arm-sme pseudo-tag escaping; AMD ISA abstracts from PDF intros); partial-results commit
- [5d8ce51](https://github.com/emchan/researchagent/commit/5d8ce51) tensorverify: add abstract+contributions directives; complete LLM/background notes (12) and hardware/ISA notes (landing); README figure-label directive
- [d60b040](https://github.com/emchan/researchagent/commit/d60b040) tensorverify: add abstract+contributions directives; complete LLM/background notes (12) and hardware/ISA notes (landing); README figure-label directive
- [bc5a5a4](https://github.com/emchan/researchagent/commit/bc5a5a4) tensorverify: complete findings HTML (sidebar outline, infographics, bug ledger, code samples, figure captions, section 9); add notes/ and references/ trees; PROGRESS.md
- [9ab115c](https://github.com/emchan/researchagent/commit/9ab115c) tensorverify: complete findings HTML (sidebar outline, infographics, bug ledger, code samples, figure captions, section 9); add notes/ and references/ trees; PROGRESS.md

### 2026-12-06 (62 commits)

- [be2e02b](https://github.com/emchan/researchagent/commit/be2e02b) Document chain infographic, Drivers tab, figure numbering and styled mirrors in README
- [ebe13da](https://github.com/emchan/researchagent/commit/ebe13da) Document chain infographic, Drivers tab, figure numbering and styled mirrors in README
- [ce4f30e](https://github.com/emchan/researchagent/commit/ce4f30e) Add sequential Figure N numbers to every figure in report and HTML mirrors
- [0e07380](https://github.com/emchan/researchagent/commit/0e07380) Add sequential Figure N numbers to every figure in report and HTML mirrors
- [f703b40](https://github.com/emchan/researchagent/commit/f703b40) Fix driver-chain infographic styling in Executive summary (wrap in .doc for .doc-scoped chain CSS)
- [26185eb](https://github.com/emchan/researchagent/commit/26185eb) Fix driver-chain infographic styling in Executive summary (wrap in .doc for .doc-scoped chain CSS)
- [4a7594b](https://github.com/emchan/researchagent/commit/4a7594b) Move driver chain infographic from Drivers tab into Executive summary
- [e8ec88b](https://github.com/emchan/researchagent/commit/e8ec88b) Move driver chain infographic from Drivers tab into Executive summary
- [74ac32a](https://github.com/emchan/researchagent/commit/74ac32a) Render HTML mirrors with the same style as the combined index.html report
- [dfae021](https://github.com/emchan/researchagent/commit/dfae021) Render HTML mirrors with the same style as the combined index.html report
- [03ecbd3](https://github.com/emchan/researchagent/commit/03ecbd3) Document HTML mirror reports and mirror-based links in README
- [ebd81a8](https://github.com/emchan/researchagent/commit/ebd81a8) Document HTML mirror reports and mirror-based links in README
- [1255efd](https://github.com/emchan/researchagent/commit/1255efd) Add HTML mirror copies of md reports; link to html mirrors instead of md
- [4e6870d](https://github.com/emchan/researchagent/commit/4e6870d) Add HTML mirror copies of md reports; link to html mirrors instead of md
- [d225b0e](https://github.com/emchan/researchagent/commit/d225b0e) Add hyperlinks to mentioned items in driver chain infographic
- [1a6124b](https://github.com/emchan/researchagent/commit/1a6124b) Add hyperlinks to mentioned items in driver chain infographic
- [f223500](https://github.com/emchan/researchagent/commit/f223500) Redraw driver chain as vertical stack infographic at top of Drivers tab
- [f2e4045](https://github.com/emchan/researchagent/commit/f2e4045) Redraw driver chain as vertical stack infographic at top of Drivers tab
- [1aeed3c](https://github.com/emchan/researchagent/commit/1aeed3c) Add interactive framework-to-accelerator-driver chain infographic to Drivers tab
- [e3182a9](https://github.com/emchan/researchagent/commit/e3182a9) Add interactive framework-to-accelerator-driver chain infographic to Drivers tab
- [1f49fd8](https://github.com/emchan/researchagent/commit/1f49fd8) Update README with Linux driver expansion and refreshed counts
- [43d5f4d](https://github.com/emchan/researchagent/commit/43d5f4d) Update README with Linux driver expansion and refreshed counts
- [e3471cc](https://github.com/emchan/researchagent/commit/e3471cc) Convert docs md file inline-code mentions to HTML links in index.html
- [700c632](https://github.com/emchan/researchagent/commit/700c632) Convert docs md file inline-code mentions to HTML links in index.html
- [00ed122](https://github.com/emchan/researchagent/commit/00ed122) Add Linux Compute Acceleration Framework AI driver findings and integration
- [87e3c74](https://github.com/emchan/researchagent/commit/87e3c74) Add Linux Compute Acceleration Framework AI driver findings and integration
- [aed2090](https://github.com/emchan/researchagent/commit/aed2090) Add Drivers tab to index.html
- [6afb962](https://github.com/emchan/researchagent/commit/6afb962) Add Drivers tab to index.html
- [03d0964](https://github.com/emchan/researchagent/commit/03d0964) MSCCL integration + collectives analysis + drivers + new repo findings (mindspore, ascend-pytorch)
- [e340b7f](https://github.com/emchan/researchagent/commit/e340b7f) MSCCL integration + collectives analysis + drivers + new repo findings (mindspore, ascend-pytorch)
- [fa5b61e](https://github.com/emchan/researchagent/commit/fa5b61e) Add MSCCL integration and collectives analysis
- [e75c1fa](https://github.com/emchan/researchagent/commit/e75c1fa) Add MSCCL integration and collectives analysis
- [d7b5390](https://github.com/emchan/researchagent/commit/d7b5390) Add global section search box
- [65763c0](https://github.com/emchan/researchagent/commit/65763c0) Add global section search box
- [8b8c7b4](https://github.com/emchan/researchagent/commit/8b8c7b4) docs: polish root README with project overview and disclaimer
- [b311451](https://github.com/emchan/researchagent/commit/b311451) docs: polish root README with project overview and disclaimer
- [165de07](https://github.com/emchan/researchagent/commit/165de07) Add # links to every section heading
- [5bb3c51](https://github.com/emchan/researchagent/commit/5bb3c51) Add # links to every section heading
- [62f2cb2](https://github.com/emchan/researchagent/commit/62f2cb2) Add # permalinks to every section heading
- [aec15a7](https://github.com/emchan/researchagent/commit/aec15a7) Add # permalinks to every section heading
- [4b8b152](https://github.com/emchan/researchagent/commit/4b8b152) Add per-tab headings with permalinks and hash deep links
- [55ecf50](https://github.com/emchan/researchagent/commit/55ecf50) Add per-tab headings with permalinks and hash deep links
- [030ff5b](https://github.com/emchan/researchagent/commit/030ff5b) Syntax-highlight Academy code and float AI warning globally
- [a925e68](https://github.com/emchan/researchagent/commit/a925e68) Syntax-highlight Academy code and float AI warning globally
- [692b8eb](https://github.com/emchan/researchagent/commit/692b8eb) Fix unreadable code block styling
- [c974095](https://github.com/emchan/researchagent/commit/c974095) Fix unreadable code block styling
- [d2f4587](https://github.com/emchan/researchagent/commit/d2f4587) Move Academy to second tab and add AI warning
- [fa5e58e](https://github.com/emchan/researchagent/commit/fa5e58e) Move Academy to second tab and add AI warning
- [8d90c81](https://github.com/emchan/researchagent/commit/8d90c81) Add illustrated kernel academy and Academy tab
- [215b49d](https://github.com/emchan/researchagent/commit/215b49d) Add illustrated kernel academy and Academy tab
- [14cfde4](https://github.com/emchan/researchagent/commit/14cfde4) Rank SWOT blocks by capability, most capable first
- [fc14a7b](https://github.com/emchan/researchagent/commit/fc14a7b) Rank SWOT blocks by capability, most capable first
- [c8222bf](https://github.com/emchan/researchagent/commit/c8222bf) Move dependency/coverage infographic near top of summary
- [4b796d5](https://github.com/emchan/researchagent/commit/4b796d5) Move dependency/coverage infographic near top of summary
- [93e5122](https://github.com/emchan/researchagent/commit/93e5122) Output the combined report as root index.html
- [63e66d1](https://github.com/emchan/researchagent/commit/63e66d1) Output the combined report as root index.html
- [da25d35](https://github.com/emchan/researchagent/commit/da25d35) Embed dependency/coverage infographic in executive summary
- [75da892](https://github.com/emchan/researchagent/commit/75da892) Embed dependency/coverage infographic in executive summary
- [6860db2](https://github.com/emchan/researchagent/commit/6860db2) Add generated executive summary to findings.html
- [2d3950c](https://github.com/emchan/researchagent/commit/2d3950c) Add generated executive summary to findings.html
- [ef12666](https://github.com/emchan/researchagent/commit/ef12666) Move kernel master comparison table to top of Kernels tab
- [63647bb](https://github.com/emchan/researchagent/commit/63647bb) Move kernel master comparison table to top of Kernels tab

### 2026-12-05 (12 commits)

- [c93cb6f](https://github.com/emchan/researchagent/commit/c93cb6f) Name and group tensorverify related-work references by theme
- [e1f3400](https://github.com/emchan/researchagent/commit/e1f3400) Name and group tensorverify related-work references by theme
- [9c834ae](https://github.com/emchan/researchagent/commit/9c834ae) Move hwaccel findings docs into software/ subdirectory; update docs and llm README
- [e974e0f](https://github.com/emchan/researchagent/commit/e974e0f) Move hwaccel findings docs into software/ subdirectory; update docs and llm README
- [c03aa62](https://github.com/emchan/researchagent/commit/c03aa62) Merge branch 'main' of https://github.com/emchan/researchagent
- [ad240d9](https://github.com/emchan/researchagent/commit/ad240d9) Merge branch 'main' of https://github.com/emchan/researchagent
- [a8d6421](https://github.com/emchan/researchagent/commit/a8d6421) Add tensorverify initial findings
- [6b71266](https://github.com/emchan/researchagent/commit/6b71266) Add tensorverify initial findings
- [8802d7f](https://github.com/emchan/researchagent/commit/8802d7f) Add papers
- [6040618](https://github.com/emchan/researchagent/commit/6040618) Add papers
- [e9b57f5](https://github.com/emchan/researchagent/commit/e9b57f5) Add papers
- [71334a3](https://github.com/emchan/researchagent/commit/71334a3) Add papers

### 2026-12-04 (2 commits)

- [717c9a7](https://github.com/emchan/researchagent/commit/717c9a7) Polish tensorverify README
- [d442e9c](https://github.com/emchan/researchagent/commit/d442e9c) Polish tensorverify README

### 2026-12-03 (6 commits)

- [fec870c](https://github.com/emchan/researchagent/commit/fec870c) Add html comparison
- [1c6723c](https://github.com/emchan/researchagent/commit/1c6723c) Add html comparison
- [64abe2e](https://github.com/emchan/researchagent/commit/64abe2e) Document findings.db schema, static call-graph method and all report outputs
- [c82ef69](https://github.com/emchan/researchagent/commit/c82ef69) Document findings.db schema, static call-graph method and all report outputs
- [badfdd1](https://github.com/emchan/researchagent/commit/badfdd1) Add non-CUDA hardware analysis documents and interactive findings report
- [016f4f9](https://github.com/emchan/researchagent/commit/016f4f9) Add non-CUDA hardware analysis documents and interactive findings report

### 2026-12-02 (4 commits)

- [de715e6](https://github.com/emchan/researchagent/commit/de715e6) Update analysis
- [2a43156](https://github.com/emchan/researchagent/commit/2a43156) Update analysis
- [50698f0](https://github.com/emchan/researchagent/commit/50698f0) Initial findings
- [ec29dfb](https://github.com/emchan/researchagent/commit/ec29dfb) Initial findings

### 2026-12-01 (4 commits)

- [7dbf395](https://github.com/emchan/researchagent/commit/7dbf395) Note findings.db schema
- [2565bc4](https://github.com/emchan/researchagent/commit/2565bc4) Note findings.db schema
- [ec5a4bd](https://github.com/emchan/researchagent/commit/ec5a4bd) Output with model name and date
- [107892d](https://github.com/emchan/researchagent/commit/107892d) Output with model name and date

### 2026-11-30 (14 commits)

- [94b564e](https://github.com/emchan/researchagent/commit/94b564e) Add Bonsai 8B results
- [be52960](https://github.com/emchan/researchagent/commit/be52960) Add Bonsai 8B results
- [ec7a37f](https://github.com/emchan/researchagent/commit/ec7a37f) Merge origin/main; adopt llm-research-{MODELNAME}-{DATE}.html deliverable name; preserve generated LLM research output
- [942e095](https://github.com/emchan/researchagent/commit/942e095) Merge origin/main; adopt llm-research-{MODELNAME}-{DATE}.html deliverable name; preserve generated LLM research output
- [6ff2c77](https://github.com/emchan/researchagent/commit/6ff2c77) Add some example outputs
- [182be24](https://github.com/emchan/researchagent/commit/182be24) Add some example outputs
- [aaaafb4](https://github.com/emchan/researchagent/commit/aaaafb4) Add agentic ecosystem research
- [31416a6](https://github.com/emchan/researchagent/commit/31416a6) Add agentic ecosystem research
- [0be4b99](https://github.com/emchan/researchagent/commit/0be4b99) LLM research
- [798073c](https://github.com/emchan/researchagent/commit/798073c) LLM research
- [ae98089](https://github.com/emchan/researchagent/commit/ae98089) Research on how AI projects optimize for different kinds of HW
- [7d99d1a](https://github.com/emchan/researchagent/commit/7d99d1a) Research on how AI projects optimize for different kinds of HW
- [d2b3b18](https://github.com/emchan/researchagent/commit/d2b3b18) Initial commit
- [72a8695](https://github.com/emchan/researchagent/commit/72a8695) Initial commit

{% endraw %}