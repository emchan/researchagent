# How strong is NVIDIA's training moat? Erosion vectors against the training rack

**Problem statement.** NVIDIA's traditional training moat is a rack-scale system sale: GB200/GB300 NVL72 ships as a full rack — NVLink switched domain (900 GB/s per GPU across 72 GPUs), NVSwitch, ConnectX scale-out, NCCL/CUDA, and the TRT-LLM/Dynamo stack — with a software ecosystem that composes state-of-the-art optimizations end to end. This chapter assesses how strong that moat remains against six erosion vectors and one structural re-reading of the training workload itself: training-free adaptation, MoE variants that tolerate weaker fabrics, CXL/NVMe-backed specialization, optimization outside SGD, memory capacity over FLOPS, and numeric-format innovation — the packaging layer (co-packaged memory, off-die controllers, optical memory interconnect), the host-memory axis (single-pool APUs vs two-pool Grace-Blackwell migration, tiered memory), on-chip collective offload (TPU SparseCore), and the finding that RL rollouts make "training" majority-inference. The companion chapter (ch. 24) decomposes the code-layer moat; this one decomposes the training-fabric moat.

## The moat's three components (what "traditional training" actually sells)

- **Fabric.** Within an NVL72 rack, expert parallelism runs across 72 GPUs without leaving the NVLink domain — roughly 7–10× the bandwidth of the InfiniBand/Ethernet scale-out fabric outside the rack (SemiAnalysis InferenceX v2, 2026-02). Prior 8-GPU NVLink domains could only do expert parallel at NVLink speed inside a node before hitting the slower fabric; the rack-scale domain is the product.
- **Software composability.** Disaggregated prefill, wide expert parallelism, and FP4 each work on rival hardware in isolation, but on NVIDIA they compose: InferenceX v2 (2026-02) found MI355X competitive on single-node FP8 and roughly level with B200 on FP8 disaggregated prefill, yet not competitive once FP4 + disagg + wideEP were enabled together — the optimizations do not yet compose in AMD's stack, and Dynamo TRT-LLM on B200 led throughput per GPU. Composability, not any single number, is the moat.
- **Production provenance.** NVLink is proven at 72 GPUs after the GB200 ramp worked through backplane faults; AMD's UALoE rack (MI455X/Helios) had first racks in late 2026 with SemiAnalysis reporting up to 85% of the backplane needing retiming (550+ retimers per rack), and no public Helios training result as of the aidatacenterguide review (2026-07). Buyers price that provenance gap: the node bet (MI355X inference) is low-regret and reversible; the rack bet (Helios training) is a multi-year procurement that cannot cheaply be unwound.

## Erosion vector 1 — training-free adaptation moves post-training off the rack

**Multi-LoRA serving.** Thousands of adapters now serve from one base model: S-LoRA (MLSys 2024) unified-paged thousands of adapters on a single GPU at up to 4× throughput; dLoRA (OSDI 2024) dynamically merges/unmerges and migrates request-adapter pairs for up to 57.9× throughput over vLLM; LoRAServe (arXiv:2511.22880) ran production traces from a large provider (Oct 2025): >1,000 adapters deployed, the top 5 carrying >70% of traffic, and rank-aware placement yielding 2× throughput, 9× lower TTFT, and 50% fewer GPUs under SLOs; Compress-then-Serve (ICML 2025) holds 1,000 LoRAs at 80% of single-LoRA throughput. Adapter weights are KB–MB objects — this workload is memory-capacity-bound, not fabric-bound.

**Steering as adaptation.** ACL 2026 (2026.acl-long.1377) frames activation steering as a distinct adaptation paradigm — local, reversible, no parameter updates. Steer2Adapt (arXiv:2602.07276) composes steering vectors at inference with no gradient updates (+8.2% average across 9 tasks); ASA (arXiv:2602.04935) is a backbone-training-free controller that lifts Qwen3-8B multi-turn tool-calling from 32.50% to 38.75% and cuts missing-tool failures from 59.14% to 6.72%; Steer2Edit (arXiv:2602.09870) translates steering into training-free rank-1 weight edits (safety +17.2%, truthfulness +9.8%, reasoning length −12.2%); LOGO (ACL 2026, 2026.acl-long.1837) selects and merges adapters per instance with zero training.

**Training-free alignment.** PaLRS (arXiv:2509.23982) extracts preference-aligned steering vectors from ~100 preference pairs, matching or beating DPO/SimPO at a fraction of the cost; Constitutional adapters (arXiv:2609.36657) distil a constitution into LoRA + steering objects whose strength scales at inference time — a dial, not a retrain.

**Implication for the rack.** Alignment, style, and safety adaptation migrate to serving time on single nodes. The tightly-coupled training rack loses part of its addressable post-training workload. Counterweight: outcome-reward RL on verifiable tasks (the R1 line, ch. 02) still needs tightly-coupled rollouts at scale — though the rollout equation below complicates even that.

## Erosion vector 2 — MoE variants that tolerate weaker fabrics

**Structural localization of communication.** Federation of Experts (arXiv:2605.06206) restructures the MoE block into per-KV-head clusters: all-to-all disappears entirely on a single node and is confined to the intra-node fabric in multi-node deployments — the only cross-node traffic is an all-reduce whose volume is independent of top-k (Θ(min(k, r)) reduction; end-to-end prefill latency up to 5.88× lower, TTFT 3.66× lower). ScMoE (ICML 2025) overlaps up to 100% of communication with computation (1.49× training / 1.82× inference vs top-2); on a weak 8×A30-PCIe link it overlaps 70% of communication for a 27% speedup.

**Systems on weak fabrics.** CoMoE (arXiv:2610.09424) runs MoE inference on PCIe consumer GPUs (RTX 5090) via host-centric routing — 1.46× throughput, approaching NVLink-capable A800 at 23.4% of the hardware cost. ThunderEP (arXiv:2609.40093) moves expert-parallel traffic through DMA engines on PCIe-only systems (2.00×/1.53× over NCCL for dispatch/combine, up to 1.66× end-to-end). X-MoE (SC 2025) scaled DeepSeek-style MoE to 545B parameters across 1,024 AMD MI250X GPUs on Frontier — 10× larger than prior methods on the same hardware budget — via cross-platform kernels and redundancy-bypassing dispatch.

**Implication.** As routing and topology designs localize communication, the marginal value of a 72-GPU NVLink domain falls for MoE inference and some training. Cost-sensitive vendors and consumer-GPU fleets close the gap where the architecture cooperates.

## Erosion vector 3 — CXL/NVMe pooled memory: specialization with fewer GPUs

**CXL as a staging tier.** A CXL memory expander with an on-device DMA controller (HotStorage 2026) reaches ~51 GB/s reads and KV-relevant 4 KB–128 KB latencies of 2.9–3.7 µs versus 52–72 µs for GPUDirect Storage over four Gen5 NVMe drives — an order of magnitude lower where KV-cache staging lives. AdaptiveKV (ACM TACO 2026) adapts KV offload to CXL pools for up to 1.90× inference throughput; its FPGA emulator finds a CXL-to-DDR bandwidth ratio above 8% already yields ≥5% speedup. Predictive multi-tier management (arXiv:2604.26968) spans HBM → DRAM → CXL → NVMe → RDMA → filesystem, extending effective KV capacity from 40 GB to >38 TB per node while keeping hot-entry TTFT sub-millisecond, and exact MLA sizing removes up to 57× KV over-provisioning (7.4× batch-size gain on DeepSeek-V3).

**Pooled specialization.** PLoRA (arXiv:2608.05483) keeps 1,000 LoRA adapters and KV cache in CXL-class pooled memory with near-data processing: on one H100 it averages 6.6× lower decode latency than a real-machine S-LoRA, and throughput saturates at 32 GB/s — a quarter of CXL 3.1 — because the link itself stops mattering: surplus bandwidth buys pooled capacity, not speed. Versus a 4-GPU S-LoRA it delivers ~6.4× better throughput per dollar. The KV-cache-server position paper (HotInfra 2026) argues for CXL-attached memory devices as a first-class datacenter tier; its analytical comparison for DeepSeek-R1-671B at 32K tokens shows 2.4× the throughput of 19× H100 at 20.6× lower CapEx and 29.5× better tokens/watt (back-of-envelope, not measured).

