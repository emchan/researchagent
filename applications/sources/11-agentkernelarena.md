# AgentKernelArena
Primary source fetched 2026-12-08: [arXiv:2605.16819](https://arxiv.org/abs/2605.16819) (Younesian, Ouyang, Rafati, Rezagholizadeh, Zhou, Liu, Liu, Liu, Yang, Li, Liu, Li, Appia, Gu, Barsoum — AMD; submitted 16 May 2026; [PDF](https://arxiv.org/pdf/2605.16819)). AgentKernelArena benchmarks **full AI coding-agent workflows** on GPU kernel optimization — not single-shot generation. **196 tasks** span HIP-to-HIP optimization, Triton-to-Triton optimization, and PyTorch-to-HIP translation (the project README records 24/148/24 for the paper version; recheck the current repo revision before repeating). Agents run in isolated workspaces with source, build infrastructure, evaluation scripts, prompt, optional cheatsheets, target functions, timeout, and iteration budget; gated compilation → correctness → performance checks feed centralized scoring, plus an **unseen-configuration generalization protocol**.

Abstract-confirmed results: near-perfect compilation and high correctness on most categories; strongest configurations achieve mean speedups up to **6.89× (PyTorch-to-HIP), 6.69× (HIP-to-HIP), 2.13× (Triton-to-Triton)**; agents tested include Cursor Agent, Claude Code, Codex Agent. The generalization finding is the scientifically interesting one: HIP-to-HIP and Triton-to-Triton optimizations largely transfer to unseen input shapes, but **PyTorch-to-HIP shows substantial correctness drops on unseen shapes — agents generating kernels from scratch frequently hardcode shape-specific assumptions**. Reported hardware: AMD Instinct MI300X/ROCm (repo docs reference gfx942/gfx1201 defaults and mi355x-runtime). Do not assume other vendors/shapes were tested.

AgentKernelArena / Figure 5 — mean speedups by task category (reported, paper version)

<div class="chart-wrap">
<svg viewBox="0 0 860 190" class="svg-chart" role="img" aria-label="Bar chart: PyTorch-to-HIP 6.89x, HIP-to-HIP 6.69x, Triton-to-Triton 2.13x mean speedups">
<g font-size="11" fill="currentColor">
<line x1="220" y1="14" x2="220" y2="150" stroke="var(--line)"/>
<rect x="220" y="24" width="483" height="26" fill="var(--accent2)"/><text x="215" y="42" text-anchor="end">PyTorch-to-HIP</text><text x="709" y="42">6.89× mean</text>
<rect x="220" y="64" width="469" height="26" fill="var(--accent)"/><text x="215" y="82" text-anchor="end">HIP-to-HIP</text><text x="695" y="82">6.69× mean</text>
<rect x="220" y="104" width="149" height="26" fill="var(--warn)"/><text x="215" y="122" text-anchor="end">Triton-to-Triton</text><text x="375" y="122">2.13× mean</text>
<text x="220" y="168" font-size="9" fill="var(--muted)">Speedup is not correctness: PyTorch-to-HIP's highest speedup coexists with substantial unseen-shape correctness drops (shape hardcoding). Compilation + tests ≠ proof for all inputs.</text>
</g></svg>
</div>
Crosswalk: [hwaccel](../hwaccel/index.html) owns per-backend kernel catalogs and repository findings; [tensorverify](../tensorverify/index.html) owns formal-verification comparison (compilation + correctness + speedup tests do not prove memory ordering, race freedom, or numerical bounds for all inputs); [aihw](../aihw/index.html) owns the hardware targets (MI300X/CDNA3, CDNA4/5, gfx1201).

<div class="takeaways"><strong>Takeaways — AgentKernelArena</strong>

- Full agent workflows beat single-shot generation as the unit of evaluation; gated checks + unseen-configuration protocols are the design contribution.
- The PyTorch-to-HIP unseen-shape correctness drop is the headline generalization finding — agents hardcode shapes.
- Speedup claims are category- and hardware-specific (MI300X/ROCm reported); do not transfer them across vendors.
</div>
