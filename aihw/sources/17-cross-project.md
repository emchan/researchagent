# Cross-Project Implications

      <div class="takeaways">
        ### Key Takeaways
        
          - Each sibling repository owns a distinct layer: `aihw` owns hardware mechanisms; `llm` owns model architecture; `hwaccel` owns real-repo kernel/driver evidence; `tensorverify` owns ISA-level reasoning; `agentic-ecosystem` owns deployments/racks; `applications` owns domains/benchmarks; `disruptive` owns future trends.
          - Hardware claims here should be consumed by those repos as the "mechanism layer"; conversely, deployment pain points recorded in `agentic-ecosystem` motivate hardware sections here.
          - Cross-references link to canonical homes rather than duplicating content (per REPORTING.md).
        
      </div>

Cross-project / Table XP.1 — cross-project ownership map

<div class="tablewrap scrollmax freeze-first">
| Sibling repo | What it owns | What aihw supplies / consumes |
|---|---|---|
| ../applications/README.md | Concrete application domains + benchmarks: hardware design, coding agents, generated-kernel optimization, verification, reliability, deployment requirements. | aihw supplies hardware mechanisms + hardware targets; applications consumes them for domain fit and benchmark design. |
| [../hwaccel/index.html](../hwaccel/index.html) | AI hardware acceleration in real software repositories: kernel families per backend (GEMM, quantized matvec, attention, MoE/grouped GEMM, collectives), driver/device-node APIs, per-project findings (CUDA, ROCm/HIP, SYCL, Vulkan, XLA/TPU, Neuron, AMX/SME…), findings.db. | aihw explains why kernels take the shapes they do (tile shapes, memory hierarchy, coherence); hwaccel provides the empirical kernel evidence that validates those explanations. |
| ../tensorverify/README.md | ISA-level reasoning: PTX vs SASS, tensor kernel semantics, GEMM accumulation, coherence, data exclusivity, cross-hardware applicability; ISA reference corpus (CDNA3/CDNA5, AMX, SME, TPU, Trainium). | aihw's coherence/ordering/page matrices depend on tensorverify's ISA ground truth; tensorverify's cross-hardware applicability questions motivate aihw's taxonomy. |
| ../agentic-ecosystem/README.md | Deployments: rack designs (GB200 NVL72 / Vera Rubin, Helios, TPU/Trainium/Maia/MTIA sandboxes), power/memory/interconnect limits (Part III Ch 10–15), customer needs (Ch 4), agentic workloads incl. KV transfer/routing/offload (Part IV). | aihw's interconnect, memory-pool, and acceptance sections feed rack design; agentic-ecosystem records the deployment ledger (e.g., Meta Vistara CXL) that aihw cites. |
| ../llm/README.md | Popular LLM architectures and trends; model-layer detail (attention variants, MoE, quantization needs). | llm connects hardware mechanisms (KV cache, attention, numerics) to model architecture; aihw keeps model-layer detail out of scope and links here. |
| ../disruptive/README.md | Upcoming hardware/interconnect/memory/packaging/accelerator/verification trends with timeframe + likely impact + confidence. | aihw checks architecture + source + physical + verification feasibility of disruptive claims (e.g., Z-Angle Memory, CXL 3.x pooled memory, optical I/O, ternary compute). |
</div>
      Table XP.1: Cross-project ownership map. Links are relative paths within the researchagent workspace; they are references, not runtime dependencies of this file.

## How conflicts and layer boundaries are handled

This table is the hardware-side mirror of the applications section's [cross-project chapter](../applications/index.html#cross-project-implications); the two are kept consistent by policy, not by synchronization: when a claim appears in both sections, the **canonical home** for that fact decides, and the other section links rather than restates (per REPORTING.md). Worked examples of the policy in force: contested HBM market-share vintages and China-list membership are adjudicated in the [gaps register](#gaps); board/harness attribution rules live in the applications requirements chapter; deployment economics and TCO live in agentic-ecosystem. Two further siblings complete the map without needing table rows: [evolution](../evolution/index.html) tracks the cross-layer coevolution timeline that these ownership boundaries produce over time, and [isagent](../isagent/index.html) carries the descriptive ISA atlas that tensorverify reasons about formally.

The layering rule for consumers: hardware claims here should be consumed by sibling repos as the "mechanism layer" — never quoted out of layer as deployment outcomes or benchmark scores. The three evidence classes (benchmark passage, formal proof, production outcome) are kept distinct in the applications chapter; aihw's matrices are mechanism evidence, and no cell of Table CM.1/PS.1/FD.1 is a performance claim until the citing chapter supplies one.
