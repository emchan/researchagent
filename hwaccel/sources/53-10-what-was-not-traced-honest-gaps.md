# 10. What was *not* traced (honest gaps) [#](#10-what-was-not-traced-honest-gaps)
- CUDA user-mode runtime/driver (libcuda.so, libcudart.so), cuBLAS, cuDNN: **binary only**.- NVIDIA GSP firmware and AMD MEC/pFP firmware: **closed**; only their kernel-side programming
interfaces are source-backed.

- Level Zero below the API entry points (NEO command submission, `i915`/`xe` kernel ioctls):
**not checked**.

- Vulkan / Metal / DirectML submission chains: **not checked** (no clones in this environment).- DRM_ACCEL vendor ioctls (`drivers/accel/*`): present in the linux clone but **not checked** stage
by stage.

- Any measured latency: **not measured**.
Cross-references: device-node and driver details in [`drivers.md`](docs/drivers.html), capability entry points in [`callgraph.md`](docs/callgraph.html), kernel families in [`kernels.md`](docs/kernels.html), snippet evidence in [`snippets.md`](docs/snippets.html), collectives in [`collectives.md`](docs/collectives.html), correctness of the traced kernels in the tensorverify project, hardware mechanisms in aihw, and deployment implications in agentic-ecosystem.
<div class="takeaways"><strong>Takeaways — Dispatch path</strong>- Dispatch traverses framework, library, runtime, and driver layers; each layer can drop or reroute a kernel.- The swimlane is the fastest way to see where a backend falls out of the path.- Profile the dispatch path before blaming kernel performance.</div></div></section>
<section class="panel" id="authors"><div class="doc"><h1 id="authors-of-non-cuda--cuda-backend-work">Authors of Non-CUDA / CUDA-Backend Work <a class=perma href="#authors-of-non-cuda--cuda-backend-work" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
This document records the people behind the 686 findings in `findings.db`: who they are, which projects they touched, their (inferred) affiliation, the languages each project is written in, and what they are notable for. Commit dates span 2020-01-09 → 2026-12-07; 480 of the 686 findings concern non-CUDA backends and 206 concern CUDA features/bugs.

**Method / caveats**

- Author name, e-mail and date were read from the commits recorded in `findings.db`
(`git show -s --format=%an|%ae|%aI <commit_id>`), so every row is tied to a real commit hash.

- **Affiliation is inferred from the commit e-mail domain.** Contributors using
`users.noreply.github.com` or a personal domain are listed as unaffiliated unless another of their findings used a corporate address. Real employers may differ.

- Mirror/automation identities appear in these histories and are *not* independent people:
`i-robot` (9), `A. Unique TensorFlower` (7), `jax authors` (4), `bottler` (1), `LightSeek Foundation` (1).

- Languages are a file census of each repository (`git ls-files` extension counts), not of the
individual's own code.

- 422 distinct author identities contributed the 686 findings; only 8 span
≥2 projects, which shows backend work is organised per-vendor rather than per-person.

Regenerate with `python3 helpers/make_authors.py`.