**Implication.** Adapters, KV cache, and expert weights are data, not compute. If they live in cheap pooled memory, specialization needs memory capacity — not a training rack. This is the direct answer to "fewer GPUs to specialize models": the specialization surface moves to a storage/memory tier, and the GPUs left behind do the compute-bound work only.

## Erosion vector 4 — optimization outside SGD

**Evolution strategies at scale.** "Evolution Strategies at Scale" (ICML 2026, PMLR v306) reports the first full-parameter LLM fine-tuning at billion scale without dimensionality reduction, finding ES beats RL implementations on long-horizon/delayed-reward tolerance, robustness across base models, resistance to reward hacking, and run-to-run stability — framed as a backpropagation-free post-training paradigm. EGGROLL (ICML 2026, PMLR v306) structures perturbations as low-rank matrices for a ~100× training-speed increase for billion-parameter models at large population sizes (up to 91% of pure batch-inference throughput) and is competitive with GRPO on reasoning post-training.

**Gradient-free alignment.** ESSA (EMNLP 2026) replaces the RLHF gradient loop with inference-only CMA-ES over LoRA singular values: INT4/INT8 weights run natively, workers exchange only a 32-bit seed and 32-bit scalar reward per iteration (no model-sized all-reduce), it matches or exceeds LoRA-GRPO across instruction/preference/reasoning suites, reaches fixed MATH500 accuracy up to 7.8× faster than LoRA-GRPO on 128 GPUs, and evaluates 72B-parameter models one-candidate-per-GPU.

**Zeroth-order and low-communication training.** DistZO2 (ACL Findings 2026) scales zeroth-order fine-tuning to OPT-175B at 18–20 GB GPU memory per device with scalar-gradient synchronization (3× over ZO2). NoLoCo (arXiv:2506.10911) removes collective communication entirely — partial subgroup weight averaging via a Nesterov variant — beating DiLoCo by up to 4% perplexity and 4× wall-clock convergence. CoPES (arXiv:2608.02391) recovers 92% of full-parameter GRPO's gain at under one-eighth the GPU memory for agentic post-training.

**Implication for the rack.** These loops need reward scalars and seeds, not model-sized gradient all-reduces. The fabric moat is largely idle during them; they run on fewer and cheaper GPUs.

## Erosion vector 5 — memory capacity over FLOPS: the LPDDR wager

**Decode is bandwidth-bound, not FLOPS-bound.** The roofline review of LLM inference hardware (arXiv:2608.28048) makes the asymmetry explicit: single-token decode sits at 1–2 FLOPs per byte, far down the memory-bound slope, and the first-order ceiling is T_max ≈ bandwidth / weight-footprint — "no quantity of additional FLOPS changes these numbers." Four-bit weight quantization raises every ceiling ~4×, "a software change worth more than a hardware generation" (the A100→B200 bandwidth jump is the same factor over two generations). Prefill is compute-bound; decode is not.

**The LPDDR machines.** Qualcomm's datacenter AI200 (2026) carries 768 GB of LPDDR per card — an order of magnitude more capacity than an H100 at lower cost and bandwidth than HBM — betting explicitly that inference is capacity- rather than bandwidth-limited; the AI250 (2027) adds near-memory computing claiming >10× effective bandwidth. Micron's analytical study (HotInfra 2026) finds on-package LPDDR matches or beats every HBM-augmentation alternative by up to 5.6× (replica shrink from 16 to 4 GPUs on a DeepSeek-V4-Pro-class model; LPDDR also absorbs KV spill that high-bandwidth flash cannot, 2.1× on KV-heavy 1M-context workloads). The economics diverge structurally: HBM $/GB and $/GBps rose 1.35× from 2023–2025 while DDR capacity cost fell to 0.54× and bandwidth cost to 0.45× (arXiv:2601.05047). Groq's SHIP paper (MLSys 2026) documents the same shift from the other direction: SRAM-resident serving where "the limiting factor shifts from bandwidth to capacity" — hundreds of billions of tokens daily, with LPUv1's 235 GB/s chip-to-chip I/O as the scaling constraint.

**Implication.** A vendor with a lot of cheap memory capacity and fewer FLOPS competes wherever the workload is decode-, adapter-, KV-, or expert-weight-bound — which is most of serving and adaptation. The moat's FLOPS advantage buys little in the bandwidth-bound regime; capacity and cost per GB are the currencies there.

## Erosion vector 6 — numeric formats: NVFP4 and what comes next

**What NVFP4 is.** 4-bit E2M1 elements with a shared FP8 (E4M3) scale per 16-value block plus an FP32 per-tensor scale — ~4.5 bits per value, ~3.5× smaller than FP16 and ~1.8× smaller than FP8, with ~88% lower quantization error than power-of-two (MXFP4-style) scaling (NVIDIA, 2025). The training story is real: Llama 3.1 405B pretraining ~1.9× faster than FP8; Llama 3 8B training on GB200 NVL72 at 1.59× BF16 throughput; MLPerf Training: 512 Blackwell Ultra GPUs across GB300 NVL72 systems completed Llama 3.1 405B pretraining in 64.6 minutes at NVFP4 — 1.9× faster than the prior round's 512 GB200s at FP8; Rubin is specified at 35 petaFLOPS NVFP4 training (3.5× Blackwell). Post-training quantization of DeepSeek-R1 to NVFP4 stays within ~1% of FP8 across reasoning benchmarks.

**Does it strengthen or erode the moat?** Both, and the split is the point. NVFP4 is NVIDIA-controlled: the format, the Blackwell silicon that executes it, and the software (TransformerEngine fused kernels, TensorRT-LLM, Model Optimizer recipes) co-design as one stack — this is the moat compounding in the numeric layer, and it is why FP4+disagg+wideEP composes on NVIDIA before anywhere else (InferenceX v2). But the open side moves too: MXFP4 is an OCP microscaling standard implemented on competing silicon; GPT-OSS trains >90% of its parameters (the MoE experts) quantization-aware in MXFP4 so the 120B model fits one 80 GB GPU; DeepSeek-V4 (1.6T MoE) trains expert weights and its sparse-attention indexer directly in FP4 via quantization-aware training — frontier quality baked into 4-bit checkpoints that any capable4-bit platform can serve. And the recipes do not transfer: format-dependent PTQ studies (arXiv:2509.23202, arXiv:2611.32873) show NVFP4's small groups neutralize traditional outlier mitigation while MXFP4's power-of-two scales need rotation and error-correcting PTQ — format specialization, not a generic FP4 upgrade.

**Implication.** If NVIDIA dictates the winning numeric (NVFP4-class), the moat strengthens in the format layer; if open microscaling formats plus QAT-trained checkpoints commoditize 4-bit, the moat weakens precisely where memory traffic dominates — and memory traffic is what defines decode, adaptation, and rollout serving.

## The packaging layer — co-packaged memory, die stringing, and optical memory interconnect

Packaging is where the moat is most physical — and where it most clearly modularizes.

**Co-packaged optics.** NVIDIA's Quantum-X/Spectrum-X Photonics switches place optical engines inside the package on TSMC's COUPE platform with SoIC-X hybrid bonding: the Quantum-X800-Q3450 surrounds each switch ASIC with 18 optical engines (28.8 Tb/s per ASIC), and Spectrum-X Photonics packs 32 active gen-2 3.2T engines (36 with redundancy) into one 102.4T multi-chip-module package, with the Spectrum 6800 reaching 409.6 Tb/s (SemiAnalysis, 2026-01). Broadcom's third generation runs the other way: Bailly (51.2T, all-optical, 7 nm CMOS EIC) is in volume manufacturing with up to 70% lower power than pluggable optics and Meta-validated deployment, and its Tomahawk-6-based Davisson parts let partners like NTT buy bare dies and build their own CPO systems (TrendForce, 2026-07-27). Both converge on TSMC COUPE (IDTechEx, 2026-03) — a foundry-level capability, not an NVIDIA-exclusive one — while TrendForce identifies advanced packaging itself as the binding bottleneck: COUPE resources compete directly with AI accelerators for the same 2.5D/3D capacity. The strategic split is platform integration (NVIDIA) versus modular supply (Broadcom); the physical substrate is shared.

