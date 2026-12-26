# Sources [#](#sources-3)
- NVIDIA Confidential Computing docs: threat model (CC/PPCIE traffic tables), configure
CC mode, configure confidential container workloads, attestation, supported platforms.

- NVIDIA whitepapers: Secure AI with Blackwell and Hopper GPUs (WP-12554-001 v1.3: bounce
buffers vs TDISP/IDE), Confidential Compute on Hopper H100 (WP-11459-001).

- NVIDIA technical blog: Confidential Computing on H100 (2023-08-03: encrypted bounce
buffers, signed command buffers, transparent CUDA in CC-on).

- Confidential Containers (CoCo) docs: NVIDIA GPU examples (SPT/PPCIE/MPT pod fragments).- gVisor.dev (Sentry user-space kernel for agents); Kata Containers docs/limitations;
Firecracker; Docker Sandboxes security model (five isolation layers); GKE Agent Sandbox architecture requirements (gVisor-only GPU/TPU sandbox support); CSA agent-runtime landscape (2026-10-27); Agent Sandbox SIG Kata/Firecracker use-cases.

- Companion note: [network-isolation.md](docs/network-isolation.html) (CPU+DPU container isolation).</div></section>
<section class="panel" id="hygon-xpu"><div class="doc"><h1 id="hygon-xpu-cpus-dcu-accelerators-and-the-hsl-ecosystem">Hygon XPU: CPUs, DCU accelerators, and the HSL ecosystem <a class=perma href="#hygon-xpu-cpus-dcu-accelerators-and-the-hsl-ecosystem" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
Research note, 2026-12-22. "Hygon XPU" in practice means two coupled things: Hygon's x86 CPU line (Dhyana / C86 platforms, built on the AMD joint-venture license) and its accelerator line — the **DCU** (Deep Computing Unit, marketed as 深算 / "DeepCalc" per generation). "xPU" is Hygon's own generic term for third-party and in-house accelerators that couple to Hygon CPUs over **HSL (Hygon System Link)**; the DCU is Hygon's xPU.
