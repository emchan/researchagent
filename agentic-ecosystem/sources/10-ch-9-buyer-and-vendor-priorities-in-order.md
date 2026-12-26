[← Back to main report](#main)

## Buyer priorities, in order
Priority order matters because buyer constraints bind in sequence: you cannot benchmark what you cannot power, you cannot scale what you cannot admit agents to, and you cannot optimize TCO for a workload whose residency architecture is wrong. The table below orders eight priorities for the typical 2026 buyer (enterprise or neocloud-adjacent), each with a "why now" grounded in a verified fact and a falsifiable test. Frontier labs reorder the top rows (interconnect first); regulated enterprises reorder toward controls first — the order below is the median case.

Two priorities are non-obvious but load-bearing. *Benchmark integrity* is a priority because the evidence base is harness-dependent: SWE-bench Verified spans 83.5%–98.2% across boards <span class="tag tag-reported">reported</span>, so a vendor's leaderboard score is a claim, not a specification. *Financing awareness* is a priority even for buyers who don't borrow, because your supplier's balance sheet is your supply chain: the guidance-to-actuals gap ($700–828B guidance vs $301B H1 actuals <span class="tag tag-reported">reported</span>) resolves somewhere, and the resolution path determines whether capacity you booked in 2026 exists in 2027.

<span class="figure-label">Ch 9 / Buyer priority table</span>
| # | Priority | Why now | When | Test of success |
|---|---|---|---|---|
| 1 | Secure power and grid position | ERCOT queue ~420–474 GW requested vs ~37 GW approved / ~9 GW energized reported; PJM capacity at $325–333/MW-day caps | Immediately; queues move in years | Contracted MW with delivery dates; time-to-energize per MW |
| 2 | Lock memory (HBM) allocations | HBM4 commercial ramp (Samsung Feb 2026); SK Hynix ~50–62% share concentration reported | Next procurement cycle | Allocated GB per accelerator; substitution plan if rationed |
| 3 | Benchmark-based procurement | Same model scores 83.5% vs 97–98.2% on SWE-bench Verified across boards/harnesses reported | Before every large purchase | Your own board run with pinned harness; variance published internally |
| 4 | Enforceable agent controls (mandates, admission) | JPMorgan blocks outside agents; "enforceable controls, not prompts"; signed-mandate PoC reported | Now — before agents touch production systems | Can an agent be revoked mid-session with an audit trail? |
| 5 | Residency architecture | EU AI Act GPAI obligations live 2026-08-02; legacy models comply by 2027-08-02 reported | Design phase; re-check 2027-08-02 | Five locational decisions documented per workload (Ch 7 flow) |
| 6 | Multi-stack optionality | Custom silicon diversification (Ironwood $12/chip-hr; Trainium3; d-Matrix production) reported | Ongoing | Can one workload run on two stacks with <20% performance delta? estimate threshold |
| 7 | Utilization / TCO discipline | Guidance-to-actuals capex gap; efficiency gains falling faster than list prices | Quarterly re-baseline | Cost-per-verified-task trend, not cost-per-GPU-hour (App E calculator) |
| 8 | Supplier financing awareness | ~$1T market-value erase referenced in Fortune coverage reported; neocloud debt exposure (Ch 23) | Continuous | Debt/revenue and contracted-revenue coverage of your suppliers |

## Vendor priorities
Vendor priorities below are analytical judgments (<span class="tag tag-estimate">estimate</span>) derived from verified 2026 moves; they are this book's reading of strategy, not vendor statements. The pattern across all ten: **everyone is racing the same two clocks** — power availability for their buyers, and evidence credibility for themselves. NVIDIA defends the scale-up domain while the Rubin roadmap absorbs reported spec-cut scrutiny; AMD converts headline GW into shipped racks; the clouds set inference price floors; the neoclouds survive concentration.

For Oracle, CoreWeave, and Lambda specifically, no company-verified facts were gathered in this research pass; their rows are marked as inference from market position and should be treated as hypotheses to test (Ch 26's job-posting intelligence is the right follow-up). The dependency chain diagram after the tables shows how vendor priorities chain into buyer priorities — a vendor missing its priority propagates downstream.

<span class="figure-label">Ch 9 / Vendor priority tables (NVIDIA / AMD / Intel / Arm / AWS / Google / Microsoft / Oracle / CoreWeave / Lambda)</span>
| Vendor | Top priority | Evidence anchor | Main risk | First test |
|---|---|---|---|---|
| NVIDIA | Defend scale-up dominance through Rubin ramp; restore roadmap credibility | Vera Rubin NVL144 volume production 2026; reported spec cuts (HBM4 pin 11.7→9.6 Gbps; Rubin CPX slippage) reported/unverified | Buyer power bills → dual-sourcing (Meta pattern) | Delivered MFU at customer sites vs roadmap |
| AMD | Convert GW headlines into shipped racks and standing fleets | Helios MI455X shipping end Q3 2026; OpenAI 6GW, Meta 6GW, Anthropic ≤2GW reported | Order book thinner than headlines unverified; software depth vs CUDA | Shipped-volume disclosure + third-party rack benchmarks |
| Intel | Win the CPU sandbox/host rack; make offload engines (QAT/IAA/DSA/AMX) the data-movement default | Xeon 6+ Clearwater Forest class in Design E analysis estimate | Arm density advantage; accelerator mindshare | Sockets shipped into agent fleets (Ch 15 Design E) |
| Arm | Be in every sandbox host (Neoverse IP: Vera CPU, Graviton-class, licensees) | Vera CPU 88-core reported; Design C/D/E use Arm-class hosts | Software gravity of x86/CUDA | Arm-hosted share of agent racks |
| AWS | Price-floor inference with Trainium3 while keeping NVIDIA elasticity credible | Trainium3: 144GB HBM3e, 4.9 TB/s, 2.52 PFLOPS reported | Custom-silicon utilization risk; customer portability expectations | Managed price-per-token trend vs Ironwood's $12/chip-hr anchor |
| Google | Set the inference price floor; scale Ironwood pods | Ironwood $12/chip-hr on-demand; pods to 9,216 chips reported | Ecosystem lock-in backlash; capacity for external demand | External tenant growth on TPU vs GPU SKUs |
| Microsoft | Close the facilities gap that cut its capex guidance | ~$170B guidance cut on third-party DC delays reported; OpenAI multi-vendor compute | Queue position behind peers; OpenAI concentration | DC delivery dates vs guidance; realized capex |
| Oracle | estimate (no verified facts this pass): sovereign/regulated-workload niche + OCI GPU capacity | None gathered — hypothesis row | Capacity financing; competition from hyperscalers | Named regulated deployments (watch Ch 26 signals) |
| CoreWeave | estimate (hypothesis): contracted-revenue coverage + queue position; survive concentration | None gathered — hypothesis row (Ch 23 bust-exposure table is the framework) | Debt-funded buildout; customer concentration | Debt/revenue; contracted backlog duration |
| Lambda | estimate (hypothesis): enterprise/GPU-cloud hybrid positioning; avoid neocloud price war | None gathered — hypothesis row | Same financing exposure as neocloud peers | Enterprise contract wins; utilization disclosures |

## Dependency chain
Vendor and buyer priorities are not independent lists; they chain. Power priority (buyer #1) depends on facility builders and grid operators; memory priority (buyer #2) depends on the HBM trio's allocation decisions; benchmark priority (buyer #3) depends on vendors shipping honest scores; controls priority (buyer #4) depends on platform vendors exposing mandate primitives. The chain diagram below shows the propagation; a failure at any node degrades everything downstream of it, which is why Ch 28 (devil's advocate) and Ch 29 (red team) exist.

<span class="figure-label">Ch 9 / Dependency chain (vendor priority → buyer constraint propagation)</span>
flowchart TD
  P[Power / grid queue ERCOT ~420-474 GW requested] --> R[Rack availability]
  M[HBM4 allocation Samsung/Micron/SK hynix] --> R
  R --> B1[Buyer priority 1-2: power + memory]
  B1 --> S[Scale-up fabric / serving density]
  S --> B3[Buyer priority 3: benchmark your own board]
  B3 --> A[Agent admission: mandates, audit]
  A --> B4[Buyer priority 4: enforceable controls]
  B4 --> TCO[Buyer priority 7: TCO discipline]
  F[Supplier financing guidance vs actuals gap] -.->|stress| R
  F -.->|stress| TCO
  C[Compliance: AI Act 2026-08-02] -.->|gates| A
</pre>
<p class="small" style="color:var(--muted)">Schematic; dashed edges are stress/dependency links, solid edges are capacity propagation. Mermaid renders client-side via CDN.

<span class="figure-label">Ch 9 / Vendor strategies infographic (interactive chip / cloud / neocloud cards with sequenced priorities)</span>
<div class="cards">
  <div class="card" data-detail="Chip vendors sequenced: NVIDIA (defend fabric → prove Rubin → dual-source accommodation), AMD (ship Helios → disclose volumes → software depth), Intel (win sandbox host → offload engines), Arm (ubiquity in every host).">### Chip vendors <span class="tag tag-estimate">estimate</span><div class="small">Sequenced priorities: NVIDIA → AMD → Intel → Arm. Tests per vendor in the table above.</div></div>
  <div class="card" data-detail="Cloud vendors: Google sets price floor ($12/chip-hr), AWS matches with Trainium3 elasticity, Microsoft closes facilities gap (guidance cut on DC delays), Oracle hypothesis row (sovereign niche).">### Cloud vendors <span class="tag tag-estimate">estimate</span><div class="small">Price-floor competition benefits buyers; watch realized capex, not guidance.</div></div>
  <div class="card" data-detail="Neoclouds: CoreWeave/Lambda hypothesis rows — contracted-revenue coverage and queue position are survival metrics; debt/revenue exposure tracked in Ch 23 bust-exposure table.">### Neoclouds <span class="tag tag-unverified">unverified</span><div class="small">No company-verified facts this pass; treated as hypotheses to test.</div></div>
  <div class="card" data-detail="Cross-cutting: every vendor is racing two clocks — power availability for buyers, evidence credibility for themselves. The buyer who benchmarks first sets the acceptance bar.">### Two clocks <span class="tag tag-estimate">estimate</span><div class="small">Power + credibility. Buyers hold one clock (theirs); vendors hold both.</div></div>
</div>

<div style="border:2px solid var(--accent);border-radius:10px;padding:10px 14px;margin:1.2em 0" data-detail="Three takeaways from Ch 9">
<span class="figure-label">Ch 9 / Key takeaways</span>

- **Priority order is a constraint chain, not a preference list.** Power → memory → benchmarks → controls → TCO; a missing link upstream degrades everything downstream (dependency diagram above).
- **Vendor priorities in this book are reads, not statements.** Rows for Oracle/CoreWeave/Lambda are explicitly hypothesis-grade <span class="tag tag-unverified">unverified</span>; test them via Ch 26 job-posting intelligence before treating them as fact.
- **The buyer's cheapest leverage is sequencing.** Lock power and memory allocations first (they move in years), benchmark second (it moves in weeks), and let vendor price-floor competition (Ironwood $12/chip-hr <span class="tag tag-reported">reported</span>) work for you.

</div>
## What each solution optimizes for (optimization targets)
The user-added Ch 9 requirement: identify which points / objectives every relevant hardware, rack, infrastructure, cloud, software, runtime, kernel, memory + networking, sandboxing, orchestration, serving, training, inference, agentic-workflow, managed-service, and repo-mentioned solution *actually optimizes for* — with source-present, vendor-claimed, inferred, measured, and unchecked variants kept distinct, competing solutions + versions + baselines + target customers + conditions recorded, and trade-offs / non-goals / sacrifices explicit. The table below is the authoritative optimization-targets record; vendor marketing is treated as claims to test, not conclusions.

Ch 9 / Optimization-targets table

<div class="chart-wrap" style="max-width:100%;overflow-x:auto">
| Solution (class) | Type | Source / version | Primary objectives (density · performance · cost · scale) | What it does NOT optimize (non-goals) | Trade-offs / sacrifices | Target workload + conditions | Evidence |
|---|---|---|---|---|---|---|---|
| NVIDIA Vera Rubin NVL144 / Kyber | rack (scale-up domain) | vendor roadmap + Hot Chips 2026 coverage; 144 GPUs/rack, ~3.6 EF FP4, 288 GB HBM4/GPU (22 TB/s class), ~600 kW Kyber class | density + performance: FLOPS/rack, tokens/s/rack, scale-up BW; cost per token at high utilization | idle cost, small-batch latency, single-rack footprint, vendor-neutral portability | power/cooling ceiling; liquid-cooling dependency; lock-in to NVLink/NVSwitch domain | frontier training + high-utilization serving; grid-connected liquid-cooled halls | reported (vendor); roadmap kW = estimate |
| AMD Helios (MI455X + Venice EPYC) | rack (scale-up domain) | vendor launch 2026-07-23; 72× MI455X + 18 Venice EPYC (≤256 cores), 31 TB HBM4, up to 2.9 EF FP4/rack, Pensando NICs | memory capacity + cost-per-token: 31 TB HBM/rack, open ROCm stack, multi-vendor EPYC host | peak single-GPU FLOPS parity claims; mature compiler ecosystem breadth | software maturity vs CUDA; order-book depth contested (ainvest: "thinner than headlines") | large-batch inference + training with open-stack preference | reported (vendor launch); order-book = unverified |
| Google TPU Ironwood pods | pod (scale-out domain) | vendor docs + IEEE Micro arXiv 2606.15870; 192 GiB HBM, ~7.37 TB/s, 4×256×256 MXU BF16, pods to 9,216 chips; $12/chip-hr on-demand (us-central1) | cost + scale: committed-use pricing ($5.40 3-yr), pod-level scale-out, TPU-XLA co-design | interactive single-user latency tails; arbitrary model architectures (JAX-first) | JAX/XLA ecosystem gravity; less portable outside Google cloud | long-running training + serving at pod scale on GCP | reported (vendor pricing page verified 2026-12-08) |
| AWS Trainium3 / Graviton5 | instance family | builder.aws.com; Trainium3 (3nm, HBM), Graviton5 192 cores, DDR5-8800, PCIe Gen6 | cost-per-token at scale + elasticity: NeuronX stack, EC2 integration, savings plans | lowest-latency single-node inference; bare-metal control | Neuron lock-in; compiler coverage for novel ops | elastic batch inference + training on AWS | reported (vendor) |
| vLLM / SGLang / TensorRT-LLM (serving engines) | software runtime | github repos (versions vary by deployment); Dynamo router = KV-aware reference (Ch 11/Ch 20) | performance + cost: continuous batching, paged KV (vLLM), radix/prefix caching (SGLang), graph capture (TRT-LLM) | cross-engine portability; cold-start latency; non-NVIDIA parity (TRT-LLM) | each engine's cache semantics differ → KV migration cost (Ch 12/Ch 20) | throughput-oriented serving; TTFT/TPOT SLOs | reported (vendor docs); engine internals = unverified for managed endpoints |
| CXL-attached memory tiers (Meta Vistara; Marvell Structera; Montage MXC) | memory + networking | CXL 2.0/1.1 Type-3 behind PCIe Gen5; recycled DDR4 at 3200 MT/s (Meta); S 30256 production / S 30260 sampling Q3 2026 (Marvell); CXL 3.2 trial (Montage) | cost (stranded-DRAM reuse) + capacity: tiering KV/spill beyond DIMM slots | latency-critical hot paths; coherence-scope guarantees beyond CXL 2.0 | added latency vs local DDR; policy tooling (numactl/mbind) required | KV spill + sandbox RAM tiers; fleet stranded-DRAM reclamation | reported (vendor/press 2026-11) |
| Agent sandboxes: microVM (Firecracker) / container / gVisor / WASM | sandboxing | Firecracker <125 ms cold boot (reported); gVisor syscall interception; WASM instantiate ~1 ms (est.) | density + security isolation: sandboxes/node, cold-start vs snapshot trade | native bare-metal performance; GPU passthrough simplicity | isolation tier ↔ density ↔ latency triangle (Ch 17 table) | multi-tenant agent code execution | reported (vendor docs); snapshot numbers = estimate |
| Managed inference endpoints (OpenAI/Anthropic/Google APIs) | managed service | list prices Nov 2026: frontier ~$2–8/M in, $12–40/M out; DeepSeek V4.1 Flash $0.15–0.30 off-peak | operational simplicity + elasticity: zero fleet management, burst capacity | data residency control; engine choice; long-run cost at high utilization | per-token cost compounds at scale; model routing opacity | spiky/low-utilization agent workloads | reported (vendor pricing); internals = unverified |
| Ray / K8s orchestration substrate | orchestration | Ray (Anyscale), Kubernetes; Dynamo-style KV-aware routing (Ch 11) | scale + portability: fleet scheduling, autoscaling, multi-cluster | single-node latency tails; ultra-dense GPU packing without device-plugin tuning | control-plane overhead; YAML/CRUD complexity | heterogeneous fleets, hybrid splits (Ch 20) | estimate (placement benefits are judgment) |
| Repo-mentioned: DeepSeek kernels / Triton / SYCL-TLA / CUTLASS forks | kernel source | github.com/deepseek-ai, triton, sycl-tla (CUTLASS fork lineage), cutlass | performance + portability: hand-tuned ISA kernels; AI-assisted authoring of new backends (hwaccel step 11) | guaranteed cross-backend parity; formal correctness (tensorverify owns proofs) | maintenance burden; ISA-version drift | backend coverage-gap filling (hwaccel docs/kernels.md) | reported (repos); fusion claims = unverified until source-checked |
</div>
Ch 9 / Optimization-targets reading

<div class="cards">
<div class="card" tabindex="0" role="button" aria-expanded="false" data-detail="Density leaders optimize FLOPS/rack and tokens/s/rack at the cost of power/cooling ceilings and vendor lock-in. Performance leaders optimize TTFT/TPOT tails at the cost of idle economics. Cost leaders optimize $/token at committed utilization, sacrificing elasticity. Scale leaders optimize fleet-level elasticity, sacrificing single-node latency. No solution optimizes for all four simultaneously — every row's non-goals column is the price of its objectives.">
### The four-objective triangle
density · performance · cost · scale — each solution class buys three and sells one; the non-goals column is the sacrifice ledger.

</div>
<div class="card" tabindex="0" role="button" aria-expanded="false" data-detail="Vendor-claimed optimization targets (marketing) vs source-present (repos/docs) vs measured (benchmarks) vs inferred (our judgment) must not be conflated. The table tags each row; the hwaccel snippet atlas + static analysis (new steps 13–15) are the source-present evidence layer for kernel/runtime claims.">
### Claim classes stay separate
reported ≠ measured ≠ inferred; vendor claims are claims to test, not conclusions.

</div>
<div class="card" tabindex="0" role="button" aria-expanded="false" data-detail="Second-order effects: optimizing one objective moves the bottleneck elsewhere (Ch 10/Ch 14). Rack-density optimization pushes power/cooling to the limit (Kyber ~600 kW class); cost optimization via committed use reduces elasticity; scale optimization via orchestration adds control-plane overhead. The optimization-targets table is the map of where the bottleneck moves next.">
### Second-order effects
every optimization relocates the bottleneck: density → power/cooling; cost → elasticity; scale → control-plane overhead.

</div>
</div>
<div class="takeaways"><strong>Takeaways — Ch 9</strong>

- Buyer priorities form a constraint chain in sequence: power, memory, credible benchmarks, agent controls, and total cost cannot be optimised independently of upstream limits.
- Benchmark integrity and financing awareness are load-bearing even though they look secondary, because misleading scores or fragile funding undermine the rest of the plan.
- Vendor priorities presented here are analytical readings of observed moves rather than vendor statements, and should be tested against independent signals.
- Every optimisation relocates the bottleneck, whether density shifts pressure to power and cooling, cost pressure shifts it to elasticity, or scale shifts it to control-plane overhead.
</div>
;</section>
<section class="chapter" id="ch10" data-part="Part III">
