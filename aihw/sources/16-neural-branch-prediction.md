# Neural branch predictors (NVIDIA Vera "Olympus") — which workloads benefit
Neural branch prediction (perceptron/path-based/CNN predictors, Jimenez et al. 2002/2005,
BranchNet, Tarsa et al.) replaces geometric history tagging with a learned linear (or
convolutional) model over branch history, so accuracy scales *linearly* with history
length instead of exponentially. NVIDIA's Vera CPU (Olympus core) ships one alongside
special-purpose predictors and claims 2 taken branches/cycle "with zero penalty", up to
2.3x higher predictions/cycle and 3.5x more taken branches/cycle vs competition, and +50%
IPC vs Grace. NVIDIA's stated target set: <em>interpreters, databases, compilers, agent
workloads, graph analytics, data-processing frameworks</em> — large instruction footprints
with irregular, statistically-biased control flow (incl. on-the-fly AI-generated Python).

<div class="tablewrap scrollmax freeze-first">
| Workload class | Why neural BP helps (or not) | Evidence |
|---|---|---|
| Interpreters / scripting engines (incl. AI-generated Python) | Long-range, statistically-biased control flow; large instruction footprint; history correlations too deep/long for geometric tagging | NVIDIA Vera whitepaper; The Register deep dive |
| DBMS dispatch / pointer-chasing | Irregular indirect branches; mispredictions concentrated in a few hot PCs — exactly the H2P tail neural predictors win | NVIDIA whitepaper ("large databases"); SONet/Bullseye H2P offload results |
| Compilers / build systems | Dense short basic blocks: frontend branch-throughput bound; 2-taken-branch/cycle sustain matters | NVIDIA whitepaper (frontend bandwidth) |
| Agent runtimes / agentic code | Branch-heavy generated stacks (PyTorch host loops, orchestration); NVIDIA positions Vera explicitly for agentic workloads | NVIDIA agentic-workloads blog (2026-06) |
| Graph analytics / data-processing frameworks | Irregular control flow + irregular memory (graph prefetcher is the companion feature) | NVIDIA whitepaper; Vera perf-tuning guide |
| Tight regular loops | No gain: TAGE/gshare already near-perfect; neural adds latency/area without accuracy | CBP2025 results; NUDT comparative study |
| Entropy-dominated branches (crypto, adversarial input) | No predictor wins; mispredictions irreducible | Workload-characterization literature (arXiv 2512.15827) |
| Multi-process / multi-tenant contexts | History pollution across contexts degrades learned weights; CNN predictors unstable there | NUDT comparative study (2025) |
</div>
The production pattern is hybrid, not neural-alone: TAGE-SC-L as base with the neural
predictor overriding only the hard-to-predict tail (CBP2025 winners Bullseye and PIP:
MPKI 3.40–3.47; SONet offloads H2P branches to a shallow online NN; BranchNet uses
compile-time CNNs for branches TAGE cannot). Path-based neural prediction shows
linearly-inseparable branches are ~50% of all branches and almost all mispredictions
(ACM TACO 2005) — the headroom neural predictors capture.

**Sources:**
[NVIDIA Vera CPU whitepaper](https://dam-cdn.nvd.orangelogic.com/AssetLink/lptf1ea6nbw67y10wro347r4a3biqt0w.pdf);
[NVIDIA agentic-workloads blog](https://developer.nvidia.com/blog/nvidia-vera-cpu-sets-a-new-standard-for-agentic-workloads-in-ai-factories);
[The Register deep dive](https://www.theregister.com/systems/2026-08-01/nvidias-vera-cpu-and-the-olympus-cores-that-power-it-deep-dive/5282056);
[Tom's Hardware](https://www.tomshardware.com/pc-components/cpus/nvidia-spills-the-beans-on-vera-cpu-spec-benchmarks-revealed-olympus-architecture-detailed-and-more/2);
[Jimenez, neural BP (TACO 2002)](https://dl.acm.org/doi/10.1145/571637.571639);
[path-based neural BP (TACO 2005)](https://dl.acm.org/doi/10.1145/1062247.1062250);
[BranchNet (IEEE 2020)](https://ieeexplore.ieee.org/document/9251928);
[workload characterization for branch predictability](https://arxiv.org/html/2512.15827).
