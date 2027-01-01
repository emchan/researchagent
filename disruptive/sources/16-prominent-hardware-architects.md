# Prominent hardware architects' thinking: Patterson, Vahdat, Keller, and others

**Problem statement.** This chapter records named architects' *stated* challenges and proposed solutions with citations — not summaries of their reputations. The goal is traceable attribution: who said what, where, and where they disagree. Covered: David Patterson (RISC history → RISC-V → TPU/AI systems), Amin Vahdat (Google: TPU pods, optical circuit switching, Jupiter-scale fabrics, agentic compute boom), Jim Keller (Tenstorrent: Tensix/RISC-V, chiplets, dataflow), plus other prominent voices identified during research (Norman Jouppi for TPU lineage; Onur Mutlu for memory hierarchy; Ljubisa Bajic for Tenstorrent's RISC-V bet). Disagreements are noted explicitly, per the directive.

## David Patterson — the quantitative-methods line

**Stated position (cited).** Patterson's through-line is *co-design under measurable cost/efficiency constraints*: instruction set, data movement, memory hierarchy, and specialized hardware must be evaluated as a quantitative system, not as isolated chips. Evidence: the 7th edition of *Computer Architecture: A Quantitative Approach* (2026, with Hennessy) remains the field's textbook; his Berkeley Par Lab history (AlexNet-era GPU work with Jensen Huang); and the IEEE Micro paper covering five TPU generations (v2 → Ironwood/TPU7) co-authored by Jouppi, Lakshmanamurthy, Young, and Patterson, whose conclusion — "the architecture barely changed, yet the system grew 3600x" — is a direct statement of his co-design thesis.

**Challenges he names.** (1) Agentic systems are causing a broad shortage of GPUs, TPUs, memory, *and CPUs* — demand is no longer inference-shaped. (2) The end of Dennard scaling forced the multi-core/many-core turn; single-thread era is over. (3) Energy and water misconceptions about datacenters need real numbers, not folklore. (4) He is most excited by high-bandwidth flash (HBF) as the next memory-tier answer — a memory-hierarchy proposal, not an accelerator proposal.

**Proposed solutions.** RISC-V openness for the control-plane/ISA layer; TPU-class domain-specific acceleration for the math layer; quantitative TCO framing (TPU payback ~1 year vs GPU ~2 years in his telling) as the decision metric.

## Amin Vahdat — the fabric-and-power line

**Stated position (cited).** Vahdat's public record (CEO Summit talk, Sequoia podcast, Google press): (1) "The network defines performance" — at AI-cluster scale, electrical links alone cannot solve power and latency; Google uses optical circuit switching (OCS) to minimize optical-electrical conversion and packet processing, rerouting around failures in real time. (2) Scaling path: TPU superpods of ~9,600 → datacenter networks of 100,000 → long-term 1,000,000 chips, all OCS-routed. (3) Efficiency framing: latest TPU roughly doubles performance-per-watt per generation; liquid cooling + optical switching gave ~100x sustained-performance improvement relative to conventional architecture design; demand for training/serving grew 10x year-over-year. (4) Agentic AI is "the next explosion" driving the compute boom; he frames value as *value per watt*. (5) On specialization: the TPU program began against the "bitter lesson of chips" conventional wisdom (don't build custom accelerators because Moore's Law generalizes); the transformer's invention mid-program was the pivot that validated specialization. He notes the *next* specialization level — burning a specific model's layer shapes into silicon — is "a very, very interesting direction."

**Challenges he names.** Power and cooling are *the* bottleneck (his chapter title, literally: "Power and Cooling: The Bottleneck"); chip cycles are getting shorter than the traditional 2-year cadence; packaging and test matter more each generation.

## Jim Keller / Tenstorrent — the heterogeneous-dataflow line

**Stated position (attributed via vendor record; primary interviews not fetched this run — gap noted).** Tenstorrent's architecture: Tensix cores (RISC-V-based vector/matrix cores in a dataflow mesh), chiplet-first design, and an explicit bet that *heterogeneous, programmable, open-ISA* compute beats both monolithic GPU and fixed-function ASIC for the long tail of workloads. Keller's public statements emphasize dataflow (deterministic movement of tiles) and the RISC-V ecosystem as the vehicle for architectural pluralism. **Where this diverges from Patterson's RISC-V minimalism:** Patterson's RISC-V is a *control-plane/ISA-layer* openness story (small, verifiable, open standard); Keller's Tenstorrent RISC-V is a *compute-mesh* story (many small cores as dataflow tiles). Same ISA, different faith: Patterson trusts the open ISA + quantitative methods; Keller trusts heterogeneous composition + dataflow scheduling. The divergence is real but narrower than it looks — both reject the monolithic general-purpose CPU as the AI-era center.

## Other prominent voices identified