**Moving the memory controller off the compute die.** Marvell's custom DRAM architecture replaces the area-hungry 2,048-bit HBM4 PHY with a proprietary 32 GT/s 512-bit die-to-die link and relocates the memory controller into a custom base die beneath a JEDEC-standard HBM4E stack: up to 25% of SoC real estate freed for compute, memory-I/O power down 45–70%, supported memory up 33% (or a smaller die at equal capacity), and four custom stacks deliver 4× capacity with 2.66× the bandwidth of the same 2,048-bit interface (EE Times, 2026-03-12). The quantitative placement study (arXiv:2611.10930) finds a D2D link saves 61% of host shoreline and 16.85 mm² of host area per stack, moves maintenance to the base die at no bandwidth cost, and runs the base die cooler than the host under streaming (<0.4 pJ/bit) — at ~20–23 ns added latency. Rambus's framing is the structural point: DRAM devices, geometry, and electricals stay JEDEC-governed while the base-die interface becomes proprietary or UCIe-packetized — supply-chain stability with logic-level differentiation. This is the packaging-layer form of the capacity-over-FLOPS wager: the compute die stops paying area tax for memory width.

**Higher stacking — and its thermal wall.** HBM4 reaches 16-high by JEDEC relaxing the module Z-height from 720 to 775 µm, keeping microbumps and postponing hybrid bonding (SK hynix states it does not meet HBM4e requirements, HBM5 at the earliest; Hot Chips 2026 saw MR-MUF extended to 16-high with 17% lower thermal resistance, and Intel EMIB adopted in the 2.5D scheme). HBM4 scales to 64 GB per stack (16-high, 32 Gb dies) at 2.0–3.3 Tb/s (Siemens, 2026-04); Samsung demonstrated a 36 GB 12-high HBM4 stack at 3.3 Tb/s with an SF4 logic base die (ISSCC 2026). The next jump — hybrid bonding, ≥18–20-high, 4,096-bit, 4 Tb/s HBM5 — lands at the end of the decade. Meanwhile stacking memory ON logic hits physics: imec's simulation puts a 3D HBM-on-GPU design at 141.7°C peak versus 69.1°C for conventional 2.5D — side-by-side integration remains the thermal reality, so capacity growth stays a packaging-and-yield game rather than a monolithic-integration game.

**Optical memory interconnect — memory leaves the package.** The most radical option is fiber-attached memory: Cornell's optically connected multi-stack HBM modules (IEEE CAL 2025) replace the six HBM stacks around an A100-sized compute chiplet with six EIC–PIC pairs over optical fiber, extending HBM into separate packages — 12 TB/s and 576 GB with existing HBM2e technology — and report 1.4× training efficiency for a trillion-parameter model versus a modeled A100 baseline (4.2× inference with a widened L2). The design attacks both constraints that bind electrical HBM: stack count limited by the compute-chiplet perimeter, and HBM PHY rates limited by DRAM speed while chiplet I/O runs at 16–32 Gb/s. The roadmap from 2D CPO to 2.5D interposer to 3D heterogeneous stacking still lists thermal management, manufacturability, and standardization as open problems. If memory becomes a network-attached resource, the package boundary — and with it the rack boundary — dissolves into the fabric, which is where the pooled-memory erosion vector above is already heading.

**Net assessment.** Packaging strengthens the moat where it is allocation and co-design: TSMC COUPE/CoWoS capacity, the 36-optical-engine assembly challenge, and NVIDIA's vertical integration are real near-term advantages that rivals must buy from the same foundry. It modularizes the moat where standards hold: JEDEC-standard DRAM under proprietary base dies, UCIe-packetized memory interfaces, open CPO ecosystems (NTT building TH6-based systems), and fiber-attached memory all move capability from the monolithic package into composable parts. The physical layer follows the same dual pattern as the numeric layer: NVIDIA's co-design compounds now; the interfaces around it commoditize next.

## Other system axes — shared memory (APU vs Grace-Blackwell), tiered memory, and on-chip collective offload

**Two kinds of CPU–GPU shared memory.** The APU idea has two distinct implementations, and the distinction matters for the moat. AMD's MI300A is the single-pool form: Zen 4 EPYC cores and CDNA 3 compute units are co-packaged and the CPU attaches directly to the Infinity Fabric memory architecture, so all data resides in one shared HBM3 pool (128 GiB, 5.3 TB/s) with no host/device distinction — physical page migration is "neither needed nor useful," only XNACK page-fault replay remains (ROCm Blogs, 2025-02). The first characterization of this unified physical memory (arXiv:2508.12743, El Capitan's 44,544 APUs) finds the unified-memory model matches or outperforms explicitly managed code while **reducing memory costs by up to 44%**. Grace-Blackwell is the two-pool form: Grace LPDDR5X and Blackwell HBM remain separate physical memories joined by coherent NVLink-C2C — one address space, page migration and eviction under the hood. Placement-controlled microbenchmarks on GB200 (arXiv:2610.20354) show why the difference is not cosmetic: local HBM reaches 3,963 GB/s while host-mapped access runs at 304 GB/s; cold CPU-initialized managed memory runs at 14.1 GB/s until prefetch lifts it to ~4.6 TB/s; at 125% of CUDA-visible capacity, prefetched pages collapse to 968 GB/s. "Unified addressability does not make the memory system uniform." Both designs dissolve the CPU–GPU copy boundary — the APU by deleting the boundary, Grace-Blackwell by making it cheap to cross — and both feed the capacity-over-FLOPS thesis: host memory becomes GPU-usable capacity, so memory-bound work (decode, KV, adapters, rollout pools) needs fewer accelerators either way.

**Tiered memory as disruption.** The logical endpoint is software-managed tiers spanning HBM → LPDDR → CXL → NVMe → flash/RDMA/filesystem — the six-tier KV hierarchy (arXiv:2604.26968) extends effective KV capacity from 40 GB to >38 TB per node; Micron's on-package LPDDR/HBF study (HotInfra 2026) shows tier-2 capacity shrinking replicas from 16 to 4 GPUs; AdaptiveKV interleaves CXL and DRAM pages by predicted bandwidth. The GB200 measurements above are the caution: tiers are not uniform, and placement policy — not tier count — decides performance. The disruption claim is therefore about fungibility: once capacity is tiered and placement is automated, the specialization surface (adapters, experts, KV, rollout state) prices as cheap bytes rather than as accelerator slots. The rack's memory hierarchy remains an advantage (NVIDIA designs HBM/C2C/tiers together), but the hierarchy itself becomes the product rather than the FLOPS attached to it.

**On-chip collective offload — Google's non-NVIDIA answer.** Google's TPUs solve the collective problem with dedicated silicon rather than fabric bandwidth: **SparseCore** units — roughly 5% of die area and5% of power — were built for embedding training (61% of the TPU v1 workload in 2016) and, from TPU v4 onward, double as offload engines for AllReduce, AllGather, ReduceScatter, and Broadcast, executing in parallel with the TensorCores (arXiv:2606.15870, IEEE Micro 2026). Ironwood's 4th-generation SparseCore (Hot Chips 2025) explicitly "offload[s] collectives for pretraining, RL-based fine-tuning … in parallel with main TensorCore computation," and Google Cloud makes SparseCore Collective Offloading the recommended overlap mechanism on TPU7x: each Ironwood chiplet carries two SparseCores, and the DeepSeek-V3 benchmark (2026-12) pins token collectives to SparseCore 0 and FSDP weight collectives to SparseCore 1 over disjoint ICI links, sustaining 4,997/4,790/3,689 tokens/s/chip at 2k/4k/8k chips (EMFU 57/55/45%) with scaling limited by ICI communication rather than by offload capacity. The offload is threshold-gated — small messages that fit in SparseCore vector memory stay on the TensorCore, because launch overhead can make offload slower (InferenceX glossary). The disruption read: the collective problem has a non-NVIDIA solution that costs ~5% of a die instead of a proprietary switch fabric, and any vendor with spare silicon real estate can copy the pattern — dedicated offload engines plus topology-aware scheduling can compensate for a weaker per-link interconnect. It is also the purest vertical-integration moat in the stack: Google designs compute, memory, network, and offload silicon as one system, and no other vendor matches that four-layer co-design today.

