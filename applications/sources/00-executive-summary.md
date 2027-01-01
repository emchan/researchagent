# Executive summary
Agentic AI in late 2026 is a **measurement problem more than a capability problem**. The same model can score 76.8% or 98.2% on SWE-bench Verified depending on the board, harness, and attempt budget; customer-support vendors publish resolution rates spanning 15%–98.3% for the same underlying metric definition; and Terminal-Bench's task set is a moving target (4.1 keeps 66 tasks while hardening verifiers against reward hacking). This report inventories what is actually shipped, piloted, or researched across seven application domains and six benchmark families, and separates <span class="tag tag-reported">reported</span> vendor claims from independently checkable numbers.

Three structural findings recur everywhere. **First, the verifier is the product:** τ-bench's pass^k reliability metric, AgentKernelArena's gated compilation/correctness/performance checks with an unseen-configuration protocol, and Terminal-Bench 4.1's hardened verifiers all exist because a single-pass score misleads. **Second, harness beats model at the frontier:** the SWE-bench Verified spread (76.8%–98.2%) is explained by harness and board choices, not by model quality alone. **Third, the pilot-to-production gap is the real adoption metric:** only ~5% of custom enterprise AI tools reach production, while 74% of organizations plan agentic deployment within two years and just 21% report mature governance <span class="tag tag-reported">reported</span> (secondary aggregators; see Cross-project implications for the disruptive scan that tracks these trends over time).

Executive summary / Table 1 — domain snapshot

<div class="tablewrap scrollmax freeze-first">
| Domain | Strongest evidence today | Status mix | Bound | Key benchmark(s) | Biggest open risk |
|---|---|---|---|---|---|
| Financial risk / payments | JPMorgan ~$18B tech budget; 400+ (Forbes) vs 450+ (~$1.5B value) production AI use cases reported | shipped + gated | Both (CPU+GPU) — model inference on GPU; data lineage, reconciliation, and controls on CPU/memory | internal; τ²-bench banking domain | agent authority enforcement ("controls, not prompts") |
| Customer support | median resolution 70% across 195 deployments; range 15–98.3% reported | shipped, uneven | Both (CPU+GPU) — LLM inference on GPU; session state, policy checks, and tool calls on CPU/memory | τ²-bench (pass^k) | metric-definition instability (±17 points by name) |
| Medical | ambient scribes scaled; omission is the dominant error class reported | shipped (admin) + research (CDS) | Memory-bound — ambient-scribe and record workloads stream encounter/EHR data; KV and document memory dominate | PhysicianBench, TeleMedBench, MedScribe | synthetic benchmark accuracy ≠ clinical safety |
| Deep research | BrowseComp: DR ~51.5% vs humans giving up on 70.8% reported | shipped products | Memory-bound — long-context KV cache and large source corpora dominate over raw FLOPs | BrowseComp, DeepResearch Bench, GAIA | citation faithfulness; contamination |
| Hardware design (RTL) | VerilogEval/RTLLM/CVDP/ChipBench cluster; LeanHardware formal layer reported | research + early product | CPU-bound — simulation, compilation, and formal tools are CPU/thread-bound; GPUs rarely accelerate the loop | VerilogEval v2, RTLLM 2.0, RTL-BenchLS | compilation ≠ functional correctness ≠ signoff |
| Coding agents | SWE-bench Verified top 83.5–98.2% by board reported | shipped everywhere | Both (CPU+GPU) — inference on GPU; builds, tests, and repo tooling on CPU | SWE-bench Verified, Terminal-Bench | board/harness variance; test gaming |
| Security-bug finding | 34 confirmed zero-days found+disclosed by an agent pipeline (ICLR 2026) reported | research + vendor tooling | CPU-bound — fuzzing, static analysis, and PoC execution are CPU-bound; model calls are a minority share | SEC-bench, CVE-Bench, CyberGym | false positives; verification is the bottleneck |
</div>
<div class="takeaways"><strong>Takeaways — Executive summary</strong>

- Reported ≠ reproduced: every number above carries a board, harness, or vendor attribution; none is claimed as independently reproduced here.
- The verifier design (pass^k, gated checks, unseen-configuration protocols, hardened verifiers) is the fastest-moving part of the evaluation stack.
- Adoption risk has shifted from "does it work" to governance, production engineering, and metric hygiene.
</div>