- **Norman Jouppi** (Google): TPU lineage author; the five-generation TPU paper is the primary source for TPU evolution numbers.
- **Onur Mutlu** (CMU/ETH): memory-hierarchy and near-memory/PIM research line — the academic backbone of the CXL-NDP/PNM designs cited in topics 13/15. (Not interviewed this run; cited via the papers his groups publish.)
- **Ljubisa Bajic** (Tenstorrent CEO→CTO swap, 2024): publicly framed Tenstorrent as the RISC-V challenger to CUDA lock-in; the swap itself signals the company's architecture-first pivot.
- **NoC/fabric voices**: the optical-switching and torus-topology line (Vahdat's org) vs the electrical scale-out line (NVIDIA NVL72 domain) is the field's central unresolved fabric disagreement of 2026.

## Explicit disagreements (per directive)

| Question | Patterson | Vahdat | Keller/Tenstorrent |
|---|---|---|---|
| Center of AI compute | Domain-specific (TPU) + open ISA (RISC-V) control plane | Fabric-first: network defines performance; TPU is one node type | Heterogeneous mesh of small cores; chiplets |
| RISC-V role | Verifiable minimalism for control/ISA layer | Not a public focus | Core compute vehicle (Tensix) |
| Scaling path | Quantitative TCO (payback years) | OCS-routed pods to 1M chips | Dataflow tiles, chiplet composition |
| Bottleneck | Memory hierarchy (HBF proposal) | Power/cooling + electrical links | Memory movement within mesh |

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| TPU system growth v2→Ironwood | 3600x system, architecture "barely changed" | IEEE Micro TPU paper (Jouppi/Patterson et al.) |
| TPU superpod → target | ~9,600 → 100k → 1M chips | Vahdat CEO Summit talk |
| TPU perf/W per generation | ~2x | Vahdat public statements |
| Sustained perf improvement (cooling+OCS) | ~100x vs conventional design | Vahdat/Google press (AIwire) |
| Training/serving demand growth | 10x YoY | Vahdat |
| TPU payback vs GPU (Patterson) | ~1 yr vs ~2 yr | Patterson talk coverage |
| Google capex (Patterson's figure) | $205B | Patterson talk coverage |

## Implications (security / performance / design)

- **Security**: the architects disagree about where trust lives (ISA openness vs fabric control vs mesh heterogeneity); guardrails (topic 12) must be layered accordingly — there is no single architect's security model to adopt.
- **Performance**: the consensus across all three is *domain-specific math + general control + composition at scale*; the disagreement is about the composition substrate (OCS vs NVLink-domain vs dataflow mesh).
- **Design**: expect the 2026-2030 procurement question to be "which fabric," not "which chip" — that is Vahdat's thesis and it is winning mindshare in vendor roadmaps.

## Workload–hardware co-evolution lens (topic 10)

Each architect's stated bottleneck is the previous generation's solution: Patterson's HBF proposal answers the memory bottleneck Vahdat's fabrics created; Keller's mesh answers the monolith bottleneck Patterson's TPU line created. The co-evolution loop is visible in real time through their public statements.

## Guardrails lens (topic 12)

None of the three proposes formal verification as a primary guardrail; the guardrails question is addressed in topic 12 by other actors (guard models, LlamaFirewall-class tooling). This is a noted absence in the architects' public record.

## Cross-links

- topic 13/15: the design directions these architects advocate
- topic 09: formal verification as the missing guardrail in all three visions
- isagent: ISA/IR cheat sheet (RISC-V/SPIR-V/PTX as the ISA layer Patterson discusses)
- llm: the workload shapes (decode GEMV, attention) that drive all three architectures

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | David Patterson — UC Berkeley EECS profile (research scope: computer architecture, RISC-V) — https://eecs.berkeley.edu/people/david-patterson | web | chapter-sourced |
| 2 | 50 Years of Computer Architecture: From Mainframe CPUs to DNN TPUs and Open RISC-V (Patterson talk) — https://r6.ieee.org/scv-cs/david-patterson-50-years | web | chapter-sourced |
| 3 | Dave Patterson: Google TPU payback / AI compute & energy limits (talk coverage) — https://www.youtube.com/watch?v=3w5b8x0ouFI | web | chapter-sourced |
| 4 | Google's Five TPU Generations and OCS (Jouppi, Lakshmanamurthy, Young, Patterson; IEEE Micro Jul/Aug 2026) — https://www.simpletechtrend.com/en/post/google-tpu-v2-to-ironwood-ocs-architecture-en | web | chapter-sourced |
| 5 | [CEO Summit Special] Google's Amin Vahdat: Agentic AI Drives a Compute Boom and Value per Watt — https://www.youtube.com/watch?v=mLMEOFdTqlU | web | chapter-sourced |
| 6 | Google's AI Infrastructure Chief Amin Vahdat on Physics & Economics of Frontier AI (Sequoia) — https://finance.biggo.com/podcast/85f0fdc552c2eea4 | web | chapter-sourced |
| 7 | Google Cloud preps for agentic AI era with Ironwood TPU (Vahdat quotes: 10x demand, 100x sustained perf) — https://hpcwire.com/aiwire/2025/04/09/google-cloud-preps-for-agentic-ai-era-with-ironwood-tpu-new-models-and-software | web | chapter-sourced |
| 8 | TPU v4 pods and optical circuit switching (architecture notes) — https://expandingfrontier.ai/node/tpu_v4 | web | chapter-sourced |
| 9 | Tenstorrent architecture (Tensix cores, RISC-V, chiplets) — https://tenstorrent.com/ | web | chapter-sourced |
| 10 | David Patterson — Google Research profile — https://research.google.com/people/davidpatterson/ | web | chapter-sourced |
| 11 | Computer Architecture: A Quantitative Approach, 7th ed. (Hennessy & Patterson, 2026) — publisher record (gap: no stable URL fetched) —  | note | chapter-sourced |

### Dead links

*Dead as of 2027-01-01 (DNS lookup failure on two public resolvers); kept for provenance.*

| # | Reference | Type | What it supports |
|---|---|---|---|
| 12 | Onur Mutlu — CMU/ETH memory hierarchy research line — https://people.ece.cmu.edu/~omutlu/ | web | chapter-sourced |