## The rollout equation — does inference change RL training?

**Rollout dominates RL wall-clock.** Rollouts generate the training data that updates the policy, and they are decode — memory-bound, sequential, straggler-prone. RhymeRL (arXiv:2508.18588) measures rollout at 91% of RL processing time for a math model and 84% for code at 16K response lengths, exceeding 95% at 32K+; the earliest-finishing rollout GPU sits idle ~76% of the rollout duration waiting for the longest sequence. The rollout-efficiency survey (ACM CSUR 2026, arXiv:2609.25463) reports prior measurements of roughly 70%, 85%, and >90% of step time spent on rollout under synchronous training, with its own production-trace reproduction at 49% (base) and 58% (long-CoT) of mean step time — the share rises with response length, model scale, and group size.

**Disaggregation is the emerging standard.** Because rollout is embarrassingly parallel and memory-bound while the update is compute-bound and tightly coupled, the two are being physically separated onto purpose-built clusters: WEAVE (OSDI 2026) states plainly that "rollout–training disaggregation is emerging as the standard architecture," evaluating on a production-scale testbed of 328 H20 + 328 H800 GPUs at 1.84× cost efficiency over standard disaggregation. RolloutPipe (arXiv:2606.26997) pipelines complete groups from rollout to trainer, cutting rollout-to-train time 30.7–42.3% and trainer waiting from 47–52% to 14–33%. RLBoost (NSDI 2026) harvests preemptible/spot resources for rollout specifically — its statelessness aligns with fragmented capacity — for 1.51–1.97× throughput at 28–49% better cost efficiency. StreamRL (arXiv:2504.15930) disaggregates from first principles and deploys cross-datacenter (2.66× throughput; 1.33× cost-effectiveness in heterogeneous cross-DC settings). INTELLECT-3 (arXiv:2512.16144) runs 60 nodes × 8 H200 split approximately 1:3 training-to-inference (16 train, 44 inference nodes), with in-flight weight updating more than halving step time at 64K context.

**Does it change the training equation? Yes — decisively, in three ways.** First, the majority of "training" GPU-hours in RL-for-reasoning are inference hours: a training rack sold as tightly-coupled compute spends most of each step waiting on or co-running memory-bound decode that favors inference-optimized hardware — disaggregated decode pools, LPDDR/SRAM machines, spot fleets. Second, the fabric moat serves only the update phase and weight synchronization (the minority share), while rollout scales across independent instances and even datacenters — the embarrassingly-parallel side does not need NVLink. Third, what keeps rollout inside the NVIDIA orbit is not the fabric but software consistency: token-level log-probabilities must agree between the rollout engine and the training computation (the rollout–training consistency requirement), which couples serving stacks to training stacks — a software moat where the hardware moat thins. The honest summary: RL changed the training equation from "tightly-coupled gradient clusters" to "inference-dominated pipelines with a tightly-coupled update attached," and the rack's value concentrates in the smaller half.

## Vendor counter-positioning (who can compete on what)

- **AMD (node bet).** MI355X carries 288 GB HBM3e (vs B200's 192 GB); single-node FP8 SGLang delivered better performance per TCO dollar than NVIDIA's SGLang path (InferenceX v2), and AMD's own 2026-01 measurement has a 3-node EP8 MI355X beating NVL72+Dynamo on throughput per GPU in the latency-sensitive 1K/1K regime. May 2026 had single-node FP8 GLM-5 up to ~30% cheaper per million tokens than B200 (aidatacenterguide ch. 7.9); the December 2026 live page had B200 10–18% cheaper on that family — treat any lead as perishable. The rack bet (Helios/UALoE) remains unproven.
- **Intel Gaudi.** Ethernet scale-up (21×200 GbE ports, ~4.2 Tb/s per accelerator) with an open PHY and a ~7:1 scale-up/scale-out ratio — same class as NVLink but on commodity Ethernet silicon.
- **AWS Trainium.** NeuronLink scale-up plus EFA scale-out, integrated into the cloud consumption model rather than sold as a rack.
- **Qualcomm (capacity bet).** AI200's 768 GB LPDDR per card is the purest form of the capacity-over-FLOPS wager: serve bigger models and more KV/adapters per dollar, accepting less bandwidth, with near-memory compute (AI250) as the bandwidth answer.
- **Cerebras / Groq / SambaNova.** Single-wafer or SRAM-resident designs sidestep the fabric for decode; the xPU-athalon study (arXiv:2604.10852) shows Groq holds the decode Pareto frontier only under zero-communication assumptions and loses it once scale-out communication is priced in, while Cerebras is optimal at low batch (22.89% of H100 latency for Llama-3.1-8B). NVIDIA's response was to absorb the challenger: the Groq 3 LPX (GTC 2026) is a 256-LPU rack positioned as a Vera Rubin decode layer.

**The pattern.** Weaker-fabric vendors compete where the workload is memory-bound, single-node, or communication-light: adaptation-dense serving, MoE on PCIe, adapters/KV in pooled memory, backprop-free post-training, decode-side rollout pools. They lose where the workload is tightly-coupled and composed — frontier pretraining and disagg+wideEP+FP4 serving on NVL72 — which is exactly where the moat compounds.

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| NVLink domain vs scale-out fabric | ~900 GB/s/GPU, 7–10× the IB/Ethernet scale-out | InferenceX v2 (2026-02) |
| FoE all-to-all reduction | Θ(min(k, r)); prefill −5.88×, TTFT −3.66× | arXiv:2605.06206 |
| CoMoE on RTX 5090 (PCIe) | 1.46× throughput; A800-class at 23.4% cost | arXiv:2610.09424 |
| X-MoE on AMD MI250X (Frontier) | 545B MoE on 1,024 GPUs, 10× prior budget ceiling | SC 2025 |
| LoRAServe production (Oct 2025) | >1,000 adapters; top-5 = >70% traffic; 2× throughput, 9× TTFT, −50% GPUs | arXiv:2511.22880 |
| PLoRA pooled-memory multi-LoRA | 6.6× below S-LoRA decode; link saturates at 32 GB/s; 6.4× throughput/$ vs 4-GPU S-LoRA | arXiv:2608.05483 |
| CXL expander vs GDS/NVMe (KV blocks) | 2.9–3.7 µs vs 52–72 µs latency | HotStorage 2026 |
| ESSA vs LoRA-GRPO | 7.8× faster to fixed MATH500 accuracy on 128 GPUs; comm = seed + scalar | EMNLP 2026 |
| EGGROLL ES speedup | ~100× for billion-param models; ~91% of batch-inference throughput | ICML 2026 |
| DistZO2 memory | OPT-175B at 18–20 GB/device | ACL Findings 2026 |
| NoLoCo vs DiLoCo | no collectives; +4% perplexity, 4× faster | arXiv:2506.10911 |
| Qualcomm AI200 capacity | 768 GB LPDDR/card (~10× H100), lower $/GB than HBM | arXiv:2608.28048 |
| On-package LPDDR vs HBM-only | up to 5.6× (replica shrink 16→4 GPUs); KV spill 2.1× over HBF | HotInfra 2026 (Micron) |
| HBM vs DDR cost trend | HBM $/GB +1.35× (2023–25) vs DDR capacity 0.54× / bandwidth 0.45× (2022–25) | arXiv:2601.05047 |
| NVFP4 training | 1.59× vs BF16 (Llama3-8B/GB200); ~1.9× vs FP8 (405B pretrain); MLPerf 64.6 min (512×GB300, 1.9× prior FP8 round) | NVIDIA (2025–2026) |
| NVFP4 memory | ~4.5 bits/value; 3.5× vs FP16, 1.8× vs FP8; ~88% lower error vs power-of-two scales | NVIDIA (2025) |
| Rollout share of RL step time | 91% math / 84% code (16K); >95% (32K+); 49–58% on production traces | arXiv:2508.18588; arXiv:2609.25463 |
| Disaggregated RL fleets | INTELLECT-3: 16 train : 44 inference nodes (≈1:3); WEAVE: 1.84× cost efficiency | arXiv:2512.16144; OSDI 2026 |
| GB300 NVL72 vs MI355X (DeepSeek V4 Pro agents) | 3.2× tokens/$ at 90 tok/s/user | aidatacenterguide (2026-07) |
| Helios backplane | up to 85% retiming, 550+ retimers/rack | SemiAnalysis via aidatacenterguide |
| KV-cache server vs 19× H100 (analytical) | 2.4× tok/s, 20.6× CapEx, 29.5× tokens/W | HotInfra 2026 (back-of-envelope) |
| Marvell custom HBM4E base-die controller | +25% SoC area for compute; I/O power −45–70%; memory +33%;4× capacity at2.66× BW vs same interface | EE Times (2026-03-12) |
| HBM4 controller placement (D2D link) | −61% host shoreline, −16.85 mm²/stack; +20–23 ns latency | arXiv:2611.10930 |
| HBM4 stacking |16-high via Z-height720→775 µm (microbumps kept); hybrid bonding → HBM5 (4 Tb/s, ≥18-high) | Semi Engineering (2026-01); Hot Chips 2026 |
| HBM-on-logic thermal wall |3D HBM-on-GPU:141.7°C vs69.1°C2.5D (imec simulation) | EE Times (2026-03-12) |
| Optical multi-stack HBM (fiber-attached) |12 TB/s /576 GB off-package;1.4× training,4.2× inference vs modeled A100 | IEEE CAL2025 |
| CPO power | Bailly51.2T all-optical: up to70% lower power vs pluggables; Spectrum6800:409.6 Tb/s | TrendForce (2026-07-27) |
| MI300A unified physical memory | one HBM3 pool (128 GiB); unified model matches managed code at −44% memory cost | ROCm Blogs (2025-02); arXiv:2508.12743 |
| GB200 placement spread | local HBM3,963 GB/s vs host-mapped304 GB/s; oversubscription collapses prefetch to968 GB/s | arXiv:2610.20354 |
| TPU SparseCore footprint | ~5% die area / ~5% power; offloads AllReduce/AllGather/ReduceScatter in parallel with TensorCores | arXiv:2606.15870; Hot Chips2025 |
| Ironwood DeepSeek-V3 training |4,997/4,790/3,689 tok/s/chip at2k/4k/8k chips (EMFU57/55/45%); token vs weight collectives split across two SparseCores | Google dev blog (2026-12-02) |

## Cross-links to sibling subprojects

- [llm](../llm/index.html) — steering survey (latent steering chapter); model-side post-training recipes; numerics (rounding/divergence chapter).
- [hwaccel](../hwaccel/index.html) — MoE/DeepEP collectives (ch. 4); NCCL/collective paths vs TPU SparseCore offload; kernel-side serving and rollout sampling throughput.
- [appendix](../appendix/index.html) — networking and collectives (ch. 9), network topologies (ch. 10).
- [aihw](../aihw/index.html) — memory/storage hardware for CXL tiers; packaging and HBM integration; RL training hardware asymmetry.
- [applications](../applications/index.html) — deployment economics of adaptation-dense serving.
- [evolution](../evolution/index.html) — compute/memory evolution context.
- [agentic-ecosystem](../agentic-ecosystem/index.html) — rack designs and capex framing.
- This chapter's companion: disruptive ch. 24 (architecture moats — code layer).

## Guardrails + co-evolution lens (topics 12/10)

All six vectors are measured at paper, prototype, or early-ramp stage; production displacement of NVL72-class training is not established. NVIDIA's composability gap (InferenceX v2) and provenance gap (GB200 ramp vs Helios) remain the defaults for frontier training, and NVFP4's format-plus-stack co-design is currently a moat-strengthening force. The honest framing is potential disruption to the established training rack: each vector narrows the addressable workload at the margin, and the rack's counter-move is to absorb challengers (Groq LPX), keep composed-SOTA ahead (Dynamo/TRT-LLM on NVLink), and own the numeric layer (NVFP4/Rubin). Record the asymmetry: the erosion is real in the papers, the moat is real in the shipments — and the rollout equation shows the "training" workload itself is mostly inference.

## Honest gap list

- **No independent rack-scale NVLink-vs-Ethernet-scale-up benchmark** exists (aidatacenterguide searched and found none); UALoE/UEC results are vendor claims and specifications.
- **Training-free alignment adoption** in production API deployments is not publicly quantified; PaLRS/constitutional-adapter results are benchmark-level.
- **ES/ZO results** are benchmark-level (IFEval, GSM8K, MATH500), not frontier-scale; no published billion-parameter ES pretraining run.
- **CXL pooled-memory serving** (PLoRA, KV-cache servers, AdaptiveKV) is prototype/FPGA/emulation/analytical; no volume commercial CXL+NDP part ships.
- **LPDDR serving at datacenter scale** is analytical (Micron) plus an announced product (Qualcomm AI200); no independent measured fleet deployments published.
- **FP4 format war**: no cross-vendor independent benchmark of NVFP4 vs MXFP4 at frontier scale; recipes are format-dependent and the QAT-checkpoint ecosystem (DeepSeek-V4, GPT-OSS) is young.
- **Rollout–training consistency costs** are quantified only inside system papers; the production mix of rollout pools (spot vs reserved, cross-DC shares) is not public.
- **CPO volume ramp** is gated by optical-engine yield, silicon photonics, and advanced-packaging capacity competing with AI chips for the same2.5D/3D resources (TrendForce2026-07); no independent CPO-vs-pluggable system benchmark published.
- **Custom base-die memory interfaces** (Marvell HBM4E, UCIe-packetized variants) are pre-volume: no independent measurement of the25% die-area / +33% capacity claims.
- **Optical memory interconnect** is research-stage (modeled A100 baseline, CAL2025); no prototype system built.
- **APU vs two-pool head-to-head**: no published same-workload comparison of MI300A unified physical memory against Grace-Blackwell placement-managed memory; the −44% memory-cost figure is characterization, not a fleet study.
- **Tiered-memory placement policies** are research-stage; the GB200 measurements show placement dominates, but no production autoscaler for HBM/LPDDR/CXL/NVMe tiers is public.
- **SparseCore offload tuning** is documented mainly via Google blogs and reverse-engineered libtpu; per-message thresholds are workload-specific and unpublished.
- **Helios/UALoE production reliability** data is immature (first racks late 2026; no public training result).

## Ranking: relative impact × effort

Ranked by impact on the training-rack moat (direction and magnitude), then by the
effort required to realize the disruption. Effort = engineering + capital +
ecosystem time: **Low** = software, deployable now; **Medium** = silicon +
ecosystem work, 1–3 years; **High** = foundry-scale capital or research-stage,
3–5+ years.

| # | Disruption | Impact on the training-rack moat | Effort to realize | Where it bites |
|---|---|---|---|---|
| 1 | RL rollout disaggregation (the rollout equation) | **High — erodes**: 49–95% of RL step time is inference; the rack's addressable training workload shrinks structurally | **Low — shipping now** (WEAVE, RolloutPipe, RLBoost, INTELLECT-3) | Update-phase fabric idles; rollout pools scale on spot and cross-datacenter fleets |
| 2 | Training-free adaptation (multi-LoRA, steering, training-free alignment) | **High — erodes** alignment and post-training demand | **Low — software-only**; multi-LoRA production-proven (>1,000 adapters) | Attacks the workload, not the benchmark |
| 3 | Numeric formats (NVFP4 vs MXFP4 + QAT checkpoints) | **Dual — NVFP4 strengthens near-term** (MLPerf 1.9×); open formats erode decode economics | **Low–Medium** — PTQ today; QAT already in frontier checkpoints | The format war decides who serves 4-bit |
| 4 | Memory capacity over FLOPS (LPDDR machines) | **Medium–High — erodes the FLOPS premium in decode** | **Low–Medium** — AI200 shipping 2026 | 768 GB/card beats H100 capacity; bandwidth still caps throughput per chip |
| 5 | Tiered memory (HBM → LPDDR → CXL → NVMe) | **Medium–High — erodes**: specialization prices as cheap bytes | **Medium** — tiers ship; placement automation is research-stage | Placement policy, not tier count, decides performance |
| 6 | Optimization outside SGD (ES, ZO, no-all-reduce) | **Medium–High — erodes** post-training compute | **Medium** — proven to 72B at benchmark scale; frontier unproven | The update phase itself gets cheaper |
| 7 | MoE variants that tolerate weaker fabrics | **Medium — erodes the NVLink-domain premium** | **Medium** — systems deployable; model restructuring needs retraining | Only where the architecture cooperates |
| 8 | Shared memory (APU single-pool vs Grace-Blackwell migration) | **Medium — erodes the CPU–GPU boundary; capacity win** | **Medium** — silicon shipping (MI300A); software transition | Memory-bound phases need fewer hosts; multi-node fabric untouched |
| 9 | On-chip collective offload (TPU SparseCore) | **Medium — erodes fabric-dependent collectives; strengthens Google** | **Medium as a pattern** (~5% die area); **High** for four-layer parity | Copyable: hide collectives in spare silicon |
| 10 | CXL/NVMe pooled memory (pooled specialization) | **Medium — erodes**: adapters/KV/experts move off-accelerator | **Medium–High** — CXL ships; NDP parts pre-volume | Fewer GPUs to specialize models |
| 11 | Packaging (CPO, off-die controllers, optical memory) | **Mixed — strengthens now** (TSMC allocation, vertical integration), **commoditizes later** (JEDEC DRAM, UCIe, open CPO) | **High** — foundry-scale capital; optical memory research-stage | The hardest disruptions are the ones NVIDIA wins first |

**Reading the table.** The ranking splits cleanly. The high-impact, low-effort
disruptions — rollout disaggregation, training-free adaptation, numeric formats —
are software-shaped and already in production; they attack the rack's addressable
workload rather than its benchmark numbers, which makes them the least visible and
most consequential. The high-effort disruptions — packaging, optical memory,
pooled near-data processing — are exactly where NVIDIA's co-design and foundry
allocation win first: effort correlates with moat strength. The middle band
(capacity machines, tiered memory, off-SGD optimization, weak-fabric MoE)
converts steadily over a 1–3 year horizon as products ship and benchmarks mature.
For a vendor with a less mature fabric the sequence is clear: compete where
impact is high and effort is low (adaptation-dense serving, decode-side rollout
pools, capacity tiers), not where NVIDIA's effort-adjusted moat is strongest
(composed-SOTA racks, frontier pretraining).

## Takeaways

1. The moat is strong where workloads are tightly-coupled and composed — frontier pretraining and disagg+wideEP+FP4 serving: fabric (900 GB/s × 72 GPUs), software composability, production provenance, and now the NVFP4 format-plus-stack layer compound.
2. The moat is thinning at six edges: post-training (training-free + ES/ZO), MoE (localized communication), specialization (pooled memory), cost-sensitive serving (PCIe/consumer), capacity-bound decode (LPDDR wager), and open numeric formats (MXFP/QAT checkpoints).
3. The rollout equation is the structural finding: RL-for-reasoning steps are majority-inference (49–95% rollout), disaggregated onto inference-shaped fleets (≈1:3 train:inference in INTELLECT-3) — the rack's fabric serves only the update phase, while software consistency keeps the stack coupled.
4. Weak-fabric and capacity-rich vendors compete on memory capacity/bandwidth, cost per token, and decode-side rollout pools — not on bare multi-node training throughput.
5. The packaging layer cuts both ways: TSMC COUPE/CoWoS allocation and vertical integration strengthen the moat now, while JEDEC-standard DRAM under proprietary base dies, UCIe memory interfaces, open CPO ecosystems, and fiber-attached memory commoditize the interfaces around it.
6. The host-memory and offload axes cut both ways: single-pool APUs and tiered memory dissolve the CPU–GPU boundary and price specialization as cheap bytes, while TPU SparseCore shows collectives can hide in ~5% of die area instead of a proprietary fabric — a pattern any vendor can copy.
7. Verdict: strong-but-narrowing, with the numeric layer (NVFP4) as the moat's newest reinforcement, the packaging layer as its most physical moat, and the rollout equation as its least-discussed exposure. Durability hinges on whether outcome-reward RL stays the capability scaler (it needs the update-phase fabric) and on open Ethernet scale-up maturing — currently no independent results exist.

<div class="takeaways"><strong>Takeaways — NVIDIA training moat</strong>- The moat is a system sale: NVLink fabric + software composability + production provenance + the NVFP4 format stack, strongest exactly where workloads are tightly-coupled and composed.- Six vectors erode the margins: training-free adaptation, weak-fabric MoE, pooled-memory specialization, backprop-free optimization, capacity-over-FLOPS LPDDR machines, and open numeric formats.- The rollout equation: RL training is majority-inference (49–95% rollout), disaggregated onto inference-shaped fleets; the fabric serves only the update phase, and software consistency is the remaining coupling.- Shared memory (APU single-pool vs Grace-Blackwell migration), tiered memory, and on-chip collective offload (TPU SparseCore) further decouple specialization from the rack: capacity becomes cheap bytes and collectives hide in spare die area.- Potential disruption to the established training rack — real in the papers, not yet in the shipments; record the asymmetry honestly.</div>

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | Co-Packaged Optics Race: Strategic Approaches from NVIDIA and Broadcom (IDTechEx, 2026-03-11) — https://www.idtechex.com/en/research-article/co-packaged-optics-race-strategic-approaches-from-nvidia-and-broadcom/34467 | analysis | COUPE/SoIC-X convergence; platform vs modular strategies |
| 2 | The Industry is Striving for Custom Memory (Part 2) (EE Times, 2026-03-12) — https://www.eetimes.com/beyond-bandwidth-the-industry-is-striving-for-custom-memory-part-2/ | trade press | Marvell base-die controller; +25% die area; −45–70% I/O power |
| 3 | Beyond Host-Side Control: HBM Controller Partitioning Across Host and HBM Base Dies (2026-11-07) — https://arxiv.org/abs/2611.10930 | arXiv | D2D link: −61% host shoreline; base-die maintenance |
| 4 | HBM4 Sticks With Microbumps, Postponing Hybrid Bonding (Semi Engineering, 2026-01-13) — https://semiengineering.com/hbm4-sticks-with-microbumps-postponing-hybrid-bonding/ | trade press | Z-height720→775 µm; hybrid bonding → HBM5 |
| 5 | Four Routes Against the Memory Wall: Hot Chips 2026 (Locsic, 2026-08-27) — https://locsic.com/thinking/hotchips-2026-memory-wall/ | analysis | SK hynix MR-MUF16-high; EMIB in2.5D; hybrid-bonding timetable |
| 6 | HBM3e and HBM4: IC design guide (Siemens EDA, 2026-04-24) — https://blogs.sw.siemens.com/semiconductor-packaging/2026/04/24/hbm3e-hbm4-ic-design-guide/ | vendor | HBM464 GB/stack;2.0–3.3 Tb/s |
| 7 | Optically Connected Multi-Stack HBM Modules for LLM Training and Inference (IEEE CAL2025) — https://www.csl.cornell.edu/~cbatten/pdfs/ou-optical-mem-llm-cal2025.pdf | IEEE | Fiber-attached HBM:12 TB/s/576 GB;1.4×/4.2× |
| 8 | How Industry Collaboration Fosters NVIDIA Co-Packaged Optics (NVIDIA,2025-08-26) — https://developer.nvidia.com/blog/how-industry-collaboration-fosters-nvidia-co-packaged-optics/ | vendor | COUPE optical engines;32-engine Spectrum-X MCM |
| 9 | NVIDIA and Broadcom Begin Volume Ramp of CPO Switches (TrendForce,2026-07-27) — https://www.trendforce.com/presscenter/news/20260727-13151.html | analysis | CPO mass production; packaging as bottleneck; NTT bare-die path |
| 10 | Co-packaged optics for HPC and AI (roadmap) — https://experts.illinois.edu/en/publications/co-packaged-optics-for-high-performance-computing-and-artificial-/ | roadmap |2D→2.5D→3D CPO; thermal/manufacturing/standardization gaps |
| 11 | SemiAnalysis InferenceX v2: NVIDIA Blackwell vs AMD vs Hopper (2026-02-16) — https://inferencex.semianalysis.com/blog/inferencex-v2-nvidia-blackwell-vs-amd-vs-hopper | analysis | Composability gap; NVLink domain vs scale-out; MI355X vs B200 |
| 12 | AMD Instinct & the Open Challenger — AI Data Center Guide (2026-07-01) — https://aidatacenterguide.com/part-7-compute-silicon-and-system-integration/7-3-amd-instinct-and-the-open-challenger | analysis | Node bet vs rack bet; Helios backplane; no independent UALoE results |
| 13 | S-LoRA: Serving Thousands of Concurrent LoRA Adapters (MLSys 2024) — https://arxiv.org/abs/2311.03285 | arXiv | Unified paging; thousands of adapters;4× throughput |
| 14 | dLoRA: Dynamically Orchestrating Requests and Adapters (OSDI 2024) — https://www.usenix.org/system/files/osdi24-wu-bingyang.pdf | USENIX | Merge/unmerge + migration;57.9× vs vLLM |
| 15 | LoRAServe: Serving Heterogeneous LoRA Adapters (2025-11-28) — https://arxiv.org/abs/2511.22880 | arXiv | Production traces (>1000 adapters); rank-aware placement |
| 16 | Compress then Serve: Serving Thousands of LoRA Adapters (ICML 2025) — https://proceedings.mlr.press/v267/gabrielsson25a.html | ICML | Joint compression;80% single-LoRA throughput at1000 LoRAs |
| 17 | From Weights to Activations: Is Steering the Next Frontier of Adaptation? (ACL 2026) — https://aclanthology.org/2026.acl-long.1377.pdf | ACL | Steering as adaptation paradigm |
| 18 | Steer2Adapt: Dynamically Composing Steering Vectors (2026-02-07) — https://arxiv.org/abs/2602.07276 | arXiv | Inference-time composition; +8.2%; no gradients |
| 19 | ASA: Backbone-Training-Free Representation Engineering for Tool-Calling Agents (2026-06-09) — https://arxiv.org/abs/2602.04935 | arXiv | Training-free tool-calling controller gains |
| 20 | Steer2Edit: From Activation Steering to Component-Level Editing (2026-02-10) — https://arxiv.org/abs/2602.09870 | arXiv | Training-free rank-1 weight edits from steering |
| 21 | LoRA on the Go: Instance-level Dynamic LoRA Selection and Merging (ACL 2026) — https://aclanthology.org/2026.acl-long.1837.pdf | ACL | Training-free per-instance adapter selection |
| 22 | PaLRS: Preference-aligned LLMs via Residual-based Model Steering (2026-09-01) — https://arxiv.org/abs/2509.23982 | arXiv | Training-free alignment from ~100 preference pairs |
| 23 | Constitutional adapters: Inference-time interventions for misalignment and misuse (2026-09-29) — https://arxiv.org/abs/2609.36657 | arXiv | LoRA+steering objects; inference-time strength scaling |
| 24 | Federation of Experts: Communication Efficient Distributed Inference (2026-09-29) — https://arxiv.org/abs/2605.06206 | arXiv | All-to-all confined intra-node; Θ(min(k, r)) reduction |
| 25 | ScMoE: Shortcut-connected Expert Parallelism (ICML 2025) — https://proceedings.mlr.press/v267/cai25c.html | ICML | Comm/compute overlap; weak-PCIe speedups |
| 26 | CoMoE: Democratizing MoE inference on commodity GPUs (2026-10-19) — https://arxiv.org/abs/2610.09424 | arXiv | PCIe consumer MoE at A800-class cost fraction |
| 27 | ThunderEP: Efficient Expert-Parallel Communication on PCIe Consumer GPUs (2026-09-30) — https://arxiv.org/abs/2609.40093 | arXiv | DMA-engine EP on PCIe-only systems |
| 28 | Predictive Multi-Tier Memory Management for KV Cache (2026-04-19) — https://arxiv.org/abs/2604.26968 | arXiv | Six-tier hierarchy;40 GB →38 TB/node; MLA sizing |
| 29 | PLoRA: NDP-Enhanced Pooled-Memory Multi-LoRA Serving (2026-08-06) — https://arxiv.org/abs/2608.05483 | arXiv | Adapters in pooled memory; link stops mattering at32 GB/s |
| 30 | Reimagining LLM Inference with Memory-Centric KV Cache Servers (HotInfra 2026) — https://hotinfra.org/2026/papers/hotinfra26-final59.pdf | HotInfra | CXL memory tier vs GPU cluster (analytical) |
| 31 | Evolution Strategies at Scale: LLM Fine-Tuning Beyond RL (ICML 2026) — https://proceedings.mlr.press/v306/qiu26f.html | ICML | Billion-param full-parameter ES; beats RL on stability |
| 32 | EGGROLL: Evolution Strategies at the Hyperscale (ICML 2026) — https://proceedings.mlr.press/v306/sarkar26a.html | ICML | Low-rank ES perturbations; ~100× speedup; GRPO-competitive |
| 33 | ESSA: Evolutionary Strategies for Scalable Alignment (EMNLP 2026) — https://aclanthology.org/2026.emnlp-main.2204.pdf | EMNLP | Inference-only alignment; comm = seed + scalar;72B single-GPU |
| 34 | DistZO2: High-Throughput Zeroth-Order Fine-tuning (ACL Findings 2026) — https://doi.org/10.18653/v1/2026.findings-acl.2128 | ACL | OPT-175B ZO at18–20 GB/device; scalar gradients |
| 35 | NoLoCo: No-all-reduce Low Communication Training (2026-09-08) — https://arxiv.org/abs/2506.10911 | arXiv | No collectives; +4% perplexity vs DiLoCo |
| 36 | Cooperative Coevolution for Resource-Constrained Agentic LLM Post-Training (2026-08-03) — https://arxiv.org/abs/2608.02391 | arXiv | CoPES; <⅛ GRPO memory;92% of GRPO gain |
| 37 | The xPU-athalon: Quantifying the Competition of AI Acceleration (2026-04-12) — https://arxiv.org/abs/2604.10852 | arXiv | Cross-accelerator roofline; Groq scale-out exposure |
| 38 | Single Node and Distributed Inference Performance on MI355X (AMD, 2026-01-06) — https://www.amd.com/en/developer/resources/technical-articles/2026/distributed-inference-performance-on-instinct-mi355x-gpu.html | vendor |3-node EP8 vs NVL72 throughput/GPU |
| 39 | AI Hardware Accelerators for LLMs: Architectures and the Memory Wall (2026) — https://arxiv.org/abs/2608.28048 | arXiv | Roofline ceilings; Qualcomm AI200 LPDDR; INT4 multiplier |
| 40 | Is High-Bandwidth Flash All You Need? (HotInfra 2026, Micron) — https://hotinfra.org/2026/papers/hotinfra26-final83.pdf | HotInfra | On-package LPDDR up to5.6× vs HBM-only; replica shrink |
| 41 | SHIP: SRAM-based Huge Inference Pipelines (MLSys 2026) — https://proceedings.mlsys.org/paper_files/paper/2026/file/9c20f16b05f5e5e70fa07e2a4364b80e-Paper-Conference.pdf | MLSys | Groq public cloud; bandwidth→capacity shift |
| 42 | Challenges and Research Directions for LLM Inference Hardware (2026-01-08) — https://arxiv.org/abs/2601.05047 | arXiv | HBM vs DDR cost divergence |
| 43 | Pushing Intelligence to 4-bit (NVIDIA, 2026-06-16) — https://research.nvidia.com/labs/eai/blogs/pushing-intelligence-to-4-bit/ | vendor | NVFP4 vs MXFP4 format comparison |
| 44 | Introducing NVFP4 for Efficient Low-Precision Inference (NVIDIA, 2025-06-24) — https://developer.nvidia.com/blog/introducing-nvfp4-for-efficient-and-accurate-low-precision-inference/ | vendor | NVFP4 spec; accuracy within ~1% of FP8 |
| 45 | 3 Ways NVFP4 Accelerates AI Training and Inference (NVIDIA, 2026-02-06) — https://developer.nvidia.com/blog/3-ways-nvfp4-accelerates-ai-training-and-inference/ | vendor | MLPerf64.6 min; Rubin35 PFLOPS NVFP4 training |
| 46 | Using NVFP4 Low-Precision Model Training (NVIDIA, 2026-02-23) — https://developer.nvidia.com/blog/using-nvfp4-low-precision-model-training-for-higher-throughput-without-losing-accuracy/ | vendor |1.59× vs BF16; selective-BF16 necessity |
| 47 | Bridging the Gap Between Promise and Performance for Microscaling FP4 (2026-03-03) — https://arxiv.org/abs/2509.23202 | arXiv | MR-GPTQ; format-specific PTQ |
| 48 | MXFP4 for LLM Inference: Complementary PTQ Techniques (2026-11-24) — https://arxiv.org/abs/2611.32873 | arXiv | Recipes format-dependent; MXFP6+MXFP4 pairing |
| 49 | History Doesn't Repeat Itself but Rollouts Rhyme (2026-03-22) — https://arxiv.org/abs/2508.18588 | arXiv | Rollout =91%/84% of RL time; straggler idleness |
| 50 | Rollout Efficiency in RL for Reasoning LLMs: A Taxonomy (ACM CSUR 2026) — https://arxiv.org/abs/2609.25463 | arXiv | Step-time shares; rollout–training consistency |
| 51 | RLBoost: Harvesting Preemptible Cloud Resources for RL (NSDI 2026) — https://www.usenix.org/system/files/nsdi26-wu-yongji.pdf | USENIX | Spot-friendly rollout;1.51–1.97× throughput |
| 52 | RolloutPipe: Overlapping Pipelined Rollout and Training (2026-06-25) — https://arxiv.org/abs/2606.26997 | arXiv | Complete-group pipelining; trainer wait −37–76% |
| 53 | WEAVE: Efficient Co-Scheduling for Disaggregated RL Post-Training (OSDI 2026) — https://home.cse.ust.hk/~weiwa/papers/weave-osdi26.pdf | USENIX | Disaggregation as standard;328 H20 +328 H800;1.84× |
| 54 | StreamRL: Disaggregated Stream Generation (2025-04-22) — https://arxiv.org/abs/2504.15930 | arXiv | Cross-datacenter RL;2.66× throughput |
| 55 | INTELLECT-3: Technical Report (2025-12) — https://arxiv.org/abs/2512.16144 | arXiv |1:3 train:inference node split; in-flight weight updates |
| 56 | MI300A — Exploring the APU advantage (ROCm Blogs, 2025-02-09) — https://rocm.blogs.amd.com/software-tools-optimization/mi300a-programming/README.html | vendor | Single HBM3 pool; no host/device split; XNACK |
| 57 | Dissecting CPU-GPU Unified Physical Memory on AMD MI300A APUs (2025-08-18) — https://arxiv.org/abs/2508.12743 | arXiv | UPM matches managed code at −44% memory cost; El Capitan |
| 58 | Understanding NVIDIA Grace–Blackwell Unified Memory Through Placement-Controlled Microbenchmarks (2026-10-14) — https://arxiv.org/abs/2610.20354 | arXiv | Placement spread3,963 vs304 GB/s; oversubscription collapse |
| 59 | Accelerate LLM Inference and KV Cache Offload with CPU-GPU Memory Sharing (NVIDIA,2025-09-05) — https://developer.nvidia.com/blog/accelerate-large-scale-llm-inference-and-kv-cache-offload-with-cpu-gpu-memory-sharing/ | vendor | NVLink-C2C unified address space for KV offload |
| 60 | Google's Training Supercomputers From TPUv2 to Ironwood (IEEE Micro,2026-06-03) — https://arxiv.org/abs/2606.15870 | IEEE Micro | SparseCore history; ~5% die area; collectives offload from v4 |
| 61 | Ironwood: Best In Class perf/TCO/Watt for Reasoning Training and Serving (Hot Chips2025) — https://hc2025.hotchips.org/assets/program/conference/day2/61_Google_Ironwood-Final.pdf | Hot Chips |4th-gen SparseCore:2.4× FLOPS; offload for pretraining/RL |
| 62 | Training large models on Ironwood TPUs (Google Cloud,2026-03-23) — https://cloud.google.com/blog/products/compute/training-large-models-on-ironwood-tpus | vendor | XLA flags for AllGather/ReduceScatter offload |
| 63 | TPU7x (Ironwood) performance optimizations (Google Cloud docs,2026-12-17) — https://docs.cloud.google.com/tpu/docs/ironwood-performance | vendor docs | SparseCore Collective Offloading = recommended overlap method |
| 64 | Benchmarking MoE Training on Ironwood, Part 2 (Google dev blog,2026-12-02) — https://developers.googleblog.com/en/benchmarking-moe-training-on-ironwood-part-2-pursuing-peak-performance/ | vendor | DeepSeek-V3 on8,192 ICI chips; two SparseCores split token/weight |
| 65 | What Is SparseCore Collective Offload? (InferenceX glossary) — https://inferencex.semianalysis.com/glossary/collective-offload | analysis | Threshold gating; offload can lose on small messages |

### Paywalled

*Full text requires a subscription or payment; kept here for provenance (moved 2027-01-01).*

| # | Reference | Type | What it supports |
|---|---|---|---|
| 66 | X-MoE: Scalable MoE Training on HPC Platforms (SC 2025) — https://dl.acm.org/doi/10.1145/3712285.3759886 | ACM | DeepSeek-style MoE on AMD MI250X Frontier (ACM DL) |
| 67 | AdaptiveKV: Accelerating KV Cache Offloading (ACM TACO 2026) — https://dl.acm.org/doi/10.1145/3821219 | ACM | CXL pool KV offload (ACM DL) |
| 68 | CXL Memory for LLM Inference Staging (HotStorage 2026) — https://dl.acm.org/doi/10.1145/3837053.3837356 | ACM | CXL expander vs GDS KV staging (ACM DL) |
| 69 | Co-Packaged Optics (CPO): Scaling with Light (SemiAnalysis,2026-01-01; paid research note) — https://newsletter.semianalysis.com/p/co-packaged-optics-cpo-book-scaling | analysis | CPO packaging details; COUPE as integration choice (subscription) |
| 70 | One Memory-Many Paths: Early Experiences on MI300A (IPDPS2026) — https://doi.org/10.1109/ipdps65963.2026.00086 | IEEE | Allocation/copy strategies on unified HBM3 pool (IEEE) |
