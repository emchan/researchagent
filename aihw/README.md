# aihw

> **Stack level — HW:** researchagent uses agents to research how agents work, from agent to LLM to SW to HW to silicon, making cross-layer insights along the way. This subproject studies the **HW** layer: accelerators, memory hierarchies, interconnect, and packaging Level map: [Academy Ch. 0 — Anatomy of an agent viewed from each level](../academy/README.md).

> **Academy foundation:** New to the basics? Start with the [`academy`](../academy/README.md) subproject — Ch. 1 (CPUs), Ch. 2 (GPUs), Ch. 3 (numbers) and Ch. 6 (kernels/systems) come first.


Survey of **AI hardware itself**: accelerator microarchitecture, systolic arrays, tensor cores,
matrix engines, vector/scalar units, analog AI, in-memory / processing-in-memory compute,
on-chip and off-chip memory, co-packaged memory, memory controllers, NICs, network fabrics,
NUMA, chiplets, multi-die packages, electrical and optical interconnects, numerics, packaging,
power/thermal limits, reliability, and deployment scaling.

The focus is the hardware, not only the software mapped onto it. Where relevant, connect each
hardware feature to ISA / programming-model implications, kernel implications, and deployment
implications — but do not let software repository mining displace the hardware analysis.

## Related repositories

Use these sibling repositories as concrete cross-references; keep `aihw` self-contained in the
final report. Follow shared report scaffolding in [REPORTING.md](../REPORTING.md).

- **[applications](../applications/)** — concrete application domains + benchmarks, including
  hardware design, coding agents, generated-kernel optimization, verification, reliability,
  deployment requirements; `aihw` supplies hardware mechanisms + hardware targets.
- **[disruptive](../disruptive/)** — upcoming hardware / interconnect / memory / packaging /
  accelerator / verification trends; timeframe + likely impact + industry disruption + confidence;
  `aihw` checks architecture + source + physical + verification feasibility + canonical details.
- **[llm](../llm/)** — popular LLM architectures and trends. Connect hardware mechanisms,
  numerics, memory, KV/cache, attention, quantization, and accelerator requirements to model
  architecture needs; keep model-layer detail in `llm`.
- **[hwaccel](../hwaccel/)** — examples of AI hardware acceleration in real AI software
  repositories. Refer especially to:
  - `docs/kernels.md` — kernel families per backend, cross-backend equivalents, backend coverage
    gaps; hardware-relevant kernel shapes such as GEMM, quantized matvec, attention, MoE/grouped
    GEMM, collectives, optimizer steps.
  - `docs/drivers.md` — device nodes, driver APIs, memory-mapping, pinned / unified / host-device
    memory, device capability queries.
  - `docs/software/{PROJECT}.md`, `docs/software/` — per-project findings on CUDA, ROCm/HIP,
    SYCL, Vulkan, OpenCL, Metal, DirectML, XLA/TPU, Neuron/Trainium, NPU, HPU, AMX/SME, CPU
    SIMD, collectives, and hardware-specific optimizations.
  - `docs/collectives.md`, `docs/callgraph.md`, `docs/dependencies.md`,
    `findings.db`, `index.html`; plus the crosscutting
    [`academy`](../academy/README.md) subproject (Kernel Academy track).
  - The accelerator/backend inventory in `README.md`, including NVIDIA, AMD, Intel, Apple,
    Qualcomm, Arm Ethos-U, Habana/Gaudi, Ascend, TPU, Trainium, ROCm, oneAPI, SYCL, Vulkan,
    DirectML, WebGPU, and CPU/SIMD examples.
- **[tensorverify](../tensorverify/)** — examples of instruction-set architectures and
  ISA-level reasoning. Refer especially to:
  - `README.md` — PTX vs. SASS, tensor kernels, data movement, kernel fusion, GEMM semantics,
    coherence, data exclusivity, cross-hardware applicability.
  - **ISA References** in `README.md`, plus `notes/` and `references/`, including:
    - NVIDIA PTX / SASS context; CDNA3 (MI300X); CDNA4; CDNA5; AMD MI300X; Intel AMX;
      Intel vISA; Arm SME; Google TPU; AWS Trainium; other systolic-array implementations.
  - `notes/tensorlean-paper.html`, `notes/mi300x-cdna3-isa.html`, `notes/cdna5-isa.html`,
    `notes/intel-amx.html`, `notes/arm-sme.html`, `notes/trainium-arch.html`, if present.
  - Target-hardware list: AMD GPUs (incl. MI300X / MI455X), TPUs, Trainium, Intel GPUs, Xeon
    CPUs using AMX, Arm CPUs using SME, systolic arrays.
- **[isagent](../isagent/)** — descriptive ISA reference atlas: master ISA component table,
  per-instruction cheat sheets by family/version (CPU/GPU/ASIC, incl. QEMU system targets), and
  cross-ISA equivalents. `aihw` remains canonical for the hardware mechanisms behind those ISAs
  (memory ordering, coherence, cache/LDS/HBM hierarchies, packaging); isagent cheat sheets link
  here for the silicon-level treatment instead of restating it.
- **[agentic-ecosystem](../agentic-ecosystem/)** — examples of deployments. Refer especially to:
  - **Part III. Physics and rack design**, especially Ch 10 power/memory/interconnect limits,
    Ch 11 rack architecture, Ch 12 memory tiers / HBM / CXL / KV cache / coherence, Ch 13
    network flow diagrams, Ch 14 cooling/power, Ch 15 reference racks.
  - **Ch 4. Detailed customer needs by segment** — CPU picks, GPU picks, sockets/PCIe, memory,
    accelerators/I/O, **NIC recommendations**, ranked picks.
  - **Ch 15. Reference rack designs** — GB200 NVL72 / Vera Rubin planning, AMD Helios MI455X,
    CPU sandbox, hybrid perf/density, custom accelerators (TPU / Trainium / Maia / MTIA),
    XPUs, unified-memory workstations.
  - **Part IV. Agentic workloads** — KV transfer, KV-aware routing, memory/KV path, DPU/IPU
    offload, agentic stacks, workload bottlenecks.
  - Deployment examples named in Ch 8 / Ch 15 / Ch 20 and vendor sections for NVIDIA, AMD,
    Intel, Arm, AWS, Google, Microsoft, Oracle, CoreWeave, Lambda, and others.

## Goal

Understand what limits AI accelerators and AI clusters at the hardware level, and what hardware
mechanisms matter for AI kernels, inference, training, memory, networking, and deployment.
Produce an evidence-tagged comparison of real architectures, grounded in **vendor hardware
manuals and programming guides**, Hot Chips presentations, SemiAnalysis, Chips and Cheese,
Tom's Hardware, academic papers, and other credible sources. Separate documented facts from
inference and unverified vendor claims. The output should help a reader choose, evaluate,
program, or improve AI hardware, not merely recite marketing specs.

## Procedure

1. **Scope the hardware, not just software.** Distinguish chip-level architecture (dies,
   tensor cores, systolic arrays, caches, memory controllers, NOCs, packaging) from system-level
   architecture (NUMA, NICs, interconnects, racks, scale-up / scale-out, cooling, power) from
   programming-model implications (ISA, compiler, runtime, driver, kernel scheduling). Cross-
   reference `llm/`, `hwaccel/`, `tensorverify/`, and `agentic-ecosystem/` but keep hardware
   mechanisms central.
2. **Segment datacenter, on-prem, edge, and embedded hardware.** Do not evaluate only
   hyperscaler accelerators or marketing TOPS. Explicitly classify targets and requirements:
   - **Datacenter / cloud hardware.** Rack-scale or pod-scale accelerators, GPU servers,
     TPU pods, Trainium clusters, CPU + accelerator servers, SmartNIC / DPU, NVLink /
     InfiniBand / RoCE / Spectrum-X / Ultra Ethernet fabrics, HBM-heavy accelerators,
     CXL-attached memory, KV-cache servers, training clusters, inference serving, MoE,
     agentic inference, reasoning models, frontier-lab vs. hyperscaler vs. neocloud vs.
     enterprise-cloud deployment, multi-tenancy, cluster scheduling, utilization,
     reliability, RAS, failover, checkpointing, cooling, liquid cooling, power delivery,
     rack density, facility power, scale-up / scale-out, topology, NUMA / chiplet locality,
     region / residency, security, compliance, OPEX / CAPEX, **performance**,
     **performance/watt**, **performance/$**, **performance/rack**, **performance/J**,
     **performance/token**, **performance/inference**, **throughput**, **latency**,
     **p50 / p95 / p99**, **time-to-first-token**, **tokens/s**, **tokens/s/W**,
     **tokens/s/$**, **requests/s**, **samples/s**, **FLOPs/s**, **FLOPs/W**,
     **FLOPs/$**, **cluster goodput**, **scaling efficiency**, **memory bandwidth**,
     **memory capacity**, **network bandwidth**, **network latency**, **storage bandwidth**,
     **accuracy / quality at target precision**, **PUE**, **TCO**, **cost per token**,
     **cost per inference**, **cost per request**, **uptime**, **MTBF**, **service levels**,
     check sources in `agentic-ecosystem/`.
   - **On-prem hardware.** Self-hosted / enterprise / private-cloud / lab / research
     deployments, standalone servers, AI appliances, private accelerator racks, CPU-only
     servers with accelerator cards, DGX / HGX / Helios-style racks, private TPU / Trainium
     clusters, on-prem CXL / memory expansion, edge + on-prem hybrids, existing infrastructure,
     air-cooled vs. liquid-cooled, facility power, cooling, floor space, rack density,
     physical security, data residency, compliance, air-gapped operation, intermittent
     upgrades, vendor support, firmware, driver, OS, CPU, NIC, storage, backup, DR,
     reliability, utilization, admin burden, deployment model, CapEx / OpEx, hardware
     refresh, warranty, service contracts, software licensing, model licensing; on-prem
     may itself contain **datacenter-class** or **edge-class** hardware; evaluate
     **performance**, **performance/watt**, **performance/$**, **performance/rack**,
     **performance/J**, **performance/TCO**, **accuracy**, **latency**, **throughput**,
     **memory**, **networking**, **reliability**, **security**, **cooling**, **power**,
     **rack footprint**, **datacenter vs. edge vs. on-prem** placement; separate cloud
     rental pricing from owned-hardware TCO.
   - **Edge hardware.** Single-board computers, accelerator cards, NPU / DPU / TPU / GPU
     modules, AI PCs, smartphones, tablets, laptops, automotive, robotics, drones, cameras,
     sensors, wearables, industrial controllers, microcontrollers, FPGAs, SoCs, ASICs,
     Arm Ethos-U55 / U65 / U85, Qualcomm Hexagon / Snapdragon, NVIDIA Jetson, Google Coral
     Edge TPU / Coral NPU, AMD Versal AI Edge, Xilinx FPGA, BrainChip Akida, SynSense,
     Innatera, Mythic where documented, Apple ANE where documented, Intel NPU / AI PC,
     Qualcomm AI Engine, Kinara, Rockchip, Kendryte, STM32N6, other MCU NPUs; inference-only
     vs. on-device training / fine-tuning / adaptation; offline vs. connected; hybrid
     edge + cloud; **real-time** deadlines; **latency**; **jitter**; **throughput**;
     **accuracy under quantization / pruning / sparsity / 1-bit / ternary**; model size;
     supported ops; compiler; runtime; memory footprint; **on-chip SRAM**; **external
     DRAM**; LPDDR; DDR; flash; storage; memory bandwidth; KV cache; context length;
     power source; battery; ambient temperature; thermal headroom; enclosure; form factor;
     size; weight; cost; BOM; volume; lifetime; reliability; EMI; vibration; humidity;
     certification; OTA updates; security; privacy; data locality; sensor bandwidth;
     wakeup; duty cycling; sleep / active power; startup time; field maintenance.
   - **Embedded-case requirements (explicit).** For embedded / edge / MCU / NPU / FPGA /
     sensor / automotive / robotics / battery-powered / thermally constrained / area-
     constrained targets, require **all** of:
     - **Performance:** target-workload throughput and latency, accuracy / output quality,
       supported precision / operators, real-time deadline, batch shape, input resolution,
       model size, context length where relevant, p50 / p95 / p99, startup / wake time,
       sensor-to-result latency, and **not just peak TOPS**; state measured vs. vendor-
       reported vs. `estimate` vs. `unverified`, hardware + software revision, compiler /
       runtime, quantization, calibration, and accuracy validation.
     - **Performance/Watt:** energy per inference / token / sample / frame; inferences/s/W,
       tokens/s/W, FPS/W, TOPS/W, FLOPs/W; active + idle + memory + accelerator + sensor +
       radio + host + peripheral power; average + peak power; battery life or energy budget;
       thermal throttling; DVFS; sleep / active duty cycle; measured vs. estimated; total
       system power vs. accelerator-only power; accuracy at the claimed energy efficiency.
     - **Performance/Area:** TOPS/mm², FLOPs/mm², inferences/s/mm², tokens/s/mm², FPS/mm²,
       operations per cycle per area, accuracy per area; **silicon die area**, **package
       area**, **PCB / board area**, **system footprint**, **memory area**, **I/O area**,
       **thermal / mechanical keep-outs**; accelerator-only vs. full-system area; shipped
       die vs. reticle vs. package; chiplet area; multi-die total area; area efficiency at
       target accuracy; cost / area; check embedded vendor app notes, Hot Chips, papers,
       datasheets, and `reported` / `estimate` / `unverified` status.
   - **Comparison matrix.** Build separate Datacenter / On-prem / Edge / Embedded tables or
     columns rather than forcing one metric set; include performance, perf/W, perf/area,
     perf/$, accuracy, latency, memory, networking, reliability, power, cooling, form
     factor, software, support, cost, evidence confidence, source. Cross-reference
     `hwaccel/` accelerator inventory, `tensorverify/` hardware targets, and
     `agentic-ecosystem/` deployment segments.
3. **Inventory AI hardware targets.** Cover at least:
   - NVIDIA GPUs (Hopper H100/H200, Blackwell B200/B300 / GB200, Blackwell Ultra, RTX /
     Blackwell consumer where relevant, Vera Rubin planning; Ampere consumer baseline:
     RTX 3060 (GA106, CC 8.6 / sm_86, 28 SM / 3,584 CUDA cores, 112 3rd-gen tensor cores,
     12 GB GDDR6 192-bit / 360 GB/s launch SKU `check`, later 8 GB 128-bit variant `check`);
     CUDA Tensor Cores, NVLink,
     NVSwitch, ConnectX / BlueField, HBM3e / HBM3E / HBM4 where documented).
   - AMD Instinct (MI300X, MI325X, MI350X / MI355X, MI400 / MI450X planning where documented;
     CDNA3, CDNA4, CDNA5; XCD / AID chiplets; Infinity Fabric; HBM; Pensando AI NICs; ROCm
     GPU architecture docs; Matrix Core / MFMA).
   - Intel (Xeon CPU with AMX; Sapphire Rapids / Emerald Rapids / Granite Rapids / Clearwater
     Forest / Diamond Rapids planning; Gaudi 2 / Gaudi 3; Habana docs; Intel NPU / AI PC;
     IPU; Foveros; EMIB; CXL; Intel optimization manual; AVX-512 / AVX10 / AMX / SME-like
     CPU features where applicable).
   - Google TPU (v4, v5e, v5p, Trillium v6e, Ironwood v7 / TPU7x; MXU systolic arrays;
     SparseCore; HBM; ICI; OCS; dual-chiplet Ironwood; JAX / Pallas / XLA; TPU system
     architecture, performance guide, TPU7x docs; Hot Chips Ironwood slides).
   - AWS Trainium / Inferentia (Trainium1, Trainium2, Trainium3, Inferentia2; NeuronCore;
     TensorE systolic array; SBUF; PSUM; HBM; DMA; NeuronLink; NKI; NeuronSDK; EFA; SRD;
     Hot Chips Trainium slides where public).
   - Microsoft Maia (Maia 100, Maia 300; Azure ND; Maia Hot Chips; Azure Maia architecture
     posts; cloud-only vs publicly documented boundaries).
   - Meta MTIA (MTIA v1 / v2 / MTIA 2i / MTIA 300; chiplets; built-in NIC chiplets;
     collective offload; recommendation / ranking workloads; public papers and Hot Chips).
   - Open / alternative accelerators: Tenstorrent (Grayskull, Wormhole, Blackhole; Tensix;
     NOC; TT-Metalium; TT-NN; TT-Fabric; Hot Chips Blackhole); Cerebras (CS-3, WSE-3;
     wafer-scale; CSL; sparse / dense compute; memory; fabric; Hot Chips); Groq (LPU, TSP;
     SRAM; functional slicing; deterministic scheduling; Hot Chips 34); Graphcore (IPU;
     BSP; Poplar; on-chip SRAM; exchange); SambaNova (SN30 / SN40L RDU; dataflow; three-tier
     memory; SambaFlow; Hot Chips); Qualcomm (Hexagon DSP / NPU / HTP; HVX; Hexagon SDK;
     QNN / QAIRT; Hot Chips Qualcomm); Arm (Ethos-U55 / U65 / U85; Cortex + NPU; SME; SVE;
     Corstone; ML embedded guides); Apple (Metal GPU; Metal Performance Shaders; ANE where
     publicly documented; Apple silicon memory bandwidth / unified memory); Google Coral
     (Edge TPU; TFLite; quantized inference); Xilinx / AMD Vitis AI / Versal AI Edge;
     Huawei Ascend (CANN; Ascend C; Ascend 910 / 910B; HCCL; chiplets where public);
     Cambricon; Kinara; SK Hynix AiM; Samsung HBM-PIM; memory-centric accelerators.
   - **Analog AI + in-memory compute:** analog compute-in-memory (aCIM / AIMC); digital
     compute-in-memory (DIMC); processing-in-memory (PIM); processing-near-memory (PNM);
     in-memory computing (IMC); in-situ vs. in-memory vs. near-memory; SRAM-PIM; DRAM-PIM;
     HBM-PIM; GDDR-PIM; Flash-PIM; ReRAM / RRAM-PIM; memristor crossbars; PCM; ECRAM;
     FeFET; MRAM; analog matrix-vector multiplication; digital in-memory matrix engines;
     bitwise PIM; SIMD PIM; tensor PIM; sparse PIM; analog accelerators; analog optical
     accelerators; neuromorphic hardware; Mythic APU; IBM analog AI / AIHWKit; BrainChip
     Akida; SynSense Speck / Xylo; Innatera Pulsar; SK Hynix GDDR6-AiM / AiMX; Samsung
     HBM-PIM; Samsung HBM-PNM; Samsung CMM-D; d-Matrix Corsair DIMC; UPMEM DPU-PIM;
     SK Hynix AiM; memory-side accelerators; Kinara; **1-bit / binary** and **ternary**
     value compute; BitNet; BitNet b1.58; BinaryConnect; XNOR-Net; TernaryConnect; TWN;
     multiplierless matrix engines; check which claims are shipping vs. research vs.
     `unverified`.
   - **Co-packaged memory next to AI compute:** package-level memory / compute co-location;
     HBM stacks on interposer; HBM attached to accelerator dies; HBM + logic die packages;
     die-stacked DRAM; DRAM-on-logic; DRAM under logic; logic-on-logic; SRAM beside compute;
     LPDDR / DDR on package; memory chiplets; compute chiplets; memory-side logic; 2.5D;
     3D; 3.5D; CoWoS; CoWoS-S / CoWoS-L / CoWoS-R; EMIB; Foveros; Samsung I-Cube /
     X-Cube; TSMC SoIC; HBM TSVs; microbumps; short reach; NV-HBI; NVLink-C2C; UCIe;
     CXL.mem vs. co-packaged memory; CXL accelerator vs. CXL memory expander; memory
     bandwidth; memory capacity; memory locality; NUMA; power; thermal; reliability;
     co-packaged memory examples in NVIDIA Blackwell, AMD MI300X, Google Ironwood,
     AWS Trainium, d-Matrix Corsair, SK Hynix AiM, Mythic APU, Samsung HBM-PIM,
     SRAM accelerators (Cerebras / Groq), and Meta MTIA.
   - CPU-side AI hardware: AMX, AVX-512 VNNI / BF16 / FP16, AVX10, Arm SME / SVE / i8mm /
     BF16, NEON, RVV, AI extensions, AMX-BF16 / AMX-INT8 / AMX-FP16, tensor tiles, cache
     blocking, NUMA, huge pages, prefetch, memory channels, SPR / EMR / GNR / Sierra Forest /
     Clearwater Forest, AMD Zen / EPYC, Apple Silicon, Grace CPU, NVLink-C2C, CXL.
4. **Catalog systolic arrays and matrix engines.** For each target, identify:
   - array shape and tile shape; PE type; MAC precision; accumulator precision; dataflow
     (weight-stationary, output-stationary, input-stationary, row-stationary, streaming,
     reconfigurable); systolic vs. tensor-core vs. MMA vs. spatial dataflow vs. in-memory
     computing; scalar/vector co-processors; matrix unit count per core / SM / die.
   - operand movement; skewing; padding; alignment; shape constraints; transpose; layout;
     block scaling; sparsity; pruning; FP32 / TF32 / BF16 / FP16 / FP8 (E4M3 / E5M2) / FP6 /
     FP4 / MXFP8 / MXFP6 / MXFP4 / NVFP4 / INT8 / INT4 / INT1 / block-scaled formats;
     rounding; saturation; accumulation; numerical reproducibility.
   - on-chip feeding: register files, shared memory, scratchpads, SBUF, PSUM, TMEM, LDS,
     L1 / L2 caches, instruction-level `mma`, `wmma`, `wgmma`, `tcgen05`, `mma.sync`, AMX
     tiles, MFMA, SME `FMOPA`, TPU MXU, Trainium TensorE, Tenstorrent Tensix,
     Graphcore exchange; TMA / DMA / async copy; double buffering; pipelining; warp / wave
     scheduling; thread-block clusters; occupancy; tail effects.
   - **Systolic-array references.** H. T. Kung, “Why Systolic Architectures?” (1982); Kung &
     Leiserson systolic arrays; N. P. Jouppi et al., “In-Datacenter Performance Analysis of a
     Tensor Processing Unit” (ISCA 2017); TPU v4 paper; Eyeriss; Eyeriss v2; Gemmini;
     SCALE-Sim; Timeloop; MAESTRO; NVIDIA Tensor Core docs; CUTLASS / CuTe; Intel AMX;
     Arm SME; `tensorverify/` ISA crosswalk.
5. **Analyze analog AI compute, in-memory compute, and 1-bit / ternary value compute.** Cover:
   - **Terminology.** Distinguish *in-memory compute* (arithmetic inside memory arrays or banks)
     from *near-memory compute* (logic close to memory but not inside the array), *in-situ*
     computation, *processing-in-memory* (PIM), *processing-near-memory* (PNM), *memory-side
     computing*, *analog in-memory computing* (AIMC / aCIM), *digital in-memory computing*
     (DIMC), *analog AI*, *neuromorphic computing*, *analog optical computing*, *photonic AI*,
     *co-packaged* memory (physical packaging, not necessarily computation), and ordinary
     HBM / DDR / SRAM acceleration. Do not equate in-memory with analog or analog with
     nonvolatile; SRAM / DRAM / Flash / ReRAM / PCM / memristor / FeFET / MRAM PIM can be
     digital or analog, inference-only or trainable, bitwise or matrix, in-situ or near-memory.
   - **Analog AI hardware.** Weights, activations, or partial sums represented as voltage,
     current, charge, conductance, resistance, phase, magnetization, or optical field; analog
     dot products; crossbar arrays; current accumulation; Kirchhoff-law accumulation; voltage
     amplifiers; current mirrors; capacitors; switched-capacitor circuits; analog MAC; analog
     MVM; analog GEMM tiling; positive / negative weights; differential pairs; two-sided
     conductance; signed currents; zero-conductance; multi-level cells; slicing; bit-serial
     operation; bit-sliced accumulation; DAC; ADC; SAR ADC; flash ADC; sigma-delta; shared
     ADC; ADC sharing; analog-to-digital conversion; digital-to-analog conversion; input
     drivers; output readout; sample-and-hold; precharge; sensing amplifiers; reference
     voltage; bias; calibration; trimming; ranging; scaling; clipping; saturation; dynamic
     range; offset; gain error; noise; random telegraph noise; shot noise; thermal noise;
     conductance variation; device mismatch; IR drop; wire resistance; sneak paths; parasitic
     capacitance; retention; drift; endurance; write precision; read disturb; program-and-
     verify; refresh; temperature sensitivity; aging; reliability; ECC where applicable;
     analog noise injection; hardware-aware training; noise-aware training; quantization-aware
     training; straight-through estimators; accuracy recovery; model robustness; calibration
     data; per-tensor / per-channel / per-block scaling; outliers; activation outliers;
     weight distribution; precision; accuracy vs. efficiency; check claims separately for
     inference-only, training, fine-tuning, and online learning.
   - **Digital in-memory compute.** Bitwise operations; AND / OR / XOR / XNOR; popcount;
     population count; addition; subtraction; accumulation; multiplication by 0 / ±1;
     shift-add; conditional add / subtract / skip; SIMD-in-memory; SIMD in DRAM; bank-level
     parallelism; all-bank parallelism; row-level operations; column operations; bitline
     computing; bitline accumulation; charge sharing; sense-amplifier reuse; near-bank logic;
     in-bank processing units; per-bank processing units; per-die processing units; DRAM-PIM;
     HBM-PIM; GDDR-PIM; LPDDR-PIM; SRAM CIM; DRAM CIM; Flash CIM; ReRAM CIM; PCM CIM;
     FeFET CIM; MRAM CIM; tensor-PIM; sparse-PIM; integer PIM; FP16 PIM; BF16 PIM; FP8 PIM;
     INT8 PIM; INT4 PIM; MXINT; block floating point; MXFP; deterministic accuracy; memory
     controller changes; mode switching; interleaved PIM / non-PIM traffic; data layout;
     tiling; transposition; broadcasting; multicast; scatter / gather; locality; bank
     conflicts; refresh interactions; QoS; coherence; memory ordering; DMA; host offload;
     check which operations are native vs. emulated vs. host-assisted.
   - **Sources / vendors / research.** IBM Analog Hardware Acceleration Kit (AIHWKit);
     IBM analog AI; IBM PCM inference chips; IBM ReRAM / ECRAM / PCM research; IBM
     AIHWKit-Lightning; **Analog Foundation Models**; “Using the IBM analog in-memory hardware
     acceleration kit”; **Mythic** APU / analog CIM; **BrainChip** Akida / MetaTF; **SynSense**
     Speck / Xylo / Sinabs / Rockpool / Samna; **Innatera** Pulsar / Talamo / Spine;
     **SK Hynix** GDDR6-AiM / AiMX / AiM; **Samsung** HBM-PIM / HBM-PNM / CMM-D / LPDDR-PIM;
     **d-Matrix** Corsair DIMC; **UPMEM** DPU-PIM; **SK Hynix AiM**; **Samsung**; **Micron**;
     **SRAM CIM**; **memristor / ReRAM / PCM / FeFET** research; **analog optical** accelerators
     (Lightmatter, Lightelligence, Celestial AI, Ayar Labs, and others—check which are
     optical I/O vs. analog optical matrix compute); **neuromorphic** processors; **1-bit /
     ternary** hardware research; check vendor manuals, SDKs, app notes, errata, hardware
     access terms, accuracy reports, and deployment limitations rather than marketing claims.
   - **1-bit value compute.** Clarify encoding:
     - **Binary unsigned:** values `{0, 1}`; output for dot product `Σ a_i w_i`; simplest
       hardware uses `AND + popcount`; scaling restores real-valued output.
     - **Binary bipolar / signed:** values `{-1, +1}` (or `{-1, +1}` weights with separate
       activation quantization); output uses `Σ ±a_i`; hardware uses `XNOR + popcount` for
       1-bit `{0,1}` representation or conditional add/subtract / sign inversion for `±1`;
       relation `XNOR-popcount` transforms to signed dot product with popcount corrections;
       scale factors restore magnitude; distinguish `{0,1}` vs. `{-1,+1}` because hardware
       and accuracy differ.
     - **Weight-only 1-bit vs. full 1-bit:** pure binary / ternary **weights** can often run
       on existing INT8 / FP16 tensor cores with unpacking + dequantization + scale, but
       native packed support is needed for the efficiency win; **full 1-bit activation +
       weight** requires activation quantization and native bit-packed MMA or bitwise PIM;
       check whether products claim weight-only BitNet inference vs. full binary / ternary
       matrix compute.
   - **1-bit hardware changes.** Replace FP / INT multipliers in PEs / tensor cores with
     **XNOR + popcount** (`{0,1}`) or **XOR + popcount correction**, or **conditional
     add/subtract** / **sign inversion + add** (`±1`); multiplierless PEs; popcount trees;
     adder trees; wider integer accumulators; accumulator depth for K; output scaling;
     per-tensor / per-channel / per-block scale; dequantization; requantization; output
     conversion; packed input registers; bit-packed memory streams; bit-packing / unpacking;
     transposition; layout conversion; alignment; padding; K / N / M shape constraints;
     K-expansion; broadcast; weight prefetch; scale storage; scratchpad sizing; instruction
     shapes; tensor-core variant; compiler backend; runtime; driver; kernels; **scale-aware
     epilogues**; perhaps reduce multiplier area at the cost of popcount / control / packing /
     accumulator / scaling; check whether memory bandwidth, not multiplier area, is the real
     bottleneck; memory traffic reduction only helps if weights dominate; **accuracy** often
     requires algorithmic / training changes even if hardware supports 1-bit.
   - **Ternary value compute.** Clarify encoding:
     - **Balanced ternary:** values `{-1, 0, +1}`; commonly called ternary weights; BitNet
       b1.58 uses ternary weights `{-1, 0, +1}` with scale; `log2(3) ≈ 1.585` bits per weight
       is theoretical entropy, not necessarily physical storage width; **BitNet b1.58** often
       uses 8-bit activations in the original setup, not necessarily ternary activations;
       distinguish ternary **weight-only** from **full ternary activation + weight**.
     - **Ternary full compute:** `a,w ∈ {-1,0,+1}`; product `a·w ∈ {-1,0,+1}`; output
       accumulates positive contributions, negative contributions, and skipped zeros; no
       multiplier is needed; hardware can implement **conditional add / conditional subtract
       / skip**; optional **add/sub accumulator**; **zero detection**; **sparsity skipping**;
       separate positive and negative paths or signed accumulator; **2-wire encoding** for
       positive / negative / zero; 2-bit physical trit packing; dense 5 trits per 8 bits
       if truly packed; sparse packing for zeros; per-block / per-channel scale.
     - **Unsigned ternary:** values `{0,1,2}` or `{0,1,X}` require different datapath; don't
       confuse balanced ternary `{-1,0,+1}` with three-level unsigned `{0,1,2}`.
   - **Ternary hardware changes.** Conditional add / subtract / skip instead of multiply;
     **multiplierless tensor-core PEs**; add/sub accumulator; zero-aware sparsity; dynamic
     sparsity; zero detection; accumulator width; saturation policy; rounding; scaling;
     learned scales; thresholds; **quantization-aware training**; **TernaryConnect**; TWN
     ternary weight networks; BitNet-style training; straight-through estimator; latent
     higher-precision master weights if training; per-block scales; packed trit storage;
     packing / unpacking; codebooks; layouts; transpose; alignment; K / M / N shapes;
     instruction shape; pipeline bubbles; broadcast; output requantization; check whether
     hardware accelerates ternary **inference only** or **training**; check whether zeros
     actually reduce energy / bandwidth or only arithmetic.
   - **Analog ternary + analog 1-bit.** Analog binary uses two conductance / current /
     voltage levels; analog ternary uses three levels or positive + negative conductance /
     current pairs, a zero state, and accurate middle-state calibration; reduced levels can
     ease noise for binary but ternary increases sensitivity to variation; output ADC
     precision, linearity, dynamic range, scale accuracy, calibration, retention, drift, and
     mismatch can dominate; digital packed ternary does not require analog multi-level
     storage; distinguish multi-level analog states from multi-bit digital cells.
   - **Memory + data movement implications for 1-bit / ternary.** Packed representation can
     reduce weight storage, weight bandwidth, cache footprint, NUMA / chiplet traffic, NIC
     payloads, and checkpoint size; it does not automatically reduce activation, accumulator,
     output, KV-cache, or full-precision training traffic; memory controllers usually need
     **packed layout + transfer granularity + alignment + scaling metadata**, not new DRAM
     arithmetic, unless PIM / CIM is used; ECC granularity, scratchpad banking, cache-line
     efficiency, burst packing, prefetch, locality, NUMA placement, and die-to-die bandwidth
     still matter; speedups depend on shape, batch, sparsity, scale overhead, unpacking cost,
     accuracy, and whether workloads are memory-bound or compute-bound; NICs need no
     arithmetic change unless in-network / in-memory compute or packed collective offload is
     added; chiplets benefit from lower payload but still need layout compatibility.
   - **Systolic-array implications.** Existing systolic arrays can emulate ternary / binary
     GEMM by padding / dequantizing to INT8 / FP16; native multiplierless systolic arrays
     would replace MAC cells with XNOR-popcount, add/sub/skip, or scaled ±1 accumulation;
     feeding bit-packed data at PE boundaries vs. unpacking at array edge changes bandwidth;
     skewing, padding, transposition, accumulator precision, output-stationary vs.
     weight-stationary choice, tile shape, sparsity, and scale handling change; array area
     savings are useful only if memory movement and accuracy keep up; relate to `tensorverify/`
     GEMM semantics, rounding / tolerance, coherence, data exclusivity, and numeric checks.
   - **Transistor-level note.** Binary compute does not require ternary transistors. Balanced
     ternary logic would require three logic levels, multi-threshold / multi-level devices,
     or multiple binary wires per trit, but AI accelerators more commonly implement ternary
     **arithmetic** with binary CMOS add/sub/skip, packed ternary storage, or analog
     multi-level states. 1-bit reduces data width, not automatically all accumulation,
     scaling, memory, interconnect, or accuracy requirements.
6. **Analyze memory controllers and memory systems.** Cover:
   - controller placement: in-core, per-die, per-chiplet, per-stack, NIC / DPU, CPU, accelerator,
     memory-side, in-memory; request queues; read / write scheduling; bank / bank-group /
     rank / channel scheduling; row buffer policy; page policy; refresh; calibration; ECC /
     RAS; reliability; wear; temperature; power; DVFS; QoS; bandwidth shaping; NUMA locality;
     cache-line size; transaction size; burst length; access granularity; coalescing; stride;
     locality; row-locality; cache conflicts; bank conflicts; capacity vs. bandwidth; latency
     vs. throughput; HBM vs. DDR vs. LPDDR vs. GDDR vs. flash vs. CXL memory; huge pages;
     transparent huge pages; interleaving; first-touch; page coloring; memory pinning; memory
     registration; zero-copy; peer-to-peer; unified / managed memory; coherence; cache
     invalidation; atomics; memory fences; memory ordering.
   - off-chip memory standards and vendor products: DDR4 / DDR5; LPDDR4 / LPDDR5 / LPDDR5X;
     HBM; HBM2; HBM2E; HBM3; HBM3E; HBM4; HBM-PIM; GDDR6 / GDDR6X / GDDR7; Flash; NVMe;
     CXL.mem; CXL.cache; CXL Type 3 memory expanders; pooled memory; KV cache memory;
     compression; quantization; offload; hierarchical memory; NUMA memory; memory bandwidth
     per die / chiplet / socket; Micron; SK Hynix; Samsung; JEDEC; memory-controller IP;
     DRAMSim3; Ramulator; SCALE-Sim + memory models; gem5; DRAMPower; Linux NUMA policy;
     `numactl`; `hwloc`; `numa(7)`; `mbind`; `set_mempolicy`; `migrate_pages`; `move_pages`;
     first-touch / interleave / local / preferred / bind policies; `numa_balancing`; CPU
     affinity; `taskset`; `cpuset`.
   - memory hierarchy on accelerators: register file; per-thread private memory; shared
     memory; L1; L2; last-level cache; Infinity Cache; scratchpad; accumulator memory; tensor
     memory; HBM; host DRAM; CXL; NVMe; remote HBM; remote NUMA; peer GPU memory; CPU memory;
     KV cache; activation cache; weight cache; expert cache; prefetch buffers; write-back /
     write-through; coherence domains; cache slices; home agents; CHA; CCX / CCD; XCD / AID;
     memory controllers per XCD / AID / die; NUMA nodes per chiplet; NUMA nodes per socket;
     NUMA nodes per GPU; NUMA nodes per MI300A / MI300X partition; GPU partitioning; compute
     partitioning; memory partitioning; `NPS` / `NPS1` / `NPS4`; `amd-smi` / `rocm-smi`
     topology; `nvidia-smi topo -m`; `numactl -H`; `hwloc-ls`.
### Master memory-technology comparison + pros / cons across hardware

One row per **memory cell / memory technology / memory class**; also compare packaging,
controller, interface, topology, workload, numerical accuracy, security, reliability,
energy, cost, and deployment status. **Not every listed technology ships in AI hardware.**
Use `reported`, `estimate`, `research`, `planned`, `shipping`, `deprecated`, `unsupported`,
`unverified`, `—`, `via …`, `emulated`, `native`, or `check`; don't infer speed, capacity,
endurance, power, accuracy, or AI speedup merely because a type is listed. Verify **cell
physics vs. packaging vs. interface vs. protocol vs. memory controller vs. OS use**; NVMe
is not intrinsically DRAM, CXL is transport rather than a cell type, and Z-Angle Memory
is not Linux `zram`. Include per-type **capacity; bandwidth; latency; random + sequential
access; read + write + erase; granularity; refresh; retention; endurance; write
amplification; ECC; RAS; temperature; power; idle + peak + leakage + active; area; cost;
yield; packaging; scaling; vendor + product + node; OS + driver + runtime + compiler +
kernel support; coherence; ordering; checkpoint; restore; security; backup + migration**.

| Memory type | What it is / key structure | Pros | Cons / tradeoffs | AI hardware + software implications | Evidence + verification |
|---|---|---|---|---|---|
| **DRAM** | Volatile dynamic cells; **DDR4 / DDR5**, server DRAM, registered + ECC DIMMs; byte-addressable; capacitors need refresh. | Low cost per bit; large capacity; byte-addressable; mature ecosystem; broad OS + accelerator support; flexible NUMA + checkpoint; read / write symmetry. | Volatile; refresh + leakage; lower bandwidth + higher latency than SRAM / HBM; speed + voltage + timing limits; susceptible to **Rowhammer**, soft errors, retention + read-disturb; power; thermal; module + controller compatibility. | Host memory; KV + checkpoint + retrieval + model offload; NUMA + page + pinning + DMA + GPUDirect checks; accuracy + contamination + restore; choose HBM / SRAM when bandwidth or latency dominates. | **reported** JEDEC + vendor datasheets; verify DIMM + ECC + speed + controller + OS + NUMA + accuracy. |
| **LPDDR** | Low-power **LPDDR4 / LPDDR4X / LPDDR5 / LPDDR5X**; **LPDDR6 `check`**; mobile / embedded DRAM; reduced voltage + power. | Low power + idle + leakage; compact + low voltage; high efficiency; suitable edge / embedded / mobile; optional features `check`. | Lower speed + bandwidth vs. server DRAM / HBM; capacity + temperature + timing + refresh + retention tradeoffs; interface + controller + package + populate + OS + driver constraints; volatile; thermal + ECC `check`. | Edge accelerators + LLM inference + KV + weights + checkpoint + streaming; measure **Performance**, **Performance/Watt**, **Performance/Area**, accuracy + latency + memory fit; verify DMA + page + coherence + shared-host + secure-boot. | **reported** vendor + JEDEC docs; verify exact LPDDR revision + speed + width + controller + temperature + security + accuracy + power. |
| **SRAM** | Static volatile cells; flip-flop-like or 6T SRAM; on-chip + off-chip + **SRAM scratchpads**; no refresh. | Fastest + lowest latency; deterministic; no refresh; high bandwidth; simple read / write; low dynamic energy per access; good caches + scratchpads + accumulators + KV check. | High area + cost per bit + leakage + power; limited density + capacity; banking + conflicts + multiport + retention checks; volatile; process + voltage + temperature + Vmin + ECC + SER + aging + reliability; thermal. | Register files; caches; scratchpads; tensor + accumulator + expert + KV + checkpoint staging; **Cerebras / Groq / Graphcore / SambaNova** check; accelerator + chiplet + edge; explicitly move data + verify layout + ordering + accuracy. | **reported** vendor + foundry + JEDEC checks; verify macro + compiler + retention + power + thermal + RAS + timing + corner + verification. |
| **Z-Angle Memory (ZAM)** | Emerging **vertically stacked DRAM**; **Intel + SAIMEMORY**; vertical DRAM + Z-angle / diagonal copper interconnects; alternative high-bandwidth high-capacity memory `check`. | Vendor-reported **high capacity; high bandwidth; low power; density; better thermal conductivity; shorter + lower-energy data movement**; possible AI + HPC memory-system advantage; **Z-Angle ≠ ZRAM / Z-RAM**. | **Not shipping**; prototypes + commercialization schedule `reported` + `unverified`; no independent product qualification + shipping specs; actual cell / protocol / timing + ECC + RAS + coherence + interface + controller + page + OS + accelerator + security + reliability `check`; thermal + packaging + process + yield + volume + cost + compatibility risks; claims are targets until measured. | Potential **HBM alternative** for datacenter AI + HPC; check KV + checkpoint + model-weight + memory-pool + CXL + chiplet + multi-die + cloud adoption; verify DMA + `mmap`, `numa`, checkpoint + restore + accuracy + bandwidth + latency + perf/W + perf/$. | Official **SAIMEMORY** press release `reported`; PCMag + Tom's + TechInsights `reported secondary`; verify current Intel + SAIMEMORY + foundry + JEDEC + vendor docs + silicon + OCP + OEM + independent benchmarks; `unverified`. |
| **HBM** | **High-Bandwidth Memory**; 3D-stacked DRAM; **HBM2 / HBM2E / HBM3 / HBM3E / HBM4 `check`**; wide parallel interface; TSVs + microbumps + interposer / hybrid bonding. | Very high bandwidth; high density; short + wide links; efficient data-center AI; compact footprint `check`. | Cost + packaging + assembly + test + KGD + repair + yield; thermal + power + stacking + reliability + ECC + RAS; refresh + capacity + latency; JEDEC + vendor + accelerator + controller + process + node matching; volatile. | GPU + accelerator + AI training + inference; tensor + KV + checkpoint + retrieval + expert + memory-pool checks; verify actual HBM revision + stack + controller + page + coherence + RAS + checkpoint + accuracy + perf/W + perf/$ + perf/rack. | **reported** JEDEC + vendor + SemiAnalysis + Hot Chips `check`; verify shipping + qualified + cloud + on-prem + edge + datacenter. |
| **GDDR** | **GDDR6 / GDDR6X / GDDR6W `check`; GDDR7 `check`**; high-speed DRAM for graphics + accelerators. | High bandwidth + capacity `check`; simple board-level packages; mature GPU ecosystem; lower packaging complexity than HBM `check`. | Power + voltage + thermal; higher pin + board + signal-integrity demands; capacity + density + latency + retention + RAS + process + controller matching; volatile; vendor-specific timing + ECC `check`. | Consumer + datacenter GPU + accelerator + KV + checkpoint `check`; verify HBM-vs-GDDR workload + accuracy + reliability + thermal + perf/W + perf/$ + cloud + edge. | **reported** JEDEC + GPU + vendor docs; verify revision + shipping + RAS + controller + accuracy. |
| **eDRAM** | DRAM cells embedded in logic process; refresh-managed dense cache + scratchpad + memory `check`. | Higher density + lower cost than SRAM; can increase cache + memory + KV + checkpoint `check`; fewer external DRAM accesses. | Process + integration + refresh + leakage + temperature + retention + Vmin + controller + reliability + test + licensing + scaling; not universally supported. | On-die cache + scratchpad + accelerator + chiplet + multi-die + embedded; verify coherence + ordering + accuracy + RAS + reset + checkpoint + restore. | **check** vendor + foundry + licensing + process + reliability + verification; `unverified`. |
| **Flash** | **NAND Flash** + **NOR Flash**; SLC / MLC / TLC / QLC + **Z-NAND `check`**; 3D NAND; nonvolatile charge trapping. | Nonvolatile; very high density + low idle + checkpoint + model-weight + KV + retrieval + dataset + checkpoint retention; low cost per bit NAND; NOR fast read + XIP check. | Block erase + read / write asymmetry; write + read + program + erase latency; endurance + wear + retention + read-disturb + temperature + ECC + FTL + GC + WAF + wear-leveling; speed + cost + endurance tradeoffs; wear; volatile vs. nonvolatile checkpoint consistency + security. | **NVMe**, SSD, **Z-NAND**, embedded Flash, USB + SD `check`; KV + checkpoint + model-weight + retrieval + cold + warm tiers; verify layout + accuracy + recovery + checkpoint + erase + secure erase + backup + migration. | **reported** vendor + JEDEC; verify SLC/MLC/TLC/QLC + DWPD + P/E + retention + temperature + ECC + FTL + power + reliability + accuracy + workload. |
| **NVMe** | **NVMe protocol** + NVMe SSD + **NVMe-oF**; usually NAND / Flash + controller + PCIe + NVMe; **NVMe CMB**; check accelerator attachment; not a distinct cell type. | High I/O + checkpoint + dataset + retrieval + model-weight + cold + warm + KV checkpoint; parallel queues + low CPU `check`; async + batching + namespace + OS + cloud + remote check. | Block + asynchronous + page + flush + cache + durability + ordering + atomicity + latency + tail + endurance + wear + ECC + FTL + protection + SPDK + DMA + `mmap` check; not byte-addressable DRAM; NVMe-oF adds network + trust + reliability + failure recovery. | `io_uring`, `SPDK`, `DPDK`, `NVMe-oF`, `fio`, `nvme`, `smartctl`, `nvme self-test`, `nvme smart-log`, `nvme sanitize` `dangerous`, checkpoint + restore + accuracy + replay + NUMA + pinned + `mmap` + `DAX` check. | **reported** NVMe + vendor + Linux docs; verify NVMe revision + namespace + format + queue + OS + cloud + FTL + durability + accuracy + recovery. |
| **Persistent memory / NVDIMM / SCM** | **NVDIMM-N / NVDIMM-P `check`; NVDIMM-F `check`; PM + SCM**; battery + flash-backed DRAM; **byte-addressable + nonvolatile** check; historical **Optane** check. | Persistence + speed + byte-addressability + checkpoint + restore + KV + memory-tier + `mmap` + `DAX` + `pmem` check. | Retention + backup + restore + failure atomicity + crash consistency + ordering + checksum + replication + flush + cache + CPU + kernel + app + library + OS + hardware + security + ECC + wear + cost + scaling + vendor support. | Check checkpoint + KV + model-weight + agentic state + checkpoint encryption + contamination + accuracy + recovery; choose NVMe + DRAM if actual shipping + workload + OS + cloud + cost + performance evidence missing. | `check` exact hardware + `libpmem` + `pmemkv` + Linux + JEDEC + vendor; `unverified`. |
| **PCM / PCMS** | **Phase-Change Memory**; chalcogenide + heater + amorphous + crystalline; **PCMS = PCM + DRAM + flash hybrids `check`**; historical **3D XPoint** + **Optane** check. | Nonvolatile + byte-addressable + denser-than-SRAM check; read + write speed check; retention + random access; PCMS hybrid tiering `check`. | Read + write asymmetry; write latency + energy + endurance + retention + temperature + variation + noise + drift + ECC + controller + wear + scaling + maturity + ecosystem. | Cold + warm + persistent + checkpoint + retrieval + memory expansion `check`; verify real shipping + accuracy + RAS + power + checkpoint + restore + OS + cloud + cost. | `check` vendor + JEDEC + foundry + historical vs. current; `unverified`. |
| **Intel Optane / 3D XPoint** | **3D XPoint** memory + Optane DC Persistent Memory + Optane SSD; **not automatically shipping**. | Byte-addressable + nonvolatile + persistent + SSD + `mmap` + `DAX` + `pmem` + checkpoint + low-latency `check`. | Product + node + scaling + ecosystem + cost + write + endurance + retention + vendor + OS + app support + cloud + reliability + consistency check. | Historical + research + memory-tier + checkpoint + retrieval + KV + verify current hardware + Linux + accelerator + accuracy + security. | `reported historical`, `deprecated`, `unverified`, `check`. |
| **MRAM** | **Magnetoresistive RAM**; magnetic tunnel junction; **STT-MRAM**; **SOT-MRAM**; **TSMC eMRAM `check`**; **Samsung eMRAM `check`.** | Nonvolatile + persistence + read + write speed check; **STT-MRAM** endurance + low idle; **SOT-MRAM** speed + endurance check; radiation + thermal + retention + ECC check; embedded memory + checkpoint. | Write energy + write + read latency + speed + thermal + process + magnetic disturb + variability + cost + scaling + ecosystem; verify STT vs. SOT + exact node + capacity + temperature + retention + RAS. | Embedded + edge + checkpoint + scratchpad + persistent state + secure storage `check`; accuracy + restore + ordering + OS + cloud + accelerator check. | `reported`, `research`, `unverified`, `check`. |
| **ReRAM / RRAM / memristor** | **Resistive RAM**; metal-oxide + filamentary + valence-change + memristor; **ECRAM `check`.** | Nonvolatile + high density + low idle + CIM potential; analog + digital + in-memory + PIM + PNM check; scaling check. | Programming + read + write + erase + retention + endurance + temperature + drift + variability + noise + mismatch + sneak currents + ECC + controller + process + reliability + yield + ecosystem; accuracy + calibration + test + restore. | **SK Hynix** + **AiM** check; in-memory + processing-in-memory + analog + 1-bit + ternary + KV + checkpoint + model-weight `check`; verify shipping + accuracy + FP + scale + cloud + on-prem + edge + reliability. | `reported`, `research`, `unverified`, `check`. |
| **FeRAM / FRAM** | **Ferroelectric RAM**; ferroelectric capacitor + switching; FeRAM. | Nonvolatile + persistence + read + write + speed + low-power + endurance check; embedded + automotive + industrial + checkpoint check. | Density + capacity + voltage + retention + temperature + scaling + radiation + ECC + process + reliability + cost + ecosystem; verify exact FRAM vs. **FeFET**. | Edge + microcontroller + sensor + state + checkpoint + secure log + secure boot `check`. | `reported`, `unverified`, `check`. |
| **FeFET** | **Ferroelectric Field-Effect Transistor**; ferroelectric gate dielectric + nonvolatile switching; FeFET. | Nonvolatile + low idle + speed + density check; **CIM** + in-memory + processing + low-power check. | CMOS integration + retention + endurance + fatigue + imprint + temperature + variability + cycling + read + write + noise + controller + process + reliability + ecosystem; research + not proven shipping. | **Analog + digital CIM** + in-memory + accelerator + edge + checkpoint + secure + retrieval check; verify accuracy + calibration + noise + checkpoint + restore + RAS + OS. | `research`, `reported`, `unverified`, `check`. |
| **Z-RAM / zram** | **Linux `zram`** compressed in-memory block device; **`zswap`** compressed swap cache `check`; **Z-RAM** cell technology `check`; **not Z-Angle Memory**. | Save DRAM + checkpoint + memory pressure + KV + model-weight + temporary + cold data `check`; Linux `zram` + `zswap` + `mkswap` + `swapon` + `madvise` check. | CPU + memory + compression + page + reclaim + swap + latency + throughput + allocation + accuracy + data + retention + restore + OS + kernel + app check; not persistent + not new cell. | Edge + CPU + checkpoint + KV + retrieval + memory-pool check; verify Linux + cloud + accelerator + NUMA + accuracy + checkpoint + security + `zram` + `zswap`. | `reported`, `check`, `unverified`. |
| **CXL attached + pooled memory** | **CXL.mem**; CXL Type 3; attached **DRAM / LPDDR / HBM / GDDR `check`; Flash `check`**; memory expander + pool + disaggregation. | Capacity + memory + checkpoint + retrieval + KV + model-weight + flexibility + tiering + NUMA + memory-pool + multi-host + CXL + cloud + on-prem `check`. | Latency + bandwidth + congestion + NUMA + coherence + ordering + isolation + protection + ECC + RAS + reliability + recovery + hotplug + migration + revocation + OS + cloud + driver + runtime + checkpoint + accuracy; underlying cell restrictions still apply. | Check **CXL page** + **CXL outputs** + **MIG** + **memory-pool** + **memory-disaggregation**; `numactl` + `hwloc` + `mbind` + `madvise` + `mmap` + `DAX` + `ndctl` + `daxctl` + `cxl` + `memkind` + `numa_balancing` + `migrate_pages` + `move_pages`. | `reported`, `research`, `unverified`, `check`. |
| **Hybrid Memory Cube (HMC)** | 3D-stacked DRAM + logic + packetized serial interface; historical exotic HBM precursor `check`. | High bandwidth + capacity `check`; logic + memory in one package `check`. | Standard + product + ecosystem + cost + reliability + power + interface + controller + scaling + compatibility + vendor + OS check. | Historical + research + checkpoint + KV + memory-pool check. | `deprecated`, `unverified`, `check`. |
| **Racetrack memory** | Nanowire + magnetic domain shifting + sequential access. | Very high density + low leakage + low power + retention check. | Shift + access + read + write + sensing + control + reliability + thermal + process + ecosystem; random + checkpoint + accuracy + scheduling checks. | Research only `check`. | `research`, `unverified`. |
| **Spin-transfer / spin-orbit + MRAM variants** | See MRAM; spintronic + skyrmion + domain-wall + vortex `check`. | Nonvolatile + low idle + density + speed checks `check`. | Maturity + process + control + sensing + retention + endurance + variability + power + thermal + reliability + ecosystem + accuracy. | `research`, `unverified`. | `check`. |
| **DNA / DNA data storage** | Synthetic DNA + bases + synthesis + sequencing + encoding; cold + archival + dense data. | Extreme density + persistence + copying check; checkpoint + archive + retrieval `check`. | Long write + read + access + retrieval + synthesis + sequencing + enzyme + error-correction + biology + latency + throughput + cost + mutation + retention + temperature + security + restore. | Cold checkpoint + model + dataset + retrieval `check`, not AI compute memory; verify durability + accuracy + consent + security. | `research`, `reported`, `unverified`. |
| **Carbon nanotube + other nanomaterial memory** | Nanotube + resistive + spin + photonic + molecular + quantum `check`. | Potential density + speed + power + scaling checks. | Research + reliability + process + manufacturing + yield + controller + ecosystem + accuracy + security + verification. | `research`, `unverified`. | `check`. |
| **3D-stacked / hybrid-bonded memory + caches** | HBM + ZAM + eDRAM + SRAM + logic + memory chiplet + TSV + hybrid bonding + interposer `check`. | Bandwidth + density + shorter + lower-energy interconnect + multi-die + AI check. | Thermal + packaging + reliability + test + KGD + repair + yield + assembly + cost + power + controller + process + OS + runtime + accuracy + RAS. | Chiplets + multi-die + CPU-GPU + accelerator + NIC + optical + memory-pool + checkpoint + KV + cloud + on-prem + edge check. | `reported`, `research`, `unverified`. |
| **On-chip + register + accumulator + scratchpad + cache** | Register + accumulator + scratchpad + SRAM + cache + tensor + TMEM + SBUF + PSUM + LDS + Flash `check`. | Fast + local + reuse + reduced DMA + KV + checkpoint + tensor + accuracy check. | Capacity + placement + explicit + software + layout + synchronization + coherence + ordering + banking + conflict + retention + RAS + reset + checkpoint + restore. | Required per accelerator + systolic + dataflow + in-memory + analog + 1-bit + ternary + CPU + GPU + NIC + chiplet + embedded + cloud check. | `reported`, `check`, `unverified`. |

**Master-table minimum extra columns:** source; date; revision + `check`; shipping vs. research
vs. preview vs. planned; hardware + software + firmware + OS + driver + compiler + runtime
support; **Performance**; **Performance/Watt**; **Performance/Area** `embedded`; perf/$;
perf/rack; perf/die `check`; accuracy; latency; throughput; bandwidth; memory; thermal;
power; area; cost; reliability; RAS; ECC; scrub; checkpoint + restore + verification;
cloud + on-prem + edge + datacenter + multi-tenant; confidence `reported` / `estimate` /
`unverified`.

7. **Analyze coherence + memory ordering + data exclusivity.** Require explicit discussion
   for every hardware design; don't treat cache coherence, memory ordering, atomicity,
   concurrency, or numerical reproducibility as interchangeable. Refer to `tensorverify/`
   for **coherence** + **data exclusivity** + GEMM semantics + formal-verification angles,
   and `hwaccel/` for software-side **races**, hangs, deadlocks, memory APIs, dispatch,
   kernel + driver + runtime findings, and per-project bug history. Check shipping hardware
   docs vs. inference; mark `unverified` where protocol details are not public. Cover:
   - **Terminology.** **Cache coherence**; shared-memory coherence; coherent caches;
     coherence domain; coherence scope; coherence granularity; cache-line coherence;
     address-based coherence; single-address coherence; multi-address coherence; coherence
     vs. **memory consistency**; coherence vs. **memory ordering**; ordering vs. atomicity;
     atomicity vs. accuracy; reproducibility vs. determinism; **data exclusivity**;
     exclusive access; private vs. shared data; read-only sharing; read-write sharing;
     mutable vs. immutable; shared vs. private; thread-safe; race-free; lock-protected;
     atomic vs. non-atomic; copy vs. migration; replication vs. shared; checkpoint vs.
     coherence; checkpoint consistency; crash consistency; persistence `separate`.
   - **Which memory is coherent?** Register file; per-thread private memory; shared
     memory / scratchpad; L1; L2; L3; LLC; cache; L1/L2 scratchpad; **GPU shared
     memory**; **GPU global memory**; **GPU local memory**; **GPU peer memory**; **GPU
     unified / managed memory**; **TMEM**; **SBUF**; **PSUM**; **LDS**; accumulator;
     tensor memory; **HBM**; **DRAM**; **SRAM**; **CXL.cache**; **CXL.mem**; **CXL Type
     1**; **CXL Type 2**; **CXL Type 3**; **CXL pooled memory**; **CXL disaggregated
     memory**; **NUMA** memory; **CPU DRAM**; **accelerator memory**; **remote HBM**;
     **NVLink**; **NVLink-C2C**; **NVSwitch**; **Infinity Fabric**; **UCIe**; **PCIe**;
     **DMA**; **NIC**; **memory pool**; **in-memory compute**; **PIM**; **PNM**;
     **analog**; **systolic array**; **Cerebras**; **Groq**; **TPU**; **Trainium**;
     **Blackwell**; **AMD XCD / AID**; **multi-die**; check which regions are coherent
     with CPU / accelerator / peer / NIC / remote / other tenant and which are explicitly
     non-coherent scratchpads or immutable buffers. **Co-packaged** memory packaging
     does not itself prove coherence; **optical interconnect** transport does not itself
     prove coherence; **memory pool** does not itself prove shared addressing.
   - **Cache + directory protocols.** MSI; MESI; MOSI; MESIF; MOESI; Dragon; Firefly;
     **snoop**; snoop broadcast; snoop filter; snoop invalidation; **directory**;
     directory protocol; home directory; home agent; cache controller; CHA; HA; CCX; CCD;
     XCD; AID; NUMA node; cluster cache; inclusive cache; exclusive cache; non-inclusive
     cache; LLC inclusion; write-back; write-through; write-allocate; no-write-allocate;
     write-combining; read-for-ownership; RFO; invalidate vs. update; invalidation-based;
     update-based; cache flush; cache clean; cache invalidate; cache purge; prefetch;
     non-temporal; streaming; volatile; cache-line size; false sharing; true sharing;
     cache-line ping-pong; atomic contention; lock contention; QoS; check vendor names
     and exact protocol rather than assuming MESI.
   - **Ownership + states.** Modified; Exclusive; Shared; Invalid; Owned; Forward;
     **M**; **E**; **S**; **I**; **O**; **F**; **MOESI**; **MESIF**; exclusive owner;
     shared readers; dirty; clean; valid; invalid; pending; transient; busy; blocked;
     retry; NACK; ACK; credit; transaction; epoch; version; tag; key; permissions;
     `IBV_ACCESS_*` separate; page protection; address translation; TLB; IOMMU; PASID;
     ACS; check ownership + transfer + invalidation + eviction + replacement + reset;
     check reads + writes + atomics + DMA + copy + migration + poison + error + recovery.
   - **Memory consistency + ordering.** Sequential consistency; SC; total store order;
     TSO; processor consistency; PSO; weak ordering; relaxed; release consistency;
     acquire / release; acquire-load; release-store; relaxed atomic; seq_cst;
     `memory_order_seq_cst`, `memory_order_acquire`, `memory_order_release`,
     `memory_order_acq_rel`, `memory_order_consume`, `memory_order_relaxed`;
     `std::atomic`; `std::atomic_thread_fence`; `std::atomic_signal_fence`; `volatile`
     `not sufficient`; `atomic`; `lock`; `mutex`; `spinlock`; **happens-before**;
     **synchronizes-with**; **sequenced-before**; **inter-thread happens-before**;
     **visible side effects**; **store buffer**; **load buffer**; **invalidation queue**;
     **write combining**; **speculation**; **reordering**; **replay**; **retransmission**
     ordering `separate`; **fences**; `mfence`; `sfence`; `lfence`; `pause`; `dmb`;
     `dsb`; `isb`; `fence`; `fence.i`; `fence rw,rw`; `atomic_fetch_*`; `__sync_*`;
     `__atomic_*`; **memory barriers**; **CUDA `__syncthreads`**; `__syncwarp`;
     `__threadfence_block`; `__threadfence`; `__threadfence_system`; `__syncthreads`;
     `__cluster_barrier`; `barrier.cluster`; `bar.sync`; `barrier.sync`; `mbarrier`;
     `fence.proxy.*`; `cp.async`; `cp.async.bulk`; `cp.async.bulk.tensor`; async copy;
     commit / wait; `membar`; `atom`; `red`; `mma.sync`; `wgmma`; `tcgen05`; check
     exact PTX / SASS / CUDA / ROCm / SME / AMX / accelerator memory model + ordering.
   - **Atomics + data exclusivity.** Atomic read-modify-write; CAS; test-and-set;
     fetch-add; atomicAdd; atomicCAS; atomicExch; atomicMax; atomicMin; atomicOr;
     atomicXor; atomicCAS; `atomicCAS_system`; `atomicAdd_system`; `atomicExch_system`;
     `atomicAdd`; `atomicAdd_block`; `red.global`; `atom.global`; `atom.shared`;
     `atom.sys`; `atom.cluster`; remote atomics; NIC atomics; in-network atomics; SHARP;
     NVLS; reduction; collective reduction; lock-free; wait-free; obstruction-free;
     mutual exclusion; exclusive region; disjoint partition; shard; ownership transfer;
     handoff; producer-consumer; barrier; scan; reduction; **atomic order**;
     **nondeterministic reduction order**; **floating-point non-associativity**; rounding;
     accuracy; reproducibility; numerical tolerance; exact integer vs. floating-point;
     check whether atomicity implies ordering and whether ordering implies accuracy.
   - **Hardware-level coherence mechanisms.** Snoop filters; directory; hierarchical
     directory; cluster; CXL back-invalidation; CXL cache-coherent accelerator; CXL Type
     1; CXL Type 2; CXL Type 3; CXL.cache; CXL.mem; CXL fabric; NVLink-C2C;
     cache-coherent CPU-GPU; NVLink cache coherence `check`; NVSwitch; Infinity Fabric;
     UCIe; chiplet coherence; cross-die coherence; XCD; AID; Blackwell dual-die;
     Ironwood dual-chiplet; AMD multi-die cache; MALL; Infinity Cache; cluster cache;
     shared L3; NUMA; socket; memory-side; cache invalidation; **DMA coherence**;
     **DMA buffer cache flushing**; `cudaHostRegister`; `cudaHostAlloc`; `cudaMallocHost`;
     `cudaMallocManaged`; `cudaMemAdvise`; `cudaMemPrefetchAsync`; `cudaMemcpyAsync`;
     `hipMallocManaged`; `hipMemAdvise`; `mmap`; `mlock`; `msync`; `madvise`;
     **zero-copy**; **peer-to-peer**; **unified memory**; **registered memory**;
     **pinned memory**; **memory registration**; check flushing / invalidation /
     ordering requirements on both CPU and accelerator; check `fork`, `exec`, `mmap`,
     `munmap`, `mprotect`, `mremap`, checkpoint, reset, GPU reset, Xid, MIG, SR-IOV.
   - **AI + kernel + system implications.** Check data races; read-after-write;
     write-after-read; write-after-write; anti-dependence; output dependence; false
     sharing; true sharing; atomic reduction order; accumulation order; deterministic
     kernels; reproducibility; accuracy; NaN; rounding; saturation; quantization;
     tolerance; cache thrash; cache locality; prefetch; alignment; vectorization;
     blocking; tiling; transposition; layout; scheduling; concurrent launch; multi-
     stream; multi-process; multi-GPU; multi-node; tensor parallel; pipeline parallel;
     data parallel; expert parallel; MoE dispatch / combine; KV cache; KV cache sharing;
     KV cache migration; KV pooling; KV-aware routing; session sharing; model-weight
     sharing; checkpoint; checkpoint restore; retrieval; RAG; agentic shared state;
     **collectives**; all-reduce; reduce-scatter; all-gather; broadcast; all-to-all;
     barrier; `NCCL`; `RCCL`; `oneCCL`; `HCCL`; NVSHMEM; `rocSHMEM`; `NVLS`; SHARP;
     NIC; RDMA; GPUDirect; CPU + GPU; NUMA; chiplet; CXL; cloud; multi-tenant;
     isolation; QoS; checkpoint consistency; accuracy + performance + perf/W + perf/$ +
     perf/area + perf/rack tradeoffs; refer to `hwaccel/docs/collectives.md`,
     `hwaccel/docs/kernels.md`, `hwaccel/docs/drivers.md`, `hwaccel/docs/findings.md`,
     `hwaccel/findings.db`, `tensorverify/`.
   - **Non-coherent + explicitly managed hardware.** Systolic arrays; MXU; TensorE;
     tensor cores; scratchpads; register files; accumulators; SRAM banks; Cerebras;
     Groq; Graphcore; Tenstorrent; SambaNova; TPU; Trainium; dataflow; streaming;
     in-memory; PIM; analog; optical; NPU; FPGA; DSP; check whether coherence is
     hardware-provided, runtime-managed, compiler-managed, software-managed, or absent;
     check explicit `memcpy`, DMA, synchronization, barrier, scratchpad allocation,
     input/output lifetimes, read/write hazards, transposition, tiling, layout, packing;
     check hardware accuracy + data movement vs. coherence; don't invent coherence.
   - **Failure + reliability + security interactions.** Memory failure; ECC; poison;
     RAS; reset; recovery; silent data corruption; accuracy; checkpoint restore;
     replay; retransmission; link flapping; NIC reset; GPU reset; Xid; NUMA failure;
     chiplet failure; CXL error; memory replacement; secure erase; scrub; key rotation;
     re-attestation; tenant isolation; contamination; stale cache; invalidation;
     revocation; checkpoint integrity; confidentiality + integrity interactions; check
     whether recovery restores coherent state + accuracy + confidentiality + integrity.
   - **Verification.** **Litmus tests**; memory ordering tests; `litmus7`; `herd`;
     `diy`; `CDSChecker`; `CHESS`; `model checking`; `happens-before`; race detection;
     `TSAN`; ThreadSanitizer; Helgrind; DRD; `compute-sanitizer`; `cuda-memcheck`;
     `CUDA racecheck`; `CUDA synccheck`; `CUDA initcheck`; `CUDA memcheck`; ROCm
     sanitizer; `rocprof`; `nsys`; `ncu`; `strace`; `fstrace`; **RTL checks**;
     **RTL2µSPEC**; memory consistency model verification; `tensorverify/`; injected
     races; concurrent reads / writes; atomics; DMA; checkpoint; reset; check whether
     tests can distinguish coherence bugs from accuracy bugs and software bugs.
   - **Source checks.** Intel SDM memory ordering + cache + NUMA; AMD memory ordering;
     Arm memory model + `dmb` / `dsb` / `isb`; NVIDIA CUDA memory model + memory
     hierarchy + synchronization + atomics + `mma`; PTX memory consistency + `mbarrier`
     + `fence` + `membar` + `cp.async`; CUDA C programming guide; HIP / ROCm memory
     model; CXL cache-coherent accelerator; CXL.mem / CXL.cache; PCIe; NVLink; UCIe;
     chiplet vendor docs; AI accelerator programming guides; verify `reported`,
     `estimate`, `unverified`.
8. **Analyze page sizes + large pages + address translation + page migration.** Require
   explicit discussion for every CPU, GPU, accelerator, memory, NIC, CXL, chiplet,
   cloud, on-prem, edge, in-memory, analog, systolic, dataflow, 1-bit, ternary,
   datacenter, multi-die, and co-packaged hardware design. Do not assume all pages are
   4 KiB, all GPU pages are 2 MiB, all accesses migrate whole pages, or all memory is
   coherent. Check current hardware + OS + driver + runtime + cloud SKU + firmware +
   BIOS + allocation API + mapping + region + silicon revision; mark `reported`, `estimate`,
   `unverified`; don't tune solely to physical page size because physical sizes can change;
   check virtual page size + physical page size + allocation granularity + access granularity
   + transfer granularity + cache-line granularity + migration granularity + checkpoint
   granularity + NUMA + chiplet + die + CPU + GPU + device + NIC + remote + pool.
   - **CPU base pages + large pages.** Typical **x86_64** default physical page size =
     **4 KiB**; call it base page, not universal; CPU examples `getconf PAGESIZE`,
     `getconf PAGE_SIZE`, `PAGESIZE`, `PAGE_SIZE`, `hwloc`, `numactl`, `lscpu`, `dmidecode`;
     **x86-64** 4 KiB + **2 MiB** + **1 GiB** large pages `check per CPU + OS + kernel +
     permissions + reservation + contiguity`; **hugepages**; **HugeTLB**; `hugetlbfs`;
     `mmap(MAP_HUGETLB)`; `memfd_create`; `sysctl vm.nr_hugepages`;
     `vm.nr_overcommit_hugepages`; `/sys/kernel/mm/hugepages`; `HugePages_Total`;
     `HugePages_Free`; `HugePages_Rsvd`; `HugePages_Surp`; `Hugepagesize`;
     `HugeTLB`; `libhugetlbfs`; `hugeadm`; `memkind`; `jemalloc`; `mimalloc`;
     **transparent huge pages (THP)**; `/sys/kernel/mm/transparent_hugepage`;
     `khugepaged`; `MADV_HUGEPAGE`; `MADV_NOHUGEPAGE`; `MADV_COLD`; `MADV_FREE`;
     `madvise`; `mlock`; `mremap`; `mprotect`; `msync`; `madvise(MADV_*)`;
     **Arm CPUs** support 4 KiB / 16 KiB / 32 KiB / 64 KiB or other documented physical
     pages; **ARM granules**; `tcr_el1`; `tg0`; `tg1`; **Apple Silicon**; **RISC-V**;
     **CPU huge pages**; check `CONFIG_TRANSPARENT_HUGEPAGE`, `CONFIG_HUGETLBFS`,
     `CONFIG_HUGETLB`, `CONFIG_ARCH_ENABLE_HUGEPAGE_MIGRATION`, page migration,
     `numa_balancing`, `kswapd`, `khugepaged`, `compact_memory`, `memory.reclaim`,
     `memory.high`, `memory.max`, `mlock`, `ulimit`; check **fragmentation** + **memory
     bloat** + **internal fragmentation** + **tail waste** + **memory pressure** +
     **overcommit** + **NUMA** + **first-touch** + **placement** + **reclaim**.
   - **GPU + accelerator page sizes.** **NVIDIA** GPU physical pages support multiple
     sizes but prefer **2 MiB** physical pages or larger; user shorthand **2 MB GPU
     large page** vs. **4 KiB CPU base page**; verified CUDA table says `cudaMalloc`
     **GPU page size = 2 MB**; `cudaMallocManaged` **CPU-resident = system page size**;
     `cudaMallocManaged` **GPU-resident = 2MB**; `cudaMallocHost`, `cudaHostAlloc`,
     `cudaHostRegister`, host memory pools **mapped by CPU = system page size**, **mapped
     by GPU = 2MB**; device-memory pools / `cudaMallocAsync` / `cuMemCreate` **= 2MB**
     `check current CUDA revision + hardware`; `malloc`, `mmap`, `new` host pages =
     system or huge page size; **Arm CPU + NVIDIA GPU combined page tables** check
     4 KiB / 16 KiB / 32 KiB / 64 KiB host + 2 MiB device; **Grace Hopper** /
     **Grace Blackwell** hardware-coherent CPU-GPU **ATS** + shared page table + NVLink-C2C
     check; `cudaDevAttrPageableMemoryAccess`; `cudaDevAttrPageableMemoryAccessUsesHostPageTables`;
     `cudaDevAttrConcurrentManagedAccess`; `cudaDevAttrManagedMemory`;
     `cudaDevAttrUnifiedAddressing`; `cudaDevAttrHostNativeAtomicSupported`; check
     **hardware coherence** vs. **software coherence**; **page migration** vs.
     **cache-line access**; **CUDA GPU page size** vs. **CPU huge page size**; check
     **AMD ROCm / HIP** `hipMem*`, `hipMemCreate`, `hipMemGetAllocationGranularity`,
     `hipMemAddressReserve`, `hipMemMap`, `hipMemSetAccess`, `hipMemUnmap`,
     `hipMemRelease`, `hipMemAddressFree`, **Intel Level Zero / SYCL USM**, **TPU**,
     **Trainium**, **Cerebras**, **Groq**, **Tenstorrent**, **Graphcore**, **Qualcomm**,
     **Arm Ethos-U**, **Apple**, **FPGA**, **DSP**; check accelerator + embedded page
     size + scratchpad + SRAM + DRAM + flash + on-package + off-package + NUMA + MIG +
     SR-IOV + CXL + remote + pooled + disaggregated + checkpoint + KV + model-weight +
     tensor + activation + expert + retrieval + RAG + agentic checkpoint granularity.
   - **CUDA VMM + allocation granularity.** `cuMemGetAllocationGranularity`;
     `CU_MEM_ALLOC_GRANULARITY_MINIMUM`; `CU_MEM_ALLOC_GRANULARITY_RECOMMENDED`;
     minimum vs. recommended; **2 MiB** `check`; `cuMemCreate`; `cuMemAddressReserve`;
     `cuMemMap`; `cuMemSetAccess`; `cuMemUnmap`; `cuMemRelease`; `cuMemAddressFree`;
     `cuMem*`; `cudaMemPool`; `cudaMallocAsync`; `cudaMallocFromPoolAsync`;
     `cudaMemPoolCreate`; `cudaMemPoolSetAttribute`; `cudaMemPoolGetAttribute`; check
     internal fragmentation + reuse + stream-ordered + `fork` + process + NUMA +
     GPU + host + peer + registered + pinned + unified + CXL + checkpoint; check whether
     allocator can use 4 KiB / 64 KiB / 128 KiB / 256 KiB / 2 MiB pages internally
     without exposing them in CUDA APIs.
   - **Virtual pages vs. physical pages vs. mapping.** **Virtual page**: fixed-size
     virtual memory chunk; **physical page**: MMU-supported physical chunk; **virtual
     page size**; **physical page size**; **page table entry (PTE)**; **page directory
     entry (PDE)**; **page table**; **page directory**; **page walk**; **page walk cache**;
     **TLB**; **Translation Lookaside Buffer**; **L1 TLB**; **L2 TLB**; **shared TLB**;
     **per-SM TLB**; **GPU TLB**; **CPU TLB**; **IOMMU TLB**; **SMMU**; **ATS**;
     **PASID**; **ACS**; **address translation**; **virtual address**; **physical
     address**; **device address**; **DPA**; **HPA**; **remote address**; **UVA**;
     **Unified Virtual Addressing**; **unified virtual memory**; **UVM**; **HMM**;
     **shared page table**; **separate page tables**; **system-wide page table**;
     **GPU-exclusive page table**; **page table sharing**; **page table mirroring**;
     **page table invalidation**; **translation shootdown**; **invalidation queue**;
     **mapping**; **unmapping**; **remap**; **remapping**; **alias**; **pinning**;
     **locking**; **registration**; **DMA**; **RDMA**; **zero-copy**; **copy-on-write**;
     **COW**; **fork**; **exec**; **mmap**; **munmap**; **mprotect**; **mremap**;
     **madvise**; **mlock**; **mlockall**; **migrate_pages**; **move_pages**;
     **numa_set_membind**; **mbind**; check permissions + keys + protection + revocation.
   - **TLB + address-translation tradeoffs.** Small pages reduce fragmentation but
     increase TLB misses; larger pages reduce TLB misses but increase fragmentation +
     memory bloat + internal fragmentation + transfer + migration + latency spikes;
     **TLB reach / coverage**; **TLB pressure**; **TLB miss rate**; **TLB shootdown**;
     **page divergence**; warp / wave / thread divergence; concurrent faults;
     duplicate faults; fault grouping; fault batching; fault replay; NACK; MSHR;
     **far-fault**; GPU far-faults; CPU minor / major page faults; replayable faults;
     non-replayable; serialized page table walks; stalls; per-SM stalls; shared TLB
     stalls; warp stalls; **GPU TLB misses can cost more than CPU TLB misses**; random
     access; irregular access; scattered access; sequential streaming; spatial locality;
     temporal locality; working set; memory footprint; page alignment; contiguity;
     fragmentation; huge-page pools; **page coalescing**; **page splintering**;
     **page splitting**; **page merging**; **page compaction**; **in-place selection**;
     **multi-page-size support**; check hardware + driver + OS + runtime.
   - **Page migration + page-fault handling.** Page faults; **GPU page faults**;
     **far-faults**; CPU-to-GPU; GPU-to-CPU; host-to-device; device-to-host;
     CPU-resident; GPU-resident; first-touch; hints; prefetch; evict; eviction;
     replacement; swap; oversubscription; **GPU memory oversubscription**;
     **Unified Memory**; **migrate full pages**; migration cost; transfer cost;
     latency spike; **2 MiB transfer**; **4 KiB transfer**; **64 KiB transfer**;
     **1 GiB transfer**; check actual chunk sizes on hardware + driver + access pattern;
     **migration granularity**; page vs. cache-line; **hardware-coherent** systems
     migrate or access at cache-line granularity; **software-coherent** systems use page
     migration; `cudaMemPrefetchAsync`; `cudaMemAdvise`; `cudaMemAdviseSetAccessedBy`;
     `cudaMemAdviseSetPreferredLocation`; `cudaMemAdviseSetReadMostly`;
     `cudaMemAdviseUnsetAccessedBy`; `cudaMemAdviseUnsetPreferredLocation`;
     `cudaMemAdviseUnsetReadMostly`; `cudaMemAdviseSetDemoted` `check`; `setAccessedBy`;
     `setPreferredLocation`; `setReadMostly`; `cudaMemPrefetchAsync`;
     **async prefetch**; **density prefetching**; **hardware prefetch**;
     **tree-based prefetching**; **sequential prefetching**; **random prefetching**;
     **bulk prefetch**; **prefetch hints**; **placement hints**; **memory policy**;
     **numa_balancing**; **page migration**; **page reclaim**; **page locking**;
     **pinned pages cannot migrate** `check`; **registered pages**; **DMA pinned**;
     **memory registration**; **memory revocation**; **page invalidation**;
     **cache flush**; **cache invalidate**; **dirty writeback**; **clean**; **poison**;
     **reset**; **checkpoint**; **restore**; **process restart**; **NUMA migration**;
     **CXL migration**; **memory pool rebalancing**; **memory hotplug**;
     **memory hot-remove**; check ordering + synchronization + atomicity + coherence.
   - **Fault + recovery + accuracy + reliability + security.** Page-fault handling can
     expose ordering + races + recovery + accuracy + reliability + security issues;
     check accidental reads + writes + stale caches + concurrent migration +
     checkpoint + restore + reset + Xid + poison + silent corruption + ECC + RAS +
     memory failure + secure erase + tenant isolation + confidentiality + integrity +
     key + protection + IOMMU + revocation + contamination; checkpoint granularity;
     page-level checkpoint; tensor-level checkpoint; model-weight checkpoint; KV
     checkpoint; restore accuracy; reproducibility; p50 / p95 / p99 latency spikes;
     throughput; bandwidth; energy; perf; perf/W; perf/area; perf/$;
     **memory efficiency**; **memory capacity**; **memory bandwidth**; **memory locality**;
     **cross-die**; **cross-chiplet**; **cross-NUMA**; **CPU-device**; **PCIe**;
     **NVLink**; **CXL**; **UCIe**; **NIC**; **remote**; **memory pool**;
     **cloud**; **on-prem**; **edge**; **embedded**; `hwaccel/` + `tensorverify/`.
   - **AI workload + kernel implications.** Large pages can help streaming + TLB +
     prefetch + locality + model loading + checkpoint + KV + retrieval + RAG + MoE +
     embedding + weights + activation + checkpoint restore + tensor layout; large pages
     can hurt sparse random + scattered + irregular + small transfers + tiny tensors +
     KV paging + expert + retrieval + 1-bit + ternary + quantized + edge + sparse +
     oversubscription + fragmentation + memory pressure + page-fault storms + tail
     latency; check **dense GEMM**; tensor shapes; alignment; transposition; packing;
     quantization; layout; batch; context; KV; MoE; sequence; prefill / decode;
     inference; training; checkpoint; **PagedAttention** `check`; **vAttention** `check`;
     **KV-cache paging**; KV block size vs. OS page size; KV block packing; model
     weights; experts; checkpoint; checkpoint restore; cluster scheduling; NUMA;
     chiplet; `hwaccel/docs/kernels.md`; `hwaccel/docs/drivers.md`; `hwaccel/`
     memory findings; `tensorverify/` GEMM + memory + coherence; `agentic-ecosystem/`.
   - **Sources + verification.** NVIDIA CUDA Programming Guide + PDF; CUDA Unified
     Memory; Memory Paging and Page Sizes; Choosing the Right Page Size; CPU and GPU
     Page Tables Hardware vs. Software Coherency; Unified Memory allocator table;
     `cudaMalloc`, `cudaMallocManaged`, `cudaMallocHost`, `cudaHostRegister`,
     `cudaMallocAsync`, `cuMem*`; CUDA GPUDirect RDMA notes `check historical vs.
     current`; **verified current CUDA statements**; Linux HugeTLB; Linux transparent
     huge pages; Linux NUMA; `numa(7)`; `numactl`; `hwloc`; `madvise`; `mmap`;
     hardware + OS + accelerator vendor manuals; AMD; Intel; Arm; Apple; cloud;
     MLPerf; research papers including Mosaic `check`, DUCATI `check`, vAttention
     `check`; verified measurements; don't invent.
   - **Required output.** **Page-size + address-translation + migration matrix**; per
     CPU + GPU + accelerator + memory + NIC + CXL + chiplet + die + cloud + on-prem +
     edge; base page; large page; huge page; physical + virtual + allocation + access +
     transfer + cache-line + migration granularity; page table; TLB; mapping; faults;
     prefetch; hints; migration; fragmentation; locality; NUMA; ordering; coherence;
     accuracy; reliability; security; perf + perf/W + perf/area + perf/$; mitigations;
     source + `reported` / `estimate` / `unverified`. **Example baseline, not hard-coded
     rule:** typical x86-64 CPU base page **4 KiB**, CPU huge pages **2 MiB / 1 GiB**,
     NVIDIA GPU physical pages prefer **2 MiB or larger**, verified CUDA `cudaMalloc*`
     / `cudaMallocManaged` GPU-resident page size **2 MB**; verify per system.
9. **Analyze co-packaged memory next to AI compute.** Cover:
   - **Scope.** Memory physically co-located in the same package / interposer / substrate /
     stack as AI compute, even when arithmetic remains in external tensor cores. Distinguish:
     *in-package memory*; *co-packaged memory*; *die-stacked memory*; *on-package memory*;
     *in-memory compute*; *near-memory compute*; *memory-side acceleration*; *in-package HBM*;
     *in-package DRAM*; *in-package SRAM*; *chiplet memory*; *memory chiplet*; *compute
     chiplet*; *memory + logic MCM*; *2.5D*; *3D*; *3.5D*; *HBM-on-logic*; *DRAM-on-logic*;
     *DRAM-under-logic*; *logic-under-DRAM*; *CXL-attached memory* (not necessarily
     co-packaged); *CXL memory expander*; *CXL accelerator*; *CXL.mem*; *CXL.cache*;
     *NVLink-C2C*; *UCIe memory chiplets*; *CXL + UCIe*; *chiplet + co-packaged memory*.
   - **Physical mechanisms.** Silicon interposer; organic substrate; package substrate;
     RDL; microbumps; bump pitch; C4 bumps; hybrid bonding; Cu-Cu bonding; TSVs;
     through-silicon vias; silicon vias; HBM stacks; DRAM dies; memory base die; logic base
     die; DRAM core dies; LPDDR dies; DDR dies; SRAM macros; embedded DRAM; eDRAM; MRAM;
     FeFET; ReRAM; PCM; Flash; NAND; NOR; phase-change; **memory controller placement**;
     **PHY placement**; memory PHY; SerDes replacement; short-reach die-to-die; die-to-die
     links; UCIe; NV-HBI; NVLink-C2C; Infinity Fabric; EMIB; Foveros; Foveros Direct; CoWoS;
     CoWoS-S; CoWoS-R; CoWoS-L; CoWoS-CT; CoWoS-X; TSMC SoIC; TSMC InFO; Samsung I-Cube;
     Samsung X-Cube; Intel Foveros; Intel EMIB; 3D packaging; 2.5D packaging; packaging
     keep-outs; package footprint; ball map; BGA; FCBGA; reticle; chiplet split; process
     mixing; yield; testing; burn-in; rework; repair; redundancy; ECC; spare rows / columns;
     **memory bandwidth**; **memory capacity**; **memory latency**; **access granularity**;
     **queueing**; **scheduling**; **refresh**; **power**; **thermal**; **reliability**;
     **mechanical stress**; **cooling**; **signal integrity**; **jitter**; **crosstalk**;
     **IR drop**; **DVFS**; **power delivery**; **QoS**; **security**; **isolation**;
     **memory partitioning**; **NUMA**; **memory locality**; **scheduler placement**;
     **cross-die traffic**; **die-to-die latency**; **die-to-die bandwidth**; **die stacking**;
     **vertical bandwidth**; **horizontal bandwidth**; **bandwidth density**; **capacity per
     compute die**; **memory bandwidth per compute die**; **compute-memory ratio**;
     **arithmetic intensity**; **roofline**; **memory wall**; **KV cache**; **weights**;
     **activations**; **checkpoint**; **expert cache**; **long-context**; **batching**;
     **prefill / decode**; **MoE**; **recommendation**; **training**; **inference**;
     **checkpoint restore**; check shipped vs. planned vs. `unverified`.
   - **Memory technology variants.** HBM; HBM2; HBM2E; HBM3; HBM3E; HBM4; HBM4E `reported`;
     HBM-PIM; LPDDR4; LPDDR5; LPDDR5X; LPDDR6 `reported`; DDR4; DDR5; GDDR6; GDDR6X;
     GDDR7; SRAM; SRAM accelerators; Groq LPU; Cerebras WSE; Graphcore IPU; **Cerebras**
     on-wafer SRAM; **Groq** SRAM; **d-Matrix** SRAM DIMC + LPDDR; **SK Hynix AiM** GDDR6;
     **SK Hynix AiMX**; **Samsung HBM-PIM**; **Samsung CMM-D**; **Meta MTIA** chiplets;
     **Mythic** nonvolatile analog; **IBM** PCM / ReRAM / ECRAM; **UPMEM** DRAM-PIM.
   - **Vendor / product examples.** NVIDIA Blackwell dual-die + HBM3E / HBM4 where documented;
     NVIDIA Hopper H100 / H200 HBM; NVIDIA GB200 NVL72; NVIDIA Vera Rubin; AMD MI300X
     XCD + AID + HBM3; AMD MI300A; AMD MI325X; AMD MI350X / MI355X HBM3E; AMD MI450 `reported`;
     AMD CDNA; Google Ironwood per-chiplet HBM3E; Google TPU v4 / v5p / v6e HBM; AWS
     Trainium HBM; AWS Trainium2 HBM3E; AWS Trainium3; Intel Gaudi HBM; Intel Ponte Vecchio;
     Intel Xeon + HBM `reported`; Intel CXL memory; Microsoft Maia; Microsoft CXL; Meta
     MTIA; d-Matrix Corsair; SK Hynix AiM; Samsung PIM; **SRAM + DRAM** hybrids; check
     which memories are on-package vs. in-package vs. in-memory vs. CXL-attached.
   - **Sources.** SemiAnalysis advanced packaging / chiplets / HBM / Blackwell / AMD MI300X /
     Google Ironwood / Trainium / CPO; Chips and Cheese MI300A / CDNA3 / CDNA4 / Blackwell;
     Tom's Hardware multi-chiplet + HBM + CoWoS + Foveros + EMIB; Hot Chips chiplets +
     packaging + memory + in-memory-compute slides; **SK Hynix AiMX** paper + Hot Chips;
     **Samsung HBM-PIM** ISSCC / Hot Chips + Samsung tech blog; **d-Matrix Corsair** Hot
     Chips + whitepaper + paper; **Meta MTIA** chiplets + NIC chiplets; **Google Ironwood**
     dual-chiplet + HBM; **NVIDIA** NV-HBI + CoWoS-L + HBM; **AMD** Infinity Fabric +
     XCD / AID + HBM; **Intel** Foveros + EMIB + CXL; **TSMC** CoWoS + 3DFabric; **UCIe**;
     **CXL**; **JEDEC**; vendor packaging briefs; packaging EDA; reliability papers; check
     public docs vs. vendor-shared vs. `unverified`.
10. **Analyze limited CPU-device + device-device link bandwidth + interconnect bottlenecks.**
   Cover not only accelerator compute + HBM bandwidth, but **link bandwidth between CPU
   and device**, device and device, accelerator and NIC, NIC and memory, host and storage,
   host and accelerator, package and die, chiplet and chiplet, CPU socket and memory, CPU
   socket and accelerator, and cluster node and fabric. Check whether **PCIe** or other
   interconnects are the limiting factor; separate **link bandwidth** from **memory
   bandwidth**, **compute throughput**, **latency**, **NUMA locality**, **congestion**,
   **protocol overhead**, **serialization**, **queueing**, **batching**, **packing**,
   **checkpoint**, **restore**, **KV**, **network**, **storage**, and **power**.
   - **PCIe.** PCIe Gen3 / Gen4 / Gen5 / Gen6 / Gen7; PCIe 3.0; PCIe 4.0; PCIe 5.0;
     PCIe 6.0; PCIe 7.0 `check`; PCIe x1 / x4 / x8 / x16; lane count; per-lane rate;
     per-direction vs. bidirectional total; x16 full-height; half-height; slot; M.2;
     **PCIe link speed**; **PCIe link width**; negotiated speed; negotiated width;
     maximum supported; BIOS / UEFI; driver; firmware; lane bifurcation; **PCIe root
     complex**; root port; endpoint; bridge; **PCIe switch**; retimer; redriver;
     cable; OCuLink; CEM; form factor; CPU PCIe lanes; per-CPU lanes; per-socket lanes;
     chipset lanes; accelerator count; NIC count; NVMe count; shared lanes; split lanes;
     PCIe pooling; PCIe over CXL; **PCIe scaling**; **PCIe bandwidth per device**;
     **aggregate PCIe bandwidth**; **PCIe bandwidth sharing**; check `lspci`, `ethtool`,
     `nvidia-smi`, `nvidia-smi topo -m`, `amd-smi`, `rocm-smi`, `hwloc`, `numactl`,
     `dmidecode`, `lshw`, `pcie`, `aer`, `pci`, BMC; check exact PCI-SIG spec +
     vendor guide + negotiated link + actual measured payload vs. raw line rate.
   - **Other CPU-device + package + chiplet interconnects.** **CXL**; CXL.mem; CXL.cache;
     CXL.io; CXL 1.1 / 2.0 / 3.0 / 3.1 / 4.0; CXL over PCIe; CXL switch;
     **NVLink-C2C**; NVLink-C2C cache-coherent CPU-GPU; NVLink-C2C bandwidth; NVLink;
     NVLink Fusion; NVSwitch; NVLink Switch; **AMD Infinity Fabric**; **AMD xGMI**;
     **Intel UPI**; **Intel QPI**; **Intel DMI**; **AMD HyperTransport**; **AMD KMI**;
     **CXL + UPI**; **CXL + Infinity Fabric**; **UCIe**; **UCIe-S**; **BoW**; **AIB**;
     **HBI**; **NV-HBI**; **NVLink chiplet**; **chiplet die-to-die**; **memory controller
     links**; **HBM**; **LPDDR**; **DDR**; **GDDR**; **SRAM**; **memory expansion**;
     **co-packaged memory**; **memory pool**; **memory disaggregation**; **CCIX**;
     **CAPI**; **OpenCAPI**; **PCI**; **SATA**; **NVMe**; **USB**; **Thunderbolt**;
     **Ethernet**; **InfiniBand**; **RoCE**; **Spectrum-X**; **Ultra Ethernet**; **CPO**;
     **optical**; **OCS**; **WDM**; **storage**; **SmartNIC**; **DPU**; **IPU**;
     **CPU-less**; **memory-only NUMA**; check which interconnects are hardware, package,
     board, rack, or network scope; check bandwidth + latency + ordering + coherence +
     reliability + power + cost + reach + availability + software support.
   - **Transfer types + directions.** **Host-to-device (H2D); device-to-host (D2H);**
     CPU-to-device; device-to-CPU; host-to-accelerator; accelerator-to-host; CPU reads;
     CPU writes; device reads; device writes; reads + writes; bidirectional; full-duplex;
     half-duplex; **DMA**; bus mastering; scatter-gather; iovec; burst; transfer size;
     small transfers; large transfers; message size; page size; huge pages; alignment;
     contiguous; strided; packed; compressed; quantized; serialized; tensor layout;
     transposition; packing; unpacking; CPU staging; bounce buffer; pinned memory;
     pageable memory; **zero-copy**; **registered memory**; **pinned host memory**;
     **unified memory**; **managed memory**; **memory registration**; **peer-to-peer**;
     **GPU-to-GPU**; **device-to-device**; **NIC-to-GPU**; **GPUDirect RDMA**;
     **GPUDirect P2P**; **GPUDirect Peer-to-Peer**; **GPUDirect Storage**;
     **GPUDirect Async**; `nvidia-peermem`; `nv_peer_mem`; **RDMA**; **RDMA read**;
     **RDMA write**; **RDMA atomics**; **NVSHMEM**; `rocSHMEM`; `cudaMemcpy`;
     `cudaMemcpyAsync`; `cudaMemcpyPeer`; `cudaMemcpyPeerAsync`; `cudaMallocHost`;
     `cudaHostAlloc`; `cudaHostRegister`; `cudaHostUnregister`; `cudaMallocManaged`;
     `cudaMemAdvise`; `cudaMemPrefetchAsync`; `cudaMemPool`; `cudaMallocAsync`;
     `cuMem*`; `hipMemcpy*`; `hipHostMalloc`; `hipMallocManaged`; `hipMemAdvise`;
     `hipMemPrefetchAsync`; `mmap`; `madvise`; `msync`; `mlock`; `RDMA`; `ibv_reg_mr`;
     `io_uring`; `SPDK`; `NVMe-oF`; `malloc`; check overhead + pinning + registration +
     page faults + refcounting + COW + fork + cache flush + invalidation + ordering.
   - **Bandwidth + latency + queueing + overlap.** Raw line rate; payload rate;
     effective bandwidth; per-lane; per-link; per-device; aggregate; per-CPU; per-socket;
     per-NUMA; per-chiplet; per-die; per-GPU; per-NIC; per-rack; per-host;
     **link utilization**; saturation; contention; congestion; fairness; QoS; arbitration;
     shared bus; root complex sharing; switch sharing; upstream; downstream; ingress;
     egress; backpressure; retransmission; FEC; **latency**; RTT; transfer time;
     setup; teardown; doorbell; interrupt; completion; synchronization; stream; event;
     graph; async; batching; chunking; overlap; pipelining; prefetch; prefetching;
     double buffering; CPU + accelerator overlap; communication-computation overlap;
     compute-communication overlap; check small-message vs. streaming; check latency-
     bound vs. bandwidth-bound; check p50 / p95 / p99; check steady-state vs. startup;
     check idle + active + peak + sustained; check full-duplex; check per-direction.
   - **AI workload implications.** Model loading; weights; checkpoint; checkpoint restore;
     **KV cache**; KV offload; KV transfer; KV migration; KV pooling; KV-aware routing;
     prompt processing; prefill; decode; time-to-first-token; tokens/s; output tokens;
     context length; session; agentic; retrieval; RAG; embedding; MoE dispatch / combine;
     expert parallel; tensor parallel; pipeline parallel; data parallel; sequence parallel;
     context parallel; disaggregated prefill / decode; distributed inference; distributed
     training; activation; activation checkpointing; optimizer; gradient; loss; scaling;
     quantization; FP4 / FP8 / INT4 / INT8; compression; sparsity; layout; batch; shape;
     CPU sandbox; edge; on-prem; cloud; hybrid; checkpoint restore; KV restore; session
     migration; check whether PCIe / other links, not HBM / tensor cores / NIC, limit
     real workloads; check **CPU-side inference** when accelerator can't keep up; check
     **small accelerator**; **embedded**; **sensor**; **camera**; **audio**; **video**;
     **real-time**; check perf; perf/W; perf/area `embedded`; perf/$; perf/rack;
     perf/token; perf/inference; perf/W; accuracy; reliability; TCO.
   - **Software + hardware mitigations.** Reduce transferred bytes; quantization;
     compression; packing; sparse; layout; transposition offload; `memcpy`; async DMA;
     pinned + registered memory; zero-copy; peer-to-peer; GPUDirect; NIC-direct;
     storage-direct; avoid CPU staging; avoid double copy; reuse; cache; KV reuse;
     prefetch; overlap; batch; chunk; pipeline; scheduling; NUMA pinning; CPU affinity;
     `numactl`; `hwloc`; `cpuset`; `iommu`; `PCIe` lane allocation; root complex
     placement; NIC + accelerator affinity; NUMA placement; chiplet placement; memory
     placement; `nvidia-smi topo -m`; `amd-smi`; `rocm-smi`; `hwloc`; `numactl`;
     place accelerator + NIC + CPU + memory on same NUMA; check PCIe switch + retimer;
     check PCIe speed + width; check BIOS; check cloud SKU; check PCIe gen + lane count;
     check CPU + GPU + NIC count; check PCIe switch oversubscription; choose faster
     interconnect; NVLink; NVLink-C2C; Infinity Fabric; CXL; UCIe; CPO; optical;
     co-packaged; memory-side; disaggregated; hardware accelerator; FPGA; DSP; edge;
     check `hwaccel/` memory + communication + topology + driver + dispatch +
     NCCL + RCCL + GPUDirect + NVSHMEM + DeepEP + DeepGEMM + oneCCL + HCCL + RDMA
     findings + `agentic-ecosystem/` NIC + memory + rack + KV + disaggregation choices.
   - **Sources + verification.** PCI-SIG PCIe specifications; PCIe 3.0 / 4.0 / 5.0 /
     6.0 / 7.0; PCIe base; PCIe CEM; PCIe switch; OCuLink; CXL; UCIe; NVLink;
     NVLink-C2C; NVLink Fusion; AMD Infinity Fabric; Intel UPI; Intel DMI; HyperTransport;
     CPU vendor platform + NUMA guides; accelerator hardware manuals; NIC programming
     guides; cloud VM SKU + PCIe docs; vendor topology + tuning guides; CUDA; ROCm;
     Neuron; NKI; NCCL; verified measurements; litmus + throughput tests; don't invent
     numbers; tag `reported`, `estimate`, `unverified`.
   - **Required output.** **CPU-device + device-device interconnect matrix**; **PCIe
     bandwidth budget**; per-link + aggregate + shared + per-device; H2D + D2H; P2P;
     NIC-GPU; NIC-memory; CPU-memory; package + chiplet; CXL + NVLink + PCIe + UCIe;
     scale-up + scale-out; bandwidth + latency + ordering + coherence + reliability;
     mitigations; software implications; perf + perf/W + perf/area + perf/$ + TCO;
     datacenter + on-prem + edge; source + `unverified`.
11. **Analyze CXL memory extension, memory pools, and memory disaggregation.** Cover:
   - **CXL fundamentals.** Compute Express Link; PCIe-derived; coherent; cache-coherent;
     CXL.io; CXL.cache; CXL.mem; CXL Type 1; CXL Type 2; CXL Type 3; CXL accelerator;
     CXL memory device; CXL memory expander; CXL memory controller; CXL PHY; CXL root
     complex; CXL switch; CXL fabric; CXL port; CXL link; CXL retimer; CXL protocol;
     CXL 1.1; CXL 2.0; CXL 3.0; CXL 3.1; CXL 3.2 `reported`; CXL 4.0; current verified
     evaluation copy vs. membership / release status; check hardware + software revision;
     check CXL-attached vs. co-packaged vs. in-package vs. in-memory; check NVLink-C2C;
     check UCIe; check PCIe-only attached memory.
   - **Memory extension.** Host DRAM expansion; memory expansion; capacity expansion;
     larger memory footprint; **CXL.mem memory extender**; **CXL DRAM expander**; **CXL
     DRAM module**; **CXL DDR**; **CXL LPDDR**; **CXL HBM**; **CXL GDDR**; **CXL flash**
     `reported`; **memory-side cache**; **CXL.cache**; **CXL shared cache**; local DRAM +
     CXL DRAM; local + remote memory; hybrid memory; memory tiering; hot / warm / cold;
     hot-page promotion; cold-page demotion; page migration; page reclaim; page placement;
     transparent memory; transparent page placement; explicit placement; memory interleave;
     first-touch; local; preferred; bind; interleave; weighted interleave; NUMA node;
     CPU-less NUMA; memory-only NUMA; NUMA distance; latency; bandwidth; capacity; cost;
     DDR; LPDDR; HBM; LLC; L3; SRAM; NVMe; storage; **memory bandwidth expansion** vs.
     **memory capacity expansion**; check whether CXL adds bandwidth or only capacity for
     target workload; check latency; check burstiness; check small vs. large accesses;
     check locality; check contiguous vs. random; check read / write; check refresh;
     check retention; check ECC; check RAS; check QoS; check reliability; check power;
     check temperature; check hot-plug; check RAS; check firmware; check device training.
   - **Memory pools.** Pooled memory; shared memory pool; memory pooling; disaggregated
     memory; memory disaggregation; memory disaggregation server; memory server; memory
     appliance; memory blade; memory chiplet `distinguish`; memory pool vs. co-packaged
     memory; memory pool vs. in-memory compute; **rack-scale pool**; **cluster-scale pool**;
     **cloud memory pool**; **multi-host shared memory**; **multi-tenant shared memory**;
     **memory sharing**; **memory borrowing**; **memory donation**; **dynamic provisioning**;
     **elastic memory**; **memory oversubscription**; **memory rightsizing**; **memory
     fairness**; **QoS**; **isolation**; **security**; **encryption**; **integrity**;
     **memory protection**; **namespace**; **partitioning**; **leasing**; **migration**;
     **checkpoint pool**; **KV-cache pool**; **KV offload pool**; **model-weight pool**;
     **embedding pool**; **vector / retrieval pool**; **activation pool**; **expert cache
     pool**; **off-chip capacity**; **scratch**; **page cache**; **object store**; check
     which pools are hardware vs. software vs. cluster-level vs. `unverified`.
   - **CXL fabric + pooling.** Single-host; multi-host; host count; root port; switch;
     fan-out; topology; mesh; tree; full mesh; fat tree; Clos; torus; CXL switching;
     fabric manager; FM; MLD; multi-logical-device; multi-headed; multi-headed device;
     global FAM; Global Fabric Attached Memory; FAM; FPM; fabric port; upstream; downstream;
     switch hierarchy; hot-plug; discovery; enumeration; address mapping; HDM; host
     physical address; device physical address; DPA; HPA; DPA→HPA; address translation;
     interleave; routing; ordering; coherence; back-invalidation; snoop; directory;
     coherence domain; cache coherence; CXL.cache + CXL.mem interactions; Type 2 accelerator
     + memory; atomics; fences; memory ordering; NUMA; NUMA node; NUMA distance; NUMA
     policy; NUMA balancing; NUMA-aware scheduling; NUMA-aware allocation; CPU affinity;
     memory affinity; page migration; page interleave; policy; security isolation; tenant
     isolation; QoS; bandwidth shaping; latency; congestion; telemetry; health; fault
     isolation; reliability; recovery; checkpoint; check public spec + product limits.
   - **Software implications.** Refer to `hwaccel/` memory APIs + `agentic-ecosystem/`
     memory-pool + KV + CXL + unified-memory + cluster + NUMA sections. Check:
     `cudaMallocHost`, `cudaMallocManaged`, `cudaMemAdvise`, `cudaMemPrefetchAsync`,
     `cudaMemPool`, `cudaMallocAsync`, `cuMem*`, `hipMalloc`, `hipMallocManaged`,
     `hipMemAdvise`, `hipMemPool`, `mmap`, `madvise`, `malloc`, `numa_alloc_*`,
     `numa_set_membind`, `numa_set_mempolicy`, `numa_set_interleave_mask`, `numa_run_on_node`,
     `mbind`, `set_mempolicy`, `migrate_pages`, `move_pages`, `numactl`, `hwloc`, `libnuma`,
     `memkind`, `memkind_*`, `hbwmalloc`, `hbw_*`, `tbb`, `jemalloc`, `mimalloc`, `tcmalloc`,
     `DAX`, `pmem`, `pmdk`, `libpmem`, `SPDK`, `DPDK`, `RDMA`, `GPUDirect`, `GPUDirect
     Storage`, `NVMe-oF`, `CXL`, `cxl` command, `cxl list`, `cxl create-region`,
     `cxl destroy-region`, `cxl enable-region`, `cxl disable-region`, `cxl rescan`,
     `ndctl`, `daxctl`, `kmem`, `memory hotplug`, `memory hot-plug`, `memory hot-remove`,
     `memory hot-add`, `memory hot-swap`, `memory reclaim`, `kswapd`, `DAMON`, `MGLRU`,
     `Multi-Gen LRU`, `KSM`, `THP`, `hugepages`, `1G`, `2M`, `hugetlbfs`, `transparent
     huge pages`, `khugepaged`, `page coloring`, `NUMA balancing`, `sched_numa_balancing`,
     `vm.zone_reclaim_mode`, `vm.min_free_kbytes`, `vm.dirty_*`, `iommu`, `SR-IOV`,
     `IOMMUFD`, `VFIO`, `SWIOTLB`, `container`, `cgroup`, `cpuset`, `Kubernetes`,
     `memory QoS`, `memory.max`, `memory.high`, `memory.low`, `memory.min`, `hugetlb`,
     `mempolicy`, `MemoryPolicy`, `VMA`, `mmap`, `mlock`, `mlockall`, `msync`, `fsync`;
     check which mechanisms are Linux + hardware + vendor + cloud + framework + scheduler;
     check which claims are documented vs. `unverified`.
   - **AI workloads + deployments.** Long-context KV cache; KV cache overflow; KV cache
     offload; KV cache pooling; KV cache migration; KV-aware routing; prefill / decode
     memory pressure; disaggregated prefill / decode; model-weight offload; model sharding;
     MoE expert memory; embedding tables; retrieval; vector search; checkpoint; checkpoint
     restore; optimizer states; activations; host offload; memory bandwidth; memory
     capacity; tail latency; agentic session pools; sandbox memory; multi-tenant memory;
     memory-safe isolation; cloud memory; on-prem; edge; hybrid; CPU + GPU; accelerator +
     memory; NIC + memory; chiplet + HBM + CXL; rack; cluster; disaggregated; check
     `agentic-ecosystem/` Ch 12 + Ch 4 + Ch 11 + Ch 15 + Ch 20 + KV + memory-pool +
     disaggregated serving sections.
   - **Cloud provider adoption + roadmap.** Check AWS, Azure, Google Cloud, Oracle,
     IBM, others; CXL memory; CXL pooling; memory expander; memory disaggregation;
     pooled memory; cloud memory; hybrid memory; CXL + HBM; CXL + DDR; CXL + NUMA; CXL +
     SmartNIC / DPU; CXL + UCIe; cloud customer availability; region; instance; VM;
     appliance; reservation; pricing; SLA; security; compliance; shipping vs. preview vs.
     planned vs. `unverified`; actual adoption issues + named customer reports where public;
     refer to **Major cloud provider adoption + roadmap** + **Adoption issue log**.
   - **Verified source starting points.** CXL Consortium <https://computeexpresslink.org/>;
     CXL specification <https://computeexpresslink.org/cxl-specification/>;
     **QEMU CXL emulation** <https://www.qemu.org/docs/master/system/devices/cxl.html>
     (QEMU master device docs; CXL 2.0+ host bridges/root ports/switches/Type 3 memory
     devices, CFMW/HDM-decoder interleaving, x86/aarch64 command-line topologies; scope is
     single-host functional emulation — electrical/protocol detail, fabric management, and
     cache-coherency protocols are explicitly out of scope, so it is a testbed reference,
     not evidence for real-hardware coherence claims);
     CXL 3.1 evaluation copy
     <https://computeexpresslink.org/wp-content/uploads/2024/02/CXL-3.1-Specification.pdf>;
     CXL 4.0 evaluation copy
     <https://computeexpresslink.org/wp-content/uploads/2026/02/CXL-Specification_rev4p0_ver1p0_2026February26_clean_evalcopy_v2.pdf>;
     Linux NUMA `numa(7)`; NUMA Memory Policy; `numactl`; `hwloc`; Linux CXL docs;
     `cxl(8)`; `ndctl`; `daxctl`; `memkind`; `DAX`; Samsung CMM-D; Samsung HBM-PNM;
     Samsung CXL memory; Micron CXL; SK Hynix CXL; JEDEC; PCIe; UCIe; vendor CXL
     memory-expander docs; check what is publicly released.
12. **Analyze NICs and network fabrics.** Cover:
   - NIC classes: standard NIC; SmartNIC; DPU; IPU; infrastructure processing unit; AI NIC;
     SuperNIC; in-network computing; NIC chiplet; NIC built into accelerator; scale-up NIC;
     scale-out NIC; front-end NIC; backend GPU NIC; storage NIC; management NIC; multi-rail;
     multi-plane; rail-optimized; NIC-per-GPU; NIC-per-die; NIC sharing; SR-IOV; VF / PF;
     PCIe; CXL; NVLink; NVLink-C2C; NVLink Fusion; NVLink Switch; NVSwitch; UCIe; optical
     I/O; co-packaged optics (CPO); optical circuit switches; electrical vs. optical; SerDes;
     retimers; transceivers; cables; switches; routers; gateways.
   - transports & APIs: RDMA; verbs; libibverbs; `rdma-core`; InfiniBand; RoCEv2; iWARP;
     NVMe-oF; libfabric / OFI; UCX; NCCL; RCCL; oneCCL; HCCL; MPI; NVSHMEM; rocSHMEM;
     NVSHMEM device APIs; GPUDirect RDMA; GPUDirect Storage; GPUDirect Peer-to-Peer;
     GDRCopy; GPUDirect Async; DOCA; DOCA GPUNetIO; DOCA GPU remote offload; DOCA Comch;
     DOCA Flow; DOCA SHA / compression / crypto / regex offload where documented; SHARP;
     NVLS; NVLink SHARP; in-network all-reduce; reduce-scatter; all-gather; broadcast;
     multicast; atomics; tag matching; rendezvous; eager; zero-copy; kernel bypass; OS
     bypass; user-space networking; DPDK; XDP; eBPF; RSS; LRO / GRO; TSO; checksum offload;
     congestion control; PFC; ECN; DCQCN; adaptive routing; packet spraying; ordering;
     reliability; retransmission; SRD (AWS Scalable Reliable Datagram); Ultra Ethernet;
     UEC; Spectrum-X; RoCE congestion; RDMA lossless Ethernet; VLAN; PFC / ECN; QoS;
     telemetry; PMU; profiling.
   - products / sources: NVIDIA ConnectX-7; ConnectX-8 SuperNIC; ConnectX-8 user manual;
     BlueField; BlueField-3; BlueField-4; NVIDIA Spectrum-X; Spectrum-X switching; Quantum
     InfiniBand; NVLink Switch; GB200 NVL72 networking; AMD Pensando Pollara 400 AI NIC;
     Pensando Pollara complete guide; UG1801 operations guide; AMD AI NIC personas; Intel
     Mount Morgan IPU; Intel E810; Intel IPU; Broadcom Tomahawk Ultra; Broadcom NetXtreme;
     Marvell; Fungible; Pensando; Enfabrica; ACF-S; Lightmatter; Celestial AI; Ayar Labs;
     d-Matrix; Huawei UB-Mesh; Tesla TTPoE; AWS EFA; AWS EFA + SRD; AWS ENA; Azure; Google
     ICI / DCN; CPO; Hot Chips Networking Processors; Hot Chips 2024 ACF-S; Hot Chips 2024
     4 Tbit/s optical compute interconnect chiplet; Hot Chips 2025 ConnectX-8; Hot Chips
     2025 Pollara; Hot Chips 2025 Tomahawk Ultra; Hot Chips 2025 Marvell “Memory: (Almost)
     the Only Thing That Matters”; MTIA 300 built-in NIC chiplets; SemiAnalysis AI
     networking; Chips and Cheese; Tom's Hardware; agentic-ecosystem NIC recommendations.
   - hardware mechanisms: descriptor rings; queues; completion queues; doorbells; memory
     registration; pinned buffers; scatter-gather; iovec; header / payload split; inline
     data; remote memory keys; protection domains; queue pairs; send / receive; read / write;
     atomics; CQE; WQE; MTU; PFC; RDMA read / write; SEND / RECV; memory windows; on-chip
     buffers; packet buffers; shallow buffers; cell buffers; shared memory pools; egress /
     ingress; backpressure; credit schemes; adaptive retransmission; ordering; flow control;
     congestion; latency; bandwidth; packets per second; message rate; small-message
     overhead; tail latency; in-cast; out-cast; many-to-one; all-to-all; MoE dispatch /
     combine; expert parallel; tensor parallel; pipeline parallel; data parallel; KV transfer;
     KV-aware routing; prefill / decode disaggregation; session fan-out; sandbox networking;
     front-end traffic; east-west vs. north-south; scale-up vs. scale-out; topology;
     full mesh; fat tree; Clos; dragonfly; torus; 3D torus; mesh; ring; NVSwitch all-to-all;
     optical reconfiguration; rail locality; locality-aware scheduling; QoS; telemetry;
     reliability; packet loss; retransmission; deterministic latency.
13. **Analyze optical interconnects.** Cover electrical vs. optical and which links actually
   become optical; separate **optical I/O**, **optical SerDes replacement**, **optical
   transceivers**, **optical retimers**, **silicon photonics**, **co-packaged optics (CPO)**,
   **on-package optics**, **in-package optics**, **in-die optics**, **3D photonic
   interposers**, **optical chiplets**, **optical retimer chiplets**, **optical switching**,
   **optical circuit switches (OCS)**, **reconfigurable optical fabrics**, **wavelength-
   division multiplexing (WDM / DWDM / CWDM)**, **wavelength routing**, **optical transport**,
   **optical switching vs. electrical switching**, **optical in-network computing**, **PAM4 vs.
   optical modulation**, **AOC**, **DAC**, **optical backplane**, **fiber**, **multimode**,
   **single-mode**, **MPO**, **QSFP**, **OSFP**, **COBO**, **ELSFP**, **pluggable
   transceivers**, and **electrical shuffle**. Do not assume optical interconnects imply
   optical tensor compute.
   - **Link scope.** Intra-die; die-to-die; chiplet-to-chiplet; chip-to-chip; CPU-GPU;
     GPU-GPU; accelerator-accelerator; NPU-memory; accelerator + HBM; NIC-accelerator;
     NIC-switch; switch-switch; ToR; leaf-spine; spine; pod; rack-scale; scale-up; scale-out;
     front-end; backend; KV transfer; MoE dispatch / combine; all-to-all; collectives;
     checkpoint; storage; management; **UCIe + optical I/O**; **NVLink + CPO**; **InfiniBand
     + CPO**; **Ethernet + CPO**; **Spectrum-X**; **Ultra Ethernet**; **UB-Mesh**; check
     which physical layer changes while transport / RDMA / NCCL protocols remain unchanged.
   - **Hardware mechanisms.** Lasers; laser source; external laser; integrated laser; comb;
     optical amplifier; modulator; Mach-Zehnder modulator; ring modulator; ring resonator;
     electro-absorption modulator; silicon photonic modulator; phase shifter; photodetector;
     receiver; TIA; transimpedance amplifier; equalizer; FEC; clock recovery; CDR; serializer;
     deserializer; SerDes; redriver; retimer; optical coupler; grating coupler; edge coupler;
     fiber attach; waveguide; mux / demux; splitter; combiner; circulator; isolator; filter;
     polarization; mode; alignment; insertion loss; return loss; extinction ratio; OSNR;
     eye diagram; BER; FEC overhead; lane count; per-lane bandwidth; wavelengths per lane;
     lanes per link; bandwidth per fiber; bandwidth per cable; bandwidth per chiplet; power
     per bit; energy per bit; pJ/bit; reach; loss budget; latency; jitter; skew; phase;
     temperature control; thermal tuning; wavelength stability; packaging; test; reliability;
     redundancy; **physical-layer transparency**; protocol compatibility; congestion;
     ordering; reliability; retransmission; QoS; telemetry; monitoring; calibration.
   - **System trade-offs.** Bandwidth; latency; reach; energy/bit; power; area; cost;
     thermal; packaging complexity; reliability; cable count; connector density; fiber
     count; rack density; airflow; cooling; vendor lock-in; component availability; test;
     yield; scale; aggregate vs. per-link bandwidth; per-GPU vs. per-rack bandwidth; message
     size; small-message overhead; topology; oversubscription; utilization; effective
     payload vs. raw line rate; FEC; header / payload; accuracy not relevant unless optical
     compute; check whether CPO saves power by removing electrical SerDes or shifts power
     into lasers / DSP / switching; check whether optical switching removes electrical
     switch power or adds control latency; check whether in-package optics helps pin /
     bandwidth / reach / power constraints.
   - **Vendor / product / source examples.** NVIDIA **CPO**; NVIDIA co-packaged silicon
     photonics switches; NVIDIA optical I/O; **NVLink + CPO**; **ConnectX + CPO**;
     **InfiniBand + CPO**; **Spectrum-X + CPO**; Broadcom **Tomahawk Ultra** electrical
     baseline + optical attach check; Broadcom optical; Broadcom Photonics; **Marvell**
     optical; **Cisco** optical; **Arista** optical; **Corning**; **Coherent**; **Lumentum**;
     **Macom**; **Ayar Labs** TeraPHY / Optical I/O retimer chiplet; **Lightmatter**
     Passage M1000 3D photonic interposer; Lightmatter Envise / Passage; Lightmatter
     photonic AI; **Celestial AI** Photonic Fabric Module; Celestial AI optical memory /
     compute fabric; **Intel** 4 Tbit/s optical compute interconnect chiplet; Intel optical
     I/O; **Broadcom** AI compute ASIC with optical attach; **Enfabrica** ACF-S + optical
     attach check; **d-Matrix** DMX Link electrical baseline vs. optical variants `reported`;
     **Huawei UB-Mesh** electrical baseline vs. optical `reported`; **Google TPU v4**
     optical circuit switches; Google Ironwood OCS; **SemiAnalysis** CPO / optical scaling;
     **Chips and Cheese**; **Tom's Hardware**; **Hot Chips** optical track.
   - **Verified Hot Chips starting points.** Hot Chips 2024 Broadcom “An AI Compute ASIC
     with Optical Attach to Enable Next Generation Scale-up Architectures” —
     <https://www.hc2024.hotchips.org/assets/program/conference/day1/61_HC2024.Broadcom.ManishMehta.v2-NO-VIDEO.pdf>;
     Hot Chips 2024 Intel “4 Tbit/s Optical Compute Interconnect Chiplet for XPU-to-XPU
     Connectivity” —
     <https://hc2024.hotchips.org/assets/program/conference/day2/62_HC2024.Intel.Fathololoumi.Final.pdf>;
     Hot Chips 2025 Celestial AI “Photonic Fabric Module (PF Module)” —
     <https://hc2025.hotchips.org/assets/program/conference/day2/76-Hotchips_25_Celestial_AI_v4.pdf>;
     Hot Chips 2025 Ayar Labs “A UCIe Optical I/O Retimer Chiplet for AI Scale-up Fabrics”
     — <https://hc2025.hotchips.org/assets/program/conference/day2/83_Ayar_Labs_Stojanovic_final.pdf>;
     Hot Chips 2025 Lightmatter “Passage M1000: 3D photonic interposer for AI” —
     <https://hc2025.hotchips.org/assets/program/conference/day2/57-lightmatter_hotchips_2025_final.pdf>;
     Hot Chips 2025 NVIDIA “Co-Packaged Silicon Photonics Switches for Gigawatt AI
     Factories” — <https://hc2025.hotchips.org/assets/program/conference/day2/HC25_NVIDIA_Shainer_v4.pdf>;
     Hot Chips 2025 Optical full session; Hot Chips 2024 Networking Processors.
   - **Source / manual status.** Find vendor hardware datasheets, optical transceiver
     manuals, CPO / DSP docs, optical module programming or control guides, register maps
     where public, SDKs, firmware notes, link-training docs, FEC / tuning guides, reliability
     reports, compliance test guides, power / thermal notes, app notes, and errata; if only
     Hot Chips slides, press releases, or SemiAnalysis / Tom's Hardware / Chips and Cheese
     analysis exist, label `reported`, `estimate`, or `unverified`, not vendor-normative
     specification. Check `agentic-ecosystem/` Ch 11 Optical Interconnects and Ch 13
     network flows for deployment context.
14. **Analyze NUMA.** Cover:
   - NUMA basics: NUMA nodes; sockets; dies; chiplets; memory controllers; local vs. remote
     memory; memory affinity; CPU affinity; NUMA domains; NUMA distance / latency matrix;
     NUMA balancing; page placement; page migration; first-touch; explicit binding; interleave;
     preferred; local; bind; replicate; huge pages; memory policies; cpusets; cgroups;
     containers; VMs; SR-IOV; IOMMU; PCIe root complexes; NUMA-aware PCIe; NUMA-aware NICs;
     NUMA-aware GPUs; GPU NUMA; GPU memory as NUMA; CPU-less NUMA; memory-only NUMA; CXL
     NUMA; HBM NUMA; MCDRAM; cluster-on-die; sub-NUMA clustering; NPS; SNC; SNC3; SNC4;
     UMA mode; NUMA emulation; AMD `NPS1` / `NPS4`; Intel `SNC`; cache partitioning; L3
     slices; CHA; CCX; CCD; XCD; AID; MI300A chiplets; MI300X chiplets; Blackwell dual-die;
     Ironwood dual-chiplet; TPU NUMA; TPU v6e NUMA; AWS Trainium NUMA; Apple unified memory;
     NVLink-C2C; NVLink-C2C cache-coherent CPU-GPU; CXL.cache; CXL.mem; CXL fabric.
   - sources: Linux `numa(7)`; NUMA Memory Policy; `numactl(8)`; `hwloc`; libnuma;
     `numastat`; `numactl -H`; `hwloc-ls`; `hwloc-info`; `lstopo`; `lscpu`; `dmidecode`;
     `/sys/devices/system/node`; `/proc/zoneinfo`; `/proc/meminfo`; `numa_balancing`;
     `nvidia-smi topo`; `rocm-smi` / `amd-smi`; `hwloc` GPU NUMA; Chips and Cheese NUMA
     articles; Chips and Cheese Intel Xeon 6 memory; Chips and Cheese AMD Turin UMA; Chips
     and Cheese MI300A; Chips and Cheese core-to-core latency; SemiAnalysis; Tom's Hardware;
     agentic-ecosystem memory / CPU picks; NUMA-aware runtime docs.
15. **Analyze MIG + partitioning schemes + migration.** Cover hardware partitioning,
    logical multi-tenancy, memory sharing, disaggregation, and **migration** as distinct
    mechanisms; check which can be changed dynamically, which require quiescing workloads,
    which require driver / firmware reload or reboot, which preserve isolation, which
    preserve accuracy, which preserve topology, and which are software-only:
    - **NVIDIA Multi-Instance GPU (MIG).** NVIDIA Ampere-and-later supported GPUs; Hopper;
      Blackwell; Rubin where documented; H100; H200; GB200; B200; A100; RTX PRO; check
      exact supported GPUs + profile tables per GPU + floorsweep + silicon revision +
      driver + firmware + OS + cloud SKU + region. MIG partitions a physical GPU into up
      to seven (or documented per-product count) **fully isolated** GPU instances; each
      instance receives dedicated **compute cores / SMs**, **memory**, **L2 cache share**,
      **memory bandwidth QoS**, **copy engines**, **media engines**, **NVDEC / NVJPEG /
      OFA** where documented, cache partitioning, fault isolation, secure tenant isolation,
      guaranteed QoS; check exactly which resources are hardware-isolated vs. shared vs.
      checked; check **MIG profile**; profile grammar `Xg.Ygb`, `Xg.Ygb+me`, `Xg.Ygb+gfx`
      where documented; `X` = compute slices, `Y` = memory size in GB; **Xg.Ygb+me** media
      extensions; `+gfx` graphics; profile IDs; placements; allowed combinations; profile
      compatibility; memory slice size; compute slice size; GPU instance; compute instance;
      MIG device; full GPU; `nvidia-smi -mig 1`; `nvidia-smi -mig 0`; `nvidia-smi -L`;
      `nvidia-smi mig -lgip`; `nvidia-smi mig -lcip`; `nvidia-smi mig -lgi`;
      `nvidia-smi mig -lci`; `nvidia-smi mig -cgi`; `nvidia-smi mig -cci`;
      `nvidia-smi mig -cgi -C`; `nvidia-smi mig -dci`; `nvidia-smi mig -dgi`;
      `nvidia-smi mig -dgi -C`; verify exact CLI syntax + version; **NVML** APIs;
      `nvmlDeviceGetGpuInstanceProfileInfo`; `nvmlDeviceCreateGpuInstance`;
      `nvmlDeviceCreateGpuInstanceWithPlacement`; `nvmlComputeInstance*`;
      **mig-parted**; `nvidia-mig-parted`; `nvidia-smi`; GPU Operator MIG Manager;
      check current vendor docs.
    - **Verified NVIDIA H100 80GB examples `reported`.** MIG `1g.10gb`; `1g.10gb+me`;
      `1g.20gb`; `2g.20gb`; `3g.40gb`; `4g.40gb`; `7g.80gb`. `1g.10gb` uses 1/8 memory +
      1/7 SMs with 7 instances; `1g.20gb` uses 1/4 memory + 1/7 SMs with 4; `2g.20gb`
      uses 2/8 memory + 2/7 SMs with 3; `3g.40gb` uses 4/8 memory + 3/7 SMs with 2;
      `4g.40gb` uses 4/8 memory + 4/7 SMs with 1; `7g.80gb` uses full GPU + full SMs with
      1; `1g.10gb+me` adds media extension for a single `1g` profile. H100 94GB / 96GB /
      H200 / GB200 / Blackwell profiles differ; do not reuse H100 numbers.
    - **Partitioning goals + tradeoffs.** Multi-tenant; dev / test; small inference;
      concurrent jobs; guaranteed QoS; fault isolation; security; fair sharing; rightsizing;
      maximize utilization; run mixed workloads; day inference + night training `reported`;
      reconfigure profiles as demand shifts; check reconfiguration downtime; check whether
      models fit per slice; check memory per instance; check compute per instance; check
      memory-bandwidth sharing; check L2 cache; check noise from co-tenants; check tail
      latency; check strict latency vs. throughput; check accuracy unaffected; check
      numerical reproducibility; check NUMA; check topology; check locality; check NIC
      affinity; check NVLink / P2P / NCCL; check checkpoint / restore; check cluster
      scheduling; check idle + active + peak power; check perf; check **perf/W**; check
      **perf/area** for embedded analogy; check **perf/$**; check TCO; check whether small
      slices pay full-GPU idle + packaging + memory + networking + cloud costs.
    - **What MIG does *not* give.** Not arbitrary slicing; not fractional memory + compute
      independently unless profile supports it; not full memory per instance; not full
      cross-GPU tensor parallel; not MPS; not time-slicing; not GPU sharing by itself;
      not necessarily P2P between MIG instances; not NCCL support in MIG `reported`; not
      P2P across GPUs; not independent power caps per MIG instance; not independent HBM
      stack partition beyond profile; not dynamic per-workload arbitrary profiles; not
      container-level memory limits; not CPU partitioning; not NUMA partitioning; not
      multi-node partitioning; not physical chiplet split; check driver `reported`.
    - **Kubernetes + cloud scheduling.** NVIDIA GPU Operator; NVIDIA Kubernetes Device
      Plugin; NVIDIA DRA driver; **MIG strategy `none`, `single`, `mixed`**; `single`:
      all MIG instances advertised as `nvidia.com/gpu`, all GPUs on node need same
      profile; `mixed`: profile-specific `nvidia.com/mig-<profile>`, e.g.
      `nvidia.com/mig-1g.10gb`, `nvidia.com/mig-3g.40gb`, `nvidia.com/mig-1g.5gb`;
      `nvidia.com/mig-*`; `nvidia.com/gpu`; pod resource requests match strategy; Pending
      pods; `kubectl describe node`; node labels `nvidia.com/mig.config`,
      `nvidia.com/mig.config.state`, `nvidia.com/mig.strategy`, `nvidia.com/mig.capable`;
      `nvidia.com/mig-*.count`; `all-disabled`, `all-enabled`, `all-balanced`,
      `all-1g.10gb`, `2x2g.10gb-3x1g.5gb`, `five-1g-one-2g`, custom `mig-parted`;
      profile layout per node; per-GPU `device-filter`; generated `mig-parted`;
      `nvidia.com/gpu.replicas`, `nvidia.com/gpu.sharing-strategy`; **MIG Manager**;
      drain + cordon; terminate GPU pods; stop workloads; reboot where cloud requires
      (`WITH_REBOOT`); `migManager.env`; **DRA** attributes; `ResourceClaim`;
      `ResourceClaimTemplate`; check current Kubernetes version + device plugin + GPU
      Operator + cloud provider. Check AWS EKS, Azure AKS, Google Cloud GKE, Oracle OKE,
      on-prem Kubernetes, Slurm, Ray, KubeRay, Volcano, Kueue, Run.ai, NVIDIA Run:ai,
      KAI Scheduler, cluster scheduler placement + topology-aware scheduling.
    - **Sharing schemes that are not MIG.** Time-slicing; NVIDIA MPS; CUDA MPS; vGPU;
      SR-IOV; VFIO; passthrough; VM sharing; Kubernetes sharing; DRA; GPU sharing;
      operator `renameByDefault`, `.shared`, `sharing.timeSlicing`, `replicas`; check
      whether sharing preserves memory / fault / performance / tenant isolation; check
      whether time-slicing can layer on MIG; check whether MPS can layer on MIG; check
      whether time-slicing + MPS mutually exclusive; check per-node vs. per-GPU; check
      **cloud provider** support; don't label non-MIG sharing as hardware partitioning.
    - **AMD Instinct GPU partitioning.** AMD CDNA3-and-later supported Instinct GPUs;
      MI300X; MI325X; MI300A; MI350X; MI355X; check firmware + driver + ROCm + reboot;
      **accelerator partitioning** vs. **memory partitioning** independent dimensions;
      **XCC** / **XCD**; **XCP**; **AID**; CU; XCD count; logical GPU count;
      **Accelerator partition modes** `SPX`, `DPX`, `TPX`, `QPX`, `CPX`; `SPX` single
      GPU all XCCs; `DPX` two logical GPUs; `TPX` three; `QPX` four; `CPX` each XCC own
      logical GPU; valid only if XCC count divides partition count; model-specific support;
      `MI300X` 8 XCCs / XCDs; `MI300A` 6; `MI325X`; `MI350X`; `MI355X`; **Memory
      partitioning `NPS`** = NUMA nodes per socket; `NPS1`, `NPS2`, `NPS4`, `NPS8`;
      `NPS1` unified memory; `NPS2`; `NPS4`; `NPS8` defined API not necessarily supported;
      check per-model `MEMORY_PARTITION_CAPS`; `amd-smi partition --accelerator`;
      `amd-smi list -e`; `amd-smi set --gpu all --compute-partition CPX`;
      `amd-smi set --memory-partition NPS4`; `amd-smi reset -r`; **driver reload required**
      for NPS changes in some versions; workloads must stop; check `amdgpu`; `rocm-smi`;
      `amd-smi`; `ROCm`; verify exact commands + current docs.
    - **Verified AMD MI300X examples `reported`.** `SPX + NPS1`, `DPX + NPS1`,
      `DPX + NPS2`, `QPX + NPS4`, `CPX + NPS1`, `CPX + NPS4`; not every combination;
      **MI300X verified table:** SPX NPS1; DPX NPS1/NPS2; QPX NPS1/NPS4; CPX NPS1/NPS4;
      CPX + NPS4 creates per-XCD logical GPUs with local memory; CPX mode `1 XCD per
      logical GPU`; NPS4 `4 memory partitions`; check **CPX + NPS4** suits bandwidth-
      bound workloads; `NPS1` interleaves all HBM; `NPS4` locality reduces cross-AID
      traffic; `SPX` round-robin across XCDs; `CPX` explicit workgroup placement;
      **MALL**; local vs. remote HBM; memory + compute tradeoffs; check NPS4 details
      against current AMD docs.
    - **Intel + other partitioning.** Intel Xeon **SNC** / `SNC2` / `SNC3` / `SNC4`;
      cluster-on-die; NUMA; memory interleave; L3 slicing; CHA; **Intel Xe GPU**; SR-IOV;
      VF / PF; compute slices; **CXL**; `LNC` `reported` on Trainium logical NeuronCore;
      `LNC=1`, `LNC=2`, `LNC=4` `unverified` exact values; **AWS Trainium** logical core
      configuration; **Google TPU** slices; TPU topology; pod slices; chiplet partition;
      TPU7x dual-chiplet; **Cerebras**; **SambaNova**; **Tenstorrent**; **FPGA**;
      partial reconfiguration; bitstream; region; **CPU**; container CPU; cpuset; cgroup;
      hugepages; `numactl`; `hwloc`; `numa`; check vendor.
    - **Physical chiplet + logical partitioning.** Don't confuse physical **multi-die**
      packaging with logical **MIG** / `SPX` / `CPX` / `NPS` partitioning; physical XCD /
      AID / NV-HBI / NVLink / UCIe / HBM stacks vs. logical compute + memory partitions;
      cross-die latency; cross-die bandwidth; die-local memory; NUMA; coherence; cache
      locality; scheduler placement; `CPX` scheduling control vs. `SPX` round-robin;
      check `CPX + NPS4` + `SPX + NPS1` + `DPX + NPS2` + `QPX + NPS4`; check whether
      partition boundaries align with physical die + memory boundaries; check full-system
      vs. per-partition perf; check NIC + CPU + HBM topology per logical GPU.
    - **Migration.** **Memory migration**; `migrate_pages`; `move_pages`; NUMA page
      migration; `numa_balancing`; CXL page migration; **checkpoint**; checkpoint restore;
      **model / KV / activation / checkpoint / weight migration**; **CXL.mem**; **CXL
      fabric**; **CXL Type 3**; memory pool migration; pool rebalancing; **GPU memory**
      migration; `cudaMemPrefetchAsync`; `cudaMemAdvise`; `hipMemAdvise`; peer-to-peer;
      remote memory; `mmap`; **VM live migration**; **container migration**; **Kubernetes
      pod rescheduling**; **Kubernetes pod migration**; **cloud VM migration**; **cloud
      spot / preemption**; checkpoint + restore; **session migration**; **KV transfer**;
      KV migration; prefill / decode disaggregation; expert / MoE migration; tensor
      migration; `migration` API; check coherence; check ordering; check downtime; check
      checkpoint size; check restore time; check accuracy; check data locality; check
      topology; check checkpoint format; check reproducibility; check hardware
      compatibility; check source vs. destination NUMA / chiplet / GPU / NIC / CXL / cloud
      SKU; check whether `mig` means NVIDIA MIG or migration in source; don't conflate.
    - **Source / manual checks.** NVIDIA Multi-Instance GPU; NVIDIA MIG User Guide;
      supported GPUs; supported MIG profiles; application considerations; placements;
      `nvidia-smi`; NVML; NVIDIA GPU Operator; NVIDIA Kubernetes Device Plugin; NVIDIA
      DRA; Kubernetes MIG docs; cloud provider MIG docs; AMD GPU Partitioning; AMD Instinct
      MI300X / MI300A overview; AMD SMI `partition`; GPU Partitioning Schemes Compatibility
      Matrix; ROCm release notes; verify `reported` facts + exact current revision.
16. **Analyze logic-cell + foundry-library + physical-design + manufacturing-yield +
   reliability constraints.** Require explicit discussion for CPU, GPU, accelerator, NIC,
   DPU, chiplet, multi-die, systolic, dataflow, in-memory, analog, 1-bit, ternary, edge,
   embedded, automotive, datacenter, cloud, on-prem, co-packaged, optical, memory, NIC,
   controller, memory-side, NIC-side, and exotic hardware. Distinguish **cell type vs.
   logic-cell library vs. standard-cell library vs. hard macro vs. soft macro vs. foundation
   IP vs. memory compiler vs. I/O + analog + RF + SerDes + PHY + custom IP vs. process node
   vs. PDK vs. package**; shipping vs. research; vendor + foundry + node + revision +
   corner + PVT + supply + temperature + application + license; `reported`, `estimate`,
   `research`, `planned`, `shipping`, `deprecated`, `unsupported`, `unverified`.
   - **Logic-cell types.** **CMOS**; NMOS + PMOS; inverter; buffer; non-inverting + inverting;
     **NAND**; **NOR**; **AND**; **OR**; **XOR**; **XNOR**; **AOI**; **OAI**; complex gates;
     **MUX**; **DEMUX**; **tri-state**; **open-drain**; **transmission gate**; **latch**;
     **flip-flop**; **scan flip-flop**; **multi-bit flip-flop**; **retention**; **always-on**;
     **clock-gating**; **integrated clock-gating cell**; **isolation**; **level shifter**;
     **power-switch**; **power-management**; **filler**; **decap**; **tie**; **antenna**;
     **well-tap**; **end-cap**; **spacer**; **clock**; **reset**; **set**; **clear**; **sync
     vs. async**; **slew**; **noise**; **power**; **leakage**; **drive-strength**; **fanout**;
     **load**; **capacitance**; **cell height + track**; **compact**; **double-height**;
     **multi-track**; **multi-channel**; **multi-Vt**; **multi-delay**; **multi-setup**;
     **multi-hold**; **skew**; **clock-to-Q**; **setup + hold**; **D-to-Q**; **propagation**;
     **operating-point**; **Vdd**; **Vmin**; **Vmax**; **Vt**; **speed**; **density**; **area**.
   - **Performance + low-power + high-density variants.**
     - **High-performance:** `HP`; `HPC`; `HPC+`; `UHP`; `HS`; `HF`; speed; fast; skew;
       **N2X `check`; N3X `check`; N4X `check`; Power Boost `check`.** Buys speed; costs
       area + leakage + power + thermal + process + aging + verification.
     - **Regular / standard:** `RVT`; `SVT`; standard; `HC check`; `HP check`; `N3 check`.
       Balances speed + power + area; don't infer exact flavor from acronym.
     - **Low-power:** `LP`; `ULP`; `ULL`; `ULV`; low-Vdd; **sleep + retention separate**.
       Buys leakage + idle + dynamic-power check; costs speed + area check; not automatically
       slowest; verify whether `LP` means low leakage or low voltage.
     - **Low-leakage:** `HVT`; `UHVT`; `eHVT`; `cHVT`; `ELVT check`; high-Vt. Buys leakage;
       costs delay + area + routing; `HVT / low-leakage` is not identical to `LP`.
     - **Fast:** `LVT`; `ULVT`; low-Vt; `UHP`; speed. Buys delay; costs leakage + aging +
       variation + thermal; `LVT / ULVT` can hurt perf/W + reliability.
     - **Slow:** `HVT`; high-Vt; low-speed `check`. Saves leakage + power; loses timing.
     - **High-density:** `HD`; `HC`; compact; ultra-high-density; **HPC vs. HD check**;
       **HPC+ check**. Buys area + wafer density; costs routing + power + thermal + reliability
       + test + verification. `HD`, `HC`, `HPC`, `HPL`, `HPM`, `LP`, `ULP`, `ULL`, `ULV`,
       `HVT`, `LVT`, `RVT`, `SVT`, `UHVT`, `ULVT`, `ELVT`, `eHVT`, `cHVT`, `HP`, `HS`, `HF`
       **only if vendor documents them; never infer from acronym**.
     - **Power-management + retention:** retention cells; power cells; always-on; body-bias;
       adaptive body bias; back-bias; reverse + forward bias; well bias; power gating; clock
       gating; sleep; retention power; isolation + level-shifter + power-switch + retention
       flip-flop `check`. Buys power reduction + checkpoint `check`; costs area + verification
       + retention + reliability + ordering + test + accuracy + recovery.
     **Do not infer actual meaning from acronym; verify per vendor + process + library + cell
     name + node + Vt flavor + drive strength + track + cell height + Vdd + temperature.**
     **Faster LVT / ULVT** generally pays with **leakage + thermal + variation + aging**;
     **HVT / low-leakage** generally pays with **higher delay + area + routing**; **high-
     performance** cells generally pay **area + leakage + power + thermal + process + test +
     reliability + NRE + mask + package + verification + volume + scaling + reliability
     checks**; **high-density** pays routing + pin + signal-integrity + thermal + power +
     reliability + test + verification checks; **low-power** doesn't necessarily mean slowest;
     **high-performance** doesn't necessarily mean highest perf/W; **smaller node** doesn't
     automatically reduce total die power + thermal + cost + reliability + package + test;
     **high-performance gate** vs. **low-power gate** vs. **high-density gate** vs. **low-
     leakage gate** vs. **low-Vt** vs. **high-Vt** vs. **regular-Vt** vs. **multi-Vt**;
     **high-performance vs. low-performance** not interchangeable with **high-density vs.
     low-density** or **low-power vs. high-power**.
   - **Vendor + foundry coverage.** **TSMC**; **Intel**; **Samsung**; **GlobalFoundries**;
     **UMC**; **SMIC**; **Hua Hong / HHGrace `check`**; **Tower Semiconductor**; **X-FAB**;
     **Microchip**; **Renesas**; **Infineon**; **NXP**; **STMicroelectronics**; **ON
     Semiconductor**; **Analog Devices**; **Dialog / Renesas `check`**; **MediaTek**; **IBM**;
     **Rapidus**; **Arm Foundation IP**; **Synopsys**; **Cadence**; **Siemens EDA**;
     **Mentor Graphics**; **OpenROAD**; **Yosys**; **SkyWater SKY130**; **GlobalFoundries
     GF180MCU**; **IHP SG13G2 `check`**; **TSMC N3 / N5 / N7 / N28 / 40 / 55 / 65 / 90 `check`**;
     **Intel 18A / 18A-P / 14A / 3 / 4 `check`**; verify current libraries + PDK + revision +
     access + NDA + license + shuttle + MPW + prototyping + packaging + test + shipping.
     - **TSMC verified + reported `check`.** N3 offers **HD + HC + HPC** cell libraries that
       can be mixed + matched; HPC cells target higher-frequency circuits; HD targets density;
       HC balances density + speed; HPC adds optimized cells; **N2X** includes **ultra-high
       performance standard cell** + **high-speed device** `reported`; **N3X** includes
       **high-speed** + cell + device variants `check`; **N4X / N4P / N5P `check`**; **28nm
       HPC / HPC+ / HP / HPL / HPM / LP / ULP** names `check`; **28HPC / 28HPC+**; **28LP**;
       **28HP**; **28HPL**; **28HPM**; **N6e eHVT / cHVT / eLL_SRAM / ULL_SRAM `check`**;
       **N12e eHVT / cHVT / LL_GPIO `check`**; verify exact vendor nomenclature not assume
       HP=HPC=HPL=HPM or LP=ULP=ULL=ULV=HVT. Source `check TSMC current technology +
       library brief + PDK + cell catalog + OIP + silicon proof + verification report`.
     - **Intel verified + reported `check`.** **Intel 18A**; **Intel 18A-P**; **RibbonFET**;
       **PowerVia**; **CFET `check`**; **CFET vs. GAA + FinFET**; **180 HP library**; **160
       HD library**; `reported` Intel says expanded device + logic **Vt options**, **low-power
       + standard + HP** devices, **Power Boost W3P**, **high-performance dual-contact**
       option `check`; **Power Boost** for frequency-critical compute; **low-power + HP**;
       **reduced-capacitance**; **mobility-enhanced**; **low-resistance contacts**;
       **Intel 18A-P**; **intermediate Vt**; **tighter skew**; **Power Boost technology**;
       **W3P**; **Intel 3 / Intel 4 / Intel 20A `check`**; don't claim unlisted `HP`, `LP`,
       `HPL`, `ULP`, `ULV`, `HVT`, `LVT`, `RVT`, `SVT` flavors without current Intel library
       documentation; verify **Intel Foundry Services** + **Intel Foundry** + current PDK +
       library + silicon proof + customer reference + packaging + test + qualification.
   - **Physical-design challenges.**
     - **Thermal.** **Power density**; heat flux; hotspots; junction + die + case + package +
       board + ambient temperature; **thermal resistance + impedance + conductivity + expansion**;
       **thermal gradient**; **spatial + temporal**; **steady + transient**; **peak + average**;
       **cooling**; heat sink; **liquid cooling**; **direct liquid**; **cold plate**; **immersion**;
       **air**; **fans**; **heat pipes**; **vapor chamber**; **thermal interface material (TIM)**;
       **packaging**; **BGA**; **flip-chip**; **microbumps**; **C4**; **TSV**; **interposer**;
       **substrate**; **CTE mismatch**; **warpage**; **stress**; **thermal runaway**;
       **temperature derating**; **clock + voltage + current**; **DVFS**; **throttling**;
       **safe operating area**; **maximum junction**; **hot-spot mitigation**; **floorplanning**;
       **power + clock + memory + tensor + accumulator + SerDes + HBM + chiplet + NIC + optical**
       hotspots; thermal + **reliability + performance + Performance/Watt + Performance/Area +
       perf/rack + cloud rack + cooling cost + checkpoint + recovery**; verify thermal maps +
       simulation + measurement + sustained workloads + worst-case + checkpoint + restore +
       accuracy + MTBF + RAS + aging + incident + replacement.
     - **Power.** **Dynamic + static + leakage + short-circuit + subthreshold + gate + junction
       + switching + internal + external**; **DVFS**; **Vmin**; **Vmax**; **Vdd scaling**;
       **clock gating**; **power gating**; **retention**; **sleep + idle + active + peak +
       average + sustained + checkpoint + recovery**; **power budget + TDP + TGP + rack kW +
       PUE**; **Performance/Watt**; **Performance**; **Performance/Area**; **perf/$**;
       **frequency + voltage + current + charge + capacitance**; `dI/dt`; `dV/dt`; **IR drop**;
       **voltage droop**; **ground bounce**; **EM**; **electromigration**; **package inductance**;
       **PDN**; **ESD**; **latch-up**; **power integrity**; **signal integrity**; **I/O power**;
       **SerDes**; **memory + HBM + LPDDR + DDR + CXL + NIC + remote + pool**; verify actual
       counters + telemetry + power meter + thermal + accuracy + reproducibility + cloud +
       billing + cost + reliability + test + checkpoint + restore.
     - **Density.** **Transistor density + logic density + chip density + cell density + track
       height + cell height + CPP + metal pitch + area + floorplan + utilization + routability +
       pin + bump + BGA + package + I/O density + power + thermal density + memory density +
       bandwidth density + checkpoint + KV + model density `check`**; **density vs. performance
       vs. Performance/Watt vs. Performance/Area vs. perf/$ vs. perf/rack**; shrink process
       doesn't automatically shrink feature-rich die; **die area + package + wafer + NRE + mask
       + yield + test + packaging + assembly + reliability + thermal + power + verification**
       tradeoffs; **Performance/Area** explicitly for embedded; verify actual workload + accuracy
       + latency + memory + numerical + checkpoint + software + compiler + runtime + cloud.
     - **Reticle size + maximum die + package.** **Reticle field / reticle size / scanner shot
       size / exposure field / printed field**; typical values only as `check` + vendor verified;
       don't assume universal **26 mm × 33 mm**, **~850 mm²**, **~858 mm²**, or maximum die;
       **printed vs. exposed**; **reticle stepping**; **field size + stepper + scanner + EUV +
       lithography + NA + wavelength + illumination + OPC + source-mask + patterning + pitch**;
       **maximum reticle-limited die**; **reticle-filler**; **dummy fill**; **non-rectangular**;
       **die shaping**; **die + block**; **system-in-package**; **multi-die chiplets**; **MCM**;
       **2.5D**; **3D**; **chiplet partitioning**; **memory + logic + I/O + SerDes + NIC +
       accelerator + HBM + SRAM + cache + controller + NIC** splitting; **CPU/GPU/AI accelerator**
       reticle-limited designs; **process shrink**; **die + package + KGD + test + reliability +
       assembly + yield + packaging + co-packaged + optical + CPO + checkpoint + cloud + OCP**
       constraints; **reticle limit is not inherently a performance + reliability + accuracy
       failure**; verify per foundry + node + PDK + design rules + package + assembly + test +
       OEM + shipping + production + volume + cost + schedule.
   - **Manufacturing yield + process + test + reliability.** **Yield**; **gross + net + final +
     assembly + tested + shipped + field + die + wafer + package + KGD + FT + WS + final test**;
     **D0 defect density**; **killer + non-killer + random + systematic + patterned + clustered
     + spatial + temporal defects**; **critical area + sensitivity + coverage + escape**;
     **particle + contamination + lithography + etch + CMP + metal + via + contact + oxide +
     implant + doping + pattern + alignment + overlay + focus + exposure + CD + SRAF + OPC +
     process window + process variation + variability + mismatch**; **Poisson + Murphy + negative
     binomial + clustering + seed + D0 + learning + ramp + maturity + excursion + scrap +
     rework + recovery**; **PVT corners**; **FF + TT + SS + FS + SF**; **FFG + SSG**;
     **RC extraction + parasitics + crosstalk + noise + IR + EM + timing + hold + setup +
     slew + fanout + antenna + DRC + DFM + DFT + LVS + ERC + signoff + verification**;
     **ATPG + scan + boundary scan + JTAG + BIST + MBIST + LBIST + scan compression + test
     compression + redundancy + repair + spare + remapping + reconfiguration + test coverage +
     test escape + DPM + KGD + marginality + stress + screen + burn-in + FT + WS + FAT**;
     **reliability screens**; **process + product + package + field**; **HTOL**; **HAST**;
     **AEC-Q100 `check`**; **ISO + automotive + medical + avionics + safety + SIL `check`**;
     **TC**; **HC**; **ESD**; **latch-up**; **EM**; **stress migration**; **TDDB**; **BTI**;
     **NBTI**; **PBTI**; **HCI**; **hot carrier**; **SRAM retention + read + write + Vmin +
     aging + soft error + SER + SEU + SET + SDC + poison + Xid + MCE + CPER + RAS + ECC +
     scrub + checkpoint + restore + replay + remapping + replacement + redundancy + spare +
     FRU + RMA + field return + incident + errata + stepping + lot + wafer + marginality +
     failure analysis**; **soft errors**; **transient faults**; **hard errors**; **stuck-at**;
     **stuck-open**; **stuck-short**; **bridging**; **open**; **short**; **resistive**;
     **wear-out**; **infant mortality**; **wear + retention + read-disturb + row hammer +
     RAM + NAND + HBM + memory reliability `check`**; **MTBF + MTTF + MTTR + FIT + PPM +
     DPPM + RMA + availability + serviceability + repair + replacement + recovery + checkpoint
     + accuracy + reproducibility**; verify per cell + library + macro + package + process +
     foundry + customer + independent test + shipping + cloud + on-prem + edge + automotive +
     evidence + source + `unverified`.
   - **Crosswalk.** `hwaccel/` + `tensorverify/` + `agentic-ecosystem/`; chiplets + multi-die;
     page size + address translation; memory + CXL + NIC + optical + cloud; checkpoint +
     restore + accuracy + verification; Master Logic-Cell + Physical-Design + Manufacturing +
     Reliability Matrix; output **Logic cell + library + physical-design + yield + reliability
     table** with cell type; variant; Vt; track; drive; speed; density; power; leakage;
     thermal; package; reticle; process; PDK; foundry; vendor; source; shipping; verification;
     `unverified`.
17. **Analyze chiplets and multi-die designs.** Cover:
   - motivation: reticle limits; die size; yield; cost; heterogeneous integration; process
     mixing; IP reuse; memory attach; I/O attach; bandwidth density; power; thermal; scaling;
     multi-chip modules; MCM; 2.5D; 3D; 3.5D; Foveros; Foveros Direct; EMIB; CoWoS; CoWoS-S;
     CoWoS-L; CoWoS-R; TSMC 3DFabric; SoIC; InFO; hybrid bonding; silicon interposer;
     organic substrate; RDL; bump pitch; microbumps; TSVs; through-silicon vias; HBM
     stacking; DRAM-on-logic; logic-on-logic; chiplet IP; die-to-die SerDes; short-reach
     die-to-die; UCIe; UCIe-S; UCIe 1.0 / 1.1 / 2.0 / 3.0 / 4.0 evaluation copies;
     BoW; AIB; HBI; NV-HBI; NVLink; NVLink-C2C; NVLink Fusion; NVLink Switch; NVLink
     chiplet; Infinity Fabric; XCD; AID; APU; CPU chiplets; I/O dies; compute dies; cache
     dies; memory dies; NPU chiplets; NIC chiplets; PHY chiplets; SerDes chiplets; SRAM
     chiplets; accelerator complex dies; base die; HBM base die; DRAM base die; interposer;
     package substrate; bridge; EMIB; optical chiplets; photonic interposer; 3D photonic
     interposer; wafer-scale; Cerebras; d-Matrix Corsair; Meta MTIA chiplets; NVIDIA
     Blackwell dual-die; NVIDIA Blackwell dual reticle; NVIDIA Blackwell NV-HBI; NVIDIA
     Vera Rubin NVLink 6 chiplet; Google Ironwood dual-chiplet; AMD MI300X 8 XCD + 4 AID +
     8 HBM; AMD MI350 series XCD / AID + HBM; Intel Ponte Vecchio; Intel Xeon chiplets;
     Intel Clearwater Forest; Intel 18A; AMD Zen chiplets; Apple; Qualcomm; Huawei;
     Multi-die NUMA implications; memory locality; cache coherence; cross-die latency;
     cross-die bandwidth; traffic; placement; scheduling; partitioning; load balancing;
     thermal; power delivery; reliability; testing; package cost; supply chain.
   - references: SemiAnalysis chiplets / multi-die / packaging; SemiAnalysis GB200 /
     Blackwell reworked; SemiAnalysis Vera Rubin; SemiAnalysis Trainium2 / Trainium3
     chiplets; SemiAnalysis HBM; SemiAnalysis CPO; Tom's Hardware multi-chiplet; Tom's
     Hardware NVIDIA dual-die Blackwell; Chips and Cheese AMD CDNA3; Chips and Cheese AMD
     CDNA4; Chips and Cheese Blackwell; Chips and Cheese Xeon 6; Hot Chips 2024 AMD MI300X;
     Hot Chips 2024 NVIDIA Blackwell; Hot Chips 2025 AMD CDNA4; Hot Chips 2025 Google
     Ironwood; Hot Chips 2025 Meta MTIA; Hot Chips 2024 Meta MTIA; Hot Chips 2025 Ayar
     Labs UCIe; Hot Chips 2025 Lightmatter; Hot Chips 2025 Celestial AI; UCIe Consortium;
     UCIe specification; UCIe white papers; CXL Consortium; PCI-SIG; TSMC CoWoS; Intel
     Foveros; Intel EMIB; Intel advanced packaging; AMD Infinity Fabric; NVIDIA NVLink;
     NVIDIA Blackwell technical brief; AMD CDNA3 / CDNA4 white papers; Google Ironwood
     dual-chiplet docs; `agentic-ecosystem/` rack + chiplet context.
18. **Analyze RAS + memory failures + network link flapping + other hardware failure
    modes.** **RAS = Reliability, Availability, Serviceability.** Separate hardware fault
    detection + containment + recovery + diagnostics + redundancy + serviceability from
    software recovery; refer to **`hwaccel/` for the software side**, not as proof of
    hardware RAS. For every hardware design, answer what happens in each failure mode, what
    the hardware itself does, what software must do, what data / workloads are lost or
    corrupted, what is isolated, what can recover automatically, what needs retry / reset /
    checkpoint / restore / failover / replacement, what is observable, what tests prove it,
    and what remains `unverified`. Check **hwaccel** findings for software-side **hangs,
    deadlocks, races, use-after-free, out-of-bounds, overflow, bug, hang, fix, improvement**
    records; `docs/findings.md`; `docs/software/{PROJECT}.md`; `docs/drivers.md`;
    `docs/callgraph.md`; `findings.db`; `hwaccel` commit-hash findings; kernel / runtime /
    driver / framework recovery; retry / replay / checkpoint; NCCL / RCCL / oneCCL / HCCL;
    CUDA graphs; async copy; memory registration; `cudaMalloc*`; `hipMalloc*`; `mmap`;
    `RDMA`; `GPUDirect`; cluster scheduler; checkpoint format; silent numerical error.
   **Memory failures.** Cover:
   - **ECC + error detection.** SECDED; single-bit correctable; multi-bit uncorrectable;
     correctable error; uncorrectable error; fatal vs. non-fatal; recoverable vs.
     non-recoverable; ECC on SRAM; register file; cache; L1; L2; L3; scratchpad; HBM;
     DRAM; LPDDR; DDR; GDDR; Flash; ReRAM; PCM; **HBM ECC**; **DRAM ECC**; **on-die ECC**;
     **link ECC**; **memory controller ECC**; **ECC scrubbing**; **patrol scrub**;
     **memory scrubbing**; **memory refresh**; **refresh rate**; **targeted row refresh**;
     **RFM** refresh management; **PRAC**; **row hammer**; **Rowhammer** mitigations;
     **read retry**; **write verify**; **memory retry**; **memory poisoning**; **poison**;
     **data poisoning**; **silent data corruption (SDC)**; **DUE**; **detected
     uncorrectable error**; **undetected error**; **single event upset**; **soft error**;
     **hard error**; **transient**; **intermittent**; **permanent**; **stuck-at**;
     **retention**; **read disturb**; **write disturb**; **temperature**; **voltage**;
     **aging**; **wearout**; **endurance**; **bad blocks**; **bad rows**; **bad columns**;
     **repair**; **row repair**; **column repair**; **spare rows**; **spare columns**;
     **hard repair**; **soft repair**; **memory sparing**; **memory mirroring**; **memory
     pooling**; **memory checkpoint**; **page retire**; **page offline**; **bad page
     retirement**; **memory test**; **memtest**; **memory diagnostics**; **RMA**; check
     exactly which errors are corrected, reported, exposed, injected, masked, poisoned,
     retried, or fatal.
   - **Error reporting + containment.** **RAS**; corrected error logs; uncorrected error
     logs; error counters; **CPER**; **Common Platform Error Records**; **APEI**; **ACPI
     Platform Error Interfaces**; **HEST**; **ERST**; **GHES**; **BMC**; **IPMI**; **SEL**;
     **system event log**; **machine check**; **MCE**; **machine check architecture**;
     **MCA**; **CMCI**; **Corrected Machine Check Interrupt**; **SMI**; **NMI**; **fault
     injection**; **error injection**; **poison**; **tagged faults**; **memory
     attributes**; **error propagation**; **error containment**; **fault isolation**;
     **blast radius**; **tenant isolation**; **MIG**; **partitioning**; **memory
     partitioning**; **CXL** isolation; **multi-tenant**; check user visibility, secure
     logging, rate limiting, interrupts, hot spare, FRU identification, DIMM / HBM /
     chiplet identity, address mapping, physical address, DPA / HPA, NUMA node, memory
     controller, channel, rank, bank, row, column, address, error address granularity,
     repair granularity, remapping, address remapping, row remapping, memory remapping.
   - **Memory recovery + availability.** Retry; replay; retransmission; refresh; rewrite;
     remapping; remapped row; remapped column; sparing; mirroring; replication; erasure
     coding; checkpoint; checkpoint restore; rollback; re-execution; **DRAM refresh**;
     **memory controller scheduling**; **QoS**; **memory pooling**; **memory migration**;
     **page migration**; **page offline**; **memory offload**; **memory replication**;
     **redundant HBM**; **redundant DRAM**; **redundant NIC**; **failover**; **hot spare**;
     **hot-swap**; **hot-plug**; **memory hot-plug**; **memory hot-remove**; **memory
     replacement**; **FRU replacement**; **field replacement**; **degraded mode**; **graceful
     degradation**; **memory capacity reduction**; **memory bandwidth reduction**;
     **partition disable**; **XCD / die disable**; **floorsweep**; **defective die**;
     **repair shipping**; **service**; checkpoint interval; checkpoint granularity;
     checkpoint validation; checkpoint integrity; checkpoint encryption; checkpoint replica;
     restore accuracy; deterministic replay; cluster restart; job requeue; scheduler
     failover; MTBF; MTTF; MTTR; FIT; availability; serviceability; check whether
     recovery preserves accuracy + memory ordering + coherence + atomicity + checkpoint
     consistency.
   - **Memory failure sources + verification.** Memory test tools; `memtest86`; `memtest86+`;
     `memtester`; `stressapptest`; `stress-ng`; `fio`; `edac-utils`; `mcelog`;
     `rasdaemon`; `ras-mc-ctl`; `rasdaemon` logs; `edac`; `EDAC`; `mce`; `mcelog`;
     `aer-inject`; `einj`; `ipmi`; `ipmitool`; `BMC`; `redfish`; `OpenBMC`; `sysfs`;
     `/sys/devices/system/edac`; `/sys/kernel/debug`; `dmesg`; `journalctl`; `syslog`;
     `nvidia-smi`; `nvidia-smi -q -d ECC`; `nvidia-smi -q -d ROW_REMAPPER`;
     `nvidia-smi -q -d PAGE_RETIREMENT`; `nvidia-smi -q -d MEMORY`; `nvidia-smi -r`;
     `nvidia-smi --gpu-reset`; `amd-smi`; `amd-smi ras`; `rocm-smi`; `rocm-smi --showras`;
     `rocm-smi --showecc`; `amdgpu`; `ras`; `dmidecode`; check exact current commands.
   - **Linux + hardware source checks.** Linux **RAS**; EDAC; `rasdaemon`; machine check;
     PCIe AER; CXL RAS; memory hotplug; `mcelog`; `ipmi`; `acpica`; `cpupower`; check
     kernel version + vendor; **NVIDIA Xid**; XID; **Xid errors**; NVIDIA Xid user guide;
     Xid PDF; working with Xid errors; NVIDIA DCGM; NVIDIA System Management Interface;
     **NVIDIA GPU Memory Error Management** `check current doc name`; NVIDIA row remapper;
     NVIDIA retired pages; NVIDIA DBE / SBE; NVIDIA HBM ECC; NVIDIA Blackwell RAS;
     **AMD RAS**; AMD SMI RAS; ROCm RAS; AMD Instinct reliability; AMD memory RAS;
     **Intel RAS**; Intel memory RAS; Intel CPU RAS; Intel Xeon RAS; Intel PCIe AER;
     Intel CXL RAS; **Arm RAS**; **server RAS**; check vendor errata + silicon revision.
   - **Verified source starting points.** NVIDIA Xid errors —
     <https://docs.nvidia.com/deploy/xid-errors/>; Xid PDF —
     <https://docs.nvidia.com/deploy/pdf/XID_Errors.pdf>; NVIDIA DCGM —
     <https://docs.nvidia.com/datacenter/dcgm/latest/>; Linux RAS —
     <https://docs.kernel.org/admin-guide/RAS>; Linux EDAC —
     <https://docs.kernel.org/driver-api/edac.html>; Linux PCIe AER —
     <https://docs.kernel.org/PCI/pcieaer-howto.html>; `rasdaemon` —
     <https://github.com/mchehab/rasdaemon>; AMD SMI RAS —
     <https://rocm.docs.amd.com/projects/amdsmi/en/latest/conceptual/ras.html>;
     check current vendor hardware + firmware + driver release notes + errata.
   **Network link flapping + link / fabric failures.** Cover:
   - **Link state flapping.** Link up / down; carrier loss; link reset; renegotiation;
     speed downgrade; width downgrade; lane drop; lane retrain; lane repair; lane disable;
     FEC correction; FEC exhaustion; pre-FEC BER; post-FEC BER; bit error rate; CRC;
     FCS; CRC error; symbol error; code violation; disparity; alignment; loss of signal;
     LOS; loss of lock; LOL; link timeout; keepalive timeout; watchdog; port disable;
     port quarantine; port isolation; port flap damping; flap suppression; hold-down;
     hysteresis; backoff; cooldown; link-flap protection; port err-disable; errdisable;
     auto-recovery; link aggregation; bonding; LAG; ECMP; multi-rail; multi-plane;
     redundancy; spare links; alternate paths; adaptive routing; packet spraying;
     multi-path; failover; drain; cordon; isolate; reset; reinitialization; retraining;
     check link speed; check link width; check cable; check transceiver; check connector;
     check fiber; check optical power; check optical alignment; check temperature; check
     calibration; check cleaning; check seating; check bend radius; check breakout; check
     cable reach; check wavelength; check laser; check LOS; check LOL; check FEC.
   - **Packet + transport consequences.** Packet loss; dropped packets; erasure;
     duplicates; out-of-order; reordering; replay; retransmission; timeout; RTO; RTT;
     jitter; latency; congestion; in-cast; congestion vs. link failure; PFC; PFC storm;
     ECN; DCQCN; CNP; adaptive congestion; QoS; traffic shaping; pause; global pause;
     head-of-line blocking; backpressure; buffer overflow; packet corruption; poisoned
     packet; link-layer retry; transport retry; RDMA retry; RDMA reliable connection;
     RC; RDMA reliable datagram; SRD; UCX; NCCL retry; NCCL timeout; NCCL hang;
     collective communication stall; collective retry; checkpoint + restart; job kill;
     check ordering + exactly-once semantics + idempotency + replay safety + accuracy.
   - **Product / fabric checks.** **Ethernet**; Ethernet link flap; **RoCE**; **RoCEv2**;
     **InfiniBand**; IB link flap; **Spectrum-X**; **Ultra Ethernet**; **NVLink**; NVLink
     error; NVLink retry; NVLink reset; NVLink FEC; NVLink flapping `check`; **NVSwitch**;
     **Infinity Fabric**; **UCIe**; **CXL**; **PCIe**; **CPO**; **co-packaged optics**;
     **optical**; **silicon photonics**; **optical transceiver**; **optical module**;
     **SFP**; **QSFP**; **QSFP-DD**; **OSFP**; **ELSFP**; **COBO**; **MPO**; **fiber**;
     **AOC**; **DAC**; **retimer**; **re-driver**; **SerDes**; **PAM4**; **FEC**;
     **BER**; **eye diagram**; **equalization**; **PRBS**; **BERT**; **optical time-domain
     reflectometer**; OTDR; **switch**; **router**; **NIC**; **DPU**; **IPU**; **SmartNIC**;
     **ConnectX**; **BlueField**; **Pensando**; **Arista**; **Broadcom**; **Marvell**;
     **Cisco**; **NVIDIA Spectrum**; **Quantum**; **fabric manager**; **subnet manager**;
     **BMC**; **telemetry**; check protocol + hardware + firmware + driver + cloud SKU.
   - **Diagnostics + verification.** `ip link`; `ip monitor`; `ip -s link`; `ethtool`;
     `ethtool -S`; `ethtool -e`; `ethtool -d`; `ethtool --show-fec`; `ethtool --set-fec`;
     `ethtool -m`; `ethtool --identify`; `ip -d link`; `nstat`; `sar`; `ifstat`;
     `tcpdump`; `tshark`; `strace`; `dmesg`; `journalctl`; `syslog`; `rdma link`;
     `rdma dev`; `ibstat`; `ibv_devinfo`; `iblinkinfo`; `ibnetdiscover`; `ibdiagnet`;
     `ibping`; `ibsysstat`; `ibqueryerrors`; `perfquery`; `perftest`; `ib_write_bw`;
     `ib_read_bw`; `ib_send_bw`; `ib_send_lat`; `ib_write_lat`; `ib_read_lat`;
     `fi_pingpong`; `fi_info`; `rping`; `ucx_perftest`; `nccl-tests`; `all_reduce_perf`;
     `alltoall_perf`; `sendrecv_perf`; `ping`; `mtr`; `traceroute`; `curl`; `iperf3`;
     `mpstat`; `pidstat`; `numactl`; `hwloc`; **Linux PCIe AER**; **CXL**; **BMC**;
     **OpenBMC**; **Redfish**; **IPMI**; **Prometheus**; **DCGM**; **NVIDIA DCGM**;
     `nvidia-smi nvlink`; `nvidia-smi nvlink -s`; `nvidia-smi nvlink -e`;
     `nvidia-smi nvlink -c`; `nvidia-smi nvlink -g`; `nvidia-smi topo -m`; `amd-smi`;
     `rocm-smi`; `mlnx_perf`; check exact syntax + current vendor docs; verify recovery
     by running checks before / during / after injection + induced flapping `where safe`.
   **Other failure modes.** Cover at least:
   - **Accelerator / GPU / NPU failures:** Xid; SXid; **NVIDIA Xid**; **GPU hang**; GPU
     reset; **GPU lost**; device removed; context loss; **CUDA_ERROR_***; `cudaError*`;
     `hipError*`; `HIP_ERROR_*`; `hsa_status_t`; kernel launch failure; kernel timeout;
     watchdog; **TDR**; **lockup**; **deadlock**; **livelock**; **hang**; **stall**;
     **infinite loop**; **persistent kernel**; **async error**; **synchronization**;
     **memory fence**; **atomic**; **race**; **memory ordering**; **illegal instruction**;
     **illegal address**; **out-of-bounds**; **misaligned address**; **stack overflow**;
     **register spill**; **SM**; **CU**; **XCD**; **die**; **chiplet**; **floorsweep**;
     **clock**; **DVFS**; **throttling**; **power**; **thermal**; **temperature**;
     **overheating**; **fan**; **pump**; **cooling**; **hotspot**; **junction**;
     **package temp**; **memory temp**; **sensor**; **VRM**; **PDN**; **IR drop**;
     **overcurrent**; **power cap**; **power delivery**; **voltage**; **brownout**;
     **PSU**; **PDU**; **UPS**; **rack power**; **facility power**; **electromigration**;
     **reset**; **firmware**; **BIOS / UEFI**; **microcode**; **driver**; **kernel**;
     **OS**; **hypervisor**; **container**; **scheduler**; check accelerator-specific
     **Xid tables** + vendor errata + reset + RMA + replacement + `nvidia-smi`, `amd-smi`.
   - **CPU + NUMA + cache failures:** machine check; corrected / uncorrected memory;
     cache ECC; LLC ECC; cache scrub; NUMA remote failure; NUMA node down; CPU offline;
     core offline; socket failure; die failure; chiplet failure; hot-plug; **NMI**;
     **MCE**; **MCA**; **CPER**; **memory poison**; **page retire**; **hugepage**;
     checkpoint; migration; `numactl`; `hwloc`; cluster scheduler.
   - **Packaging + physical failures:** BGA; solder; bump; microbump; TSV; interposer;
     package crack; board crack; trace; connector; socket; PCIe lane; CXL lane; NVLink
     lane; UCIe lane; HBM stack; DRAM die; base die; compute die; I/O die; SerDes; PHY;
     retimer; optical; coupler; fiber; hot-plug; rework; test; reliability; aging;
     contamination; dust; humidity; vibration; ESD; EMI; radiation; physical tamper;
     check supply-chain + RMA + replacement + field service + telemetry + diagnostics.
   - **Storage + persistence failures:** NVMe; SSD; Flash; bad blocks; wear; retention;
     read disturb; write failure; fsync; checkpoint corruption; checkpoint partial write;
     checkpoint replica; object storage; NFS; Lustre; CXL; restore failure; scrub;
     backup; snapshot; disaster recovery; check checkpoint integrity + restore testing.
   - **Software-adjacent hardware symptoms:** CPU starvation; NUMA imbalance; cache
     thrashing; bank conflict; memory bandwidth saturation; PCIe congestion; NIC
     saturation; NIC drop; MTU; PFC; ECN; congestion; packet loss; latency; jitter;
     thermal throttling; power throttling; clock throttling; memory pressure; OOM; KV
     cache OOM; checkpoint I/O; slow disk; driver bug; firmware bug; runtime bug;
     compiler bug; kernel bug; numerical instability; accuracy regression; `hwaccel`
     hangs / races / OOB / overflow / use-after-free / dispatch bugs; check hardware
     fault vs. software fault vs. configuration vs. workload vs. cloud incident.
   - **RAS features + requirements.** **Fault detection**; **fault containment**;
     **fault isolation**; **fault recovery**; **fault repair**; **fault diagnosis**;
     **fault prediction**; **fault injection**; **fault logging**; **fault telemetry**;
     **error checking**; **ECC**; **parity**; **checksum**; **CRC**; **FEC**; **watchdog**;
     **heartbeat**; **health checks**; **self-test**; **BIST**; **POST**; **scan**;
     **scrub**; **retry**; **replay**; **retransmission**; **reset**; **restart**;
     **reconfiguration**; **failover**; **failback**; **hot spare**; **hot-swap**;
     **hot-plug**; **redundancy**; **replication**; **mirroring**; **checkpoint**;
     **rollback**; **snapshot**; **restore**; **erasure coding**; **quorum**; **consensus**;
     **leader election**; **cluster membership**; **fencing**; **taint**; **cordon**;
     **drain**; **quarantine**; **disable**; **partition**; **MIG**; **NPS / SPX / CPX**;
     **XCD / AID disable**; **memory partition**; **tenant isolation**; **secure erase**;
     **scrub**; **RMA**; **field replacement**; **serviceability**; **maintenance**;
     **diagnostic port**; **JTAG**; **BMC**; **out-of-band**; **in-band**; **telemetry**;
     **monitoring**; **alerting**; **tracing**; **profiling**; **logs**; check security
     of logs + reset + diagnostics + recovery + access control.
   - **Hardware failure + acceptance testing tools + acceptance testers.** Require explicit
     listing + use cases + scope + failure modes + correctness + performance + reliability
     + diagnostic + stress + acceptance + regression + regression test + repeatability +
     checkpoint + restore + logs + source + current version + safety + permissions +
     production vs. isolated test + non-destructive vs. destructive + `reported` /
     `estimate` / `unverified`. **Distinguish** performance benchmarks from correctness
     tests from hardware diagnostics from reliability stress tests from failure injection
     from vendor acceptance tests; no single tool proves RAS. Do not run fault injection,
     resets, memory tests, link tests, firmware updates, partition changes, or destructive
     commands on shared / production / unrecoverable hardware. Check commands + syntax +
     versions + driver + firmware + OS + cloud restrictions against current vendor docs;
     don't claim tests were run unless they were actually run.
     - **NVIDIA GPU + accelerator acceptance.** **`nvbandwidth`** —
       <https://github.com/NVIDIA/nvbandwidth>; **verified current README**; `nvbandwidth
       -l` lists testcases; `nvbandwidth -t host_to_device_memcpy_ce device_to_host_memcpy_ce`;
       `nvbandwidth -p device_to_device`; `nvbandwidth --format json`; **copy-engine + SM +
       TMA** testcases `check current list`; CPU→GPU (H2D), GPU→CPU (D2H), GPU→GPU,
       peer-to-peer (P2P), CPU + GPU + HBM memory, per-direction + bidirectional;
       output bandwidth matrix in GB/s; **memory latency + device-to-device latency**;
       testcases `host_device_latency_sm`, `device_to_device_latency_sm`,
       `device_to_device_latency_tma`; options `-i` test samples, `-b` buffer MiB, `-H`
       huge pages, `-s` / `--skipVerification`, `-d` disable affinity, `-m`, `-F`, `-P`,
       `--pair`, `--version`, `-v`, `-h` `check current version`; **data verification
       unless explicitly skipped**; limited-link CPU-device + device-device bandwidth
       diagnosis; compare per-direction + bidirectional + copy method + message size +
       NVLink / NVLink-C2C / NVSwitch + PCIe + GPU architecture + topology + NUMA +
       affinity; check NIC + storage + other busy traffic separately; **huge-page page-size
       interaction**; check **Confidential Computing latency invalidity**; **performance
       test, not automatically full hardware-failure test**.
       **NCCL Tests** — <https://github.com/NVIDIA/nccl-tests>; verified test binaries
       `all_reduce_perf`; `all_gather_perf`; `reduce_scatter_perf`; `alltoall_perf`;
       `alltoallv_perf`; `broadcast_perf`; `reduce_perf`; `gather_perf`; `scatter_perf`;
       `sendrecv_perf`; `hypercube_perf`; `comm_ops_perf`; MPI variants incl.
       `all_reduce_perf_mpi` `check build MPI=1`; collective **correctness + performance**;
       `-c N` check output correctness on N iterations; `-d nccltype/all`; `-b min`;
       `-e max`; `-i stepbytes`; `-f factor`; `-n iters`; `-w warmup`; `-m aggregation`;
       `-t threads`; `-g GPUs-per-thread`; `-a average`; `-o op`; `-r root`; `-C`
       report CPU time not latency; `-R local_register`; `-G CUDA-graph`; `-M memory`;
       `-S timestamps`; `-U tuning`; `-V device_cta_count`; `-z blocking`; `-N run_cycles`;
       `-I per-iteration`; `-K skip`; `-J JSON`; `-T timeout`; `-u unalign`; `-p`; `-D`;
       `-H`; verify current `--help` output; `NCCL_DEBUG=INFO`; `NCCL_DEBUG_SUBSYS`;
       `NCCL_DEBUG_FILE`; `NCCL_TOPO_DUMP_FILE`; `NCCL_GRAPH_DUMP_FILE`; `NCCL_ALGO`;
       `NCCL_PROTO`; `NCCL_IB_HCA`; `NCCL_SOCKET_IFNAME`; `NCCL_P2P_LEVEL`;
       `NCCL_NET_GDR_LEVEL`; `NCCL_NVLS_ENABLE`; `NCCL_IB_DISABLE`; `NCCL_SHM_DISABLE`;
       check hangs, timeouts, mismatches, retransmission, congestion, topology, Xid, poison,
       checkpoint restart; check NIC + NVLink + NVSwitch + GPU + CPU + NUMA + rail +
       scale-up + scale-out; **collective test, not full memory scrub / optical FEC /
       thermal / packaging test**.
       **DCGM** — <https://github.com/NVIDIA/dcgm>; NVIDIA Data Center GPU Manager;
       **`dcgmi`**; `dcgmi diag`; `dcgmi health`; `dcgmi stats`; `dcgmi discovery`;
       `dcgmi nvlink`; `dcgmi policy`; `dcgmi test`; `dcgmi group`; `dcgmi fieldgroup`;
       `dcgmi dmon`; `dcgmi stats`; `dcgmi modules`; `dcgmi profile`; `dcgmi introspect`;
       `dcgmi config`; `dcgmi set`; `dcgmi test`; **diagnostic run selection** `1`, `2`,
       `3`, `4`, `short`, `medium`, `long`, `x`, `all`, `quick` `check mapping`;
       **verified named testcases** incl. `pcie`; `memory`; `memory_bandwidth`; `nvbandwidth`;
       `targeted_power`; `targeted_stress`; `memtest`; `pulse`; `diagnostic`; check current
       names + levels; diagnostic reference — <https://docs.nvidia.com/datacenter/dcgm/latest/user-guide/dcgm-diagnostics.html>;
       diagnostic checks; memory; PCIe; NVLink; SM; thermal; power; NVDEC; NVJPEG;
       `nvidia-smi`; **nvidia-smi + NVML**; `nvidia-smi -q`; `nvidia-smi -q -d ECC`;
       `nvidia-smi -q -d ROW_REMAPPER`; `nvidia-smi -q -d PAGE_RETIREMENT`;
       `nvidia-smi -q -d MEMORY`; `nvidia-smi -q -d POWER`; `nvidia-smi -q -d TEMPERATURE`;
       `nvidia-smi -q -d CLOCK`; `nvidia-smi -q -d PERFORMANCE`; `nvidia-smi topo -m`; `nvidia-smi nvlink`; `nvidia-smi nvlink -s`;
       `nvidia-smi nvlink -e`; `nvidia-smi nvlink -c`; `nvidia-smi dmon`;
       `nvidia-smi pmon`; `nvidia-smi -l`; `nvidia-smi -L`; Xid; **Xid errors**;
       `dmesg`; `journalctl`; `nvidia-smi --gpu-reset` `dangerous`; check driver version +
       `nvidia-driver`; `nvidia-persistenced`;
       **NVIDIA Fabric Manager**; `nvidia-fabricmanager`; `nv-fabricmanager`;
       **NVIDIA GPU Operator** health checks; **DCGM exporter**; **Prometheus**;
       **Grafana**; check logs + RMA + replacement + FRU + memory + PCIe + NVLink +
       optical + power + cooling + thermal + reliability + replay + checkpoint.
       **GPU Burn** — <https://github.com/wilicc/gpu-burn>; compute + thermal +
       correctness + stress + soak + throttling + memory `check`; **GPU burn-in**; check
       safe temperature + power + cooling; compare output + accuracy + clocks + power +
       thermal + Xid + ECC + reset; **not full acceptance**. **CUDA sanitizer**;
       **compute-sanitizer**; `memcheck`; `racecheck`; `synccheck`; `initcheck`;
       `compute-sanitizer --tool memcheck`; `compute-sanitizer --tool racecheck`;
       `compute-sanitizer --tool synccheck`; `compute-sanitizer --tool initcheck`;
       **CUDA memcheck**; **CUDA racecheck**; **CUDA synccheck**; **CUDA initcheck**;
       check software correctness not hardware ECC. **CUDA sample tests**; **GPU memory
       test**; **memtest** `check`; **DGX acceptance testing** `check`; **NVIDIA system
       acceptance** `check`; **NVIDIA AI Enterprise** `check`; **OCP** `check`;
       **OEM diagnostic suites**; **Supermicro**; **Dell**; **HPE**; **Lenovo**;
       **Quanta**; **Cisco**; **Inspur**; **OCP-Diag** `check`.
     - **AMD accelerator acceptance.** **ROCm Validation Suite (RVS)** —
       <https://github.com/ROCm/ROCmValidationSuite>; `rvs`; **current verified modules**:
       `gpup`; `peqt`; `rcqt`; `gst`; `pbqt`; `pebb`; `iet`; `mem`; `babel`; `tst`;
       `pulse`; check installed `rvs --help` + `.rvsmodules.config` + current release;
       `gpup` GPU properties; `peqt` PCIe qualification; `rcqt` ROCm configuration;
       `gst` GEMM stress; `pbqt` peer-to-peer; `pebb` PCIe bandwidth; `iet` power;
       `mem` GPU memory; `babel` BabelStream; `tst` test; `pulse` `check`; **XGMI /
       Infinity Fabric** testing `check PBQT / Babel / TransferBench current config`;
       **rocm_bandwidth_test** — <https://github.com/ROCm/rocm_bandwidth_test>;
       **RDC** ROCm Data Center tool — <https://github.com/ROCm/rdc>; `rdc`;
       **amd-smi**; **rocm-smi**; `amd-smi ras`; `amd-smi diag`; `amd-smi health` `check`;
       `amd-smi metric`; `amd-smi list`; `amd-smi partition`; `amd-smi topology`;
       `rocm-smi --showecc`; `rocm-smi --showras`; `rocm-smi --showclocks`;
       `rocm-smi --showtemp`; `rocm-smi --showpower`; `rocm-smi --shownvlink` `check`;
       `rocminfo`; `rocm-bandwidth-test`; `rocm-bandwidth-test` alias `check`;
       **RCCL tests** — <https://github.com/ROCm/rccl-tests>; `all_reduce_perf`;
       `all_gather_perf`; `reduce_scatter_perf`; `alltoall_perf`; `broadcast_perf`;
       `sendrecv_perf`; check correctness + performance + hangs + link + XGMI +
       Infinity Fabric + NIC + NUMA + XCD / AID + NPS + SPX / DPX / CPX / QPX +
       checkpoint; **HPL**; **HPL-MxP**; **HPCG**; **DGEMM**; **STREAM**; **AMD Instinct
       acceptance** `check`; **ROCm reliability** `check`.
     - **Intel + other accelerator acceptance.** **Intel Gaudi `hl_qual`**; **Habana
       Labs Qualification Tool**; Gaudi Qualification Library —
       <https://docs.habana.ai/en/latest/Management_and_Monitoring/Qualification_Library/index.html>;
       `hl_qual`; `hl-smi`; `hl-smi -q` `check`; **Gaudi diagnostics**; HCCL tests;
       **Intel Gaudi software**; **Gaudi memory**; **Gaudi NIC**; check current names +
       version. **Intel XPU / GPU**; `xpu-smi`; `xpumcli`; `xpu-smi diag`;
       `xpu-smi test` `check`; `sycl-ls`; `clinfo`; `vulkaninfo`; `intel_gpu_top`;
       **IGT GPU Tools**; **Intel Cluster Checker**; **Intel Memory Latency Checker**
       `mlc`; **Intel VTune**; check. **Arm**; **Qualcomm**; **Apple**; **FPGA**;
       **Cerebras**; **Groq**; **SambaNova**; **Tenstorrent** `tt`; **TT-Metalium**
       tests; `tt-smi` `check`; **Graphcore** `gc`; **IPU diagnostics**; check vendor
       acceptance suites + vendor manuals + Hot Chips + RMA + OCP.
     - **CPU + memory acceptance.** **memtest86**; **memtest86+**; **memtester**;
       **stressapptest**; **stress-ng**; **sysbench**; **Prime95**; **Linux `memtest`
       boot**; **AMD μProf**; **Intel Memory Latency Checker `mlc`**; **STREAM**;
       **Linux `perf`**; **`numactl`**; **`hwloc`**; **`numastat`**; **`numactl -H`**;
       **Linux RAS**; **`rasdaemon`**; **`mcelog`**; **`edac`**; **`EDAC`**; **CPER**;
       **APEI**; **IPMI**; `ipmitool`; **BMC**; **OpenBMC**; **Redfish**; **`dmidecode`**;
       `dmesg`; `journalctl`; `syslog`; **page retire**; **memory scrub**; **memory
       test**; **checkpoint + restore**; **multi-socket**; **NUMA**; **hugepages**;
       **CXL**; **memory pool**; check accuracy + retention + read / write + address
       sweep + pattern + temperature + NUMA + contamination + silent corruption. **Memory
       failure vs. CPU failure vs. NUMA failure vs. packaging failure** separate.
       **Storage**; `fio` + `fio --verify`; `badblocks`; `smartctl`; `nvme`;
       `nvme self-test`; `nvme smart-log`; `nvme-cli`; `nvme sanitize` `dangerous`;
       `SMART`; `f3`; `memtester`; `stressapptest`; checkpoint; restore; check storage
       vs. memory; don't destroy data.
     - **NIC + network + fabric acceptance.** **`perftest`**; `ib_write_bw`; `ib_read_bw`;
       `ib_send_bw`; `ib_send_lat`; `ib_write_lat`; `ib_read_lat`; `ib_atomic_bw`;
       `ib_atomic_lat`; **`rping`**; `fi_pingpong`; `fi_info`; `fi_rdm_pingpong`
       `check`; **`rdma`**; `rdma link`; `rdma dev`; `ibv_devinfo`; `ibstat`;
       `iblinkinfo`; `ibnetdiscover`; `ibqueryerrors`; `ibping`; `ibsysstat`;
       `ibdiagnet`; `ibdiag`; `ibdiagpath`; `ibcheck*`; `perfquery`; `ibdiagnet`;
       `mlnx_perf`; `mst`; `mstflint`; `mlxconfig`; `mlxfwmanager`; `mlxlink`;
       `mlxdump`; `mlxcables`; `mlxreg`; **DOCA**; `doca`; `doca_bench` `check`;
       **RDMA Core**; `libibverbs`; `librdmacm`; `libfabric`; `UCX`; `ucx_perftest`;
       **MPI**; `mpi`; **OSU Micro-Benchmarks** — <https://mvapich.cse.ohio-state.edu/benchmarks/>;
       `osu_latency`; `osu_bw`; `osu_bibw`; `osu_message_rate`; `osu_mbw_mr`;
       `osu_multi_lat`; `osu_multi_bw`; `osu_allreduce`; `osu_alltoall`; `osu_allgather`;
       `osu_bcast`; `osu_reduce`; `osu_reduce_scatter`; `osu_barrier`; `osu_gather`;
       `osu_scatter`; `osu_get_bw`; `osu_put_bw`; `osu_get_lat`; `osu_put_lat`;
       `osu_acc_lat`; `osu_get_acc_lat` `check`; **Intel MPI Benchmarks** `IMB`;
       **`iperf3`**; `iperf`; `netperf`; `sockperf`; `ping`; `mtr`; `traceroute`;
       `tcpdump`; `tshark`; `nstat`; `sar`; `ifstat`; `ss`; `netstat`; `dropwatch`;
       `ethtool`; `ethtool -S`; `ethtool -t <if> online`; `ethtool -t <if> offline`
       `check disruptive`; `ethtool -m`; `ethtool -e`; `ethtool -d`; `ethtool --show-fec`;
       `ethtool --set-fec` `check`; `ethtool --identify`; `ip -s link`; `ip monitor`;
       **Ethernet self-test**; **PRBS**; **BERT**; **FEC**; **pre-FEC BER**; **post-FEC
       BER**; **FEC stress**; **CRC**; **FCS**; **symbol error**; **lane error**;
       **LOS**; **LOL**; **FEC exhausted**; **FEC correction**; **eye scan**; **OTDR**;
       **optical power**; **optical telemetry**; **CPO telemetry**; **cable pull**
       `safe only`; **link flap test** `safe only`; **transceiver test**; **fabric
       manager**; **subnet manager**; **OpenSM** `check`; **InfiniBand fabric
       validation**; **fabric diagnostics**; **CXL**; **PCIe**; **PCIe AER**; **Linux
       PCIe**; `aer-inject` `dangerous`; `einj` `dangerous`. Check **packet loss**;
       **packet reorder**; **packet duplication**; **packet corruption**; **retransmission**;
       **timeout**; **congestion**; **PFC**; **ECN**; **DCQCN**; **adaptive routing**;
       **packet spraying**; **multi-rail**; **multi-plane**; **QoS**; **fairness**;
       **ordering**; **exactly-once**; **accuracy**; **hangs**; **RDMA reliable
       connection recovery**; **NCCL recovery**; **checkpoint restart**; check cloud
       networking + NIC + DPU + NIC + switch + optical + link + FEC + telemetry +
       reliability + serviceability + replacement + RMA + source. **Link flapping +
       network link flapping + other hardware failure modes** map here + RAS.
     - **CXL + memory-pool acceptance.** `cxl`; `cxl list`; `cxl create-region`;
       `cxl destroy-region` `check`; `cxl enable-region`; `cxl disable-region`;
       `ndctl`; `daxctl`; `memkind`; `fio`; `memtest`; `numactl`; `hwloc`;
       `numa_balancing`; `migrate_pages`; `move_pages`; `rasdaemon`; PCIe AER; CXL RAS;
       `malloc`; `mmap`; `DAX`; `memory hot-add`; `memory hot-remove`; `memory hotplug`;
       **CXL memory test**; **CXL pooled memory test**; **multi-host**; **fault
       isolation**; checkpoint; restore; accuracy; capacity + bandwidth + latency +
       NUMA + retention + ECC + poison + revocation + key + security + confidentiality;
       check vendor + current CXL revision + Linux + cloud. **Memory extension** +
       **memory pools** + **memory disaggregation** testing maps here + page-size +
       migration + coherence + link bandwidth.
     - **RAS + reliability + availability + serviceability acceptance.** Run **burn-in**;
       **soak test**; **stress test**; **stress-ng**; **stressapptest**; **GPU Burn**;
       **HPL**; **NCCL**; **nvbandwidth**; **network stress**; **memory stress**;
       **thermal**; **power**; **aging**; **retention**; **read / write**; **scrub**;
       **ECC injection** `safe`; **uncorrectable ECC injection** `safe`; **poison
       injection** `safe`; **memory address injection** `safe`; **aer-inject** `safe
       isolated`; **einj** `safe isolated`; **Xid injection** `check`; **GPU reset**
       `safe`; **GPU hang test** `safe`; **kernel timeout**; **checkpoint kill**;
       **checkpoint restore**; **checkpoint corruption**; **restore kill**; **process
       kill**; **node kill** `safe`; **NIC reset** `safe`; **switch port reset** `safe`;
       **cable pull** `safe`; **transceiver pull** `safe`; **link flap injection** `safe`;
       **lane drop** `safe`; **FEC stress**; **packet loss**; **packet reorder**;
       **packet duplication**; **packet corruption**; **power event** `safe`; **thermal
       event** `safe`; **fault injection**; **RAS tests**; **RMA test**; check corrected
       vs. uncorrectable; recover vs. fail; accuracy after recovery; checkpoint validity;
       **checkpoint restore testing**; **checkpoint restore accuracy**; **checkpoint
       integrity**; **checkpoint replication**; **checkpoint recovery**; **failover**;
       **failback**; **re-attestation**; **scrub**; **secure erase**; **replacement**;
       **FRU**; **field replacement**; check logs + telemetry + CPER + Xid + ECC +
       silent data corruption + silent numerical error + memory ordering + coherence +
       checkpoint consistency.
     - **Cloud + OEM + OCP + vendor acceptance.** **AWS** GPU / NIC / Trainium /
       EFA / NCCL checks; `nccl-tests`; `rccl-tests`; `efa` `check`; `aws` checks;
       **Azure** GPU + ND + Confidential + InfiniBand + EFA equivalent `check`;
       **Google Cloud** GPU quick starts + TPU checks; **Oracle Cloud Infrastructure
       GPU Quick Starts** — verified `docs.oracle.com` link; includes hardware
       configuration + OS + drivers + verification + benchmarks + health + issue
       diagnosis + approved images + Kubernetes + advanced configurations; **IBM**
       acceptance; **NVIDIA DGX** acceptance; **NVIDIA AI Enterprise**; **AMD Instinct
       Customer Acceptance** verified `instinct.docs.amd.com`; **Intel Gaudi** `hl_qual`;
       **Supermicro**; **Dell**; **HPE**; **Lenovo**; **Quanta**; **Cisco**;
       **Broadcom**; **Marvell**; **Arista**; **NVIDIA Spectrum**; **Corning**;
       **OCP** Open Compute Project acceptance + hardware validation; **OCP-Diag**
       `check`; **JEDEC**; **PCI-SIG**; **CXL Consortium**; **InfiniBand Trade
       Association**; **Ethernet Alliance**; **Ultra Ethernet Consortium**; **MLPerf** /
       **MLCommons** `check not hardware fault test`; **OEM diagnostic tools** `check`.
   - **Failure semantic tests.** Corrected ECC injection; uncorrectable ECC injection;
     memory address injection; poison injection; packet drop injection; packet reorder;
     packet duplication; packet corruption; link flap injection; lane drop; FEC stress;
     cable pull; transceiver pull; NIC reset; switch port reset; GPU reset; Xid injection;
     GPU hang; thermal event; power event; checkpoint kill; restore kill; process kill;
     node kill; rack power loss; reliability tests; long soak; stress; burn-in; recovery
     tests; accuracy after recovery; cluster-scale test; don't run destructive fault
     injection on shared / production / unrecoverable hardware; mark `unverified`.
   - **Metrics.** MTBF; MTTF; MTTR; FIT; DUE; SDC; corrected error rate; uncorrected
     error rate; error accumulation; retired pages; remapped rows; memory sparing;
     availability; uptime; downtime; service time; incident count; blast radius; job
     failure rate; checkpoint overhead; recovery time; restore time; re-execution time;
     data loss; accuracy loss; tail latency; p99; **perf**; **perf/W**; **perf/area**;
     **perf/$**; perf/TCO; reliability per cost; reliability per watt; check tradeoffs.
19. **Analyze security, trusted computing, confidentiality, and integrity.** Cover hardware
   + firmware + software roots of trust; what hardware provides; what software must enforce;
   what confidentiality / integrity / authenticity / attestation / isolation guarantees are
   claimed; what is inside vs. outside the trusted computing base; threat model; adversary;
   physical vs. remote; malicious user; malicious tenant; malicious cloud operator;
   malicious vendor; compromised OS; compromised hypervisor; compromised container;
   compromised NIC; compromised switch; compromised memory; compromised checkpoint;
   compromised model; compromised KV; compromised logs; compromised telemetry;
   compromised firmware; compromised supply chain; side channels; recovery; revocation;
   key management; debugging; serviceability; cloud; on-prem; edge; performance / accuracy /
   reliability tradeoffs; `hwaccel/` software-side **memory-safety + kernel + driver +
   runtime** findings are relevant but are not a substitute for hardware security review.
   - **Trusted computing fundamentals.** **Trusted Platform Module (TPM)**; TPM 1.2; TPM
     2.0; **root of trust**; **RTM**; **RTR**; **RTS**; **RTU**; **CRTM**; **secure boot**;
     **verified boot**; **measured boot**; **SRTM**; **DRTM**; **measurement**; **event
     log**; **PCR**; **Platform Configuration Registers**; **hash chain**; **firmware
     measurement**; **BIOS / UEFI measurement**; **bootloader**; **kernel measurement**;
     **initramfs**; **root filesystem**; **TPM quote**; **TPM attestation**; **remote
     attestation**; **local attestation**; **attestation report**; **attestation evidence**;
     **appraisal policy**; **verifier**; **attester**; **relying party**; **challenge**;
     **nonce**; **freshness**; **identity**; **endorsement key**; **attestation key**;
     **storage root key**; **sealing**; **unsealing**; **sealed secrets**; **TPM NV**;
     **certificate**; **PKI**; **vendor PKI**; **key hierarchy**; **key provisioning**;
     **key injection**; **key rotation**; **key revocation**; **key wrapping**; **secret
     provisioning**; **secret store**; **KMS**; **HSM**; **secure key storage**;
     **eFuse**; **OTP**; **fuse**; **PUF**; **unique device secret**; **lifecycle**;
     **manufacturing**; **provisioning**; **RMA**; **recovery**; **rollback protection**;
     **anti-rollback**; **version**; **firmware signing**; **secure update**; **signed
     firmware**; **verified update**; **revocation**; **secure supply chain**;
     **hardware provenance**; **counterfeit**; **tamper**; **anti-tamper**; **tamper
     evidence**; **tamper response**; **physical security**; **scrub**; check cloud
     customer vs. cloud provider responsibility.
   - **CPU trusted execution + confidential computing.** **TEE**; trusted execution
     environment; confidential computing; confidential VM; CVM; confidential container;
     **Confidential Containers**; sandbox; microVM; **Kata Containers**; **SEV**;
     **AMD SEV**; **AMD SEV-ES**; **AMD SEV-SNP**; **AMD SME**; **AMD PSP**; **AMD TSM**;
     **memory encryption**; **memory integrity**; **address encryption**; **key per VM**;
     **key per tenant**; **key per process**; **key per CVM**; **key per chiplet** `check`;
     **Intel SGX**; SGX enclave; SGX attestation; SGX sealing; SGX TCB; SGX TCB recovery;
     **Intel TDX**; TDX trust domain; TDX attestation; TDX key; TDX memory encryption;
     TDX memory integrity; **Intel TXT**; **Intel TME**; **Intel TME-MT**; **Intel MKTME**;
     multi-key total memory encryption; **Intel Key Locker**; **Intel SDM**; **Arm TrustZone**;
     **Arm SEL**; **Arm CCA**; Confidential Compute Architecture; realm; realm world;
     secure world; normal world; RMM; trusted services; **OP-TEE**; secure monitor;
     firmware; hypervisor; VM; container; runtime; kernel; driver; check exact hardware +
     microcode + firmware + OS + hypervisor + cloud requirements + supported instance.
   - **Confidential GPU + accelerator.** NVIDIA Confidential Computing; NVIDIA confidential
     VM; confidential GPU; NVIDIA Hopper H100; NVIDIA Blackwell; NVIDIA Confidential
     Computing deployment; NVIDIA Attestation; NVIDIA Attestation SDK; `nvidia-attester`;
     NVIDIA `nvtrust`; NVIDIA GPU attestation; CPU + GPU attestation; secure GPU boot;
     GPU firmware measurement; GPU secure update; GPU root key; GPU key; **GPU memory
     encryption**; encrypted GPU memory; HBM encryption; GPU + CPU encryption; encrypted
     PCIe; **PCIe IDE**; PCIe Integrity + Data Encryption; **PCIe TDISP**; Trusted Device
     Interface Security Protocol; **PCIe TEE Device Interface Security Protocol**;
     **CXL** security; CXL encrypted memory; CXL attestation; CXL key management;
     CXL secure sharing; CXL pooled memory isolation; **GPU-to-GPU encryption**; NVLink
     encryption `reported`; NVLink C2C encryption `check`; NCCL encrypted collectives
     `check`; **GPUDirect RDMA** encryption check; check what happens on reset, recovery,
     Xid, checkpoint restore, GPU reset, partitioning, MIG, SR-IOV, multi-tenant, chiplet;
     check whether trusted computing protects weights / activations / KV / prompts /
     outputs / checkpoint / logs / traffic / metadata / debug; check whether accuracy +
     performance + latency + perf/W + perf/$ + perf/area change; check whether
     trusted computing blocks NUMA / chiplet / co-packaged / optical / in-memory hardware
     benefits or requires encrypted data movement.
   - **Memory confidentiality + integrity.** Memory encryption; confidential memory;
     **ECC vs. security**; integrity protection; replay protection; **MAC**; message
     authentication code; **integrity tree**; **Merkle tree**; **counter**; nonce;
     counter replay; cut-and-paste; splicing; remapping; alias; address remapping;
     **memory poisoning**; **data remanence**; **cold boot**; **memory dump**; **DMA
     attack**; **DMA remapping**; **IOMMU**; **ACS**; **PCIe ACS**; **SR-IOV**; **VFIO**;
     **IOMMUFD**; **PASID**; **ATS**; **PRI**; **RID**; **TLP**; **DMA-BUF**;
     **RDMA** memory safety; **RDMA verbs** protection; **memory registration**; pinned
     memory; shared memory; peer memory; `rkey`; `lkey`; `mkey`; `qkey`; `pkey`;
     protection domains; **IBV_ACCESS_LOCAL_WRITE**; **IBV_ACCESS_REMOTE_READ**;
     **IBV_ACCESS_REMOTE_WRITE**; **IBV_ACCESS_REMOTE_ATOMIC**; **IBV_ACCESS_MW_BIND**;
     `ibv_reg_mr`; `ibv_dereg_mr`; `ibv_alloc_pd`; `ibv_alloc_dm`; check memory window
     scope + access rights + revocation + lifetime + `fork` + COW + user / kernel + peer +
     GPU + CPU + NIC + chiplet + remote + cloud; check host DRAM + accelerator HBM + SRAM
     + CXL + disaggregated + pooled + shared + checkpoint + KV + in-memory + PIM + analog
     memory encryption feasibility + impact on precision + impact on accuracy.
   - **Data in transit + network security.** TLS; mutual TLS; IPsec; MACsec; secure
     Ethernet; encryption; integrity; authentication; replay protection; QoS vs. security;
     **InfiniBand security**; **RoCE security**; **RDMA security**; **RDMA over Converged
     Ethernet**; **RoCEv2**; PFC + security; congestion vs. confidentiality; **Spectrum-X**
     security; **Ultra Ethernet**; **CPO**; **optical** links; check whether optical
     interconnects change confidentiality or merely physical layer; **NIC**; **DPU**;
     **IPU**; **SmartNIC**; in-network computing; **SHARP**; **NVLS**; in-network
     reduction + confidentiality / accuracy; **NCCL**; **RCCL**; **NVSHMEM**; `rocSHMEM`;
     `NIXL`; **KV transfer**; KV cache encryption; KV cache integrity; KV-aware routing;
     session isolation; tenant isolation; key exchange; certificate rotation; secret
     injection; audit logging; secure telemetry; telemetry confidentiality; check network
     namespace; firewall; security group; ACL; fabric manager; subnet manager; admin;
     control plane; data plane; management plane; check cloud + on-prem + edge.
   - **Confidential AI workloads.** Model confidentiality; model integrity; weights;
     weights protection; **checkpoint confidentiality**; checkpoint integrity; activations;
     hidden states; KV cache; KV cache encryption; KV cache sharing; KV pooling; KV
     migration; prompts; outputs; embeddings; retrieval; retrieval corpus; RAG; session
     data; tool calls; agentic state; agent sandbox; code execution; user data; tenant
     data; secrets; API keys; cloud credentials; **training**; fine-tuning; inference;
     serving; quantization; calibration; hardware-aware training; on-prem; cloud; edge;
     hybrid; multi-tenant; multi-model; **model theft**; **weight exfiltration**;
     **prompt leakage**; **output leakage**; **membership inference**; **model inversion**;
     **data poisoning**; **model poisoning**; **backdoors**; **supply chain attack**;
     **checkpoint poisoning**; **firmware attack**; **side-channel attack**; **covert
     channel**; **cache attack**; **memory attack**; **NUMA**; **chiplet**; **cross-die**;
     **DRAM**; **HBM**; **SRAM**; **Flash**; **ReRAM**; **PCM**; **analog noise**;
     **in-memory compute**; **PIM**; **CXL**; **memory pool**; **optical**; **NIC**;
     **storage**; **logs**; **profiling**; **debug**; **JTAG**; **BMC**; check which
     guarantees remain when sharing hardware / memory / cache / NIC / network / rack /
     cluster / cloud.
   - **Side channels + physical attacks.** **Spectre**; **Meltdown**; **L1TF**; **MDS**;
     **Foreshadow**; **RDCL**; **cache side channel**; **timing side channel**; **power
     side channel**; **EM side channel**; **acoustic**; **optical**; **thermal**;
     **row hammer**; **RAMBleed**; **DRAMA**; **cross-VM**; **cross-tenant**;
     **cross-process**; **cross-core**; **cross-die**; **NUMA**; **shared cache**;
     **shared memory**; **shared NIC**; **shared HBM**; **memory bandwidth contention**;
     **scheduling**; **branch prediction**; **speculative execution**; **prefetch**;
     **DVFS**; **frequency scaling**; **temperature**; **voltage**; **glitch**; **fault
     injection**; **laser**; **electromagnetic**; **probe**; **JTAG**; **debug port**;
     **RMA**; **tamper**; check hardware + microcode + firmware + OS + scheduler +
     workload mitigations + performance cost + accuracy + availability + serviceability.
   - **Trusted computing + RAS + security interactions.** Poison vs. confidentiality;
     ECC vs. integrity; checkpoint encrypted + verified; scrub + key rotation; reset +
     re-attestation; recovery + trusted state restore; secure checkpoint; secure reset;
     scrub memory; key revocation; compromised tenant; contamination; quarantine; fault
     isolation; secure erase; memory sanitization; replacement; re-attestation; cluster
     recovery; RMA; failure + security tradeoffs; check `RAS` + `MIG` + `NPS` + `CXL`
     partitioning + `NUMA` + chiplet + cloud provider isolation.
   - **Security manuals + source checks.** Find vendor **hardware security** +
     **trusted computing** + **confidential computing** + **attestation** + **memory
     encryption** + **secure boot** + **firmware update** + **RAS** + **errata** docs:
     Intel SDM; Intel SGX; Intel TDX; Intel TME; Intel TXT; Intel ISE; Intel security
     guides; AMD SEV; AMD SEV-SNP; AMD PSP; AMD TSM; AMD confidential computing;
     AMD memory encryption; AMD RAS; AMD Instinct security; NVIDIA Confidential Computing;
     NVIDIA Attestation; NVIDIA secure boot; NVIDIA firmware update; NVIDIA GPU
     confidential computing; NVIDIA CC; NVIDIA H100 / Blackwell confidential; NVIDIA
     GPU Operator; NVIDIA DOCA; Arm TrustZone; Arm CCA; OP-TEE; TPM; PCIe TDISP;
     PCIe IDE; CXL; UCIe secure chiplets; TSMC; packaging; supply chain; cloud provider
     confidential VM docs; AWS Nitro; AWS Nitro Enclaves; AWS KMS; Azure Confidential
     Computing; Azure CVM; Azure Attestation; Azure Confidential GPU; Google Confidential
     Computing; Google Confidential VM; Google Confidential GPU; Oracle Confidential
     Computing; check `reported`, `estimate`, `unverified`.
   - **Verified source starting points.** NVIDIA Confidential Computing —
     <https://docs.nvidia.com/confidential-computing/>; NVIDIA Attestation —
     <https://docs.nvidia.com/attestation/>; NVIDIA Attestation SDK —
     <https://github.com/NVIDIA/attestation-sdk>; NVIDIA Confidential VMs —
     <https://docs.nvidia.com/confidential-computing/virtual-machines/>; Linux PCIe AER —
     <https://docs.kernel.org/PCI/pcieaer-howto.html>; PCI-SIG TDISP ECN listing
     — <https://pcisig.com/PCI%20Express/ECN/Base/TEEDeviceInterfaceSecurityProtocol>;
     PCIe specification index — <https://pcisig.com/specifications>;
     CXL Consortium security references — <https://computeexpresslink.org/>; check current
     revision + vendor normative documents before relying on details.
   - **Cloud provider security + confidentiality + trusted-computing roadmap.** Check AWS,
     Azure, Google Cloud, Oracle, IBM, Alibaba, Tencent, Huawei + others; confidential
     VM; confidential container; confidential GPU; trusted execution; hardware attestation;
     secure boot; memory encryption; data in use; data at rest; data in transit; customer-
     managed keys; cloud KMS; HSM; secret manager; key provisioning; remote attestation;
     tenant isolation; secure sandbox; region; instance type; GPU SKU; MIG; partitioning;
     CXL; memory pool; NIC; DPU; optical; checkpoint; model serving; agentic; private
     cloud; on-prem; edge; shipping vs. preview vs. planned vs. `unverified`; actual
     adoption issues + named customer reports `reported`; refer to **Major cloud provider
     adoption + roadmap** + **Adoption issue log**.
20. **Analyze hardware + software performance counters + profiling instrumentation.** Require
   explicit discussion for every CPU, GPU, accelerator, systolic, tensor-core, dataflow,
   in-memory, PIM / PNM, analog, 1-bit, ternary, FP4 / FP8 / low-precision, NIC, SmartNIC,
   DPU, switch, CPO / optical, fabric, memory-controller, SRAM / DRAM / LPDDR / HBM /
   NVMe / Flash, CXL, memory-pool, chiplet, multi-die, NUMA, embedded, edge, cloud,
   on-prem, datacenter, multi-tenant, checkpoint, restore, KV, prefill / decode, training,
   inference, retrieval, RAG, MoE, agentic, CPU-device, device-device, link, power,
   thermal, RAS, reliability, security, hardware-failure + acceptance testing design.
   **Discussion + master comparison**, not just lists.
   - **Counter taxonomy.** **Hardware performance counters**; architectural + micro-
     architectural; **PMU**; per-core + uncore; **performance monitoring unit**; event
     count + cycle + instruction + request + completion + occupancy + stall + sample +
     trace + telemetry + log + RAS + ECC + error + power + thermal + frequency + current +
     voltage + temperature + memory + link + network + cache + TLB + page + migration +
     checkpoint + restore + accuracy + numerical + reliability + security + scheduling;
     **event**; event name + alias + event code + event encoding + `umask` + `cmask` +
     `edge` + `invert` + `any` + filter + extension + event scheduling + event groups +
     event leader + pinned + exclusive + shared + per-process + per-CPU + per-thread +
     per-die + per-chiplet + per-NUMA + per-device + per-MIG + per-SR-IOV + per-tenant;
     **hardware vs. software events**; OS + kernel + runtime + driver + framework + app +
     instrumentation + `bpftrace` + eBPF + `ftrace` + `tracefs` + `sysfs` + `debugfs` +
     `NVTX` + `CUPTI` + `ROCm` + `OpenTelemetry` + `Prometheus` + logs `separate`;
     **event counts vs. derived metrics**; **aggregate vs. per-event**; **sampled vs.
     counted**; **traced vs. timed**; **reported vs. estimate vs. unverified**.
   - **Units + scope + formula + attribution.** Instructions retired vs. instructions issued;
     `IPC`; `CPI`; `MIPS`; cycles; seconds; nanoseconds; microseconds; milliseconds;
     bytes; bytes/sec; packets; packets/sec; operations; operations/sec; FLOPS; TFLOPS;
     FP4 / FP8 / FP16 / BF16 / TF32 / FP32 / FP64; tensor-core + MMA + matrix utilization;
     `occupancy`; `warp`; `wave`; `SM`; `CU`; `XCD`; `AID`; `SIMD`; `VALU`; `MFMA`;
     `L1`; `L2`; `LLC`; `L3`; cache hit / miss + hit rate + miss rate + `MPKI`; `RFO`;
     read-for-ownership; invalidation; eviction; replacement; `dTLB`; `iTLB`; `TLB`;
     page fault; page-table walk; page divergence; page migration; NUMA local + remote;
     memory read + write + refresh + row + bank + channel + rank + stack + die + chiplet +
     controller + queue + retry + scrub + ECC + poison + remapping + failure; PCIe;
     NVLink; NVLink-C2C; CXL; UCIe; Infinity Fabric; XGMI; Ethernet; InfiniBand; RoCE;
     Ultra Ethernet; NIC; DPU; switch; FEC; CRC; symbol + lane + discard + drop + loss +
     error + retry + retransmission + recovery + congestion + PFC + ECN + pause + QoS +
     out-of-order + duplicate + timeout + link + transceiver + optical + CPO + flapping;
     `ethtool`; `ip -s`; `nstat`; `ifstat`; `sar`; `dropwatch`; `perfquery`; `ibdiag*`;
     `rdma`; `mlnx_perf`; `DOCA`; `DCGM`; `nvidia-smi`; `ROCm` `check`; power + energy +
     joules + watts + temperature + throttling + thermal + idle + active + sleep + peak +
     sustained + checkpoint + recovery; `Performance`; `Performance/Watt`;
     `Performance/Area`; perf/$; perf/rack; perf/die; accuracy; reproducibility; latency;
     p50 / p95 / p99; throughput; straggler + imbalance + hotspot + stall + inefficiency;
     `roofline`; **arithmetic intensity**; memory + compute + network + I/O + checkpoint +
     retrieval + KV + expert + tensor + collective + prefill / decode + agentic boundary;
     **derived metric source + numerator + denominator + sampling window + alignment +
     aggregation + correlation + timestamp + clock + wall-clock + CPU + GPU + device +
     process + thread + stream + kernel + range + rank + node + die + chiplet + tenant +
     source + evidence**; don't divide incompatible scope + window + units + event domains.
   - **Counter availability + correctness + reliability + safety.** Check hardware + OS +
     kernel + driver + firmware + microcode + BIOS + vendor + silicon revision + process +
     SKU + cloud + VM + container + MIG + SR-IOV + vGPU + multi-tenant + partition +
     NPS + SPX / DPX / CPX / QPX + cgroup + namespace + Kubernetes + scheduler + quota +
     `CAP_PERFMON`; `CAP_SYS_ADMIN`; `kernel.perf_event_paranoid`; `kernel.nmi_watchdog`;
     `perf_event_open`; `RDPMC`; `MSR`; `msr-safe`; `/proc`; `/sys`; `sysfs`; `tracefs`;
     `debugfs`; privilege + permissions + restriction + security + multi-tenant + data +
     profiling + logs + key + secret + checkpoint + contamination; **check whether counters
     are unsupported**; `not supported`; `unknown`; `not counted`; `not available`; `0`;
     `NaN`; `-1`; `N/A`; `unknown event`; `event alias`; `event name changed`; `firmware
     update`; `silicon stepping`; **event legality + event compatibility + event sharing +
     pinning + multiplexing + scaling + rounding + overflow + wrap + reset + clear + read +
     snapshot + synchronization + atomicity + snapshot + start + stop + flush + epoch +
     timestamp + clock + frequency + DVFS + power + thermal + idle + noise + skew + jitter
     + prefetch + caching + replay + retransmission + reset + warmup + steady-state +
     repeated runs + confidence + reproducibility + accuracy + checkpoint + restore +
     silent numerical error + silent hardware corruption + security + reliability +
     profiling perturbation**; no claim test was run unless it was actually run; `check
     current vendor event list + formula + guide + version + errata + examples + source`.
     Performance counters **measure**, not by themselves prove **hardware correctness**;
     use **acceptance testing + verification + tensorverify + RAS + diagnostic + stress +
     checkpoint accuracy + silent-corruption** separately. `nvbandwidth`, NCCL Tests,
     DCGM, `hl_qual`, ROCm Validation Suite, `memtest`, `fio`, `perftest`, `ibdiagnet`,
     `ethtool`, `nvidia-smi`, `rocm-smi`, `amd-smi`, `rdc`, `hwaccel/`, `tensorverify/`.
   - **Multiplexing + sampling + profiling modes.** Limited physical counters; event
     multiplexing; `time_running`; `time_enabled`; scaled counts; percentage run; `NOT
     COUNTED`; event-group atomic reads; event scheduling; counter sharing; per-core +
     uncore + per-GPU + per-chiplet + per-memory + per-NIC + per-cloud partition;
     sampling period + frequency + trigger + event + instruction + cycle + PC + address +
     memory + latency + cache + branch + `PEBS`; **IBS**; **SPE**; **Arm SPE**; **ETM**;
     **LBR**; **LBS**; **BTS**; **BRBE**; **PC sampling**; instruction sampling; warp
     sampling; **Nsight Compute replay**; kernel replay + kernel-profile replay +
     application replay + hardware replay + **CPU replay** + **GPU replay**; **CUPTI PC
     Sampling**; **CUPTI Profiler API**; **CUPTI Range Profiler**; **ROCm PC sampling**;
     **SQTT**; **RGP**; **GPUView** `check`; instrumentation + ranges + markers +
     `NVTX`; `ROCTX`; **ITT**; `SYCL` + `SYCL profiler` `check`; **XLA** + TensorBoard +
     XProf + TPU profiler `check`; **Neuron** + Neuron profiler + Neuron monitor +
     Neuron top `check`; **NKI** `check`; **TT** + TT-Metalium + Tracy + Watcher `check`;
     **Graphcore PopVision** `check`; **Gaudi `hl_qual` + profiler `check`**; **FPGA**
     cycle + resource + bandwidth + AXI + PCIe + timing + place + route + simulation +
     hardware emulation `check`. Check profiling **overhead**; perturbation; cache + TLB +
     clock + power + thermal + scheduling + synchronization + concurrency + accuracy +
     reproducibility + event + memory + checkpoint + restore + cloud + cost + source +
     **Performance/Watt** + **Performance/Area** + perf/$ + `reported` / `estimate` /
     `unverified`.
   - **Software + system implications.** Required for `hwaccel/`; `tensorverify/`;
     `agentic-ecosystem/`; kernels; GEMM + MMA + tensor + vector + sparse + quantized +
     1-bit + ternary + in-memory + analog + systolic + dataflow + KV + checkpoint + restore;
     CPU + GPU + NIC + NUMA + chiplet + multi-die + CXL + memory-pool + cloud + embedded;
     driver; kernel; compiler; ISA; layout; numerics; accuracy + tolerance + reproducibility;
     memory; page size + large pages + TLB + address translation + page migration +
     fragmentation + coherence + memory ordering + data exclusivity + atomic + race +
     cache + scratchpad + DMA + zero-copy + pinned + registered + unified + peer + remote +
     prefetch + eviction + flush + invalidate + fence + checkpoint + restore; communication;
     NCCL + RCCL + MPI + RDMA + UCX + GPUDirect + NIC + collective + MoE + retrieval +
     agentic + KV + scheduling + batching + async + stream + queue + prefill / decode +
     multi-tenant + MIG + SR-IOV + cloud + container + VM + orchestration + DVFS + power +
     thermal + RAS + reliability + security + failure + recovery + reset + checkpoint +
     restore + checkpoint validation + accuracy + verification; output **source + findings +
     hwaccel findings + tensorverify + agentic-ecosystem**.
   - **Practical tools + verification.**
     - **CPU + Linux.** `perf`; `perf list`; `perf stat`; `perf record`; `perf report`;
       `perf top`; `perf annotate`; `perf mem`; `perf c2c`; `perf kmem`; `perf lock`;
       `perf sched`; `perf trace`; `perf probe`; `perf script`; `perf inject`; `perf diff`;
       `perf bench`; `perf test`; `perf_event_open`; **PAPI**; `papi_avail`; `papi_native_avail`;
       `papi_component_avail`; `papi_command_line`; `papi_cost`; **LIKWID**; `likwid-perfctr`;
       `likwid-topology`; `likwid-powermeter`; **Intel VTune**; `vtune`; **AMD μProf**;
       `AMDuProf`; **Arm Streamline**; **Perfetto**; **Sysprof**; **OProfile**; **gprof**;
       **Valgrind Callgrind**; `mpstat`; `pidstat`; `iostat`; `vmstat`; `numastat`; `sar`;
       `numactl`; `hwloc`; `strace`; `ltrace`; `strace`; `bpftrace`; `bcc`; `ftrace`;
       `trace-cmd`; **Apple Instruments**; **Windows Performance Toolkit**; check vendor +
       event + version + permissions + cloud + container + accuracy + overhead. Common CPU
       events `instructions`; `cycles`; `branches`; `branch-misses`; `cache-references`;
       `cache-misses`; `L1-dcache-loads`; `L1-dcache-load-misses`; `LLC-loads`;
       `LLC-load-misses`; `dTLB-loads`; `dTLB-load-misses`; `iTLB-loads`; `iTLB-load-misses`;
       `page-faults`; `minor-faults`; `major-faults`; `context-switches`; `cpu-migrations`;
       `stalled-cycles-frontend`; `stalled-cycles-backend`; **TopDown**; **Retiring**;
       **Frontend**; **Backend**; **Bad Speculation**; **Fetch**; **Decode**; **Execution**;
       `cycles` + `instructions` `check`; don't assume every alias is supported.
     - **NVIDIA GPU.** **Nsight Compute** `ncu`; `ncu-cli`; `nv-nsight-cu-cli`; `ncu
       --query-metrics`; `ncu --list-metrics`; `ncu --list-sets`; `ncu --list-sections`;
       `ncu --set`; `ncu --section`; `ncu --metrics`; `ncu --kernel-name`; `ncu
       --launch-skip`; `ncu --launch-count`; `ncu --replay-mode`; `ncu --cache-control`;
       `ncu --clock-control`; `ncu --export`; `ncu --import`; `ncu --csv`; `ncu
       --target-processes`; `ncu --check-exit-code`; `ncu --force-overwrite`; **metric
       names + sections + sets + replay + event `check`**; **Nsight Systems** `nsys`;
       `nsys profile`; `nsys stats`; `nsys recipe`; `nsys sessions`; `nvidia-smi`;
       `nvidia-smi dmon`; `nvidia-smi -q`; `nvidia-smi pmon`; `nvidia-smi topo -m`;
       `nvidia-smi nvlink -s`; `nvidia-smi nvlink -e`; `nvidia-smi nvlink -c`; `nvidia-smi
       -q -d ECC`; `nvidia-smi -q -d ROW_REMAPPER`; `nvidia-smi -q -d POWER`; `nvidia-smi
       -q -d TEMPERATURE`; `nvidia-smi -q -d PERFORMANCE`; **CUPTI**; **NVTX**; **DCGM**;
       `dcgmi`; `dcgmi diag`; `dcgmi health`; `dcgmi stats`; `dcgmi nvlink`;
       **DCGM exporter**; `nvidia-driver`; NVIDIA **Fabric Manager**; Xid + NVLink + PCIe +
       ECC + power + thermal + memory + Fabric + reset + recovery + checkpoint `check`;
       **nvbandwidth** + NCCL test output can complement profiling, not replace it; MIG +
       SR-IOV + cloud restrictions + current **Profiling Guide** + **Nsight Compute CLI** +
       **CUPTI** + **NVTX** + **DCGM** + vendor errata.
     - **AMD accelerator.** **ROCm Profiler** `rocprof`; `rocprofv3`; `rocprofiler`;
       **ROCm Profiler SDK** `rocprofiler-sdk`; `rocprofiler-register`; **ROCTracer**;
       **ROCm Compute Profiler** `omniperf` `check`; **ROCm Compute Profiler** `rocprof-compute`
       `check`; **ROCm Systems Profiler** `omnitrace` `check`; **ROCm Systems Profiler**
       `rocprof-sys` `check`; **Radeon GPU Profiler (RGP)**; **GPUView**; `rocprofv3
       --list-avail`; `rocprofv3 --stats`; `rocprofv3 -i`; `rocprofv3 -o`; `rocprofv3 -c`;
       `rocprofv3 --kernel`; `rocprofv3 --runtime`; `rocprofv3 --pmc`; verify current `--help` output + guide + event list; **RDC**;
       **AMD SMI** `amd-smi`; `amd-smi ras`;
       `amd-smi diag`; `amd-smi health`; `amd-smi metric`; `rocm-smi`; `rocm-smi
       --showclocks`; `rocm-smi --showtemp`; `rocm-smi --showpower`; `rocm-smi --showras`;
       `rocm-smi --showecc`; `rocm-smi --shownvlink`; `rocminfo`; **RCCL test**; XGMI;
       Infinity Fabric; XCD / AID; NPS; SPX / DPX / CPX / QPX + current **ROCm Profiling
       Guide** + **rocprofiler-sdk** + vendor event list + MIG check.
     - **Other accelerators + embedded + cloud + fabric + memory.** **Intel Gaudi `hl_qual`**;
       `hl-smi`; **Intel XPU** `xpu-smi`; `xpumcli`; **Intel VTune**; **Level Zero**; **ITT**;
       **SYCL**; **Google Cloud TPU** XProf + TensorBoard + `capture_tpu_profile` `check`;
       `tpu_info` `check`; **AWS Trainium** Neuron + NKI + **HCCL** + NCCL check;
       **Cerebras** + **Groq** + **SambaNova** + **Tenstorrent** + **Graphcore** +
       **d-Matrix** + **FPGA** + **Arm Ethos** + **Qualcomm** + **Apple** + **CXL** +
       **NIC** + **UCIe** + **CPO** + **optical** vendor tools `check`; `ethtool -S`;
       `ethtool -S <if>`; `ethtool --statistics`; `ethtool -t` `check`; `ethtool -m`;
       `ethtool --show-fec`; `ip -s link`; `nstat`; `sar -n DEV`; `sar -n EDEV`; `sar
       -n TCP`; `sar -n ETCP`; `dropwatch`; `tcpdump`; `tshark`; `perftest`; `ib_write_bw`;
       `ib_read_bw`; `ib_send_bw`; `ib_send_lat`; `ib_write_lat`; `ib_read_lat`; `ib_atomic_*`;
       `ibdiagnet`; `ibdiag`; `ibdiagpath`; `ibcheck*`; `ibqueryerrors`; `ibstat`;
       `iblinkinfo`; `ibnetdiscover`; `ibv_devinfo`; `rdma statistic`; `rdma statistic
       show`; `rdma link`; `rdma dev`; `mlnx_perf`; `mst`; `mstflint`; `mlxlink`; DOCA;
       `iperf3`; `netperf`; `sockperf`; `OSU`; `STREAM`; `smartctl`; `nvme`; `fio`; `edac`;
       `rasdaemon`; `mcelog`; `cxl list`; `ndctl`; `daxctl`; `numa_balancing`; `numastat`;
       **OpenTelemetry**; **Prometheus**; **AWS CloudWatch**; **Azure Monitor**; **Google
       Cloud Monitoring**; check **cloud restrictions + MIG + SR-IOV + multi-tenant +
       permissions + cost + sampling + retention + accuracy + checkpoint + restore**.
   - **Validation workflow.** Choose workload + correctness check + accuracy baseline +
     target counter + target hardware + target version + clean environment + topology +
     affinity + NUMA + MIG + cloud + power + cooling + clock + steady state + warmup +
     repeat + controlled + reproducible + checkpoint + restore + checkpoint accuracy +
     hardware + software + firmware + driver + OS + runtime + container + cloud + safety +
     permissions; record **all**; compare per-run + per-die + per-chiplet + per-thread +
     per-process + per-kernel + per-GPU + per-node + per-rank + per-tenant + per-NIC +
     per-memory + per-link; **profile stalls + bottlenecks + hotspots + imbalance + tail
     latency + stragglers + overhead + contention + congestion + bandwidth + latency +
     power + thermal + memory + NUMA + cache + TLB + page + tensor + collective + checkpoint
     + restore + accuracy + reliability + security**; `hwaccel` bug + finding + test +
     checkpoint + `tensorverify` accuracy + `agentic-ecosystem` cloud + deployment +
     source + `unverified`; don't extrapolate from microbenchmarks to production or from
     aggregate to per-event + per-die + accuracy + power + reliability + checkpoint.

### Master performance-counter type comparison across hardware

**One row per hardware class; include actual vendor event names + scope + units + formula +
availability + restrictions + tools + source + verification; use `reported`, `estimate`,
`research`, `shipping`, `planned`, `unsupported`, `unverified`, `check`, `via …`, `—`.**
No claim in this table proves measured performance on a specific shipping SKU.

| Hardware | Counter types + typical events | Scope + granularity | What they measure + formula / diagnostic meaning | Availability + caveats + complications | Profiling tools + source + verification |
|---|---|---|---|---|---|
| **CPU core** | `instructions`, `cycles`, `IPC`, `CPI`, `branches`, `branch-misses`, cache + TLB, stalls, faults, `RFO`, `PEBS`, `IBS`, `SPE`, `LBR`, **TopDown**, power `check`. | Per-thread + per-core + per-process + per-CPU + per-NUMA; per-instruction + per-cycle + per-event samples + aggregate. | Retired + issued work; cache + TLB efficiency; branch prediction; frontend + backend + bad-spec + retiring; page + context + migration; formulas only when scope + window match. | Event lists per CPU + firmware; multiplexing; permissions; container + cloud restrictions; noise; other tenants; `check`. | `perf`, PAPI, LIKWID, Intel VTune, AMD μProf, Arm Streamline; vendor SDM + current `perf list`. |
| **CPU uncore + memory controller + NUMA** | LLC + snoop + directory + coherence + invalidation + home-agent + memory + NUMA + **CHA** + **HA** + **MC** + read + write + refresh + row + bank + channel + scrub + ECC + CXL + PCIe + QoS + power `check`. | Per-socket + per-die + per-chiplet + per-CHA + per-memory-controller + per-channel + per-DIMM `check`; per-NUMA; system + process + kernel scope. | Local + remote traffic; LLC + snoop + directory pressure; row + bank + channel; DRAM + HBM + LPDDR + DDR read + write bytes; bandwidth + latency + conflicts + refresh + errors + throttling + power; per-process attribution `check`. | Uncore event availability + privilege + event sharing + multiplexing; shared + co-tenant traffic; event + formula per CPU + node; `check`. | `perf`, LIKWID, VTune, μProf, vendor uncore profiler; `numactl`, `hwloc`, `numastat`. |
| **GPU CUDA / ROCm** | `SM`, `CU`, `XCD`, `AID`, `warp`, `wave`, `occupancy`, `SMSP`, `SM`, `GPC`, `TPC`, `L1`, `L2`, `MALL`, `LDS`, `cache`, `instruction`, `stall`, `memory`, `tensor`, `SM`, `warp`, `Xid`, `ECC`, `NVLink`, `PCIe`, `power`, `thermal`, `clock`, `Fabric`, `check`. | Per-kernel + per-GPU + per-SM + per-CU + per-XCD + per-AID + per-die + per-thread + per-warp + per-stream + per-process + per-MIG + per-SR-IOV; aggregate + sampled + trace. | Occupancy; instruction issue + retirement; warp / wave divergence; cache + TLB + page + memory + NUMA; shared + tensor + MFMA + FP + INT utilization; `SM`, `CU`, `HBM`, NVLink + PCIe + CXL + remote bandwidth + latency; stalls; accuracy checks separate. | Event names + formula + replay + clock + power + thermal + MIG + SR-IOV + cloud + permissions + hardware + version + firmware + driver + `check`. | Nsight Compute + Systems + CUPTI + NVTX + DCGM + `nvidia-smi`; ROCm Profiler `rocprofv3`, `rocprof`, `rocprofiler-sdk`, `RGP`, `RDC`, `amd-smi`, `rocm-smi`. |
| **Tensor Core + matrix accelerator** | `MMA`, `WGMMA`, `tcgen05`, `mma.sync`, `sm__inst_executed_pipe_tensor_op_*`, `tensor`, `MFMA`, `V_MFMA_*`, `SM`, `CU`, `XCD`, `AID`, `TMEM`, `SBUF`, `PSUM`, `LDS`, `accumulator`, `cache`, `stall`, `memory`, `power`, `thermal`, `check`. | Per-tensor-op + per-kernel + per-SM + per-CU + per-die + per-GPU + per-node; per-dtype + per-tile + per-shape + per-layout check. | Tensor instructions + matrix + FP4 / FP8 / FP16 / BF16 / TF32 / INT + scaling + accumulation + stall + cache + memory + bandwidth + occupancy + utilization + accuracy + reliability; actual **MFU** + **HFU** + utilization `check`. | Counter semantic + event + formula + tile + shape + layout + numeric + accuracy + version + checkpoint + replay + cloud + `check`. | Nsight Compute; ROCm Compute Profiler; TPU + Trainium + vendor profiler `check`. |
| **Systolic array** | Cell + row + column + diagonal + pipeline + MAC + accumulator + operand + scratchpad + SRAM + memory + injection + ejection + stall + idle + active + pipeline + fill + drain + power + thermal + reliability `check`. | Per-cell + per-row + per-column + per-tile + per-array + per-chiplet + per-die + per-kernel + per-workload `check`. | Pipeline + array + operand + accumulator + memory + layout + stall + imbalance + boundary + precision + accuracy + utilization + perf/W + perf/area; don't assume conventional `SM` + `warp` counters. | Likely vendor-specific + hidden + limited + research + `unverified`; check shipping + documentation + access + test + verification + checkpoint. | Vendor systolic profiler `check`; compiler + runtime + RTL + simulator + hwaccel + tensorverify; `research`. |
| **Dataflow + streaming accelerator** | **SBUF**; **PSUM**; accumulator + stream + injection + ejection + pipeline + functional-unit + token + tile + expert + memory + network + stall + idle + backpressure + queue + bandwidth + congestion + accuracy + checkpoint + `check`. | Per-cell + per-function + per-pipeline + per-stream + per-die + per-node + per-kernel + per-workload + per-MoE + per-expert `check`. | Data movement + pipeline + functional-unit + memory + network + backpressure + imbalance + scheduling + layout + accuracy + checkpoint + restore + perf/W + perf/area. | Hardware + vendor + version + profiler + restrictions + verification + cloud + on-prem + edge `check`. | Cerebras + Groq + SambaNova + Graphcore + Tenstorrent + vendor profiler `check`; hwaccel. |
| **In-memory + PIM + PNM** | Bank + row + column + array + controller + data + command + read + write + compute + accumulator + scratchpad + energy + latency + bandwidth + ECC + retention + reliability + accuracy + process + analog `check`. | Per-bank + per-die + per-chiplet + per-stack + per-memory + per-controller + per-command + per-workload `check`. | Traffic reduction + in-situ + in-memory + processing-near-memory + bandwidth + latency + energy + accuracy + numerical + reliability + checkpoint + restore; don't assume conventional DRAM hit/miss means PIM work. | Availability + protocol + layout + packing + numerical + accuracy + reliability + verification + vendor + research + shipping `check`. | Vendor + ROCm + DIMC + SK Hynix AiM + Samsung + ReRAM + FeFET + PCM `check`; `research`. |
| **Analog AI / CIM** | DAC + ADC + conductance + current + voltage + slicing + scale + accumulation + noise + variation + mismatch + drift + calibration + accuracy + energy + latency + retention + ECC + saturation + checkpoint `check`. | Per-crossbar + per-tile + per-array + per-bank + per-die + per-chiplet + per-operation + per-workload `check`. | Analog MVM + accumulation + quantization + scaling + calibration + accuracy + noise + variation + retention + reliability + perf/W + perf/area; can't infer accuracy from utilization. | Counters + accuracy + hardware + calibration + verification + reliability + version + shipping + research + `unverified`. | Vendor analog profiler `check`; hwaccel + tensorverify accuracy + stress + test + checkpoint. |
| **1-bit + ternary** | Binary `{0,1}`; `{-1,+1}`; ternary `{-1,0,+1}`; XNOR + popcount; AND + popcount; conditional add + skip; scales + accumulator + packing + sparsity + stall + memory + instruction + energy + accuracy `check`. | Per-bit + per-trit + per-packed-word + per-kernel + per-array + per-chiplet + per-GPU + per-node `check`. | Instruction count + bit + trit density + XNOR + popcount + add + sub + skip + accumulator + scale + sparsity + memory + bandwidth + energy + accuracy + reliability; don't infer native acceleration from software emulation. | Native vs. emulated + hardware + accuracy + layout + verification + shipping + cloud + edge + `check`. | Native vendor + BitNet + compiler + profiler `check`; hwaccel + tensorverify. |
| **NIC + SmartNIC + DPU + RDMA + NIC fabric** | Packet + byte + frame + descriptor + queue + drop + loss + error + retry + retransmission + CRC + FCS + FEC + symbol + lane + discard + congestion + PFC + ECN + QoS + out-of-order + duplicate + timeout + latency + bandwidth + `RDMA` + `GPUDirect` + `offload` + `checkpoint`. | Per-port + per-lane + per-queue + per-flow `check`; per-PID `check`; per-process `check`; per-GPU + per-NIC + per-switch + per-node + per-cloud check. | Packet + byte + bandwidth + latency + message rate + congestion + loss + retry + recovery + ordering + checkpoint + restore accuracy + offload + CPU + NIC + GPU + memory + NIC-GPU + NIC-memory + remote + pool + cloud + agentic boundary. | Event + firmware + driver + cloud + MIG + permissions + checkpoint + restore + source `check`. | `ethtool -S`, `ip -s`, `nstat`, `dropwatch`, `perftest`, `ib*`, `rdma`, `mlnx_perf`, `DOCA`, `ROCE`, `OpenSM`, `Prometheus`, `DCGM`. |
| **Switch + network fabric + optical + CPO** | Port + lane + FEC + BER + pre-FEC + post-FEC + CRC + symbol + LOS + LOL + temperature + optical + power + bias + wavelength + congestion + drop + loss + retry + retransmission + link + flap + QoS + PFC + ECN + adaptive + packet-spray + recovery. | Per-port + per-lane + per-switch + per-link + per-rail + per-plane + per-pod + per-rack + per-fabric + per-GPU + per-node check. | Pre-FEC + post-FEC + link + retransmission + congestion + ordering + reliability + latency + bandwidth + straggler + recovery + checkpoint + accuracy + availability; optical + electrical + link + package check. | Firmware + tools + restrictions + test + replacement + checkpoint + verify + `check`. | `ethtool`, `mlnx_perf`, `mlxlink`, `DOCA`, `ibdiagnet`, `ibqueryerrors`, `perfquery`, `iblinkinfo`, OTDR + BERT + `check`. |
| **SRAM + DRAM + LPDDR + HBM + NVMe + Flash memory** | Capacity + bandwidth + read + write + refresh + retention + ECC + scrub + row + bank + channel + remap + temperature + power + endurance + read-disturb + row-hammer + FTL + erase + GC + wear + `check`. | Per-memory + per-bank + per-channel + per-stack + per-die + per-chiplet + per-NUMA + per-page + per-block + per-SSD `check`. | Utilization + bandwidth + locality + retention + error + reliability + read + write + erase + remapping + replacement + checkpoint + restore accuracy + KV + model + retrieval + temporal / spatial + accuracy. | Underlying type + controller + interface + firmware + OS + driver + accuracy + checkpoint + restore + cloud + restrictions `check`. | `STREAM`, `memtest`, `EDAC`, `rasdaemon`, `mcelog`, `smartctl`, `nvme`, `fio`, `numactl`, `hwloc`, `DRAMSim3`, `Ramulator`. |
| **CXL + memory pool + disaggregated memory** | Capacity + bandwidth + latency + NUMA + remote + local + tiering + migration + eviction + promotion + demotion + pool + revocation + coherence + ordering + ECC + poison + congestion + retransmission + checkpoint + KV + retrieval + accuracy + `check`. | Per-host + per-tenant + per-memory-server + per-pool + per-NUMA + per-die + per-chiplet + per-CXL-link + per-switch + per-GPU + per-CPU `check`. | Memory + checkpoint + retrieval + KV + model + remote + pool + memory + bandwidth + latency + NUMA + migration + reliability + checkpoint + restore + accuracy + cloud + on-prem + edge + confidentiality `check`. | Hardware + driver + OS + cloud + CXL revision + controller + ECC + RAS + security + isolation + checkpoint + restore `check`. | `cxl`, `ndctl`, `daxctl`, `numactl`, `hwloc`, `memkind`, `numa_balancing`, `migrate_pages`, `move_pages`, `mmap`, `DAX`, `DCGM`, `RAS`. |
| **Chiplet + multi-die + package + NUMA** | Per-die + per-chiplet + per-XCD + per-AID + per-CPU + per-GPU + per-memory + per-IO + per-SerDes + per-NIC + per-optical + per-package + die-to-die + cross-die + NUMA + congestion + thermal + power + test + ECC + checkpoint `check`. | Per-die + per-chiplet + per-XCD + per-AID + per-socket + per-package + per-stack + per-node `check`. | Cross-die + cross-chiplet + cross-NUMA + CPU-GPU + memory + cache + coherence + latency + bandwidth + congestion + imbalance + thermal + power + reliability + checkpoint + accuracy + packaging `check`. | Counter availability + placement + affinity + permissions + cloud + version + verification + source `check`. | `hwloc`, `numactl`, `nvidia-smi topo`, `amd-smi topology`, vendor chiplet + Fabric + `DCGM`, `RDC`. |
| **Embedded + edge + NPU + FPGA + microcontroller** | Cycle + instruction + event + stall + power + energy + temperature + frequency + idle + active + sleep + memory + DMA + tensor + accuracy + reliability + watchdog + checkpoint + restore + `check`. | Per-core + per-accelerator + per-NPU + per-FPGA + per-kernel + per-function + per-workload + per-board + per-device `check`. | **Performance**; **Performance/Watt**; **Performance/Area**; perf/$; accuracy; latency; throughput; memory; thermal; idle + peak + sustained; BOM; reliability + checkpoint + restore + OTA + cloud + edge verification. | Limited + vendor + cloud + multi-tenant + `check`. | `perf`, `itt`, `sycl`, `xpu-smi`, `hl-smi`, `ncu`, `rocprof`, FPGA + vendor + Arm + Qualcomm + Apple + TSMC `check`; `agentic-ecosystem`. |
| **Cloud VM + container + Kubernetes + MIG + SR-IOV + multi-tenant** | Host + guest + VM + container + cgroup + namespace + Kubernetes + scheduler + quota + per-GPU + per-MIG + per-SR-IOV + per-VF + per-PF + per-node + per-process + per-workload + per-tenant + per-link + per-memory + per-cloud check. | Per-VM + per-container + per-pod + per-node + per-MIG + per-SR-IOV + per-GPU + per-tenant + per-cloud check. | Availability + performance + utilization + straggler + congestion + checkpoint + restore + accuracy + reliability + checkpoint + recovery + cost + power + `Performance/Watt` + perf/$ + cloud + on-prem + edge check. | Restricted counters + hidden hardware + noisy neighbors + scheduling + cloud + `check`. | DCGM exporter + `nvidia-smi` + `amd-smi` + `rocm-smi` + `hl-smi` + Kubernetes + `Prometheus` + `OpenTelemetry` + cloud monitoring + vendor `check`. |
| **Acceptance testing + RAS + reliability + failure recovery** | `nvbandwidth`, NCCL `-c`, `nccl-tests`, DCGM diag + health, `nvidia-smi`, Xid + ECC + `ROW_REMAPPER`, `memtest`, `hl_qual`, RVS mem + pcie + pbqt + pebb + gst + iet + babel, `fio`, `smartctl`, `ibdiagnet`, `ethtool`, FEC + BER + `check`. | Per-test + per-GPU + per-memory + per-link + per-node + per-rack + per-checkpoint + per-restore + per-recovery + per-cloud + `check`. | Corrected + uncorrectable + soft + hard + silent + poison + remapping + retention + read + write + retransmission + FEC + flapping + hang + reset + failure + recovery + accuracy + checkpoint + restore + verification + replacement + RMA + `check`. | No single test proves RAS; safe isolated testing + permissions + checkpoint + restore + accuracy + failure injection `safe only`. | Acceptance testing matrix + `hwaccel/` + `tensorverify/` + `agentic-ecosystem/`. |

**Sources + verification.** NVIDIA Nsight Compute **Profiling Guide**; Nsight Compute CLI;
CUPTI; NVTX; NVIDIA DCGM diagnostics; `nvidia-smi`; AMD **ROCm Profiler SDK**; `rocprofv3`;
`rocprof`; `rocm-smi`; `amd-smi`; AMD **μProf**; Arm **Streamline**; Intel **VTune**;
Intel PMU event lists + SDM; Linux `perf`, `perf_event_open`, `perf_events`, `PMU`,
`tracefs`, `eBPF`, `ftrace`, `bpftrace`, `sysstat`, `numastat`, `hwloc`, `numactl`; **PAPI**;
**LIKWID**; **OSU**; **STREAM**; **MLPerf** `check`; verified hwaccel + tensorverify +
agentic-ecosystem; `check` current version + event + formula + scope + accuracy + source;
`unverified`.

21. **Derive software implications for every hardware design.** Do not stop at hardware
   mechanisms. Refer to `hwaccel/` for concrete patterns, then answer per accelerator,
   microarchitecture, memory, networking, packaging, numeric, analog, in-memory, edge,
   datacenter, on-prem, chiplet, and multi-die design:
   - **What software changes are required?** Source-kernel changes; new intrinsic; new ISA
     instruction; new PTX / SASS target; backend port; HIP / SYCL / Metal / Vulkan / OpenCL
     port; CUDA-specific vs. portable kernel; Triton backend; XLA / Pallas lowering; NKI;
     CSL; TT-Metalium; Poplar; Qualcomm QNN / QAIRT; Arm CMSIS-NN / KleidiAI; analog
     hardware-aware training; noise-aware training; quantization-aware training; calibration;
     runtime support; driver support; firmware; compiler support; codegen; scheduler support;
     memory allocator; collective communication; NIC configuration; NUMA policy; chiplet
     partitioning; packaging-aware placement; format conversion; checkpoint conversion;
     model export; quantization tooling; profiler; tests; docs. Use **substitution** vs.
     **AI-assisted authoring** vs. **native implementation** vs. **not feasible** vs.
     `unverified`, following `hwaccel/docs/kernels.md` backend-coverage-gap methodology.
   - **Kernel catalog + coverage.** Start from `hwaccel/docs/kernels.md` master comparison;
     map kernel families per backend; compare equivalent kernels; find missing or weak
     coverage; mark `—`, `via …`, emulation, fallback, delegated library, unsupported,
     accuracy-limited, shape-limited, memory-limited, synchronization-limited, or
     `unverified`. Require at least: dense GEMM FP16 / BF16; FP8 / FP4 / MX / INT8 / INT4 /
     1-bit / ternary GEMM where documented; quantized matvec; quantized GEMM; grouped / MoE
     GEMM; expert dispatch / combine; flash / prefill attention; decode attention; paged /
     KV-cache attention; long-context attention; KV quantization; KV transfer; softmax;
     RMSNorm / LayerNorm; RoPE; GeGLU / SiLU / GLU; activation; embedding / get_rows;
     argmax / argsort / top-k; scans; Conv2D / Conv3D; pooling; im2col; quantize /
     dequantize; copy / convert / cast; collectives; all-reduce; reduce-scatter; all-gather;
     broadcast; all-to-all; barrier; optimizer step; checkpoint; sampling; recommendation;
     sparse ops; analog CIM MVM; in-memory / PIM kernels; bitwise kernels; ternary kernels;
     scaled-mm; transformer-engine kernels; CPU reference fallback; correctness reference.
     For each missing family, record substitution or AI-assisted authoring path.
   - **Instruction-set + tensor-shape implications.** Refer to `tensorverify/`; document
     supported matrix shapes; K / M / N alignment; padding; transposition; operand layout;
     fragment layout; register packing; scale layout; block scaling; accumulator type;
     input / output precision; FP32 accumulation; rounding; saturation; overflow; NaN /
     Inf; tolerance; numerical reproducibility; GEMM semantics; data movement; kernel
     fusion; coherence; data exclusivity; synchronization; memory ordering; atomics;
     barriers; async copy; commit / wait; event; stream; queue; `mma.sync`; `wmma`; `wgmma`;
     `tcgen05`; TMEM; TMA; `cp.async`; `cp.async.bulk.tensor`; `ldmatrix`; `stmatrix`;
     AMD `V_MFMA_*`; Intel AMX `TILE*` / `TDP*`; Arm SME `FMOPA`; TPU MXU; Trainium NKI;
     Hexagon HVX; check exact names in current vendor ISA. Separate **weight-only**,
     **full low-precision**, **mixed-precision**, **block-scaled**, **sparse**, **analog**,
     **1-bit**, **ternary**, and **emulated** support.
   - **Compiler + runtime + driver work.** Refer to `hwaccel/docs/drivers.md`,
     `hwaccel/docs/callgraph.md`, `hwaccel/docs/software/{PROJECT}.md`, `findings.db`.
     Trace device discovery; capability queries; `supports_op`; `device_properties`;
     `get_device_capability`; `get_device_properties`; `get_device_name`; `get_device_count`;
     `get_current_device`; backend registration; dispatch; kernel launch; command submission;
     streams / queues; events; synchronization; callbacks; graphs; graph capture / replay;
     persistent kernels; CUDA graphs analogs; PDL; pipeline scheduling; work queues; task
     scheduling; interrupts; `/dev`; ioctls; `mmap`; DMA; driver modules; `DRM_ACCEL`;
     `dma-buf`; IOMMU; SR-IOV; VFIO; firmware; RAS; error recovery; reset; power; profiling;
     hooks; instrumentation; logging; sandboxing; permissions; multi-process; multi-tenant.
   - **Memory-management implications.** Refer to `hwaccel` unified / pinned / host-device
     memory analysis. Check host memory; device memory; unified / managed memory; pinned
     memory; registered memory; shared memory; scratchpad; cache; peer memory; remote HBM;
     CXL; NUMA; memory pools; stream-ordered allocation; `cudaMalloc`; `cudaMallocHost`;
     `cudaMallocManaged`; `cudaMallocAsync`; `cudaMemAdvise`; `cudaMemPrefetchAsync`;
     `cudaMallocDevice`; `cudaMemcpyAsync`; `cudaHostRegister`; `cudaHostAlloc`;
     `cudaMemPool`; `cuMem*` VMM; `hipMalloc`; `hipHostMalloc`; `hipMallocManaged`;
     `hipMemAdvise`; `hipMemPool`; `hipMemImportFromShareableHandle`; `malloc`; `mmap`;
     `RDMA` registration; `GPUDirect`; `NVSHMEM`; `rocSHMEM`; allocation granularity;
     alignment; cache hints; cache invalidation; memory fences; ECC; checkpoint; KV cache;
     KV offload; KV migration; memory compression; quantization; pinned staging; scratch
     reuse; allocator fragmentation; memory capacity; memory bandwidth; locality; placement;
     first-touch; interleave; huge pages; NUMA pinning; `numactl`; `hwloc`; CPU affinity.
   - **Scheduling + topology + placement.** Hardware design changes scheduling at every
     level: instruction scheduling; PE scheduling; systolic skewing; dataflow scheduling;
     warp / wave scheduling; thread-block clusters; cooperative launch; SM / CU partitioning;
     XCD / AID; chiplet-aware scheduling; die-to-die locality; cache locality; NUMA node;
     memory controller; HBM stack; CPU-GPU affinity; NIC affinity; rail locality; NIC per
     GPU; NUMA per NIC; PCIe root complex; CXL; peer topology; NVLink; NVSwitch; Infinity
     Fabric; UCIe; die-to-die; multi-die; scale-up / scale-out topology; ring / tree /
     halving-doubling / NVLS / SHARP; tensor / pipeline / data / expert / context / sequence
     parallelism; sharding; MoE routing; KV-aware routing; prefill / decode disaggregation;
     batching; chunking; overlap; scheduling priority; QoS; fairness; multi-tenancy; cluster
     scheduler; topology-aware placement; checkpoint scheduling; `nvidia-smi topo -m`;
     `amd-smi`; `rocm-smi`; `hwloc`; `numactl`. Check `hwaccel/docs/collectives.md` for
     collective algorithm + topology implications.
   - **Communication + NIC implications.** Map hardware bandwidth / latency / reliability /
     ordering / in-network features to NCCL / RCCL / oneCCL / HCCL / MPI / NVSHMEM /
     rocSHMEM / NIXL / UCX / libfabric / DPDK / DOCA; RDMA; InfiniBand; RoCE; GPUDirect;
     SHARP; NVLS; CPO; optical transport; packetization; chunking; quantization; KV transfer;
     MoE dispatch / combine; expert parallel; collective offload; NIC chiplets; DPU / IPU;
     check congestion / PFC / ECN / DCQCN / adaptive routing / retransmission / ordering /
     telemetry; check `agentic-ecosystem/` KV + network + DPU / IPU + rack sections.
   - **Numerics + correctness + verification.** Map hardware formats to model export,
     quantization, calibration, accuracy tests, rounding / tolerance, accumulation,
     saturation, scale factors, outliers, noise, drift, mismatch, retention, read / write
     errors, ECC, silent data corruption, reproducibility, CPU / CUDA reference, formal
     verification (`tensorverify/`), `hwaccel` bug fixes, regression tests, fuzzing,
     shape tests, layout tests, randomized tests, accuracy-at-target-precision tests,
     hardware-in-loop tests, simulator tests, `AIHWKit` non-ideality tests, BitNet /
     ternary accuracy checks, analog noise robustness, reliability tests. Test on real
     hardware where accessible; don't claim checks performed without running them.
   - **Performance + profiling + bottlenecks.** Identify compute-bound vs. memory-bound vs.
     bandwidth-bound vs. latency-bound vs. network-bound vs. synchronization-bound vs.
     launch-bound vs. scheduling-bound vs. NUMA-bound vs. cross-die-bound vs. power /
     thermal throttled vs. accuracy-blocked vs. packing / unpacking overhead vs.
     calibration overhead vs. communication overhead; arithmetic intensity; roofline;
     occupancy; register pressure; spills; shared-memory / scratchpad use; cache hit rate;
     bank conflicts; coalescing; vectorization; tile efficiency; padding overhead; alignment;
     tail effects; batch shape; KV reuse; weight reuse; memory locality; prefetch; DMA;
     async overlap; kernel fusion; persistent kernels; CPU overhead; framework overhead;
     serialization; checkpointing; benchmark methodology; measured vs. `reported` /
     `estimate` / `unverified`. Use Nsight / rocprof / Metal / XLA / Neuron / TT / vendor
     profilers; `hwaccel` findings + performance findings; `agentic-ecosystem` benchmark
     scepticism. Distinguish **performance**, **performance/watt**, **performance/area**
     (embedded), **performance/$**, **performance/rack**, **accuracy**, **latency**,
     **throughput**, **TCO**.
   - **Framework + ecosystem integration.** Refer to `hwaccel` cloned projects and findings;
     PyTorch; JAX; TensorFlow; vLLM; SGLang; TGI; llama.cpp; Transformers; Diffusers;
     DeepSpeed; FlashAttention; XFormers; SageAttention; CUTLASS; Triton; CUDA Tile; TVM;
     MLX; DirectML; NCCL; RCCL; DeepEP; DeepGEMM; MSCCL; oneDNN; XLA; ROCm; SYCL; Vulkan;
     OpenCL; Metal; Neuron; Trainium; TPU; Habana; Ascend; Qualcomm; Arm; Edge; embedded
     runtimes; CMSIS; TensorFlow Lite; ONNX Runtime; OpenVINO; ExecuTorch; `hwaccel`
     backend-add checklist; `hwaccel` dependency + call graph context. Identify which
     existing kernels can be reused, which need porting, which require new vendor primitives,
     which can use slower fallbacks, which block model architectures, and which require
     software ecosystem maturity.
   - **Deployment + operations.** Refer to `agentic-ecosystem/`; check packaging; driver /
     firmware; BIOS / UEFI; NUMA; CPU affinity; memory placement; NIC tuning; rack topology;
     scale-up / scale-out; power; cooling; reliability; monitoring; telemetry; observability;
     sandboxing; security; multi-tenancy; rollout; rollback; OTA; field update; reliability;
     support; checkpoint; restore; scheduling; agentic workloads; edge update; on-prem;
     datacenter; cloud; hybrid. Connect hardware feature → required software change →
     kernel / compiler / runtime change → deployment implication → benchmark → evidence.
   - **Required per-design output.** For each hardware design produce a **Hardware →
     software implications matrix** row or subsection: hardware mechanism; target workload;
     kernels affected; new vs. reused software; ISA / instruction shape; compiler; runtime;
     driver; memory; NUMA / chiplet / die locality; communication; NIC; numerics; accuracy;
     verification; performance; perf/W; perf/area or perf/$; power; thermal; reliability;
     packaging; datacenter vs. on-prem vs. edge; deployment; evidence tags; source;
     unanswered questions. Include a compact **software change checklist** modeled on
     `hwaccel` Steps needed to add a backend, adapted to this hardware rather than merely
     adding a software backend. Checkpoint partial results in `PROGRESS.md`, `notes/`, and
     section drafts as each design is processed.
22. **Crosswalk hardware → ISA / programming model.** Refer to `tensorverify/` for ISA depth;
   here map each hardware feature to software implications:
   - systolic array / tensor core → instruction shapes; tile sizes; fragment layouts; register
     packing; data types; scale factors; alignment; padding; accumulation; transposition;
     synchronization; async copies; barriers; commit / wait; TMA; `cp.async`; `cp.async.bulk`;
     `cp.async.bulk.tensor`; `mbarrier`; `wgmma`; `mma.sync`; `tcgen05`; TMEM; AMX
     `LDTILECFG`, `TILELOADD`, `TILESTORED`, `TILEZERO`, `TDPBSSD`, `TDPBSUD`, `TDPBUSD`,
     `TDPBUUD`, `TDPBF16PS`, `TDPFP16PS`, `TILERELEASE`; AMD `V_MFMA_*`; Arm SME; TPU MXU;
     Trainium NKI; CSL; TT-Metalium; Poplar; Qualcomm HVX; ROCm MFMA builtins.
   - memory controller / caches / scratchpads → alignment; vectorization; blocking; reuse;
     prefetch; cache policy; `ldmatrix`; `stmatrix`; shared-memory swizzling; bank conflicts;
     occupancy; register pressure; spills; locality; layout; transposition; cache hints;
     non-temporal; streaming; memory fences; atomics; volatile; cooperative groups; named
     barriers; cluster barriers; async barriers; DMA; tensor memory; scratchpad allocation;
     pinned memory; unified memory; peer access; managed memory; host-device copies.
   - NIC / network → collectives; algorithm choice; ring / tree / halving-doubling / NVLS /
     CollNet; topology; rail locality; chunking; overlap; compute-communication overlap;
     KV transfer; disaggregated prefill / decode; expert parallel; MoE dispatch / combine;
     RDMA; GPUDirect; CPU staging; NUMA pinning; CPU affinity; pinned buffers; memory
     registration; QP tuning; MTU; congestion; telemetry; NCCL / RCCL / HCCL / oneCCL;
     libfabric; UCX; NVSHMEM; NIXL; LMCache; KV connector; DOCA offload.
   - NUMA / chiplets / multi-die → scheduling; memory placement; partitioning; cache locality;
     die locality; XCD / AID; NPS; SNC; huge pages; interleave; first-touch; pinned; peer
     memory; cross-die penalties; cluster scheduling; topology-aware placement; CPU-GPU
     affinity; NIC affinity; memory-bandwidth sharing; cache sharing; compute partitioning;
     memory partitioning; chiplet-aware kernels; cross-die reduction placement.
   - numerics → FP32 accumulation; BF16; FP16; FP8; FP4; FP6; MX scaling; block scales;
     NVFP4; MXFP8; MXFP4; quantization; calibration; outliers; saturation; scaling factors;
     sparsity; structured sparsity; unstructured sparsity; MoE; attention; GEMM; conv;
     transformer engine; scaled mm; checkpoint format; reproducibility; error bounds;
     accuracy validation; `tensorverify/` formal-verification angle.
23. **Survey major cloud provider adoption + roadmap.** Check current shipping, preview,
    planned, research, canceled, discontinued, `reported`, `estimate`, and `unverified`
    status as of the snapshot date; do not infer adoption from announcement language. Cover
    **AWS**, **Microsoft Azure**, **Google Cloud**, **Oracle Cloud Infrastructure (OCI)**,
    **IBM Cloud**, **Alibaba Cloud**, **Tencent Cloud**, **Huawei Cloud**, **Samsung Cloud
    / Sovereign AI**, **CSP custom silicon**, **major cloud GPU + accelerator rentals**,
    **hyperscaler-owned inference**, **cloud + on-prem hybrids**, **sovereign cloud**,
    **neoclouds** only where relevant to major providers, and **Meta / OpenAI / Anthropic /
    xAI** infrastructure only when framed as cloud-provider ecosystem adoption, not confused
    with standalone cloud services. Cover **all hardware tracks added in `aihw`**, not just
    NVIDIA GPUs:
    - **Datacenter AI accelerators:** NVIDIA Hopper / Blackwell / Blackwell Ultra / Vera
      Rubin; AMD MI300X / MI325X / MI350X / MI355X / MI450X / Helios `reported`; Google
      TPU; AWS Trainium / Inferentia; Azure Maia; Oracle accelerators; IBM Spyre; Huawei
      Ascend; Intel Gaudi; Qualcomm; Arm; custom silicon; Cerebras; Groq; SambaNova;
      Tenstorrent; d-Matrix; Graphcore; FPGA; CPU AI; edge cloud.
    - **Compute architecture:** systolic arrays; tensor cores; MMA; dataflow; analog AI;
      in-memory / processing-in-memory; processing-near-memory; co-packaged memory; SRAM /
      DRAM / HBM acceleration; 1-bit / binary; ternary; BitNet; BitNet b1.58; FP4 / FP6 /
      FP8; MXFP4 / MXFP8; NVFP4; INT4 / INT8; sparsity; MoE; long-context; KV-cache;
      disaggregated prefill / decode; KV transfer; KV-aware routing; agentic inference;
      training; fine-tuning; inference; recommendation; video; diffusion; speech; edge;
      embedded cloud.
    - **Memory + packaging:** HBM2 / HBM3 / HBM3E / HBM4 / HBM4E `reported`; DDR5; LPDDR;
      GDDR; SRAM; CXL.mem / CXL.cache; CXL Type 2 / Type 3; pooled memory; memory
      expanders; on-package memory; die-stacked DRAM; HBM-on-logic; DRAM-under-logic;
      chiplets; multi-die; UCIe; CoWoS; EMIB; Foveros; NV-HBI; Infinity Fabric; NVLink-C2C;
      NVLink Fusion; package-level memory; memory-side compute; accelerator + memory
      co-packaging; check public vs. internal vs. planned.
    - **NIC + interconnect + optical:** ConnectX; BlueField; SmartNIC; DPU; IPU; AI NIC;
      SuperNIC; Pensando Pollara; NIC chiplets; built-in NICs; collective offload; RDMA;
      InfiniBand; RoCE; Spectrum-X; Ultra Ethernet; Ethernet; CPO; co-packaged optics;
      optical I/O; optical transceivers; optical retimers; silicon photonics; photonic
      interposers; OCS; NVLink; NVSwitch; scale-up; scale-out; rail-optimized; multi-rail;
      in-network reduction; SHARP; NVLS; GPUDirect; NVSHMEM; EFA; SRD; NeuronLink; Neuron
      Switch; TPU ICI / OCS; UB-Mesh; CXL fabric; check cloud-specific availability.
    - **Cloud products + services:** EC2; SageMaker; SageMaker HyperPod; Bedrock; Neuron;
      AWS ParallelCluster; EKS; ECS; Trainium / Inferentia instances; GPU instances;
      Azure ND; Azure Maia; Microsoft Foundry; Azure AI; Copilot; GitHub Copilot; Azure
      Kubernetes; CycleCloud; VM series; Google Cloud TPU; GKE; Compute Engine; Vertex /
      Microsoft Foundry equivalent; Google AI Hypercomputer; TPU APIs; Cloud TPU; JAX;
      PyTorch; vLLM; SGLang; OCI Supercluster; OCI GPU Quick Starts; Oracle AI; IBM
      Spyre; watsonx; Red Hat AI; cloud HPC; private cloud; hybrid.
   - **Provider roadmap extraction.** For each provider + product track, find current
     official announcements, product pages, release notes, instance docs, quick starts,
     region availability, pricing, reservation / quota, GA / preview / coming-soon /
     roadmap disclaimers, target year / quarter, shipping customers, named partners,
     supplier partnerships, CapEx, power, cooling, datacenter builds, fabrication,
     packaging, memory supply, rack deployment, production ramp, software enablement,
     compiler / kernel support, model support, benchmark releases, customer access, cloud
     region, on-prem appliance, OEM, internal-only vs. external-customer, discontinued /
     replaced products, migration path, refresh cycle, backwards compatibility, pricing
     model, contractual commitments, support, reliability, service SLAs, security,
     compliance, data residency, sovereignty, export controls, geopolitical constraints,
     roadmap confidence, evidence tag, source, checked date. Check provider-specific
     statements like “coming soon,” “in development,” “roadmap,” “planned,” “preview,”
     “generally available,” “production,” “early access,” “internal,” “research,” “reported,”
     `unverified`; never convert roadmap language to shipped adoption.
   - **Timeline.** Build a current snapshot + 12-month + 24-month + 36-month + longer
     roadmap table; distinguish announcement date, target availability, actual GA date,
     production ramp, customer access, regional rollout, independent validation, retirement;
     compare provider generations; check whether roadmap items are technology roadmap or
     committed product roadmap; check conflicts between provider + supplier + independent
     reports; mark holes `unverified`.
   - **Adoption + issue harvesting from `agentic-ecosystem/`.** Refer explicitly to:
     - **Related repositories** + scope + evidence tags (`reported`, `estimate`,
       `unverified`); claims must be tested, no supplier is default.
     - **Part I Strategic insights** — SWOT, concentration risk, scenarios, red-team,
       no-regret moves; **Part II Ch 2** forces + vendor strategic moves + benchmark
       scepticism; **Ch 3** named deployments + evidence limits + provider footprints +
       workload families + trajectory; **Ch 4** buyer needs, hardware picks, NICs, memory,
       accelerator / I/O, ranked picks; **Ch 8** who deploys what, hyperscaler platforms,
       named enterprise customers, managed pricing, reported outcomes; **Ch 9** buyer +
       vendor priorities + dependency chain for NVIDIA, AMD, Intel, Arm, AWS, Google,
       Microsoft, Oracle, CoreWeave, Lambda; **Ch 15** reference racks; **Ch 20** agentic
       stacks; **Ch 22** benchmarks + gaps; **Ch 23** vendor SWOT + bust exposure + fleet
       mix + 2027 tests; **Ch 24** current strategic priorities; **Ch 25** vendor-claims
       critical audit, headline vs. conservative reading, claim-by-claim verdicts, bake-off
       protocol; **Ch 26** job-posting intelligence, layoffs / disinvestment; **Ch 27**
       scenarios; **Ch 28** devil's advocate + what breaks + monitoring signals; **Ch 29**
       red team + triggers + winners / losers; appendices method, confidence, sources,
       recent developments.
     - If a generated `agentic-rack-*.html` output exists, extract actual adoption issues;
       if only `agentic-ecosystem/README.md` is present, mine required artifacts + source
       requirements + verify against external sources; **do not invent named customer
       outcomes** or pretend `agentic-ecosystem/` contains completed findings.
   - **Adoption issue log.** One row per issue / claim, preserving negative + mixed +
     fixed + historical + disputed findings. Required fields: provider; product; vendor;
     hardware / software component; claimed advantage; adoption blocker; issue type;
     affected customer / workload; named customer if reported; anonymous vs. named;
     customer-specific vs. systemic; shipping vs. preview vs. planned; hardware vs.
     software vs. packaging vs. memory vs. thermal vs. power vs. reliability vs. supply
     vs. cost vs. operations vs. cloud lock-in; accuracy / quality; performance; perf/W;
     perf/area; perf/$; TCO; latency; throughput; availability; region; quota; support;
     ecosystem; migration; security; compliance; scaling; debugging; reliability; RMA;
     firmware; driver; BIOS; NUMA; chiplet; die; NIC; optical; CPO; memory; KV; MoE;
     FP4 / FP8; ternary / 1-bit; analog noise; in-memory accuracy; packaging yield;
     independent check; vendor response; current status (`open`, `fixed`, `historical`,
     `disputed`, `reported`, `estimate`, `unverified`); source; checked date.
   - **Issues various companies faced in adopting these products.** Search provider +
     vendor + customer + independent + trade-press sources; include successes + failures;
     don't infer causality from specs alone. Capture concrete examples where public:
     - **AMD Instinct MI300X:** reported Microsoft adoption then drop after unreliable
       Samsung 2023 HBM memory + poor software quality; reported skipped MI325X / MI355X;
       later Microsoft MI455X Helios deployment announcements; independent reports of
       public-vs-internal ROCm builds, software quality, accuracy, disaggregated inference,
       FP4 + expert-parallel + prefill composability, driver / firmware / OS, cluster
       ramp, HBM, SerDes / retimer, backplane reliability, cableless tray, CPO + electrical
       tradeoffs, benchmark methodology; check current status + not overstate historical
       issues. Source leads: SemiAnalysis MI300X vs H100 / H200; SemiAnalysis AMD Can
       AMD break the CUDA Moat; SDxCentral; Chipstrat; Chips and Cheese; Tom's Hardware;
       Oracle AMD MI300X + MI355X; provider docs; `agentic-ecosystem/`.
     - **NVIDIA Blackwell / Hopper / GB200 / Rubin:** shipment delays; production rework;
       packaging; yield; HBM quality; memory; NVLink; CPO; power; cooling; liquid cooling;
       rack deployment; regional availability; capacity; quota; pricing; software; kernel
       compatibility; FP4 / FP8; model shapes; MoE; KV; cluster scheduling; reliability;
       customer migration; check public vs. `reported` / `unverified`. Source leads:
       SemiAnalysis NVIDIA Blackwell Reworked; GB200; Vera Rubin; CPO; Chips and Cheese;
       Tom's Hardware; Hot Chips; NVIDIA; provider docs; agentic deployment evidence.
     - **Google TPU:** CUDA moat; software ecosystem; PyTorch / JAX; TorchTPU; vLLM;
       SGLang; XLA; Pallas; framework lock-in; model co-design; attention shapes; padding;
       MoE routing; KV cache; KV offload; disaggregated prefill / decode; agentic
       workloads; prefill latency; realized vs. peak FLOPS; independent benchmarking;
       availability; pricing; regional access; enterprise access; model support; training +
       inference tradeoffs; GA vs. coming soon; reported named customers vs. marketing;
       roadmap confidence. Source leads: SemiAnalysis TPU inference externalization /
       Ironwood / TPUv7 / TPUv8; Google Cloud TPU docs + release notes; Ch 8 / Ch 23 /
       Ch 25 in `agentic-ecosystem/`; check whether issues are current or fixed.
     - **AWS Trainium:** Neuron software; NKI; TorchNeuron; TorchTitan; Hugging Face;
       vLLM; SGLang; compilation time; first-step latency; shape bucketing; dynamic shapes;
       model-architecture changes; CPU fallback; custom kernels; accuracy checks; MoE;
       attention; video; agentic; research iteration; inference vs. training; recipes;
       operator coverage; performance across shapes; version compatibility; debugging;
       profiling; availability; pricing; reliability; migration; CUDA / Triton porting;
       check `reported` independent + vendor-planned fixes. Source leads: SemiAnalysis
       Amazon Trainium; Amazon Science; AWS Neuron; SemiAnalysis InferenceX;
       agentic-ecosystem; check current Neuron release notes.
     - **Microsoft Azure Maia:** internal-first vs. customer-accessible; no Maia instances
       publicly announced for direct rental `reported`; Microsoft services vs. Azure
       customer exposure; cloud lock-in; Azure-specific SDK; Triton / PyTorch; model
       coverage; dynamic shapes; compiler; kernel optimization; NVIDIA coexistence;
       training vs. inference; NVLink vs. Ethernet; scale-up; chiplet; HBM4; memory;
       NUMA; SDLA; NIC; rack; power; cooling; supply; independent measurement; claimed
       perf/W vs. reproducible benchmarks; GPU displacement vs. complement; check public
       production vs. 2027 roadmap. Source leads: Microsoft Maia announcements + technical
       paper; Hot Chips Inside MAIA 100; TechTarget; Moor; Inside Deep Tech; Open Cloud
       Coalition; agentic-ecosystem.
     - **Oracle Cloud:** availability; capacity; provisioning; quota; regional rollout;
       bare-metal + VM; GPU choice; NVIDIA + AMD; RDMA; Spectrum-X; NVLink; OCI software;
       model recipes; cluster scheduling; checkpoint; storage; power; cooling; pricing;
       on-demand vs. reservation; cloud vs. on-prem; migration; software validation;
       check historical issues vs. current `reported`.
     - **IBM Cloud / Spyre / Z / Power:** hybrid cloud; on-prem + cloud; enterprise
       workloads; software stack; compiler; runtime; driver; FP8 / FP16; inference-only;
       model compatibility; agentic; memory; scale-out; no multi-node `reported` in some
       materials; check current; avoid conflating IBM Spyre + IBM Z + Power11 + cloud;
       verified Redbooks + IBM docs as starting points.
     - **Analog AI / in-memory / PIM:** noise; precision; variation; mismatch; drift;
       retention; endurance; calibration; ADC / DAC overhead; peripheral overhead; energy
       overhead used to recover accuracy; full-system vs. accelerator-only power; memory
       density; capacity; reliability; repair; testing; yield; thermal; retention under
       temperature; aging; data conversion; activation conversion; weight stationarity;
       pipelining; model adaptation; hardware-aware training; accuracy vs. efficiency;
       narrow workloads; matrix shape; batch; model size; software stack; compiler;
       runtime; simulator; vendor SDK; ecosystem; independent full-workload benchmarks;
       commercialization; supply; cloud availability; adoption `unverified`. Source leads:
       SemiEngineering Is In-Memory Compute Still Alive; IBM AIHWKit; Nature Reviews;
       Nature accuracy reviews; Hot Chips SK Hynix AiMX; Samsung HBM-PIM; d-Matrix;
       Mythic; BrainChip; SynSense; Innatera; SK Hynix; check what is research vs. shipping.
     - **1-bit / ternary:** accuracy at scale; training recipe; hardware-aware training;
       native kernels; packing; unpacking; layout; scale; activation precision; supported
       models; shapes; W1.58A8; W2A8; bit-slicing; current hardware emulation; memory
       traffic vs. arithmetic; actual end-to-end speedups; edge + datacenter; cloud
       support; software ecosystem; hardware investment uncertainty; check BitNet paper
       claims vs. independent measurements + actual BitNet kernels; check BitNet b1.58;
       BitBLAS; bitnet.cpp; check hardware `reported` statements carefully.
     - **Co-packaged memory:** HBM supply; packaging capacity; packaging cost; test;
       rework; repair; yield; known-good-die; reliability; thermal; power; refresh;
       memory repair; NUMA; data placement; software locality; capacity vs. bandwidth;
       memory-controller; cloud rollout; customer access; check planned vs. shipping.
     - **Optical interconnects / CPO:** manufacturability; supply chain; standards;
       interoperability; electrical / optical / mechanical; serviceability; field
       replacement; disassembly; fiber coupling; sub-micron alignment; connector;
       insertion loss; thermal; laser; reliability; aging; contamination; calibration;
       telemetry; diagnostics; failure modes; rework; testing; liquid cooling; fiber
       density; rack density; cost; TCO; interoperability with pluggables; mixed optical +
       electrical; vendor lock-in; single-system-vendor requirement; hybrid CPO + DAC;
       hybrid CPO + pluggable; operations; software-configurable diagnostics; protocol
       standards; CPO readiness; check actual adoption conditions. Source leads: SemiAnalysis
       CPO; SemiEngineering CPO at scale; Nature; APNIC; IET; Hot Chips optical; provider
       CPO + NVIDIA + Broadcom + Marvell + Astera + Ayar + Lightmatter + Celestial;
       check current + historical.
     - **Cloud + custom silicon adoption:** CUDA / ROCm / CUDA-compatible moat; software
       quality; open-source vs. customer-specific patches; testing; reliability; public
       builds; stable releases; documentation; debugging; profiler; compiler; kernels;
       model recipes; inference engine support; PyTorch; JAX; TensorFlow; vLLM; SGLang;
       TensorRT-LLM; Neuron; NKI; Pallas; XLA; ROCm; SYCL; oneAPI; Qualcomm; Arm;
       migration; portability; model lock-in; cloud lock-in; vendor lock-in; pricing;
       performance claims; conservative reading; accuracy; matched + independent reading;
       named customers; customer concentration; revenue vs. orders vs. capex; shipments
       vs. production; paid adoption; utilization; scaling; idle power; TCO; perf/W;
       perf/$; perf/rack; perf/area; accuracy; latency; memory; networking; supply;
       power; cooling; regional; compliance; security; data residency; exit strategy;
       multi-cloud; hybrid; on-prem; edge; check `agentic-ecosystem/` Ch 23-29.
   - **Verified cloud-provider starting points.**
     - **AWS:** Trainium page; Trn3 UltraServers; Trn2; Trainium3SR; Trainium4
       “Coming Soon” / 2027 `reported`; Trainium4 NVLink Fusion `reported`; Graviton5;
       Nitro v7; EC2 instance types; EFA; Neuron; GPU instances; Bedrock; SageMaker;
       HyperPod; verified links `https://aws.amazon.com/ai/machine-learning/trainium/`,
       `https://aws.amazon.com/ec2/instance-types/trn3/`,
       `https://aws.amazon.com/ec2/instance-types/trn2/`,
       `https://www.aboutamazon.com/news/aws/aws-trainium3sr-ai-inference-chip`;
       check current AWS announcements.
     - **Microsoft Azure:** Maia 200 production; Maia 300 production deployments in 2027;
       multi-gigawatt scaling starting 2027; Maia 300 96-accelerator rack; Maia 300
       multi-chiplet; compute + memory-controller + I/O die separation; HBM4; NUMA;
       software-defined dataflow; scale-up; narrow-precision; hardware-accelerated type
       conversion; Cobalt 200 GA; Cobalt 200 regional expansion; Azure Boost; ND GB300;
       Blackwell Ultra; NVIDIA Vera Rubin NVL72 + Vera CPU announcements `reported`;
       verified links
       `https://blogs.microsoft.com/blog/2026/10/12/microsoft-to-expand-azure-maia-system-to-multi-gigawatt-deployments/`,
       `https://azure.microsoft.com/en-us/blog/deep-dive-into-azure-maia-300-architecture/`,
       `https://azure.microsoft.com/en-us/blog/azure-maia-for-the-era-of-ai-from-silicon-to-software-to-systems/`,
       `https://azure.microsoft.com/en-us/blog/azure-cobalt-200-vms-now-available-proven-on-real-workloads-and-built-for-the-agentic-era/`,
       `https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/gpu-accelerated/nd-gb300-v6-series`;
       check product names + no direct rental claims carefully.
     - **Google Cloud:** TPU v4 / v5e / v5p / Trillium v6e / Ironwood TPU7x shipping;
       TPU7x dual-chiplet; NUMA; HBM3E; SparseCore; TPU8t; TPU8i; TPU8tx; TPU8i Max
       “Coming soon”; TPU8t training; TPU8i inference; TPU8tx secure / confidential
       inference + small-scale training; TPU8i Max larger context + compute density;
       Boardfly; CAE; OCS; TPUDirect Storage; PyTorch; TorchTPU; JAX; vLLM; SGLang;
       verified links `https://docs.cloud.google.com/tpu/docs/tpu7x`,
       `https://cloud.google.com/tpu`, `https://cloud.google.com/tpu/docs/v4`,
       `https://docs.cloud.google.com/tpu/docs/v5e`, `https://docs.cloud.google.com/tpu/docs/v5p`,
       `https://docs.cloud.google.com/tpu/docs/v6e-intro`,
       `https://cloud.google.com/blog/topics/ai-infrastructure/tpu-8tx-and-tpu-8i-max`,
       `https://cloud.google.com/blog/products/compute/tpu-8t-and-tpu-8i-technical-deep-dive`,
       `https://docs.cloud.google.com/tpu/docs/release-notes`; check current availability.
     - **Oracle Cloud Infrastructure:** GPU quick starts; B200; B300; GB200; GB300;
       H100; H200; MI300X; MI355X; MI355X-Pollara; AMD Helios; Vera Rubin NVL72; Vera
       CPU; Blackwell; Hopper; Spectrum-X; RDMA; NVLink; OCI Supercluster; OKE; verified
       links `https://docs.oracle.com/en-us/iaas/Content/Compute/gpu-quick-start/overview.htm`,
       `https://docs.oracle.com/en-us/iaas/Content/Compute/gpu-quick-start/nvidia/B300/README-B300.htm`,
       `https://www.oracle.com/ai-infrastructure/`,
       `https://blogs.oracle.com/cloud-infrastructure/oci-achieves-nvidia-exemplar-cloud`,
       `https://www.oracle.com/news/announcement/ai-world-nvidia-and-oracle-expand-nvidia-vera-rubin-to-multi-gigawatt-scale-2026-10-27/`;
       check which shapes are GA vs. planned.
     - **IBM Cloud / Power / Z:** Spyre; Power11; Power10; Telum; Telum II; Z17; LinuxONE;
       FP8; FP16; integer + floating-point formats; chiplet roadmap `unverified`;
       on-prem + hybrid + cloud; verified links `https://www.redbooks.ibm.com/redbooks/pdfs/sg248592.pdf`,
       `https://www.ibm.com/docs/en/ibm-spyre-for-power`,
       `https://www.ibm.com/docs/en/systems-hardware/zsystems/9175-ME1?topic=introduction-spyre-accelerator`,
       `https://research.ibm.com/blog/lifting-the-cover-on-the-ibm-spyre-accelerator`;
       check IBM Cloud offerings separately + do not confuse Spyre + Z + Power + cloud.
     - **Alibaba Cloud / Tencent / Huawei:** verify current accelerator SKUs, CPU + GPU,
       custom NPU, Ascend, Hanguang, PPU, eRDMA, CXL, HBM, optical, cloud TPU-like,
       FP8, FP4, in-memory, ternary `unverified`; find official roadmap + customer
       adoption; check export / regional constraints; check verified vendor manuals before
       making claims.
   - **Bake-off protocol.** Require independent, matched testing per provider + product:
     same model + model revision + precision + accuracy target + shapes + batch + context +
     concurrency + sequence lengths + KV + MoE + prefill / decode + agentic workload +
     dataset + eval + region + instance + cluster + topology + NIC + scale-up + scale-out +
     software + driver + firmware + BIOS + compiler + runtime + serving engine + kernels +
     batching + scheduling + KV + checkpoint + restore + warmup + steady-state + cold start
     + tail latency + p50 / p95 / p99 + time-to-first-token + tokens/s + tokens/s/user +
     tokens/s/W + tokens/s/$ + perf/W + perf/area + perf/rack + perf/TCO + accuracy +
     reliability + utilization + goodput + idle + peak + sustained + thermal + power;
     separate provider-run, independent, conservative, matched, reproduced, `estimate`,
     `unverified`. Follow `agentic-ecosystem/` Ch 25 claim audit + bake-off protocol;
     record what remains unanswered + what would break the conclusion (Ch 28 / Ch 29).
   - **Output.** Add **Major cloud provider adoption + roadmap matrix**, **Cloud provider
      roadmap timeline**, **Adoption issue log**, **Vendor claims audit**, **SWOT per
      provider + product**, **Named-customer evidence table**, **Reported outcomes table**,
      **Fleet mix**, **Dependency chain**, **Hardware + software co-design checklist**,
      **Migration / exit strategy**, **Monitoring signals**, **2027 / 2028 tests**. Link
      results back to hardware implications + software implications + datacenter / on-prem /
      edge segmentation + perf / perf-W / perf-area / perf-$ metrics.
24. **Crosswalk hardware → deployment.** Refer to `agentic-ecosystem/`; evaluate:
   - scale-up vs. scale-out; GB200 NVL72; NVL72; NVLink domain; NVSwitch; rack-scale;
     disaggregated prefill / decode; KV cache; KV transfer; memory bandwidth; HBM capacity;
     HBM bandwidth; host DRAM; CXL; storage; NICs per GPU; NICs per CPU; rails; NUMA;
     chiplets; dual-die; power per rack; cooling; liquid cooling; air cooling; PDU; facility
     limits; TCO; reliability; cluster scheduling; topology; placement; multi-tenancy;
     partitioning; agentic sandboxes; CPU sandbox racks; inference racks; training racks;
     reasoning model serving; MoE; long context; KV-heavy workloads; retrieval; agentic
     workflows; session fan-out; sandbox fan-out; frontend network; backend GPU network;
     storage network; multi-region; residency; compliance; vendor lock-in; supply chain;
     export controls; custom silicon; Maia / MTIA / Trainium / TPU / MI300X / MI350X /
     MI450X / Helios / Blackwell / Rubin / Ironwood / Cerebras / Groq / Tenstorrent.
25. **Find actual vendor hardware manuals and programming guides.** Prefer primary vendor
    documents over marketing pages. Record title, vendor, document number / revision, date,
    URL, hardware target, whether it is a *manual*, *programming guide*, *architecture
    whitepaper*, *technical brief*, *datasheet*, *ISA reference*, *tuning guide*, *user
    manual*, *operations guide*, *specification*, or *SDK guide*; note license, registration,
    click-through, member-only, NDA, confidential, or “non-confidential” status; note which
    claims are normative vs. marketing; note gaps where only slides / blogs / press releases
    exist. Save per-reference notes in `notes/ARTICLENAME.html`; save full-text copies in
    `references/ARTICLENAME.html`; persist progress in `PROGRESS.md`; checkpoint after each
    major round. See also `tensorverify/` full-text / notes conventions and `hwaccel/`
    findings DB conventions.

26. **Analyze interconnect signalling: modulation, symbol rate, parallel bits.** Every
    interconnect spec sheet reduces to two numbers — **how many wires run in parallel** and
    **how fast each one toggles** — plus the modulation that decides bits-per-symbol. The
    generational race is a rebalancing of those factors against channel loss, pin/connector
    count, energy per bit (pJ/bit), and FEC latency. Cover:
    - **The aggregate identity.** Link bandwidth = parallel bits × per-bit rate × encoding
      efficiency. Read every spec as (width, rate, modulation): NVLink "900 GB/s" = 18 links ×
      2 lanes × 100 Gb/s PAM4 × 2 directions; HBM4 "2 TB/s" = 2,048 pins × 8 Gb/s ÷ 8.
    - **The modulation ladder.** **NRZ (PAM2)**: 1 bit/symbol, 2 levels, one eye. **PAM4**:
      2 bits/symbol, 4 levels, three eyes each ~1/3 the NRZ eye height at the same swing
      (≈ −9.5 dB SNR penalty) — buys 2× rate on the *same* channel/Nyquist, pays with
      lightweight FEC + CRC (PCIe 6.0 raw BER target ~1e-6, FEC-corrected, CRC-replayed),
      new TX linearity requirements (RLM, SNDR), and heavier RX equalization (PCIe 6.0
      reference: 6-pole CTLE / 16-tap DFE vs 4-pole / 3-tap for NRZ). **PAM3/PAM6/PAM8**:
      research/trial stage for optics. **Coherent** (DP-QPSK, DP-16QAM, 64QAM): long-haul
      optical only (800G ER1/LR1 single-wavelength, ~119–124 GBd). **Forwarded-clock
      single-ended** (DDR, HBM, NVLink-C2C, UCIe): the clock rides a separate wire, no
      embedded-clock DSP — cheapest per bit (NVLink-C2C 1.3 pJ/bit) but distance-limited by
      clock skew, which is why it survives only inside packages and over ~1 m.
    - **Frequency math.** bits/s = baud × log2(levels); Nyquist = baud/2. The ladder holds
      baud roughly constant per modulation step: 25G NRZ ≈ 25.8 GBd → 50G PAM4 ≈ 26.6 GBd
      (same channel, 2× bits) → 100G PAM4 ≈ 53.1 GBd → 224G-class PAM4 = **106.25 GBd** →
      200 Gb/s payload per lane ("224G" names the signaling class, not the payload). PCIe
      shows the same trick: 5.0 = 32 GT/s NRZ (16 GHz Nyquist); 6.0 = 64 GT/s PAM4 at the
      *same* 32 GBd / 16 GHz Nyquist — the channel loss budget (≈32–36 dB at 16 GHz) is what
      PAM4 was adopted to fit.
    - **Per-interconnect table** (modulation | per lane | baud | Nyquist | parallel bits |
      aggregate): NVLink 1–6 (8→4→2 pairs/link as modulation improves; C2C single-ended
      forwarded clock, 9 wires × 40 Gb/s/dir/link, 10 links/socket = 900 GB/s bidir,
      1.3 pJ/bit); PCIe 5.0 NRZ / 6.0 PAM4 (x16 = 256 GB/s); UCIe (NRZ even at 48/64 GT/s —
      short-reach wires have little loss to save, so the eye margin PAM4 would cost is not
      worth paying; 16 lanes standard module / 64 advanced; forwarded clock); HBM3E 1,024-bit
      @ 9.2–9.8 Gb/s vs HBM4 2,048-bit / 32 channels @ 8–13 Gb/s (width *grows* for
      package-internal memory because pins are free on an interposer and there is no FEC);
      Ethernet 800G = 8×100G PAM4 (802.3df) vs 1.6TBASE-DR8 = 8×200G PAM4 (P802.3dj,
      106.25 GBd) vs coherent 16QAM 1-lane ER1; InfiniBand HDR 4×50G / NDR 4×100G / XDR
      4×200G (IBTA 2026 also defines 8-lane 1,600G XDR); CXL (PHY inherits PCIe rates:
      CXL 1.1/2.0 → PCIe 5.0 32 GT/s NRZ; CXL 3.x → PCIe 6.0 64 GT/s PAM4).
    - **Parallel-bit shrinkage as rate rises.** NVLink pairs per link 8→4→2 (gen1→3→4) at
      constant per-link bandwidth; 1.6T Ethernet 16×100G → 8×200G; each step trades wires
      for baud and pays in SI/equalization, not in channel bandwidth. Reach follows rate:
      100G/lane passive copper ~2 m (802.3ck objective), 200G/lane ~1 m (P802.3dj).
    - **Energy and latency of the modulation choice.** ~4 pJ/bit long-reach 224G SerDes vs
      1.3 pJ/bit forwarded-clock C2C; at Blackwell's 1.8 TB/s NVLink5 that is ~58 W per GPU
      just moving bits off the package. PAM4 FEC adds ~10–15 ns per hop; NRZ generations
      relied on CRC+replay instead (NVLink3 raw BER ~1e-12 handled by link-layer retry).
    - **Naming hygiene.** GT/s (transfers) ≠ GBd (baud) ≠ Gb/s payload (post line-code/FEC);
      line codes 8b/10b → 128b/130b → 256B-flit; "224G class" = 106.25 GBd PAM4 signaling,
      ~200 Gb/s payload per lane. Quoting one number without the others is the most common
      interconnect spec error.
    - Sources: factryze.ai NVLink bandwidth math; fergusfinn.com / doubleword.ai NVLink scale-up
      (C2C 1.3 pJ/bit, ~4 pJ/bit Marvell 224G SerDes, 58 W/GPU); Wikipedia NVLink transfer-rate
      table; Hot Chips 2022 NVSwitch slides (x4@50Gbaud-NRZ → x2@50Gbaud-PAM4); fibermall /
      IONOS / prompt20 NVLink generation tables (NVLink6 3.6 TB/s per GPU `reported`, link count
      32 vs 36 conflicting); Glenn Lockwood NVLink-C2C (single-ended NRZ, 9 wires × 40 Gb/s,
      forwarded clock); NVIDIA docs "Key Technologies" (50G/100G/200G-PAM4 clock ladder,
      800G = 8×100G-PAM4); fs.com 224G SerDes (106.25 GBd, 1.6TAUI-8, 8×200G); Nokia P802.3dj
      tables (GBd per PMD: 50/100/119–124); photonstek + aicassindra IB HDR/NDR/XDR lane tables;
      PCI-SIG FAQ + Synopsys/Teledyne LeCroy app notes (PAM4 rationale, 3 eyes, −9.5 dB, RLM/
      SNDR, 16-tap DFE, flit mode); sipi.work UCIe (NRZ at 48/64 GT/s, forwarded clock, module
      widths); JEDEC JESD270-4 + Samsung/Micron/SKH HBM4 pages (2,048-bit, 32 channels, pin
      rates); themodelpress HBM arithmetic table (width × rate ÷ 8).

27. **Analyze AI-assisted design economics: cheap generation, expensive validation, and the
    trust stack.** AI collapses the marginal cost of *producing* design artifacts (RTL,
    testbenches, constraints, floorplans, scripts — days instead of months) but can raise the
    *total* cost of a design, because validation was never the cheap part and AI changes its
    shape. Cover:
    - **The verification paradox.** 60–70% of chip-design effort is already verification
      (PRO-V-R1 DAC'26; UVMarvel DAC'26; LLM-Assisted Circuit Verification survey: "up to
      70% of the development cycle"). Agents generate *more variants* through aggressive
      exploration, so verification workload grows even as design productivity rises (UCSD
      Cognitive Silicon workshop 2026: "AI-generated RTL may increase verification burden
      rather than decrease it"). Jevons shape: cheaper designs → more designs → more
      validation; the bottleneck moves from "can we write it" to "can we trust it".
    - **Why AI-generated design is hard to trust.** Generation is syntactically fluent but
      semantically unreliable where it matters: temporal reasoning, state-space management,
      and open-loop hallucination are the "last mile" failures (Agentic AI for Chip Design
      Verification: Failure Modes, IEEE 2026). Self-generated evidence is a weak foundation —
      the generator validates its own work: LLM-generated testbenches fell below 50% line/
      toggle coverage on FIXME (AAAI'26), and ~30% of errors went undetected behind
      low-coverage testbenches; simulation gates killed only 76% of 399 netlist mutants in the
      PQC post-quantum port study (arXiv 2611.25339). A passing formal check does not prove
      the *assertion* captures intent (arXiv 2612.18509: mutation kill rate 66.7% → 88.9%
      only after two harness revisions). And counterexample feedback from SMT solvers does not
      improve LLM performance — effective validation ≠ effective improvement guidance
      (Artificial Incorrectness, NFM 2026): the verifier and the generator fail differently,
      so agreement between them is not evidence.
    - **New process questions the artifacts don't answer.** For agentic flows: did the agent
      use the correct input data? Did it invoke authorized tools? Did it follow the required
      methodology? Did it modify the specification? Can its work be reproduced? (SemiAnalysis
      / Semiengineering "What It Will Take To Trust AI In Chip Design", 2026-12). An agent's
      explanation of its own actions is not evidence that the actions were correct.
    - **What must be done — the trust stack, layered:**
      1. **Independent evidence.** Author-independent mutants and negative controls: a gate
         counts only if shown able to fail (PQC study: mutation testing, fault mutants);
         mutation-based assertion-adequacy measurement (arXiv 2612.18509: kill rate as the
         metric, not pass/fail); differential simulation against golden/reference models
         (TheoremV's Speculated IRs filter bad candidates this way); exhaustive ground truth
         where feasible (trust-layer study: 581/581 non-equivalent mutants refuted vs 146/300
         rare-trigger bugs missed by 4,096-vector random simulation).
      2. **Formal methods as the backstop, not the oracle.** Equivalence checking of generated
         RTL against high-level references (TheoremV: Lean 4 proof chains across the
         abstraction gap); SMT for direct synthesis where correctness is decidable (Artificial
         Incorrectness: SMT beats LLMs on functional correctness); formal checks for
         custody/security invariants (PQC study: planted key-custody flaws caught 20/20 by
         formal checks, only 3/20 by scoped LLM review); bounded proofs with replayed
         counterexample witnesses.
      3. **Coverage as a gate, not a report.** Functional/line/toggle/code coverage thresholds
         tied to sign-off; coverage-guided stimulus generation closing the loop
         (ChatTest spec-feature→stimuli; GoGoTB coverage bins→named behaviors; SHARP coverage
         gaps→HLS artifacts; UVMarvel: 95.65% average coverage, days→4.5 h automated);
        FIXME-style end-to-end benchmarks (747 tasks across spec comprehension, reference
         models, testbenches, assertions, debugging) to measure, not assume.
      4. **Workflow/provenance verification.** Typed evidence certificates with hash-chained
         verdicts (A Trust Layer for AI-Native EDA: function/timing/power-yield/physical/
         routability/thermal claims each get a verdict + evidence class, checked by an
         independent checker); provenance tracking of inputs, tool invocations, spec edits;
         behavioral auditing of agent actions; reproducibility requirements (same seed/tool
         versions → same artifact). EDA sign-off extends from checking artifacts to checking
         the *process* that produced them.
      5. **Scoping and human gates.** Module-scoped review catches what whole-design review
         misses (PQC study: module-scoped LLM review caught every known flaw in 54/54 sessions;
         undirected whole-design review only 3/6 and 1/6); engineers check LLM trace
         explanations against evidence rather than trusting them; senior-architect judgment
         stays on consequential decisions (Chip Dispatch panel 2026-12-21: formal methods
         remain hard for average engineers; AI may make them usable).
      6. **Security verification in the loop.** AI-assisted threat modeling, asset
         identification, test-plan generation, countermeasure reasoning (AI-Assisted Hardware
         Security Verification survey, IEEE 2026, NVDLA case study); CWE-aware generation
         (DIVAS: spec→CWE→SVA); training-data contamination and Trojan-style insertion are
         design-time supply-chain questions — cross-link [disruptive 19 trusted foundry /
         secure packaging](../disruptive/sources/19-trusted-foundry-secure-packaging.md):
         the same trust-boundary logic applies to the *design* pipeline as to the fab.
      7. **Honest evaluation.** Report inference + verification runtime, tool calls, refinement
         iterations, and human intervention; controlled ablations isolating each technique's
         contribution (LLM-Integrated Hardware Design Verification survey, arXiv 2610.10580);
         benchmarks that include verification, not just generation (FIXME; RTLBench-style).
    - **Economic reading.** Value shifts from writing logic to *evidence*: certification,
      sign-off, and audit become the product differentiators; verification expertise becomes
      the bottleneck skill; juniors gain architectural exposure earlier (Chip Dispatch panel);
      token expense rises with productivity (Davidmann). The design that is cheap to generate
      is only trustworthy if the validation stack above is bought *independently of the
      generator* — otherwise the industry trades expensive human verification bugs for cheap
      machine-generated ones at scale.
    - Sources: UCSD Cognitive Silicon Design workshop (vlsicad.ucsd.edu, 2026-05); PRO-V-R1 +
      UVMarvel (DAC'26); LLM-Assisted Circuit Verification survey (IEEE 2026); A Survey on
      LLM-Integrated Hardware Design Verification (arXiv 2610.10580); Agentic AI for Chip
      Design Verification: Failure Modes (IEEE 2026); Agentic Chip Design survey (2026-10);
      Quality-Aware Formal Verification of LLM-Generated RTL Assertions (arXiv 2612.18509);
      TheoremV (arXiv 2611.36857); Artificial Incorrectness (NFM 2026); From FIPS to FPGA with
      LLM Agents (arXiv 2611.25339); FIXME (AAAI'26); A Trust Layer for AI-Native EDA
      (Research Square 2026-11); What It Will Take To Trust AI In Chip Design (Semiengineering
      2026-12); 10× Bigger Verification Problems (Chip Dispatch 2026-12-21); LLM-assisted
      Bug Identification for Verilog (ACM TODAES 2025, OpenTitan ~60% correction); AI-Assisted
      Hardware Security Verification survey (IEEE 2026); arXiv 2405.07061 (LxM chip-design
      security/trustworthiness). Cross-links: aihw topic 26 (signalling),
      [disruptive 19](../disruptive/sources/19-trusted-foundry-secure-packaging.md) (supply-chain
      trust), hwaccel containerization-open-problems (sandbox substrates), llm numerics note
      (per-architecture numerics).

## Hardware source map

### Hardware analysis, industry research, and journalism

- **SemiAnalysis** — <https://semianalysis.com/>, <https://newsletter.semianalysis.com/>.
  Prioritize articles on Blackwell, Blackwell reworked, GB200 hardware architecture, Vera
  Rubin, NVIDIA GTC, AMD MI300X / MI350X / MI450X, CDNA, Helios, Trainium2 / Trainium3,
  TPU v5e / v5p / Trillium / Ironwood, CPO, NVLink, InfiniBand problem / Spectrum-X,
  ConnectX, NICs, AI networking, HBM, “Scaling the Memory Wall: The Rise and Roadmap of
  HBM,” “The Memory Wall,” chiplets, advanced packaging, multi-die, UCIe, packaging supply
  chain, memory controller, NUMA, CXL, DRAM, LPDDR, HBM3E, HBM4, accelerator + HBM models,
  GPU specs, rack architecture, power, cooling, deployment. Treat SemiAnalysis model outputs,
  leaks, estimates, and vendor claims as evidence-tagged `reported` / `estimate` /
  `unverified`, not automatically verified hardware documentation. SemiAnalysis paywalls
  should be noted. Example verified entry point:
  <https://newsletter.semianalysis.com/p/scaling-the-memory-wall-the-rise-and-roadmap-of-hbm>.
- **Chips and Cheese** — <https://chipsandcheese.com/>, <https://old.chipsandcheese.com/>,
  archive <https://chipsandcheese.com/archive>. Prioritize microarchitecture, caches,
  memory latency, memory bandwidth, DRAM, HBM, L3 / CHA / CCX / CCD, NUMA, UMA mode,
  AMD Turin, AMD EPYC, Intel Xeon 6, Sapphire Rapids, Granite Rapids, Apple, RISC-V,
  Blackwell, NVIDIA, AMD CDNA3, AMD CDNA4, MI300A / MI300X memory subsystem, NPU,
  systolic arrays, tensor cores, core-to-core latency, multi-die, chiplets. Examples:
  - Inside the AMD Instinct MI300A's Giant Memory Subsystem —
    <https://chipsandcheese.com/p/inside-the-amd-radeon-instinct-mi300as>
  - AMD’s CDNA 3 Compute Architecture — <https://chipsandcheese.com/p/amds-cdna-3-compute-architecture>
  - AMD’s CDNA 4 Architecture Announcement —
    <https://old.chipsandcheese.com/2025/06/17/amds-cdna-4-architecture-announcement>
  - Blackwell: Nvidia's Massive GPU — <https://chipsandcheese.com/p/blackwell-nvidias-massive-gpu>
  - A Look into Intel Xeon 6’s Memory Subsystem —
    <https://chipsandcheese.com/p/a-look-into-intel-xeon-6s-memory>
  - Evaluating Uniform Memory Access Mode on AMD's Turin —
    <https://chipsandcheese.com/p/evaluating-uniform-memory-access>
  - Core to Core Latency Data on Large Systems —
    <https://chipsandcheese.com/p/core-to-core-latency-data-on-large-systems>
- **Tom's Hardware** — <https://www.tomshardware.com/>. Prioritize CPU / GPU launches,
  chiplets, multi-chiplet packages, MCM, HBM, HBM3E, DDR5, LPDDR, NUMA, NICs, Blackwell,
  dual-die Blackwell, CoWoS-L, MI300X / MI300A, Intel 47-tile Ponte Vecchio, TSMC
  multi-chiplet roadmap, packaging, power, cooling, AI hardware, memory, interconnect,
  cloud accelerators. Examples:
  - Intel extreme multi-chiplet packages —
    <https://www.tomshardware.com/tech-industry/semiconductors/intel-displays-tech-to-build-extreme-multi-chiplet-packages-12-times-the-size-of-the-largest-ai-processors-beating-tsmcs-planned-biggest-floorplan-the-size-of-a-cellphone-armed-with-hbm5-14a-compute-tiles-and-18a-sram>
  - NVIDIA dual-die Blackwell with CoWoS-L packaging —
    <https://www.tomshardware.com/pc-components/gpus/nvidia-reportedly-prioritizing-dual-die-blackwell-gpus-with-cowos-l-packaging>
  - AMD unveils Instinct MI300X / MI300A —
    <https://www.tomshardware.com/pc-components/cpus/amd-unveils-instinct-mi300x-gpu-and-mi300a-apu-claims-up-to-16x-lead-over-nvidias-competing-gpus>
  - TSMC massive multi-chiplet processors —
    <https://www.tomshardware.com/tech-industry/tsmc-mulls-massive-1000w-class-multi-chiplet-processors-with-40x-the-performance-of-standard-models>
- **Hot Chips** — <https://hotchips.org/>, proceedings + archives; conference sites
  <https://hc2024.hotchips.org/>, <https://hc2025.hotchips.org/>, <https://hc34.hotchips.org/>,
  earlier `hc*.hotchips.org` sites; “A Symposium on High Performance Chips.”
  - **Hot Chips 2024 full proceedings** —
    <https://hc2024.hotchips.org/assets/program/hotchips-2024-program-v2.zip>
  - **Hot Chips 2025 full proceedings** —
    <https://hc2025.hotchips.org/assets/program/hc2025-full-program-v4.zip>
  - NVIDIA Blackwell Platform — HC2024 day1 `64_HC2024.NVIDIA.TirumalaWong.pdf`
    <https://hc2024.hotchips.org/assets/program/conference/day1/64_HC2024.NVIDIA.TirumalaWong.pdf>
  - AMD Instinct MI300X — HC2024 day1
    <https://hc2024.hotchips.org/assets/program/conference/day1/23_HC2024.AMD.MI300X.ASmith%28MI300X%29.v1.Final.20240817.pdf>
  - Intel Gaudi 3 — HC2024 day1
    <https://hc2024.hotchips.org/assets/program/conference/day1/60_HC2024.Intel.RomanKaplan.Gaudi3-0826.pdf>
  - SambaNova SN40L — HC2024 day1
    <https://hc2024.hotchips.org/assets/program/conference/day1/48_HC2024.Sambanova.Prabhakar.final-withoutvideo.pdf>
  - Tenstorrent Blackhole + TT-Metalium — HC2024 day1
    <https://hc2024.hotchips.org/assets/program/conference/day1/88_HC2024.Tenstorrent.Jasmina.Davor.v7.pdf>
  - Cerebras Wafer-Scale AI — HC2024 day2
    <https://hc2024.hotchips.org/assets/program/conference/day2/72_HC2024.Cerebras.Sean.v03.final.pdf>
  - Microsoft Inside MAIA 100 — HC2024 day2
    <https://hc2024.hotchips.org/assets/program/conference/day2/81_HC2024.Microsoft.Xu.Ramakrishnan.final.v2.pdf>
  - Next Gen MTIA — HC2024 day2
    <https://hc2024.hotchips.org/assets/program/conference/day2/82_HC2024.Meta.MadduryKansal.final.pdf>
  - SK Hynix AiM / AiMX — HC2024 day1
    <https://hc2024.hotchips.org/assets/program/conference/day1/11_HC2024.SKhynix.GuhyunKim.rev920240822.pdf>
  - AMD Versal AI Edge Gen 2 — HC2024 day2
    <https://hc2024.hotchips.org/assets/program/conference/day2/21_HC2024.AMD.KnoppChu.final.pdf>
  - Enfabrica ACF-S SuperNIC — HC2024 day2
    <https://hc2024.hotchips.org/assets/program/conference/day2/79_HC2024.Enfabrica.Mukherjee.v5-0826.pdf>
  - Intel 4 Tbit/s optical compute interconnect chiplet — HC2024 day2
    <https://hc2024.hotchips.org/assets/program/conference/day2/62_HC2024.Intel.Fathololoumi.Final.pdf>
  - Tesla TTPoE / Dojo — HC2024 day2
    <https://hc2024.hotchips.org/assets/program/conference/day2/17_HC2024_Tesla_TTPoE_v5.pdf>
  - NVIDIA ConnectX-8 SuperNIC — HC2025 day1
    <https://hc2025.hotchips.org/assets/program/conference/day1/CX8%20HotChips%20Aug25v2.pdf>
  - AMD Pensando Pollara 400 AI NIC — HC2025 day1
    <https://hc2025.hotchips.org/assets/program/conference/day1/HC%20Pollara%20400%20Final%2020250824.pdf>
  - Broadcom Tomahawk Ultra — HC2025 day1
    <https://hc2025.hotchips.org/assets/program/conference/day1/TU-HotChips-2025-Final-2025-08-25-v1.pdf>
  - Intel Mount Morgan IPU — HC2025 day1
    <https://hc2025.hotchips.org/assets/program/conference/day1/HC2025%20Intel%20E2200%20IPU.pdf>
  - AMD RDNA 4; RTX 5090; NVIDIA GB10; NVIDIA CPO — HC2025
  - 4th Gen AMD CDNA / MI350 Series — HC2025 day2
    <https://hc2025.hotchips.org/assets/program/conference/day2/HC%20AMD%20Instinct%20MI350%20Series%20GPUs%20and%20Platforms%20FINAL.pdf>
  - Google Ironwood TPU — HC2025 day2
    <https://hc2025.hotchips.org/assets/program/conference/day2/61_Google_Ironwood-Final.pdf>
  - d-Matrix Corsair in-memory computing chiplet — HC2025 day2
    <https://hc2025.hotchips.org/assets/program/conference/day2/24_dMatrix_Bhoja_final.pdf>
  - Huawei UB-Mesh — HC2025 day2
    <https://hc2025.hotchips.org/assets/program/conference/day2/67_Huawei_Liao_final.pdf>
  - Marvell “Memory: (Almost) the Only Thing That Matters” — HC2025 day2
    <https://hc2025.hotchips.org/assets/program/conference/day2/40_Marvell_Kuemerle_final.pdf>
  - NVIDIA GB10 SoC — HC2025 day2
    <https://hc2025.hotchips.org/assets/program/conference/day2/21_nvidia_skende_final.pdf>
  - Ayar Labs UCIe optical I/O retimer chiplet — HC2025 day2
    <https://hc2025.hotchips.org/assets/program/conference/day2/83_Ayar_Labs_Stojanovic_final.pdf>
  - Lightmatter Passage M1000 3D photonic interposer — HC2025 day2
    <https://hc2025.hotchips.org/assets/program/conference/day2/57-lightmatter_hotchips_2025_final.pdf>
  - Celestial AI Photonic Fabric Module — HC2025 day2
    <https://hc2025.hotchips.org/assets/program/conference/day2/76-Hotchips_25_Celestial_AI_v4.pdf>
  - **Groq** Hot Chips 34 —
    <https://hc34.hotchips.org/assets/program/conference/day2/Machine%20Learning/HotChips34%20-%20Groq%20-%20Abts%20-%20final.pdf>
  - **Hopper** Hot Chips 34 —
    <https://hc34.hotchips.org/assets/program/conference/day1/GPU%20HPC/HC2022.NVIDIA.Choquette.vfinal01.pdf>
- **Other sources.** Real World Tech <https://www.realworldtech.com/>; The Next Platform
  <https://www.nextplatform.com/>; ServeTheHome <https://www.servethehome.com/>;
  TechInsights <https://www.techinsights.com/>; Fabricated Knowledge; SemiEngineering
  <https://semiengineering.com/>; IEEE Micro; IEEE Spectrum; Communications of the ACM;
  AnandTech historical archives / 2024 backups where available (site closed); Phoronix;
  Chips and Cheese; Tom's Hardware; SemiAnalysis; vendor engineering blogs; NVIDIA Technical
  Blog; AMD ROCm Blogs; Intel Foundry; Intel Developer; Google Cloud Blog; Google Research;
  AWS Architecture Blog; Microsoft Azure Blog; Meta Engineering / AI Research; Arm Research;
  Qualcomm Developer; Tenstorrent docs + tech reports; Cerebras blog; Groq blog; Graphcore
  research; SambaNova papers; Hot Chips; ISSCC; VLSI Symposia; MICRO; ISCA; HPCA; ASPLOS;
  NSDI; SOSP; OSDI; SC; HPDC; MLSys; NeurIPS / ICML / ICLR systems papers; MLPerf /
  MLCommons; OpenCompute; OCP accelerator / networking / DC-MHS projects; Linux kernel
  docs; DPDK; UCX; libfabric; OpenFabrics; NCCL; CUDA samples; CUTLASS; Triton; XLA;
  Pallas; Neuron / NKI; ROCm; oneAPI; SYCL; OpenCL; Vulkan; Metal.

### Memory-technology + logic-cell + physical-design + performance-counter sources

**Memory technology + pros / cons**
- **JEDEC** — <https://www.jedec.org/standards-documents>; **DDR4 / DDR5** JESD79-4 /
  JESD79-5 check; **LPDDR** JESD209 check; **HBM** JESD235 check;
  **NVMe** is separate; check per revision + vendor + datasheet + controller + test + accuracy
  + reliability + shipping + source + `unverified`. **Samsung** + **SK Hynix** + **Micron** +
  **Kioxia** + **Western Digital** + **Toshiba** + **Macronix** + **Cypress** + **ISSI** +
  memory vendor datasheets + programming guides + errata + JEDEC + temperature + ECC + RAS +
  retention + endurance + read + write + erase + power + thermal + process + package + cloud
  + OS + driver + checkpoint + accuracy.
- **Z-Angle Memory (ZAM)** official **SAIMEMORY** press release (verified reachable) —
  <https://www.saimemory.co.jp/en/news/press/20260203_01> `reported`; Intel + SAIMEMORY
  collaboration; Z-Angle Memory / ZAM; vertical DRAM; high capacity + high bandwidth + low
  power `reported`; diagonal copper + thermal `reported secondary`; **PCMag**;
  **Tom's Hardware**; **TechInsights**; official + secondary + independent + vendor +
  foundry + JEDEC + OCP + OEM + shipping + prototype + commercialization + FY2029 + schedule
  + 2027 prototype check; no shipping + no independent verification + no exact
  technical + protocol + capacity + bandwidth + latency + power + reliability + accuracy +
  checkpoint + cloud + accuracy `unverified`.
- **Persistent + exotic memory.** **3D XPoint** + **Optane** + **PCM** + **PRAM** historical
  + current `check`; **MRAM** + **FRAM** + **ReRAM** + **FeRAM** + **FeFET** + **Z-RAM** +
  **Racetrack** + **DNA** + **Z-NAND** + **CXL flash** check; vendor + foundry +
  JEDEC + Linux `zram` + `zswap` + `libpmem` + `pmemkv` + `DAX` + `ndctl` + `daxctl`;
  verify shipping + research + accuracy + checkpoint + restore + reliability + security +
  source + `unverified`.
- **CXL memory.** **CXL Consortium** + **CXL memory** + **CXL pooled** + **CXL disaggregated**
  + **CXL attached DRAM + LPDDR + HBM + GDDR + Flash** check; check CXL source
  section + JEDEC + Linux + cloud + OCP + OEM + vendor + shipping + test + accuracy.

**Logic cells + foundry + physical design + reliability + manufacturing**
- **TSMC** official technology + PDK + cell-library + silicon-proof + verification + OIP
  docs — <https://www.tsmc.com/english/dedicatedFoundry/technology/platform_HPC_tech_advancedTech>;
  verified discovery: **N3 HD + HC + HPC** mix + match; **N3 HPC** higher-frequency; **HD**
  density; **HC** balance; **N2X ultra-high performance standard cell + high-speed device**
  `reported`; **N3X** check; **28nm HPC + HPC+ + HP + HPL + HPM + LP + ULP** check
  `check`; don't infer acronyms; `reported`, `check`, `unverified`.
- **Intel Foundry + Intel Foundry Services + Intel 18A + Intel 18A-P + Intel 14A + CFET**
  official process brief + PDK + cell library + silicon + customer + package + test +
  qualification + current revision check; verified discovered official PDF —
  <https://www.intel.com/content/dam/www/central-libraries/us/en/documents/2025-03/foundry-18a-platform-brief.pdf>;
  verified discovered process page — <https://www.intel.com/content/www/us/en/foundry/process/18a.html>;
  `reported` Intel **180 HP**; **160 HD**; expanded **Vt**; low-power + standard + HP;
  **Power Boost**; **W3P**; **PowerVia**; **RibbonFET**; don't claim unlisted cells;
  direct reachability may be blocked, verify current vendor document `check`.
- **Synopsys logic library capabilities** verified source —
  <https://www.synopsys.com/articles/logic-library-capabilities.html>; standard cells;
  combinational + sequential + multi-bit + multi-setup + multi-delay + multi-hold + skew +
  power-management + retention + clock + scan + memory + IO + process + verification check
  `check`.
- **Cadence + TSMC N3 Breakfast Bytes** verified discovered —
  <https://community.cadence.com/cadence_blogs_8/b/breakfast-bytes/posts/oip-2021-n3>;
  HD + HC + HPC; cell + process + PDN + IR + EM + MiM + place + route + timing + power +
  verification `reported secondary`; check primary vendor source `check`.
- **Other foundries + cell vendors + EDA + PDKs.** Samsung; GlobalFoundries; UMC; SMIC;
  Hua Hong; Tower; X-FAB; Microchip; Renesas; Infineon; NXP; STMicroelectronics; ON
  Semiconductor; Analog Devices; IBM; Rapidus; Arm; Synopsys; Cadence; Siemens; Mentor;
  **SkyWater SKY130**; **GF180MCU**; **IHP SG13G2**; **OpenROAD**; **Yosys**; verify
  cell + library + macro + memory compiler + track + Vt + drive + speed + power + density +
  reliability + test + source + shipping + access + license + NDA.
- **Reliability + manufacturing + physical references.** Foundry **reliability manuals**;
  cell **electrical + timing + power + noise + EM + IR + DRC + DFM** docs; **PVT + FF +
  TT + SS + FS + SF + FFG + SSG** corner + signoff; **JEDEC** reliability + qualification;
  **AEC-Q100** `check`; **IEEE + JEDEC + SEMI + OCP** test + reliability + package +
  qualification + failure-analysis + errata + revision + stepping.

**Performance counters + profiling**
- **Linux** `perf` + `perf_events` + `perf_event_open(2)` — <https://perf.wiki.kernel.org/index.php/Main_Page>;
  <https://man7.org/linux/man-pages/man2/perf_event_open.2.html>; **Perf Wiki** + Linux
  **`perf(1)`** + `perf list`, `perf stat`, `perf record`, `perf report`, `perf top`,
  `perf annotate`, `perf mem`, `perf c2c`, `perf sched`, `perf trace`, `perf script`,
  `perf probe`, `perf bench`; **perf_event_paranoid**; `kernel.perf_event_paranoid`;
  **perf security** <https://docs.kernel.org/admin-guide/perf-security.html>;
  `CAP_PERFMON` + `CAP_SYS_ADMIN`; `tracefs` + `ftrace` + eBPF + `bpftrace` + `bcc` +
  **sysstat** + `numastat` + `hwloc` + `numactl`.
- **PAPI** — <https://icl.utk.edu/papi/>; event + component + native + derived + PMU +
  CPU + GPU + accelerator `check`; **LIKWID** — <https://github.com/RRZE-HPC/likwid>;
  `likwid-perfctr` + `likwid-topology` + `likwid-powermeter`; verified reachable.
- **NVIDIA Nsight Compute** Profiling Guide —
  <https://docs.nvidia.com/nsight-compute/ProfilingGuide/index.html>; **Nsight Compute
  CLI** — <https://docs.nvidia.com/nsight-compute/NsightComputeCli/index.html>; `ncu`;
  **metric + section + set + replay + formula + event + version check**; **CUPTI**; **NVTX**;
  **Nsight Systems** `nsys`; **DCGM** + `dcgmi` + DCGM diagnostics + DCGM exporter;
  `nvidia-smi`; verified reachable; check MIG + SR-IOV + cloud + permissions + accuracy +
  reproducibility + version.
- **AMD ROCm Profiler SDK** — <https://rocm.docs.amd.com/projects/rocprofiler-sdk/en/latest/>;
  `rocprofv3` + `rocprof` + `rocprofiler` + `rocprofiler-sdk` + `rocprofiler-register`;
  **ROCTracer**; **ROCm Compute Profiler**; **ROCm Systems Profiler**; `rocprofv3
  --list-avail`; `rocprofv3 --pmc`; verified `rocprofv3` docs —
  <https://rocm.docs.amd.com/projects/rocprofiler-sdk/en/latest/how-to/using-rocprofv3.html>;
  event + counter + formula + scope + version check. **AMD μProf** verified source —
  <https://www.amd.com/en/developer/uprof.html>; `AMDuProf`.
- **Intel VTune** official docs `check reachable blocked`; Intel **PMU** + event lists + SDM;
  **Arm Streamline + SPE + ETM + Perfetto**; **Apple Instruments**; **Google TPU XProf +
  TensorBoard + capture_tpu_profile**; **AWS Neuron + NKI + HCCL + Trainium**; **Gaudi
  `hl_qual` + `hl-smi`**; **Cerebras + Groq + SambaNova + Tenstorrent + Graphcore + FPGA**
  vendor profiler `check`; check hardware + version + cloud + permissions + event + formula
  + accuracy + checkpoint + restore + source + `unverified`.
- **Required generated outputs.** Interactive counter + memory + cell + physical + reliability
  tables; per-hardware + per-event + per-counter + per-kernel + per-process + per-node +
  per-die + per-chiplet + per-tenant + per-cloud table; Roofline + stall + bottleneck +
  imbalance + hotspot + straggler + power + thermal + accuracy + checkpoint + restore +
  reliability + verification; source links + evidence + `reported` + `estimate` +
  `unverified`.

### Page-size + address-translation + large-page sources

- **NVIDIA CUDA Programming Guide + PDF** — <https://docs.nvidia.com/cuda/cuda-programming-guide/>;
  PDF <https://docs.nvidia.com/cuda/cuda-programming-guide/pdf/cuda-programming-guide.pdf>;
  **Unified Memory** <https://docs.nvidia.com/cuda/cuda-programming-guide/04-special-topics/unified-memory.html>;
  **Memory Paging and Page Sizes**; **Choosing the Right Page Size**; **CPU and GPU
  Page Tables: Hardware Coherency vs. Software Coherency**; **Unified Memory allocator
  table**; verified current text: typical x86_64 physical page size **4 KiB**; Arm physical
  page sizes 4 KiB / 16 KiB / 32 KiB / 64 KiB depending on CPU; NVIDIA GPUs support
  multiple physical sizes but prefer **2 MiB or larger**; physical + virtual page sizes;
  powers-of-two + multiples; TLB; fragmentation; migration; `cudaMalloc`;
  `cudaMallocManaged`; `cudaMallocHost`; `cudaHostAlloc`; `cudaHostRegister`;
  `cudaMallocAsync`; `cuMem*`; CPU-resident / GPU-resident; cache-line vs. page;
  hardware-coherent vs. software-coherent; Grace Hopper; Grace Blackwell; NVLink-C2C;
  ATS; `cudaMemPrefetchAsync`; `cudaMemAdvise`; check current revision.
- **Linux HugeTLB** — <https://docs.kernel.org/admin-guide/mm/hugetlbpage.html>;
  huge pages; `hugetlbfs`; `mmap(MAP_HUGETLB)`; `sysctl vm.nr_hugepages`; `/proc/meminfo`;
  `Hugepagesize`; `HugePages_Total`; check reservation + NUMA + permissions + contiguity.
- **Linux transparent huge pages** — <https://docs.kernel.org/admin-guide/mm/transhuge.html>;
  `khugepaged`; `madvise(MADV_HUGEPAGE)`; `MADV_NOHUGEPAGE`; fragmentation; `kswapd`;
  `compact_memory`; check `CONFIG_TRANSPARENT_HUGEPAGE`.
- **Linux NUMA** — `numa(7)` <https://kernel.org/doc/man-pages/online/pages/man7/numa.7.html>;
  NUMA Memory Policy <https://docs.kernel.org/admin-guide/mm/numa_memory_policy.html>;
  `numactl`, `hwloc`, `mbind`, `set_mempolicy`, `migrate_pages`, `move_pages`,
  `numa_balancing`, first-touch, interleave, local / preferred / bind, page migration;
  **hwaccel** memory + NUMA findings; **tensorverify** memory ordering + coherence.
- **Linux HMM internals (secondary reference)** —
  <https://kernel-internals.org/mm/hmm/>; community explanation of heterogeneous memory
  management: shared CPU/GPU virtual address space, `ZONE_DEVICE` + `struct page` for
  device memory (`MEMORY_DEVICE_PRIVATE`, `MEMORY_DEVICE_COHERENT`, `MEMORY_DEVICE_FS_DAX`,
  `MEMORY_DEVICE_PCI_P2PDMA`), `devm_memremap_pages()`, `mmu_interval_notifier` (Linux 5.5+,
  sole API after `hmm_mirror` removal in 5.10), `hmm_range_fault()`, `migrate_vma_*`
  device-private migration and SVM in CUDA/ROCm; use kernel.org `mm/hmm.rst` + `mm/hmm.c`
  as the authoritative source and treat this page as explanatory, not normative.
- **AMD ROCm HIP unified memory management** —
  <https://rocm.docs.amd.com/projects/HIP/en/docs-6.3.0/how-to/hip_runtime_api/memory_management/unified_memory.html>
  (HIP 6.3.42131 docs; `docs-6.3.0`, check latest version); single address space across
  CPU + GPUs; hardware on-demand page migration vs. driver-managed pre-kernel migration;
  allocator support by architecture (`hipMallocManaged()` / `__managed__` on Vega onward;
  `new` / `malloc()` from CDNA2 with `XNACK=1` + Linux HMM support); ROCm-vs-CUDA
  allocation behaviour tables; `hipDeviceAttributeManagedMemory`,
  `hipDeviceAttributePageableMemoryAccess`, `hipDeviceAttributeConcurrentManagedAccess`;
  `hipMemPrefetchAsync` (incl. `hipCpuDeviceId`), `hipMemAdvise`, `hipMemRangeGetAttribute`,
  `hipStreamAttachMemAsync`; pinned-memory zero-copy; sparse-access benefit vs. migration
  overhead; cross-check with `tensorverify` coherence + `hwaccel` memory findings.
- **CPU + accelerator vendor address-translation guides.** Intel SDM paging + cache +
  NUMA + memory ordering; Intel optimization manual huge pages + TLB; AMD processor
  programming + memory + NUMA; Arm memory model + `mmap` + granules; Apple Silicon
  memory; NVIDIA GPU MMU; NVIDIA GPUDirect RDMA note `check historical Kepler 64KB
  vs. current CUDA table`; AMD ROCm `hipMem*`; Intel Level Zero; SYCL USM; TPU;
  Trainium; CXL; check vendor + version + exact API.

## Vendor hardware manuals & programming guides

Prefer these **official vendor documents**. Verify current revision, hardware target, license,
registration / member requirements, errata, and generated-on-demand PDFs. “Find” means locate
and record the current authoritative source, not necessarily mirror proprietary content. Some
vendor sites return bot checks to command-line clients; use a browser or vendor portal when
needed. Full SASS encodings, microarchitectural RTL, confidential errata, NDA documents, and
unreleased hardware should be marked `unverified`, `reported`, or “not publicly documented,”
not invented. Cross-reference `tensorverify/` for ISA-level verification; `hwaccel/` for
software dispatch; `agentic-ecosystem/` for deployment choices.

### NVIDIA

**Core CUDA / GPU programming**
- **CUDA C++ Programming Guide / CUDA Programming Guide** —
  <https://docs.nvidia.com/cuda/cuda-programming-guide/>;
  PDF <https://docs.nvidia.com/cuda/cuda-programming-guide/pdf/cuda-programming-guide.pdf>;
  legacy CUDA C Programming Guide entry
  <https://docs.nvidia.com/cuda/cuda-c-programming-guide/index.html>.
- **CUDA Best Practices Guide** — <https://docs.nvidia.com/cuda/cuda-c-best-practices-guide/>.
- **CUDA C Programming Guide (archived versions)** — NVIDIA CUDA Toolkit Documentation
  archives; check matching CUDA Toolkit version.
- **PTX ISA** — <https://docs.nvidia.com/cuda/parallel-thread-execution/index.html>;
  PDF <https://docs.nvidia.com/cuda/pdf/ptx_isa_9.5.pdf>; check newest PTX ISA version.
- **CUDA Binary Utilities** — <https://docs.nvidia.com/cuda/cuda-binary-utilities/>;
  `nvdisasm`, `cuobjdump`, SASS inspection; do not assume full proprietary SASS encodings
  are publicly specified unless NVIDIA documents them. `tensorverify/` PTX-vs-SASS material
  is relevant.
- **CUDA Driver API / Runtime API** — NVIDIA CUDA Toolkit docs; memory allocation,
  `cudaMalloc`, `cudaMallocAsync`, `cudaMallocManaged`, `cudaMemAdvise`, `cudaMemPrefetchAsync`,
  `cudaMemcpy`, `cudaMemcpyAsync`, `cudaHostRegister`, `cudaHostAlloc`, `cudaMallocHost`,
  `cudaIpc`, `cudaExternalMemory`, `cudaExternalSemaphore`, `cuMem*`, VMM, memory pools,
  streams, events, graphs, cooperative groups, peer access, device attributes, topology.
- **CUDA Occupancy Calculator / Nsight Compute / Nsight Systems** docs.
- **CUDA samples** and **CUDA GPU Compute Capability** pages; per-architecture tuning guides.

**Architecture tuning + whitepapers**
- **NVIDIA Hopper Tuning Guide** — <https://docs.nvidia.com/cuda/hopper-tuning-guide/>;
  PDF <https://docs.nvidia.com/cuda/pdf/Hopper_Tuning_Guide.pdf> if generated by docs.
- **NVIDIA Blackwell Tuning Guide** — <https://docs.nvidia.com/cuda/blackwell-tuning-guide/>;
  PDF <https://docs.nvidia.com/cuda/pdf/Blackwell_Tuning_Guide.pdf>.
- **Ampere / Ada / Turing / Volta tuning guides** — matching CUDA Toolkit archive versions.
- **NVIDIA H100 Tensor Core GPU Architecture** whitepaper —
  <https://resources.nvidia.com/en-us-tensor-core/gtc22-whitepaper-hopper>;
  also <https://resources.nvidia.com/en-us-hopper-architecture/nvidia-h100-tensor-c>;
  Hopper architecture page <https://www.nvidia.com/en-us/data-center/technologies/hopper-architecture/>.
- **NVIDIA Blackwell Architecture Technical Brief** —
  <https://resources.nvidia.com/en-us-blackwell-architecture/blackwell-architecture-technical-brief>;
  PDF mirror on NVIDIA-hosted CDN where provided;
  Blackwell page <https://www.nvidia.com/en-us/data-center/technologies/blackwell-architecture/>.
- **NVIDIA Blackwell Ultra** — NVIDIA technical blogs + Blackwell Architecture Technical
  Brief; check GB300 / B300 / Blackwell Ultra hardware targets separately.
- **NVIDIA GB200 NVL72 / DGX B200 / HGX B200** reference architecture docs; NVLink Switch
  systems; rack-scale documentation; GB200 NVL72 Hot Chips / SemiAnalysis / agentic-ecosystem
  crosswalk.
- **NVIDIA Hopper H100 Family** whitepapers; H100 / H200 hardware datasheets.
- **NVIDIA CUTLASS** — <https://docs.nvidia.com/cutlass/>; CuTe; GEMM; grouped GEMM; MoE;
  FP8; FP4; NVFP4; MXFP8; MXFP4; tensor memory; `tcgen05`; warp-specialized kernels;
  persistent kernels; scheduling; epilogues; layouts; collective builders; examples.
- **NVIDIA Transformer Engine** —
  <https://docs.nvidia.com/deeplearning/transformer-engine/>; FP8; FP4; NVFP4; scaling;
  recipes; Blackwell / Hopper support.
- **NVIDIA Triton** — OpenAI Triton docs for NVIDIA / AMD backends; check not to confuse
  with NVIDIA AI Triton Inference Server; hwaccel Triton findings.
- **NVIDIA nvFuser / Apex / FlashAttention / xFormers** kernel docs only as programming
  examples, not hardware-manual substitutes.

**Interconnect, memory, networking, DPU**
- **NVLink** — <https://www.nvidia.com/en-us/data-center/nvlink/>; NVLink-C2C
  <https://www.nvidia.com/en-us/data-center/nvlink-c2c/>; NVLink Fusion
  <https://www.nvidia.com/en-us/data-center/nvlink-fusion/>; NVSwitch; NVLink Switch;
  NVLink domains; NVLink 4 / NVLink 5; NV-HBI; topology; NVLink SHARP.
- **NCCL** — <https://docs.nvidia.com/deeplearning/nccl/user-guide/docs/>; collectives;
  algorithms; protocols; topology; `NCCL_ALGO`, `NCCL_PROTO`, `NCCL_NVLS_ENABLE`,
  `NCCL_IB_HCA`, `NCCL_SOCKET_IFNAME`, `NCCL_NET_GDR_LEVEL`, `NCCL_P2P_LEVEL`; NVLS;
  CollNet; PXN; SHARP; tuning; NCCL debug; NCCL tests.
- **NVIDIA SHARP** —
  <https://docs.nvidia.com/nvidia-scalable-hierarchical-aggregation-and-reduction-protocol-sharp-rev-3-6-0.pdf>;
  NVIDIA Scalable Hierarchical Aggregation and Reduction Protocol; in-network reduction;
  SHARP in-network computing; NVLS.
- **GPUDirect** — <https://developer.nvidia.com/gpudirect>;
  **GPUDirect RDMA** <https://docs.nvidia.com/cuda/pdf/GPUDirect_RDMA.pdf>;
  GPUDirect RDMA user manual <https://networking-docs.nvidia.com/gpudirectrdma>;
  `nvidia-peermem` / `nv_peer_mem`; GPUDirect Storage; GPUDirect P2P; GPUDirect Async;
  GDRCopy.
- **RDMA Aware Networks Programming User Manual** —
  <https://docs.nvidia.com/rdma-aware-networks-programming-user-manual-1-7.pdf>;
  verbs; QP; CQ; MR; PD; SRQ; RDMA CM; SEND / RECV; READ / WRITE; atomics.
- **ConnectX-7 Adapter Cards User Manual** — <https://networking-docs.nvidia.com/connectx7hw/introduction>.
- **ConnectX-8 SuperNIC** —
  <https://docs.nvidia.com/networking/display/nvidia-connectx-8-supernic-for-ocp-3-0-user-manual.pdf>;
  ConnectX-8 Hot Chips slides; ConnectX-8 SuperNIC product docs; programmable RoCE; AI
  data-center networking; OCP 3.0; 400G / 800G / multi-rate variants as documented.
- **BlueField DPU / SuperNIC** — NVIDIA BlueField docs; BlueField-3; BlueField-4;
  BlueField DPU OS; BlueField SR-IOV; BlueField VF; hardware offload.
- **DOCA** — <https://docs.nvidia.com/doca/>;
  **DOCA Programming Guide** <https://docs.nvidia.com/doca/sdk/doca-programming-guide.pdf>;
  DOCA Core; DOCA Flow; DOCA Comch; DOCA GPUNetIO; DOCA GPU remote offload; DOCA
  Applications; DOCA DPU-GPU; DOCA Libs; DOCA SDK architecture; BlueField + ConnectX.
- **RDMA over Converged Ethernet** — NVIDIA DOCA RoCE docs
  <https://docs.nvidia.com/doca/sdk/rdma-over-converged-ethernet.pdf>; RoCEv2; PFC; ECN;
  DCQCN; congestion; Spectrum-X; lossless Ethernet; adaptive routing.
- **NVSHMEM** — <https://docs.nvidia.com/nvshmem/>; PGAS; symmetric memory; one-sided
  operations; GPU-initiated communication; NCCL interop.
- **NVIDIA Networking Linux Drivers / MLNX_OFED / DOCA-OFED**; `rdma-core`; `ibverbs`;
  `ibv_*`; `rdma_cm`; `ibstat`; `ibv_devinfo`; `perftest`; `ib_write_bw`; `ib_read_bw`;
  `ib_send_bw`; `ib_send_lat`; `nvidia-smi topo -m`; NCCL tests; `doca` tools.

### AMD

**CDNA instruction sets + whitepapers**
- **AMD Instinct MI300 (CDNA3) Instruction Set Architecture Reference Guide** —
  <https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-mi300-cdna3-instruction-set-architecture.pdf>
- **CDNA3 white paper** —
  <https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/white-papers/amd-cdna-3-white-paper.pdf>
- **CDNA4 Instruction Set Architecture Reference Guide** —
  <https://amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-cdna4-instruction-set-architecture.pdf>
- **CDNA4 architecture whitepaper** —
  <https://amd.com/content/dam/amd/en/documents/instinct-tech-docs/white-papers/amd-cdna-4-architecture-whitepaper.pdf>
- **CDNA5 Instruction Set Architecture Reference Guide** —
  <https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-cdna5-instruction-set-architecture.pdf>;
  `tensorverify/` also lists this under CDNA5 ISA.
- **AMD CDNA architecture page** — <https://www.amd.com/en/technologies/cdna.html>.
- **CDNA5 architecture whitepaper** —
  <https://www.amd.com/content/dam/amd/en/documents/products/technologies/cdna/amd-cdna5-whitepaper.pdf>;
  check current revision and whether it supersedes the older Instinct-hosted CDNA whitepapers.
- **GPUOpen: AMD GPU architecture programming documentation** —
  <https://gpuopen.com/amd-gpu-architecture-programming-documentation/>;
  canonical index for public PDF ISAs: RDNA 1 / 2 / 3 / 3.5 / 4, CDNA 1 / 2 / 3 / 4 / 5,
  Vega / GCN 3, plus the RDNA 3 MES (micro engine scheduler) firmware overview;
  check revision + hardware target; `tensorverify/` is the canonical ISA-verification layer.
- **Micro Engine Scheduler Specification (RDNA 3 MES firmware, GPUOpen)** —
  <https://gpuopen.com/download/micro_engine_scheduler.pdf>; 54-page PDF internally dated
  April 2024, published May 2024 (announced 2024-05-09); MES firmware + Queue Manager
  scheduling architecture for RDNA 3 (two-level scheduling, scheduler API/context/API
  processor/core scheduler/interrupt handler, round-robin + four priority levels, MES API
  surface pp. 16-46); an architecture overview, explicitly not a programming guide or ISA;
  cross-ref `isagent` Ch. 8.6.
- **GPUOpen: AMD machine-readable GPU ISA documentation** —
  <https://gpuopen.com/machine-readable-isa/>;
  XML ISA specifications (instructions, encodings, operands, data formats, descriptions)
  for CDNA 1–5, RDNA 1–4 and RDNA 3.5; `amdgpu_isa_cdna5.xml` + schema v1.2.0
  (CDNA5 only, updated 2026-08); C++ `IsaDecoder` API + `explorer::Spec`, ZIP spec
  download and GitHub [`GPUOpen-Tools/isa_spec_manager`](https://github.com/GPUOpen-Tools/isa_spec_manager)
  (MIT; CMake ≥3.10; `IsaDecoder` + `explorer::Spec`) schema; prefer these XML specs
  over community Markdown conversions when decoding/verifying instructions.
- **RDNA 3.5 ISA reference guide announcement (GPUOpen news)** —
  <https://gpuopen.com/news/amd-rdna-3-5-isa/>; originally posted 2024-09-16;
  links the RDNA 3.5 ISA reference guide PDF
  <https://www.amd.com/content/dam/amd/en/documents/radeon-tech-docs/instruction-set-architectures/rdna35_instruction_set_architecture.pdf>
  (3.2 MB); covers shader-core execution model, wave modes, memory hierarchy and
  instruction encodings.
- **AMD RDNA / CDNA / GCN ISA docs**; Radeon vs. Instinct distinctions; `gfx942`, `gfx950`,
  `gfx1200`, `gfx1201`, `gfx90a`, `gfx908`, `gfx1030`, `gfx1100` target names; verify target
  names against ROCm. `gfx1103` specifically = RDNA 3 Phoenix/Hawk Point iGPU (Radeon
  780M/760M/740M; 12/8/4 CU per the AMD ROCm GPU specifications table,
  <https://rocm.docs.amd.com/en/latest/reference/gpu-specs.html>, which lists gfx1103 under
  RDNA3); historically run via `HSA_OVERRIDE_GFX_VERSION` mapping to gfx1102, with official
  ROCm support reported from ROCm 7.13 TP `check` against the current support matrix.
  `gfx1151` = RDNA 3.5 Strix Halo iGPU (Radeon 8060S; 40 CU, up to 2.9 GHz, shared
  LPDDR5x-8000) per the same ROCm GPU specifications table.
- **AMD GPU ISA manuals as Markdown** community conversions only as secondary references;
  prefer AMD PDFs.

**ROCm + optimization**
- **ROCm documentation** — <https://rocm.docs.amd.com/>;
  **AMD ROCm Programming Guide (handbook, v10.2.0)** —
  <https://rocm-handbook.amd.com/projects/amd-rocm-programming-guide/en/latest>
  (source: <https://github.com/ROCm/amd-rocm-programming-guide>); official HIP programming
  model/runtime reference — kernel programming, runtime API (memory management, async
  execution, HIP graphs, cooperative groups, multi-device), tutorials (matmul, atomics,
  stencil), compilers; check current version (supersedes older HIP docs-6.3.0 pages cited
  below for unified memory — recheck before citing version-specific behaviour);
  ROCm hardware / GPU architecture <https://rocm.docs.amd.com/en/latest/reference/gpu-arch-specs.html>;
  **AMD GPU specifications** — <https://rocm.docs.amd.com/en/latest/reference/gpu-specs.html>;
  **AMD GPU architecture documentation** —
  <https://rocm.docs.amd.com/en/latest/reference/gpu-arch/index.html>;
  AMD Instinct; Radeon PRO; Radeon; CDNA; RDNA; GCN; VRAM; compute units; caches;
  registers; LDS; per-GPU specifications + architecture pages; MI300X; MI300A; MI325X;
  MI350X; MI355X; MI400; MI450; CDNA3; CDNA4; CDNA5; MFMA; HBM; NUMA; XCD / AID;
  memory partitioning; compute partitioning.
- **ROCm Optimization Guide**; CDNA3 dense MFMA builtins; CDNA4 dense MFMA builtins;
  `V_MFMA_*`; matrix cores; FP8 / FP4 / FP6; MXFP; scaling; transposition; LDS conflicts;
  register pressure; occupancy; `rocprof`; `rocprofiler`; `omnitrace`; `rocm-smi`;
  `amd-smi`; `rocminfo`; `hipcc`; HIP programming guide.
- **AMD Instinct MI300X accelerator docs** — <https://instinct.docs.amd.com/>;
  customer acceptance; system acceptance; MI300X data sheet
  <https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/data-sheets/amd-instinct-mi300x-data-sheet.pdf>;
  MI300X workload optimization; MI300X + H100 / H200 comparisons are marketing evidence,
  not hardware specification; MI300X memory capacity / bandwidth; XCD; AID; HBM3;
  Infinity Fabric; NUMA.
- **AMD Instinct MI300 series architecture deep dive**; MI300X 8 XCD + 4 AID + 8 HBM;
  MI300A CPU + GPU APU; MI300A memory subsystem; MI300X partitioning; `NPS1`, `NPS4`;
  XCD partition; memory partition; compute partition; `amd-smi` topology.
- **MI350 / MI355 / MI450 series docs**; CDNA4; HBM3E; packaging; cooling; rack design.
- **MI400-series AI/HPC split + UALink (secondary reporting)** —
  <https://www.tomshardware.com/pc-components/gpus/amd-to-split-flagship-ai-gpus-into-specialized-lineups-for-for-ai-and-hpc-add-ualink-instinct-mi400-series-models-takes-a-different-path>
  (Tom's Hardware, 2025-05-15, citing SemiAnalysis); reports MI450X tailored for low-precision
  AI (FP4 / FP8 / BF16) and MI430X for high-precision HPC (FP32 / FP64) from subsets of the
  CDNA Next architecture, plus UALink for scale-up; `reported`, not a vendor specification —
  verify model names, ISA and shipping status against AMD docs.
- **AMD Helios** reference rack — <https://www.amd.com/en/products/rackscale-solutions/helios.html>;
  MI455X planning in `agentic-ecosystem/`; verify whether hardware docs are public,
  vendor-shared, or `unverified`.
- **AMD Infinity Fabric**; Infinity Cache; XGMI; AMD 3D V-Cache; chiplets; Zen chiplets;
  EPYC NUMA; EPYC DDR5; AMD CPU + GPU; Grace-style coherent CPU-GPU alternatives.
- **AMD EPYC 9006 ("Venice") / Zen 6 + Zen 6c whitepaper coverage (secondary)** —
  <https://www.pcgameshardware.de/CPU-CPU-154106/Specials/Zen-6-Zen-6c-Epyc-Venice-Whitepaper-DDR6-Infinity-Fabric-Ethernet-1562186/>
  (English-translated article, 2026-12-09); summarizes AMD's 34-page Epyc 9006 whitepaper
  <https://www.amd.com/content/dam/amd/en/documents/epyc-business-docs/white-papers/amd-epyc-9006-server-cpus-architectural-leadership.pdf>:
  Zen 6 "Morpheus" (up to 96 cores) + Zen 6c "Monarch" (up to 256 cores) on TSMC N2 CCDs,
  identical ISA, AVX-512 + `AVX512_BMM`, DDR5-8000 / MRDIMM-12800, CXL 3.1, MEXT DRAM-to-flash
  tiering, SEV-SNP / SEV-TIO, UBPS / UPP / FAST power management, and Infinity Fabric over
  Ethernet (IFoE) as a future rack/pod fabric; DDR6 and IFoE are statements of intent without
  a date — prefer the AMD PDF for claims and tag secondary reporting `reported`.
- **AMD ROCm communication**; RCCL; ROCm RDMA; `rocSHMEM`; AMD communication libraries;
  MPI; UCC; libfabric; UCX; `RDMAV_FORK_SAFE`; GPU Direct RDMA on AMD; `hipMalloc`;
  `hipHostMalloc`; `hipMallocManaged`; `hipMemAdvise`; `hipMemPool`; `hipExtMalloc`.
- **RCCL documentation** — <https://rocm.docs.amd.com/projects/rccl/en/latest/>;
  ROCm Communication Collectives Library (RCCL 2.32.3 docs at time of check), multi-GPU /
  multi-node collectives optimized for AMD GPUs over PCIe + xGMI; install + build from source
  (`ROCm/rocm-systems` `projects/rccl`); device API + GIN, RMA / GIN / tuner / environment /
  Inspector plugins, NCCL Net plugin, fault tolerance, network telemetry, API reference,
  precision support + environment variables; check version + topology claims; `hwaccel/docs/collectives.md`
  is the canonical kernel-level collection.
- **Data movement on AMD multi-GPU systems (research evidence)** —
  <https://arxiv.org/html/2410.00801v1> — Schieffer et al., *Understanding Data Movement in
  AMD Multi-GPU Systems with Infinity Fabric* (arXiv:2410.00801v1, 2024-10-01); measured
  4x MI250X / 8 GCD node: Infinity Fabric/xGMI tiered links, HIP allocation strategies
  (`hipHostMalloc`, `hipMallocManaged`, XNACK), `hipMemcpyPeer` limited by SDMA engines
  (`HSA_ENABLE_PEER_SDMA`, `HSA_ENABLE_SDMA`), direct zero-copy kernel access, GPU-aware MPI
  vs. RCCL collectives; ROCm 5.7.0 / RCCL 2.17.1; benchmarks at
  <https://github.com/KTH-ScaLab/multi-gpu-comm>; single study, verify against current ROCm.
- **AMD Pensando** — <https://www.amd.com/en/products/network-interface-cards/pensando.html>;
  **Pollara 400 AI NIC**; **Pollara 400 complete guide** —
  <https://www.amd.com/content/dam/amd/en/documents/pensando-technical-docs/other/pensando-pollara-400-complete-guide.pdf>;
  **UG1801 AI NIC Pollara 400 Adapter Operations and Troubleshooting User Guide** —
  <https://docs.amd.com/r/en-US/ug1801-ai-nic-pollara-400-ops-guide>;
  AI NIC personas; VF creation; congestion; selective retransmission; path-aware congestion
  avoidance; software + hardware programmability; P4; Pensando DSC; DPU; OCP form factor;
  scale-out AI NIC + front-end host NIC; Hot Chips Pollara slides.
- **AMD AI networking direction and strategy (article PDF)** —
  <https://www.amd.com/content/dam/amd/en/documents/pensando-technical-docs/article/amd-ai-networking-direction-and-strategy.pdf>;
  vendor strategy article under Pensando technical docs; check revision + claims against
  product documentation, not as a hardware specification.

### Intel

**CPU ISA + optimization**
- **Intel® 64 and IA-32 Architectures Software Developer’s Manuals** —
  <https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html>;
  combined volumes PDF —
  <https://cdrdv2-public.intel.com/868137/325462-089-sdm-vol-1-2abcd-3abcd-4.pdf>;
  Volume 1 basic architecture; Volumes 2A/2B/2C/2D instruction reference; Volumes
  3A/3B/3C/3D system programming; Volume 4 MSRs; check current revision number.
- **Intel® Architecture Instruction Set Extensions and Future Features Programming Reference** —
  <https://cdrdv2-public.intel.com/790021/architecture-instruction-set-extensions-programming-reference.pdf>;
  current generated Intel instruction-set extensions PDF when reachable from
  <https://www.intel.com/content/www/us/en/content-details/790021/intel-architecture-instruction-set-extensions-programming-reference.html>;
  check latest revision; `tensorverify/` lists this as Intel AMX ISA reference.
- **Intel® Advanced Matrix Extensions (AMX)** chapter in instruction-set extensions reference.
  Hardware tiles; `LDTILECFG`; `STTILECFG`; `TILELOADD`; `TILESTORED`; `TILEZERO`;
  `TILERELEASE`; `TDPBSSD`; `TDPBSUD`; `TDPBUSD`; `TDPBUUD`; `TDPBF16PS`; `TDPFP16PS`;
  AMX-INT8; AMX-BF16; AMX-FP16; AMX-FP8 / AMX-FP16 variants where documented; OS permission;
  XTILECFG; XTILEDATA; CPUID; `XFEATURE_XTILEDATA`; `XFEATURE_XTILECFG`; Linux `ARCH_REQ_XCOMP_PERM`;
  XSAVE; XRSTOR; tile shape; tile registers; `tmm` registers; `TMUL`; intrinsic headers.
- **Intel® 64 and IA-32 Architectures Optimization Reference Manual** —
  <https://cdrdv2.intel.com/v1/dl/getContent/671488>; Volume 1;
  Volume 2 <https://cdrdv2.intel.com/v1/dl/getContent/787036>; documentation changes
  <https://cdrdv2.intel.com/v1/dl/getContent/779559>; cache; NUMA; SIMD; AVX; AVX2;
  AVX-512; AVX10; AMX; Sapphire Rapids; Emerald Rapids; Granite Rapids; Xeon 6; CPU
  topology; cluster-on-die; sub-NUMA clustering; memory; prefetch; instruction throughput
  and latency <https://cdrdv2.intel.com/v1/dl/getContent/723498>.
- **Intel Intrinsics Guide**; compiler docs; oneAPI; oneDNN; oneCCL; `icx`; `icc`;
  `clang`; `gcc` AMX intrinsics; `_tile_loadconfig`; `_tile_loadd`; `_tile_stored`;
  `_tile_dpbssd`; `_tile_dpbf16ps`; `_tile_dpfp16ps`; verify exact intrinsic names against
  compiler headers.

**Gaudi + accelerator software**
- **Intel® Gaudi® AI accelerator** docs; **Gaudi 3**; Gaudi 2; Gaudi 3 Hot Chips slides;
  Gaudi software suite; Habana docs <https://docs.habana.ai/>; PyTorch integration; custom
  ops; fused optimizers; `habana_frameworks.torch`; Gaudi model references; HCCL; Habana
  Collective Communications Library; Gaudi NIC; 24×200G / high-speed networking where
  documented; HBM; TPC; MME; tensor processing; systolic / matrix engine details from
  official docs; check which Habana docs are Intel-published vs. historical.
- **Intel oneAPI**; oneDNN; Xeon + GPU; XPU; Level Zero; SYCL; OpenCL; Vulkan; Intel
  Extension for PyTorch; OpenVINO; `sycl`; `ze_loader`; device memory; USM; `hwaccel/`
  SYCL / oneAPI / XPU findings.
- **Intel Xeon Scalable**; Xeon 6; Sapphire Rapids; Emerald Rapids; Granite Rapids; Sierra
  Forest; Clearwater Forest; Diamond Rapids; Xeon 6 SoC; Lunar Lake; AI PC; NPU; Intel Core
  Ultra; efficiency cores; performance cores; DDR5; LPDDR; CXL; NUMA; cache; chiplets;
  Foveros; EMIB; Intel 18A; Intel Foundry advanced packaging.
- **Intel packaging technology briefs** — Foveros; Foveros Direct 3D; Foveros 2.5D; EMIB;
  EMIB 3.5D; EMIB + Foveros; Co-EMIB; Intel advanced packaging paper
  <https://cdrdv2-public.intel.com/826148/Volume%206%20Intel%20Advanced%20Packaging%20Technology.pdf>;
  verify current product briefs on Intel Foundry.
- **Intel Mount Morgan IPU** — Hot Chips 2025; Intel E2200 IPU; infrastructure processing;
  network + security + storage offload; check public docs.
- **Intel IPU / DPU**; Intel SmartNIC; RDMA; GPUDirect equivalents; `iommu`; SR-IOV;
  VFIO; SPDK; DPDK.

### Google

**TPU architecture + programming**
- **TPU architecture** — <https://docs.cloud.google.com/tpu/docs/system-architecture-tpu-vm>;
  TPU system architecture <https://docs.cloud.google.com/tpu/docs/system-architecture>;
  TPU overview <https://cloud.google.com/tpu>; TPU VM; TPU pods; TPU slices; multi-slice;
  NUMA on TPU v6e; TPU v6e slices; TPU topology; 3D torus; OCS; ICI; DCN; HBM; MXU;
  SparseCore; scalar unit; vector unit; layout; sharding; MegaCore; dual-chiplet Ironwood.
- **TPU v4** — <https://docs.cloud.google.com/tpu/docs/v4>; TPU v4 paper
  <https://arxiv.org/abs/2304.01433>; optical circuit switches; OCS; TPU v4 pods;
  reconfigurable interconnect; Cube; `libtpu`; XLA; JAX; TensorFlow; Pallas.
- **TPU v5e** — <https://docs.cloud.google.com/tpu/docs/v5e>; training
  <https://docs.cloud.google.com/tpu/docs/v5e-training>; inference; cost-efficient
  inference; HBM; ICI; pods; slices; shapes.
- **TPU v5p** — <https://docs.cloud.google.com/tpu/docs/v5p>; training + serving; HBM;
  pods; 3D torus; performance; FP8 where documented.
- **Trillium / TPU v6e** — <https://docs.cloud.google.com/tpu/docs/v6e-intro>; Trillium;
  per-chip HBM; ICI; pods; slices; NUMA; training + inference; FP8; BF16.
- **Ironwood / TPU7x** — <https://docs.cloud.google.com/tpu/docs/tpu7x>; Ironwood; v7;
  TPU7x; dual-chiplet architecture; two TensorCores per chip; SparseCores; HBM3E; FP8;
  BF16; FP4 `unverified` unless documented; ICI; DCN; 9216-chip pods; OCS; Cube; Hot
  Chips Ironwood; Google Ironwood blog.
- **Cloud TPU performance guide** — <https://docs.cloud.google.com/tpu/docs/performance-guide>;
  model design considerations — <https://developers.googleblog.com/tpu-model-design-considerations-and-optimization-guide/>;
  shape alignment; padding; layout; systolic arrays; FP8; FP4; sparse; MoE; KV; flash
  attention; pipelining.
- **Pallas** — <https://docs.jax.dev/en/latest/pallas/index.html>; Pallas TPU; Pallas GPU;
  Mosaic TPU; `jax.experimental.pallas`; `pallas.tpu`; `pallas.mosaic_gpu`; block shapes;
  grid; pipelining; `pl.load`; `pl.store`; `pl.dot`; async; VMEM; SMEM; scratch; DMA;
  Hot Chips Pallas tutorial.
- **JAX**; XLA <https://openxla.org/xla>; `jax.jit`; `shard_map`; `PartitionSpec`;
  `NamedSharding`; `Mesh`; collectives; auto-sharding; SPMD; `donate`; layout; compiler;
  `XLA_FLAGS`; `LIBTPU_INIT_ARGS`; TorchTPU; PyTorch on TPU; MaxText; vLLM TPU.
- **Google TPU papers** — original TPU paper; TPU v1; TPU v2 / v3; TPU v4; TPU v5e;
  TPU v5p; Trillium; Ironwood; inference scaling; embeddings; SparseCore; OCS; systolic
  array; TPU hardware + software co-design.
- **Google Coral Edge TPU** — <https://coral.ai/docs/>; accelerator get started
  <https://coral.ai/docs/accelerator/get-started/>; TensorFlow Lite; quantized inference;
  INT8; Edge TPU compiler; runtime; Coral NPU separately at
  <https://developers.google.com/coral/guides/intro-coralNPU>; check first-gen Edge TPU
  vs. Coral NPU vs. TPU Cloud.
- **Google Coral NPU** — open RISC-V NPU docs; edge AI; quantization; Coral software.

### AWS

**Trainium + Neuron**
- **AWS Neuron** — <https://awsdocs-neuron.readthedocs-hosted.com/en/latest/>;
  NeuronSDK; PyTorch Neuron; JAX Neuron; TensorFlow Neuron; NeuronX; `torch-neuronx`;
  `jax-neuronx`; compilation; profiling; `neuron-ls`; `neuron-top`; `neuron-monitor`;
  Neuron runtime; Neuron compiler; model optimization.
- **NKI — Neuron Kernel Interface** —
  <https://awsdocs-neuron.readthedocs-hosted.com/en/latest/nki/get-started/about>;
  NKI Language Guide; NKI Programming Guide; NKI API; kernel authoring; direct access to
  Trainium instruction set, memory, scheduling; sequential programming model; tensor
  operations; DMA; collective; profiling; `nki` examples; NKI deep dives; MXFP8 matmul;
  `nki.isa`; `nki.language`; `nki.compiler`; check current namespace.
- **Trainium architecture**
  - Trainium1 — Trainium inferentia2 architecture reference —
    <https://awsdocs-neuron.readthedocs-hosted.com/en/latest/nki/guides/architecture/trainium_inferentia2_arch.html>;
    `tensorverify/` Trainium ISA reference.
  - Trainium2 — Trainium2 architecture; NeuronCore-v3; SBUF; PSUM; HBM3e; DMA;
    NeuronLink; trn2; UltraServers; SemiAnalysis Trainium2; Hot Chips.
  - Trainium3 — <https://awsdocs-neuron.readthedocs-hosted.com/en/latest/nki/guides/architecture/trainium3_arch.html>;
    Trainium3 architecture; NeuronCore-v4; TensorE systolic array; SBUF; PSUM; HBM;
    DMA engines; NeuronLink-v4; CC-Cores; FP8; MXFP8; BF16; FP32 accumulation; Hot Chips;
    `nki/guides/architecture/`; check current `trainium3_arch.html`.
  - **Memory hierarchy** —
    <https://awsdocs-neuron.readthedocs-hosted.com/en/latest/nki/get-started/about/memory-hierarchy-overview.html>;
    HBM; SBUF; PSUM; host memory; DMA; layout; tiling; accumulator; scratch.
- **Inferentia2**; inference; Trainium1; `inf2`; `trn1`; `trn1n`; `trn2`; `trn3`; AWS
  instance types; NeuronLink; topology; NUMA; EFA.
- **AWS EFA** — <https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/efa.html>; Elastic
  Fabric Adapter; OS bypass; RDMA read / write; **SRD — Scalable Reliable Datagram**; EFA
  + ENA; EFA-only; libfabric EFA provider; NCCL; MPI; `fi_info`; `fi_pingpong`; `efa`
  driver; `rdma-core`; `FI_PROVIDER=efa`; `NCCL_PROTO`; `NCCL_ALGO`; `FI_EFA_*`; AWS
  distributed training; `aws-ofi-nccl`; `aws-ofi-nccl` plugin; `EFA_INSTALLER`; verify
  current AWS docs.
- **AWS Nitro**; ENA; EBS; EFS; FSx; storage; security; SR-IOV; hardware offload.
- **AWS Neuron + EFA + NCCL**; NeuronLink vs. EFA; scale-up vs. scale-out; topology;
  NUMA; placement; cluster scheduling.

### Microsoft / Azure

- **Azure Maia 100**; Maia 300; Azure Maia for the era of AI; Hot Chips Inside MAIA 100;
  Hot Chips / Azure Maia 300 docs where public; Maia silicon + software + systems +
  networking + racks co-design; hardware semaphores; asynchronous programming; Maia +
  Microsoft AI frameworks; check which details remain `unverified`.
- **Azure ND**; NDv4; NDv5; ND Maia; ND H100; ND H200; ND Blackwell; ND GB200; Azure
  CycleCloud; Azure Batch; Azure Kubernetes; AKS GPU; NCCL; InfiniBand; Spectrum-X;
  RoCE; Ethernet; NVLink; NVSwitch; GB200 NVL72; cloud VM SKUs vs. chip-level facts;
  separate documented hardware from inferred deployment.
- **Microsoft CXL**; Type 3 memory; pooled memory; CXL.mem; CXL.cache; CXL 3.1; CXL 4.0;
  Azure memory; cloud memory expansion; check public docs.
- **Microsoft OCP** contributions; data-center hardware; rack; power; cooling; network;
  agentic-rack `agentic-ecosystem/` crosswalk.

### Meta

- **MTIA** — Meta Training and Inference Accelerator; MTIA v1; MTIA v2; MTIA 2i; MTIA
  300; MTIA 400 `reported`; next-generation training + inference accelerator; ranking /
  recommendation; DLRM; sparse compute; on-chip SRAM; LPDDR; HBM; NoC; chiplets; RISC-V;
  Hot Chips 2024 Next Gen MTIA; Hot Chips MTIA slides; Meta engineering blogs; MTIA 300
  paper “MTIA 300: Meta's First Training Chip Featuring Built-in NICs and Collective
  Offloading Engines”; 12×800 Gbps RDMA NIC chiplets; near-memory collective; message
  engines; ReduceScatter; collective offload; built-in NIC chiplets; check public vs.
  `unverified`.
- **Meta Catalina** NVL72; GB200 NVL72; rack architecture; liquid cooling; power;
  `agentic-ecosystem/` Ch 15.
- **Meta custom silicon**; MTIA + CPU + GPU; inference + training; recommendation;
  generative AI; scale; co-design.

### Other accelerator vendors & chiplet / memory companies

**Tenstorrent**
- Docs <https://docs.tenstorrent.com/>; **TT-Metalium** low-level kernel programming;
  TT-Metalium guide <https://docs.tenstorrent.com/tt-metal/latest/tt-metalium/index.html>;
  **METALIUM_GUIDE.md**; TT-NN; TT-Buda; TT-Fabric; **Blackhole**; Wormhole; Grayskull;
  Tensix; RISC-V; SFPU; FPU; NOC; NOC topology; data movement; explicit scratchpads;
  L1; DRAM; ethernet; multi-chip; TT-Fabric; Hot Chips Blackhole; community examples;
  `tt-metal`; `tt-nn`; check current docs namespace.

**Cerebras**
- SDK <https://sdk.cerebras.net/>; Cerebras SDK docs; CSL (Cerebras Software Language);
  **CSL programming**; tensor streaming; `SdkRuntime`; host runtime; `memcpy`; WSE;
  WSE-3; CS-3; wafer-scale; SRAM; memory; fabric; sparse; dense; dataflow; pipelines;
  kernels; **Computing with Cerebras** <https://sdk.cerebras.ai/computing-with-cerebras>;
  Hot Chips Cerebras; Cerebras CS-3 page <https://www.cerebras.ai/cs3>; check versioned
  SDK docs (`sdk.cerebras.net` vs. `sdk.cerebras.ai`; `training-api.cerebras.ai`).

**Groq**
- GroqDocs <https://console.groq.com/docs/overview>; API docs; LPU; TSP; Tensor Streaming
  Processor; SRAM; deterministic execution; functional slicing; matrix units; vector
  units; switch units; memory units; producer-consumer streams; compile-time scheduling;
  paper “Think Fast: A Tensor Streaming Processor (TSP) for Accelerating Deep Learning
  Workloads” <https://groq.com/groq-isca-paper-2020>; “A Software-defined Tensor
  Streaming Multiprocessor”; Hot Chips 34 slides; LPU explained; check hardware-manual
  vs. cloud API-only docs.

**Graphcore**
- IPU Programmer's Guide <https://docs.graphcore.ai/projects/ipu-programmers-guide/en/latest/>;
  Poplar SDK; PopLibs; PopART; PopTorch; IPU hardware; BSP; exchange; on-chip SRAM;
  memory; tiles; vertices; compute sets; sync; pipelining; MoE; transformer; examples;
  check SSL / current docs portal if offline.

**SambaNova**
- Docs <https://docs.sambanova.ai/>; SambaFlow; SambaStack; SambaCloud; SN30; SN40L;
  RDU; Reconfigurable Dataflow Unit; tiles; dataflow; vector + scalar + matrix + DMA;
  three-tier memory; HBM; DDR5; host memory; remote RDU; TLN; **SN40L paper**
  <https://sambanova.ai/hubfs/SN40L%20RDU%20Paper%2009%2007%2025.pdf>;
  SN40L hardware reference; **SN40L-16 hardware reference**; SN40L RDU paper; Hot Chips
  SN40L; “SambaNova SN40L Scaling the AI Memory Wall with Dataflow and Composition of
  Experts”; check current versioned docs.

**Qualcomm**
- **Hexagon DSP SDK** <https://developer.qualcomm.com/software/hexagon-dsp-sdk/getting-started>;
  **Qualcomm AI Engine Direct / QNN / QAIRT SDK**
  <https://qualcomm.com/developer/software/qualcomm-ai-engine-direct-sdk>;
  HTP backend; QHPI; custom op packages; QNN HTP; Hexagon NPU; Hexagon DSP; HVX; V68;
  **Hexagon V68 Programmer's Reference Manual** —
  <https://docs.qualcomm.com/doc/80-N2040-46/80-N2040-46_REV_B_Hexagon_V68_Programmers_Reference_Manual.pdf>;
  **Hexagon V68 HVX Programmer's Reference Manual** —
  <https://docs.qualcomm.com/doc/80-N2040-47/80-N2040-47_REV_E_Qualcomm_Hexagon_V68_HVX_ProgrammerS_Reference_Manual.pdf>;
  Hexagon LLVM tools; QuRT; FastRPC; shared memory; tensor accelerator; NPU + CPU + GPU
  partitioning; Snapdragon; Hot Chips Qualcomm; check NPU vs. DSP vs. HTP nomenclature.
- **Qualcomm Hexagon DSP architecture** historical paper / slides; Hexagon V66 / V68
  HVX; Hexagon microarchitecture paper; Qualcomm Snapdragon docs; check licensing.

**Arm**
- **Ethos-U55 NPU Technical Reference Manual** —
  <https://developer.arm.com/documentation/102420/0200>; support portal
  <https://support.arm.com/documentation/102420/0200>; non-confidential version; PDF
  download; NPU introduction; programmer's model; operator support; weight stream format;
  command stream; `NPU_OP_*`; driver; CMSIS; ethos-u-core-driver; Corstone-300;
  Corstone reference; Ethos-U55; check bot checks / sign-in; verified product brief
  <https://armkeil.blob.core.windows.net/developer/Files/pdf/arm-ethos-u-processor-series-brief-v2.pdf>.
- **Ethos-U65** — <https://developer.arm.com/documentation/102023/0000> if current; or
  Ethos-U65 docs portal; higher memory; check revision.
- **Ethos-U85** — <https://developer.arm.com/documentation/102685/0000>;
  support <https://support.arm.com/documentation/102685/0000>; command stream; transformer
  support; scalable MAC units; check current revision.
- **Arm SME** — Scalable Matrix Extension; SME Overview; SME2; `FMOPA` floating-point
  outer-product-and-accumulate; `FMOPS`; `BFMOPA`; `UMOPA`; `SMOPA`; verify exact
  instruction names; `tensorverify/` ARM SME reference
  <https://support.arm.com/documentation/109246/0101/SME-Overview/SME-and-SME2>;
  SME programming guide; streaming SVE; ZA storage; tile; vector length; Arm CPU matrix
  extensions; `hwaccel/` SME findings.
- **Arm SVE / NEON / i8mm / BF16 / DOTPROD**; Arm Neoverse; Arm Cortex; Arm CPU AI
  extensions; Arm SME + SVE; CMSIS-NN; KleidiAI; KleidiCV; KleidiAI kernels; Arm
  Compute Library; XNNPACK; oneDNN; Linux perf; check current docs.
- **Arm Coral NPU**; open RISC-V NPU; edge inference; quantization.

**Apple**
- **Metal** <https://developer.apple.com/metal/>; **Metal Shading Language Specification**
  <https://developer.apple.com/metal/Metal-Shading-Language-Specification.pdf>;
  Metal feature set tables; GPU families; Apple silicon; tile-based deferred rendering;
  imageblocks; threadgroups; simdgroups; `simdgroup_matrix`; matrix operations; shader
  storage; private / threadgroup / device memory; unified memory; `MTLBuffer`;
  `MTLDevice`; `MTLCommandQueue`; `MTLComputeCommandEncoder`; Metal Performance Shaders
  <https://developer.apple.com/documentation/metalperformanceshaders>;
  **MPSMatrix**; **MPSGraph**; **MPSNeuralNetwork**; Core ML; ANE `unverified` /
  not publicly specified; Apple Silicon memory bandwidth; HBM vs. unified DRAM `unverified`;
  `hwaccel/` Metal findings.
- **Apple GPU**; M1 / M2 / M3 / M4; Neural Engine; accelerated ML; check publicly
  documented vs. reverse-engineered; do not cite reverse engineering as vendor manual.

**Huawei / Ascend + China accelerators**
- **Ascend CANN** documentation <https://www.hiascend.com/en-sg/document>;
  CANN Community Edition; **Ascend C Operator Development**; **Ascend C Programming Guide**;
  operator library; `ops-math`; `ops-nn`; `ops-cv`; `ops-transformer`; HCCL; SHMEM; HIXL;
  AscendNPU IR; PTO Virtual Instruction Set; CATLASS; PyPTO; MindSpeed; Ascend product
  models; Ascend 910; Ascend 910B; Ascend 910C; Ascend 950; Atlas; check current vendor
  naming + public English docs.
- **Ascend** hardware architecture; AI Core; Cube; Vector; Scalar; MTE; UDMA; L0A / L0B /
  L0C; L1; L2; HBM; DDR; on-chip buffer; tensor; ND; NZ; FP16; BF16; INT8; FP8; check
  official names; separate `reported` / `unverified`.
- **Cambricon**; Biren; Moore Threads; MetaX; Iluvatar; Enflame; Kunlun; Tiangong;
  check public manuals vs. marketing; hwaccel Moore Threads / NPU references.

**Memory + in-memory / near-memory computing**
- **SK Hynix AiM** — AI-specific computing memory; AiMX; GDDR6-AiM; GDDR-PIM; Hot Chips
  SK Hynix; verified Hot Chips 2024 AiMX + Hot Chips 34 + ASPLOS slides; check official
  SK Hynix docs.
- **Samsung HBM-PIM**; HBM2-PIM; LPDDR5X-PIM; CMM-D; in-memory compute; processing-in-
  memory; near-memory; memory controller hooks; check publicly released manuals.
- **Micron** HBM; HBM3; HBM3E; HBM4; HBM4E `reported`; DDR5; LPDDR; datasheets; memory
  timing; refresh; ECC; HBM base die; HBM stack; in-memory compute.
- **d-Matrix Corsair**; in-memory computing chiplet; Hot Chips; check public docs.
- **Verified d-Matrix Corsair starting points.** Hot Chips 2025 slides —
  <https://hc2025.hotchips.org/assets/program/conference/day2/24_dMatrix_Bhoja_final.pdf>;
  Corsair whitepaper — <https://d-matrix.ai/pdf/d-Matrix-WhitePaper-Technical-FINAL.pdf>;
  product brief — <https://d-matrix.ai/pdf/d-Matrix-Corsair-Product-Brief-FINAL.pdf>;
  **DIMC**; SRAM; LPDDR5; chiplets; multi-die; DMX Link; DMX Bridge; check current
  revision + licensing; check whether DMX Link uses OCP ODSA vs. UCIe vs. proprietary
  extensions against current vendor docs.
- **UPMEM**; PIM; in-memory processing; check vendor docs.
- **Verified Hot Chips 31 starting point:** Fabrice Devaux, “Processing in Memory” /
  UPMEM PIM DRAM — <https://old.hotchips.org/hc31/HC31_1.4_UPMEM.FabriceDevaux.v2_1.pdf>;
  in-DRAM processing units; memory-native compute; check current SDK + hardware docs
  separately.
- **Kinara**; Ethos; edge NPU; check vendor docs.

### Memory + CXL + packaging standards

**Memory standards / vendor documents**
- **JEDEC** <https://www.jedec.org/standards-documents>; **DDR5**; JESD79-5; JESD79-5D
  <https://www.jedec.org/standards-documents/docs/jesd79-5d>; DDR5 SDRAM; LPDDR; LPDDR5;
  LPDDR5X; LPDDR6 `reported`; HBM; JESD235A HBM
  <https://www.jedec.org/standards-documents/docs/jesd235a>; HBM2; HBM3 JESD238B01
  <https://www.jedec.org/standards-documents/docs/jesd238b01>; HBM3E; HBM4 JESD270-4;
  HBM4E `reported`; GDDR; JEDEC press releases; full standards may require JEDEC membership
  or purchase; separate normative specs from press releases.
- **Micron HBM** <https://www.micron.com/products/memory/hbm>; HBM3; HBM3E
  <https://www.micron.com/products/memory/hbm/hbm3e>; HBM4
  <https://www.micron.com/products/memory/hbm/hbm4>; DDR5; LPDDR; datasheets; HBM stack
  capacity / bandwidth / organization; check current product pages.
- **Samsung HBM** <https://semiconductor.samsung.com/dram/hbm/>; HBM3; HBM3E
  <https://semiconductor.samsung.com/dram/hbm/hbm3e/>; HBM4
  <https://semiconductor.samsung.com/dram/hbm/hbm4/>; HBM4E; CMM-D; LPDDR5X-PIM;
  datasheets; check current product pages.
- **SK Hynix HBM**; HBM3; HBM3E; HBM4; HBM4E `reported`; HBM2-PIM; HBM-PIM; newsroom;
  `news.skhynix.com`; check product pages.
- **CXL Consortium** <https://computeexpresslink.org/>;
  **CXL specification** <https://computeexpresslink.org/cxl-specification/>;
  **CXL 3.1 evaluation copy**
  <https://computeexpresslink.org/wp-content/uploads/2024/02/CXL-3.1-Specification.pdf>;
  CXL 3.1 errata + clarifications; **CXL 4.0 evaluation copy**
  <https://computeexpresslink.org/wp-content/uploads/2026/02/CXL-Specification_rev4p0_ver1p0_2026February26_clean_evalcopy_v2.pdf>;
  CXL 3.0; CXL 3.2 `reported`; CXL 1.1 / 2.0; CXL.cache; CXL.mem; CXL.io; CXL.Type1;
  CXL.Type2; CXL.Type3; CXL switches; CXL fabric; coherent memory; pooled memory; memory
  expanders; KV cache; `numa`; Linux CXL docs; `cxl` tool; check current release.
- **CXL memory products**; Samsung CXL; Micron CXL; SK Hynix CXL; Intel CXL; Astera;
  SK Hynix; Samsung; Montage; Rambus; check publicly released manuals.
- **Cache coherence + memory ordering**; MESI; MESIF; MOESI; directory; snoop; HA / CHA;
  memory fences; atomics; acquire / release; sequential consistency; weak ordering;
  RTL2µSPEC references in `tensorverify/`; verify hardware-specific ordering.

**Chiplets + multi-die packaging standards**
- **UCIe Consortium** <https://www.uciexpress.org/>; <https://uciexpress.org/>;
  **Specifications** <https://www.uciexpress.org/specification>; **UCIe white papers**;
  **UCIe evaluation copy** —
  <https://uciexpress.org/_files/ugd/0c1418_93535a298a1444b3a39be31f878c68f6.pdf>;
  UCIe 1.0; UCIe 1.1; UCIe 2.0; UCIe 3.0; UCIe 4.0; UCIe-S; UCIe-A; UCIe-B; advanced
  package; standard package; FDI; RDI; die-to-die; protocol; PHY; link training; power;
  reliability; security; memory-centric chiplets; check member / evaluation-copy terms.
- **OCP / Open Domain-Specific Architecture** chiplet efforts; OCP accelerator; OCP
  hardware; open chiplet IP; check current OCP projects.
- **TSMC CoWoS** <https://www.tsmc.com/english/dedicatedFoundry/technology/cowos>;
  **TSMC 3DFabric**; CoWoS-S; CoWoS-L; CoWoS-R; CoWoS-X; CoWoS-CT; SoIC; InFO; HBM;
  silicon interposer; organic substrate; reticle; 2.5D; 3D; packaging; check current
  public TSMC pages.
- **Intel Foundry** Foveros; Foveros Direct; EMIB; EMIB 3.5D; Foveros + EMIB; Intel
  advanced packaging; Intel 18A; product briefs; check current URLs.
- **Samsung I-Cube / X-Cube**; Samsung FO-PLP; advanced packaging; HBM; check public docs.
- **ASE**; Amkor; JCET; Besi; Brewer Science; HD MicroSystems; Synopsys; Cadence; Siemens;
  packaging EDA; packaging analysis; check only if needed.
- **NVIDIA packaging**; NVIDIA Blackwell NV-HBI; Blackwell dual-die; CoWoS-L; HBM;
  Vera Rubin chiplets; NVLink chiplet; CPO; check NVIDIA + SemiAnalysis + Hot Chips
  sources.

**PCIe / CXL / network interconnects + NIC programming**
- **PCI-SIG** <https://pcisig.com/specifications>; PCIe Base Specification; PCIe 3.0 /
  4.0 / 5.0 / 6.0 / 7.0; PCIe 6.0 page <https://pcisig.com/pci-express-6.0-specification>;
  lanes; root complex; endpoint; switch; ACS; ATS; PASID; SR-IOV; VF / PF; IOMMU;
  resizable BAR; `VFIO`; `iommu`; `pcie_aspm`; `lspci`; `setpci`; PCIe bandwidth; PCIe
  latency; PCIe NUMA; PCIe topology; check specification purchase / member terms.
- **CXL** above; CXL over PCIe; CXL switches; Type 3; coherent memory; check public eval
  copy.
- **InfiniBand Trade Association** <https://www.infinibandta.org/>;
  **InfiniBand specification** <https://www.infinibandta.org/ibta-specification/>;
  Volume 1; Volume 2; RoCE; RoCEv2; XDR; NDR; HDR; EDR; 800G; 400G; link speeds; QP;
  transport; reliable connection; reliable datagram; unreliable datagram; multicast;
  SHARP; `IBV_*`; `ibv_*`; `rdma_*`; `ibstat`; `ibv_devinfo`; `perftest`; `rping`;
  `rdma_cm`; check member-only full text.
- **RoCEv2**; RDMA over Converged Ethernet; PFC; ECN; DCQCN; lossless; congestion;
  adaptive routing; NVIDIA DOCA RoCE guide; NVIDIA ConnectX; Cisco; Broadcom; Marvell;
  check vendor config guides.
- **Ultra Ethernet Consortium** <https://ultraethernet.org/>;
  **Ultra Ethernet Specification** <https://ultraethernet.org/specification-history/>;
  current 1.1 spec; UEC 1.0; UEC 1.0.2; UEC 1.0.3; transport; congestion; packet
  spraying; ordering; reliability; in-network telemetry; AI / HPC; check current release.
- **RDMA**; kernel bypass; OS bypass; user-space; zero-copy; one-sided; two-sided;
  registered memory; pinned memory; scatter-gather; memory windows; `libibverbs`;
  `librdmacm`; `rdma-core`; `libfabric` <https://ofiwg.github.io/libfabric/>;
  libfabric man pages; `fi_*`; `FI_PROVIDER`; UCX <https://openucx.readthedocs.io/>;
  UCX prog guide; NCCL plugins; `aws-ofi-nccl`; DPDK <https://doc.dpdk.org/guides/prog_guide/>;
  DPDK PMD; AF_XDP; XDP; `tc`; `ethtool`; `iproute2`; `mlnx_perf`; `perftest`.
- **NVMe-oF**; NVMe; NVMe over Fabrics; NVMe over RDMA; NVMe over TCP; NVMe over FC;
  storage network; GPUDirect Storage; KV offload; check vendor docs.
- **DPU / SmartNIC programming**; P4; eBPF; XDP; DOCA Flow; DOCA Pipeline; Flow offload;
  crypto offload; compression offload; TLS offload; storage offload; RDMA offload; AI
  inference on DPU; DPU memory; host isolation; telemetry; check publicly released
  programming guides.

### Systolic arrays + accelerator research

- **H. T. Kung**, “Why Systolic Architectures?” *IEEE Computer*, 1982 —
  <https://eecs.harvard.edu/~htk/publication/1982-kung-why-systolic-architecture.pdf>;
  Kung & Leiserson, “Systolic Arrays (for VLSI)”; systolic algorithms; I/O complexity;
  compute-bound vs. memory-bound; VLSI.
- **N. P. Jouppi et al.**, “In-Datacenter Performance Analysis of a Tensor Processing
  Unit” — <https://arxiv.org/abs/1704.04760>; TPU v1; systolic array; MACs; memory;
  latency; throughput; cost-performance; inference.
- **N. P. Jouppi et al.**, “TPU v4: An Optically Reconfigurable Supercomputer for Machine
  Learning with Hardware Support for Embeddings” — <https://arxiv.org/abs/2304.01433>.
- **Eyeriss** <https://eyeriss.mit.edu/>; Eyeriss papers; row-stationary dataflow;
  energy-efficient CNN accelerator; memory hierarchy; spatial arrays; data reuse; Eyeriss
  v2.
- **Gemmini** <https://github.com/ucb-bar/gemmini>; paper
  <https://arxiv.org/abs/1911.09925>; Berkeley spatial array generator; systolic array;
  RoCC; matrix multiplication; dataflow; scratchpad; accumulator; DMA; software stack;
  Chipyard.
- **SCALE-Sim** <https://github.com/scalesim-project/SCALE-Sim>; original ARM SCALE-Sim;
  SCALE-Sim v3; cycle-accurate systolic accelerator simulator; dataflow; memory; Ramulator;
  GEMM; conv; pooling.
- **Timeloop** <https://timeloop.csail.mit.edu/>; NVlabs timeloop; mapping; dataflow;
  architecture DSE; memory hierarchy; accelerator modeling; `timeloop-mapper`;
  `timeloop-model`; Accelergy.
- **MAESTRO** <https://github.com/maestro-project/maestro>; dataflow; accelerator
  modeling; cost model; memory; check current docs.
- **DRAMSim3** <https://github.com/umd-memsys/dramsim3>; **Ramulator**
  <https://github.com/CMU-SAFARI/ramulator>; Ramulator 2; memory controller simulation;
  DDR; LPDDR; HBM; GDDR; timing; scheduling; check current repo names.
- **gem5**; architectural simulation; NUMA; cache; memory; CPU + accelerator; check
  versions.
- **DianNao / DaDianNao / ShiDianNao / PuDianNao**; TPU; NPU; NN accelerator history;
  dataflow; check papers.
- **NVIDIA CUTLASS**; CUTLASS profiler; GEMM; MMA; tensor cores; Blackwell; Hopper;
  FP8; FP4; sparse; grouped; persistent; stream-K; cluster; check docs.
- **Triton**; FlashAttention; xFormers; SageAttention; DeepGEMM; DeepEP; CUDA Tile;
  Megakernels; ThunderKittens; CUTLASS; hwaccel kernel catalog; hardware-specific
  optimization not substitute for vendor hardware manuals.

## ISA references

Refer to `tensorverify/` for full ISA verification; this repo should map hardware to ISA,
not duplicate tensor-kernel proof work. Starting references:

- **NVIDIA PTX ISA** — <https://docs.nvidia.com/cuda/parallel-thread-execution/index.html>;
  PDF <https://docs.nvidia.com/cuda/pdf/ptx_isa_9.5.pdf>; SASS inspection tools; Hopper
  tuning; Blackwell tuning; `mma.sync`; `wmma`; `wgmma`; `tcgen05`; TMEM; TMA; async
  copy; barriers; `ldmatrix`; `stmatrix`; `cp.async`; `cp.async.bulk`; `cp.async.bulk.tensor`;
  `mbarrier`; `elect.sync`; `fence`; `membar`; `bar.sync`; `barrier.cluster`;
  `mma.sp`; block scaling; `mxfp`; `nvfp4` where documented. Secondary browsable indexes:
  instructionsets.com PTX integer-arithmetic category
  (<https://instructionsets.com/ptx/categories/integer-arithmetic-instructions/>) and its
  cross-ISA Bit-Field Extract compare (PTX `bfe` vs AMDGPU)
  (<https://instructionsets.com/compare/bit-field-extract/>), and the PTX-basics tutorial
  (<https://viswaravi.github.io/blog/cuda/microarchitecture/ptx-basics/>); navigation /
  background only — verify semantics against the official PTX ISA and AMD machine-readable
  ISA; canonical verification home is `tensorverify/`.
- **AMD CDNA3 (MI300X) ISA** —
  <https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-mi300-cdna3-instruction-set-architecture.pdf>;
  `tensorverify/`.
- **AMD CDNA4 ISA** —
  <https://amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-cdna4-instruction-set-architecture.pdf>.
- **AMD CDNA5 ISA** —
  <https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-cdna5-instruction-set-architecture.pdf>;
  `tensorverify/`.
- **Intel AMX** —
  <https://cdrdv2-public.intel.com/790021/architecture-instruction-set-extensions-programming-reference.pdf>;
  `tensorverify/`.
- **Intel vISA** — <https://github.com/intel/intel-graphics-compiler/blob/master/documentation/visa/6_instructions.md>;
  `tensorverify/`.
- **Arm SME** — <https://support.arm.com/documentation/109246/0101/SME-Overview/SME-and-SME2>;
  `tensorverify/`.
- **Arm Ethos-U55** — <https://developer.arm.com/documentation/102420/0200>;
  command stream; operator list; weight stream; check current revision.
- **Arm Ethos-U85** — <https://developer.arm.com/documentation/102685/0000>.
- **Qualcomm Hexagon V68** —
  <https://docs.qualcomm.com/doc/80-N2040-46/80-N2040-46_REV_B_Hexagon_V68_Programmers_Reference_Manual.pdf>;
  **HVX V68** —
  <https://docs.qualcomm.com/doc/80-N2040-47/80-N2040-47_REV_E_Qualcomm_Hexagon_V68_HVX_ProgrammerS_Reference_Manual.pdf>.
- **Google TPU / Pallas** — TPU system architecture; Pallas TPU guide; TPU7x; verify
  instruction-set references where Google publishes them; separate public docs from
  inferred internals.
- **AWS Trainium** —
  <https://awsdocs-neuron.readthedocs-hosted.com/en/latest/nki/guides/architecture/trainium_inferentia2_arch.html>;
  Trainium3 architecture; NKI language guide; NKI instruction set; `tensorverify/`.
- **Tenstorrent TT-Metalium**; Blackhole; Wormhole; check published ISA / instruction
  docs vs. C++ kernel APIs.
- **Cerebras CSL**; **Groq TSP**; **Graphcore Poplar**; **SambaNova**; check vendor SDK
  docs for instruction-level vs. library-level programming.
- **Apple Metal** shading language; `simdgroup_matrix`; check hardware matrix instruction
  mapping only where documented.
- **RISC-V**; RVV; custom AI extensions; Arm; x86; CPU SIMD; check vector lengths,
  matrix extensions, and AI accelerator instructions.

## Deployment references

Refer to `agentic-ecosystem/`; verify which claims are `reported`, `estimate`, or
`unverified`. Map hardware mechanisms to realistic deployments rather than assuming a chip
feature implies a shipped product.

- **Reference racks:** NVIDIA GB200 NVL72; NVIDIA GB300 / Blackwell Ultra NVL72; NVIDIA
  Vera Rubin; NVIDIA Kyber; NVIDIA CPO; Meta Catalina NVL72; AMD Helios MI455X; AMD
  MI300X / MI325X / MI350X / MI355X racks; Google TPU pods / TPU7x; AWS Trainium2 /
  Trainium3 UltraServers; Azure ND; Azure Maia; Microsoft Maia rack; Intel Gaudi racks;
  CPU sandbox racks; hybrid CPU + GPU; CXL memory racks; disaggregated prefill / decode;
  KV cache servers; inference servers; training clusters; MoE clusters; reasoning model
  serving; agentic fleets.
- **Deployment questions:** scale-up vs. scale-out; NVLink vs. InfiniBand vs. RoCE vs.
  Spectrum-X vs. Ultra Ethernet vs. Ethernet vs. NVLink-C2C vs. CXL; HBM capacity;
  HBM bandwidth; DDR; LPDDR; CXL; NUMA; chiplets; multi-die; power per rack; cooling;
  reliability; SLAs; TCO; utilization; cluster scheduling; placement; multi-tenancy;
  sandboxing; security; compliance; data residency; supply chain; vendor roadmaps;
  benchmark scepticism; MLPerf; agentic workloads; session fan-out; KV reuse; KV
  migration; KV-aware routing; disaggregated serving; retrieval; tools; orchestration;
  sandbox pools; checkpointing; checkpoint restore; snapshot; fork; memory pressure;
  tail latency; p50 / p95 / p99; queueing; overprovisioning; failure recovery.
- **Sources in `agentic-ecosystem/`:** Part I physical limits; Ch 4 NIC + memory + CPU +
  GPU recommendations; Ch 10 power / memory / interconnect; Ch 11 rack; Ch 12 memory;
  Ch 13 network; Ch 14 cooling; Ch 15 reference racks; Ch 16 workloads; Ch 17 scheduling;
  Ch 18 swarms; Ch 19 workflows; Ch 20 agentic stacks; Ch 22 performance / throughput;
  Ch 23-29 vendor SWOT, scenarios, red team. Cross-check hardware claims against vendor
  manuals and independent hardware analysis, and tag confidence.

## Output

Write a descriptive, source-grounded research article in **`findings-MODELNAME.html`**.
Replace `MODELNAME` with the model name; replace spaces / special characters outside letters,
digits, dot, underscore, hyphen with hyphens if needed. Keep it academic in tone but
self-contained and readable. If a date-sensitive snapshot date is needed, use the current
date; source revision dates should come from documents, not invented.

**Required sections**
- **Executive summary** with concept map / infographic; key hardware takeaways; hardware
  taxonomy; what is documented vs. `reported` / `estimate` / `unverified`; top sources.
- **Executive-summary major design archetypes infographic.** Near the top of the executive
  summary, include a large **interactive infographic** of major hardware design archetypes.
  Required nodes / cards / clickable regions at minimum:
  - **CPU** — scalar + SIMD + multi-core + NUMA + cache hierarchy + memory controller +
    AI extensions (AMX / AVX / SME / VNNI); CPU + accelerator heterogeneity; CPU memory
    pooling; checkpoint / orchestration / KV / retrieval; datacenter / on-prem / edge.
  - **GPU** — SIMT + SIMD + tensor cores + HBM + caches + scratchpad + NOC + multi-die +
    NVLink + NIC; GPGPU + AI; training + inference; FP16 / BF16 / FP8 / FP4; CUDA / ROCm /
    SYCL / Metal ecosystems; scale-up + scale-out.
  - **Dataflow** — spatial dataflow; systolic arrays; streaming; weight-stationary;
    output-stationary; input-stationary; reconfigurable; pipeline; scratchpad; DMA;
    tensor core + MXU + TensorE + RDU + IPU + TSP + WSE; data movement; scheduling;
    compile-time vs. runtime; accuracy + shape constraints.
  - **In-memory** — compute inside memory arrays / banks; SRAM / DRAM / HBM / Flash /
    ReRAM / PCM / FeFET / memristor; analog + digital; bitwise + matrix; PIM; in-memory
    computing; in-situ; noise / accuracy; calibration; packing; reliability; software
    model.
  - **Near-memory compute** — logic next to memory rather than inside cells; per-bank;
    per-die; base-die; memory-side; NIC-side; CXL; chiplet; HBM-attached; LPDDR;
    memory-side acceleration; data movement reduction; scheduling; locality; coherence.
  - **Co-packaged** — co-packaged memory; co-packaged optics; chiplets; multi-die; HBM
    on interposer; DRAM-under-logic; SRAM beside compute; NIC chiplets; optical chiplets;
    UCIe; CoWoS; EMIB; Foveros; NV-HBI; Infinity Fabric; package-level bandwidth; NUMA;
    thermal + packaging + test + reliability; `reported` vs. shipping + `unverified`.
  - **Optical** — optical interconnects; CPO; silicon photonics; optical chiplets; photonic
    interposer; optical I/O; optical switching; OCS; WDM; laser + modulator +
    photodetector; NIC + switch + rack + chiplet + scale-up + scale-out; optical vs.
    electrical; protocol transparency; telemetry; reliability; serviceability; check not
    all optical links imply optical compute.
  - **Memory pool** — CXL.mem; CXL.cache; pooled memory; memory expanders; CXL Type 3;
    disaggregated memory; shared memory; KV cache pools; NUMA; remote memory; cloud
    memory; CXL switches; hierarchy; capacity vs. bandwidth vs. latency; placement;
    policy; security; reliability; check CXL-attached vs. co-packaged vs. in-memory.
  - **Others** — systolic array; tensor core; analog AI; neuromorphic; photonic AI;
    FPGA; ASIC; DSP; NPU; TPU; Trainium; edge NPU; SmartNIC / DPU / IPU; in-network
    computing; SRAM accelerator; wafer-scale; SIMD; VLIW; MIMD; reconfigurable;
    CGRA; memory-centric; quantum `unverified`; 1-bit; ternary; FP4; FP8; MX; MoE;
    KV; attention; diffusion; recommendation; real-time; checkpoint; restore.
  - Each archetype node should show: definition; representative real hardware / product;
    who uses it; datacenter vs. on-prem vs. edge; workload; key bottleneck; hardware
    mechanism; software implications; kernels; memory; interconnect; NUMA / chiplets;
    numerics; accuracy; perf; perf/W; perf/area `embedded`; perf/$; packaging; power;
    thermal; reliability; cloud provider adoption + roadmap; source links; confidence
    (`reported`, `estimate`, `unverified`); contrast with nearest archetypes; click /
    hover / focus reveals full reasoning; links jump to relevant sections. Include visual
    comparison rather than just lists / cards / grids of text; label figure with number +
    caption; caption explains archetype edges and which claims are `reported`, `estimate`,
    or `unverified`.
- **AI hardware taxonomy:** accelerator class; workload; compute; memory; I/O; network;
  packaging; deployment; software exposure.
- **Systolic arrays & matrix engines:** systolic array; tensor core; MMA; MXU; TensorE;
  systolic dataflow; tile shapes; numerics; operand movement; instruction mapping;
  compute-bound vs. memory-bound; references.
- **Vector, scalar, control, sparsity, attention, KV-cache hardware;** what is hardware vs.
  software; check whether KV cache is HBM / SRAM / CXL / host / remote; KV transfer.
- **On-chip memory:** register files; caches; scratchpads; accumulators; tensor memory;
  SBUF / PSUM; LDS; Infinity Cache; cluster cache; shared memory; coherence; banking;
  capacity; bandwidth; latency; ECC.
- **Memory controllers:** scheduling; banking; row buffer; refresh; ECC; QoS; HBM / DDR /
  LPDDR / CXL; bandwidth; capacity; locality; NUMA; per-die / per-chiplet controllers;
  memory-side compute.
- **Coherence + memory ordering + data exclusivity:** hardware-provided vs.
  software-managed vs. non-coherent; scope; cache-coherent regions; scratchpads;
  register files; accumulators; shared vs. private; exclusive ownership; shared reads;
  shared writes; atomic read-modify-write; ordering; fences; acquire / release;
  release / acquire `check`; `memory_order_*`; `__syncthreads`; `__threadfence`;
  `__threadfence_system`; `__syncwarp`; `mbarrier`; `bar.sync`; `membar`; `fence`;
  `mfence`; `sfence`; `lfence`; `dmb`; `dsb`; `isb`; `cp.async`; async copy; commit /
  wait; DMA; cache flush; cache invalidate; unified / managed memory; pinned memory;
  peer-to-peer; CPU-GPU; GPU-GPU; NIC; NUMA; multi-socket; chiplets; multi-die;
  **MESI**; MSI; MOSI; MESIF; MOESI; snoop; directory; invalidation; eviction;
  write-back; write-through; RFO; read-for-ownership; `CHA`; `HA`; `CCX`; `CCD`;
  `XCD`; `AID`; `MALL`; Infinity Cache; cluster cache; CXL.cache; CXL.mem; CXL Type
  1 / Type 2 / Type 3; CXL back-invalidation; NVLink-C2C; NVLink; NVSwitch; Infinity
  Fabric; UCIe; **cache coherence vs. memory consistency**; atomicity vs. ordering;
  ordering vs. accuracy; **data exclusivity**; concurrent access; **races**; false
  sharing; true sharing; read-after-write; write-after-read; write-after-write;
  atomic reduction order; floating-point non-associativity; reproducibility; accuracy;
  `tensorverify/`; `hwaccel/`; **KV**; KV sharing; KV migration; model-weight sharing;
  checkpoint consistency; recovery; security; reliability; checkpoint `reported`.
- **Coherence + memory-ordering matrix:** per hardware design; coherent vs. non-
  coherent memory; coherence scope; protocol; cache states; ownership; invalidation;
  atomics; fences; DMA; ordering; CPU + accelerator; GPU-GPU; NIC; NUMA; chiplets;
  CXL; multi-die; systolic / scratchpad; verification; source + `unverified`.
- **Page-size + address-translation + large-page + migration matrix:** per hardware
  design; base page; large page; huge page; CPU 4 KiB base; x86-64 2 MiB / 1 GiB
  check; Arm 4 KiB / 16 KiB / 32 KiB / 64 KiB check; NVIDIA GPU prefer 2 MiB or
  larger; verified CUDA `cudaMalloc*` / `cudaMallocManaged` GPU-resident **2 MB**;
  CPU-resident system page; `cudaMallocHost`; `cudaHostRegister`; `cudaMallocAsync`;
  `cuMem*`; virtual + physical + allocation + access + transfer + cache-line +
  migration granularity; page table; TLB; address translation; mapping; faults; prefetch;
  hints; migration; eviction; fragmentation; memory bloat; internal + external
  fragmentation; contiguity; alignment; NUMA; chiplets; cross-die; CPU-device; PCIe;
  NVLink; CXL; UCIe; NIC; remote; memory pool; KV; checkpoint; accuracy; reliability;
  security; perf + perf/W + perf/area + perf/$; mitigations; source + `unverified`.
- **Page-size + address-translation + migration table:** component; base page size;
  large-page size; supported sizes; virtual + physical; allocator; page table; TLB;
  migration granularity; fault type; prefetch; placement; locality; ordering; coherence;
  accuracy; reliability; software + hardware requirement; verification; source.
- **CPU-device + device-device interconnect bandwidth + bottlenecks:** PCIe; PCIe
  Gen3 / Gen4 / Gen5 / Gen6 / Gen7 `check`; PCIe x1 / x4 / x8 / x16; negotiated speed;
  negotiated width; per-lane; per-direction; bidirectional; payload vs. raw; lane
  count; CPU PCIe lanes; per-socket; per-NUMA; shared lanes; root complex; PCIe
  switch; retimer; CXL; NVLink; NVLink-C2C; NVLink Fusion; NVSwitch; AMD Infinity
  Fabric; Intel UPI; DMI; HyperTransport; UCIe; CCIX; CAPI; OpenCAPI; NVMe; SATA;
  USB; Ethernet; InfiniBand; RoCE; Spectrum-X; Ultra Ethernet; CPO; optical; OCS;
  memory; HBM; co-packaged; memory pool; NIC; GPUDirect; P2P; NIC-GPU; NIC-memory;
  H2D; D2H; host-to-device; device-to-host; device-to-device; transfer size;
  serialization; packing; quantization; compression; alignment; contiguous vs. strided;
  pinned; registered; pageable; zero-copy; async; DMA; overlap; batching; chunking;
  latency; RTT; queueing; congestion; ordering; reliability; aggregate vs. per-device;
  scale-up; scale-out; **PCIe bandwidth budget**; measured vs. `reported` vs. `estimate`
  vs. `unverified`; check `nvidia-smi topo -m`, `lspci`, `hwloc`, `numactl`, `ethtool`.
- **CPU-device + device-device interconnect matrix:** component; link type; speed;
  width; shared vs. dedicated; per-direction; bidirectional; per-device; aggregate;
  bandwidth; latency; reach; ordering; coherence; reliability; contention; power; cost;
  software; workload; cloud / on-prem / edge; evidence + source; mitigation.
- **NICs & networking:** NIC class; RDMA; verbs; InfiniBand; RoCE; GPUDirect; NVLink;
  NVSwitch; SHARP; NVLS; CPO; Spectrum-X; Ultra Ethernet; scale-up / scale-out; topology;
  congestion; reliability; in-network computing; DPU / SmartNIC; MoE / KV traffic;
  NIC-per-GPU; NIC chiplets.
- **NUMA:** NUMA nodes; memory policy; pinning; affinity; first-touch; interleave; CPU +
  GPU; chiplets; CXL; topology; diagnostics; workarounds; implications for kernels and
  scheduling.
- **Chiplets & multi-die:** packaging; UCIe; CoWoS; EMIB; Foveros; NV-HBI; Infinity
  Fabric; XCD / AID; Blackwell dual-die; Ironwood dual-chiplet; HBM stacks; cross-die
  latency / bandwidth; NUMA / coherence; placement; reliability; supply chain.
- **Interconnects:** die-to-die; chiplet; chip-to-chip; CPU-GPU; GPU-GPU; NVLink-C2C;
  PCIe; CXL; NVLink; InfiniBand; Ethernet; RoCE; Ultra Ethernet; CPO; optical; NOC;
  fabric; bandwidth; latency; ordering; reliability.
- **Numerics:** FP32; TF32; BF16; FP16; FP8; FP6; FP4; INT8; INT4; MX; NVFP4; block
  scaling; accumulation; sparsity; quantization; check accuracy; tensor verification link.
- **Power, thermal, packaging, reliability:** watts; density; cooling; memory supply;
  HBM; packaging cost; yield; testing; ECC; RAS; faults; errata; reliability; redundancy;
  checkpoint; deployment constraints.
- **Hardware failure + acceptance testing tools matrix:** `nvbandwidth`; NCCL Tests;
  `all_reduce_perf`; `all_gather_perf`; `reduce_scatter_perf`; `alltoall_perf`;
  `broadcast_perf`; `sendrecv_perf`; correctness; performance; `-c N` output checks;
  RCCL tests; NVIDIA DCGM `dcgmi diag`, `dcgmi health`, `dcgmi stats`, `dcgmi nvlink`;
  `nvidia-smi`, `nvidia-smi -q`, ECC, `ROW_REMAPPER`, Xid, NVLink, PCIe, memory,
  thermal, power, NVIDIA Fabric Manager; GPU Burn; `compute-sanitizer`; `memcheck`;
  `racecheck`; `synccheck`; `initcheck`; CPU `memtest86`; `memtest86+`; `memtester`;
  `stressapptest`; `stress-ng`; `mcelog`; `rasdaemon`; `EDAC`; `ipmitool`; `BMC`;
  memory + checkpoint + restore + accuracy + soak + burn-in + scrub + remapping +
  fault injection `safe only`; `fio`; `badblocks`; `smartctl`; `nvme self-test`;
  `numactl`; `hwloc`; NUMA; CXL `cxl` `ndctl` `daxctl`; NIC + NIC-test + network-test;
  `perftest`; `ib_write_bw`; `ib_read_bw`; `ib_send_bw`; `ib_send_lat`; `ib_write_lat`;
  `ib_read_lat`; `ib_atomic_*`; `rping`; `fi_pingpong`; `fi_info`; `ucx_perftest`;
  `ibv_devinfo`; `ibstat`; `iblinkinfo`; `ibnetdiscover`; `ibqueryerrors`; `ibping`;
  `perfquery`; `ibdiagnet`; `ibdiag`; `ibsysstat`; `iperf3`; `netperf`; `sockperf`;
  `ethtool`; `ethtool -S`; `ethtool -t online/offline check`; `ethtool -m`; FEC; BER;
  FEC stress; CRC; symbol; lane; LOS; LOL; PRBS; BERT; OTDR; `mlnx_perf`; `mst`;
  `mstflint`; `mlxlink`; `DOCA`; **OSU Micro-Benchmarks**; `osu_latency`; `osu_bw`;
  `osu_bibw`; `osu_allreduce`; `osu_alltoall`; `osu_allgather`; `osu_reduce`;
  `osu_reduce_scatter`; `osu_bcast`; `osu_barrier`; `osu_get_bw`; `osu_put_bw`;
  **Intel MPI Benchmarks**; **HPL**; **HPL-MxP**; **HPCG**; **DGEMM**; **STREAM**;
  **AMD RVS**; `rocm_bandwidth_test`; **RDC**; `amd-smi`; `rocm-smi`; **RCCL tests**;
  **Intel Gaudi `hl_qual`**; `hl-smi`; `xpu-smi`; `xpumcli`; **OCP**; **OCP-Diag**;
  **OEM** acceptance; **cloud provider** acceptance; **Supermicro**; **Dell**; **HPE**;
  **Lenovo**; **Cisco**; **Broadcom**; **Marvell**; **Arista**; **Cerebras**;
  **Groq**; **Tenstorrent**; **Graphcore**; **SambaNova**; **AMD Instinct**;
  **NVIDIA DGX**; check tool version + syntax + permissions + safety + `unverified`.
- **RAS + reliability + availability + serviceability + failure-mode matrix:** hardware
  fault detection; containment; isolation; recovery; repair; diagnostics; telemetry;
  logging; monitoring; alerting; testing; redundancy; checkpoint; restore; retry; replay;
  retransmission; reset; failover; replacement; scrub; spare; repair; RMA; hot-swap;
  fault injection; silent data corruption; checkpoint consistency; accuracy after recovery;
  MTBF; MTTF; MTTR; FIT; availability; incident; errata; `hwaccel/` software side.
- **Memory failure table:** corrected ECC; uncorrectable ECC; single-bit; multi-bit;
  poisoned data; silent data corruption; HBM / DRAM / SRAM / cache / Flash / CXL memory
  failure; address; bank; row; column; channel; rank; stack; die; chiplet; NUMA; memory
  controller; remapping; row repair; spare; scrub; refresh; retention; read disturb;
  Rowhammer; hot rows; memory scrub; bad page; page retire; bad row; bad column; memory
  sparing; memory mirroring; checkpoint restore; page migration; memory replacement;
  source + `unverified`.
- **Network link flapping + fabric failure table:** link up / down; carrier loss; link
  reset; renegotiation; speed / width downgrade; lane drop; lane retrain; FEC; pre-FEC
  BER; post-FEC BER; CRC; packet drop; packet loss; packet reorder; duplicate; timeout;
  retransmission; RDMA retry; NCCL timeout; congestion; PFC; ECN; adaptive routing;
  packet spraying; multi-rail; redundancy; failover; drain; quarantine; reset; replace;
  Ethernet; InfiniBand; RoCE; NVLink; NVSwitch; Infinity Fabric; UCIe; CXL; PCIe; CPO;
  optical; SFP / QSFP / OSFP; transceiver; laser; coupling; FEC; SerDes; retimer; switch;
  NIC; DPU; NIC reset; fabric reset; fabric manager; BMC; telemetry; diagnostic commands;
  source + `unverified`.
- **Other failure modes table:** GPU Xid; SXid; GPU reset; GPU hang; kernel timeout;
  watchdog; TDR; device lost; illegal address; illegal instruction; OOB; race; deadlock;
  hang; silent corruption; SM / CU / XCD / die / chiplet; CPU MCE / MCA; cache; NUMA;
  thermal throttling; power throttling; clock; DVFS; overheating; power; VRM; PSU;
  facility; reset; firmware; driver; BIOS; microcode; OS; hypervisor; scheduler; packaging;
  connector; BGA; TSV; interposer; HBM; PCIe; NVLink; CXL; UCIe; storage; NVMe; Flash;
  checkpoint; restore; replacement; checkpoint restore; checkpoint corruption; checkpoint
  integrity; accuracy; reliability; availability; serviceability; check `hwaccel/`.
- **Security + trusted computing + confidentiality + integrity matrix:** threat model;
  adversary; trusted computing base; root of trust; secure boot; measured boot; TPM;
  TPM 2.0; attestation; remote attestation; local attestation; attestation evidence;
  appraisal policy; verifier; attester; relying party; challenge + nonce; freshness;
  measurement; PCR; event log; firmware measurement; secure update; signed firmware;
  rollback protection; key storage; key injection; key rotation; key revocation; key
  wrapping; secret provisioning; KMS; HSM; sealing; unsealing; PUF; eFuse; OTP; supply
  chain; anti-tamper; physical security; RMA; recovery + re-attestation; source +
  `unverified`.
- **Confidential computing matrix:** TEE; CPU confidential VM; CVM; Confidential Containers;
  microVM; sandbox; **Intel SGX**; **Intel TDX**; **Intel TME**; **Intel TME-MT**;
  **Intel MKTME**; **Intel TXT**; **AMD SEV**; **AMD SEV-ES**; **AMD SEV-SNP**;
  **AMD SME**; **AMD PSP**; **Arm TrustZone**; **Arm CCA**; realm; OP-TEE; **NVIDIA
  Confidential Computing**; confidential GPU; NVIDIA Attestation; NVIDIA Attestation SDK;
  secure GPU boot; GPU firmware; GPU key; GPU memory encryption; HBM encryption;
  GPU + CPU encryption; encrypted PCIe; **PCIe IDE**; **PCIe TDISP**; CXL; UCIe;
  NVLink encryption `reported`; GPU-to-GPU encryption `reported`; encrypted collectives
  `check`; GPUDirect `check`.
- **Confidentiality + integrity outputs:** model confidentiality; model integrity; weights;
  checkpoint; checkpoint integrity; activations; hidden states; KV cache; KV cache
  encryption; KV cache integrity; KV cache pools; KV transfer; KV migration; prompts;
  outputs; embeddings; retrieval; RAG; session data; agentic state; sandbox; code;
  secrets; credentials; data at rest; data in transit; data in use; metadata; logs;
  profiling; debug; trace; checkpoint restore; model poisoning; data poisoning;
  checkpoint poisoning; firmware attack; supply-chain attack; tenant isolation; multi-
  tenant; cloud; on-prem; edge; hybrid; key management; revocation; scrub; secure erase;
  secure reset; re-attestation; contamination; quarantine; incident response.
- **Security + reliability + hardware implications:** memory encryption vs. ECC; integrity
  vs. poison; scrub vs. key rotation; reset + re-attestation; checkpoint encrypted +
  verified; compromised tenant; contamination; failure + recovery + trusted restore;
  MIG; SR-IOV; partitioning; NPS; CXL; memory pool; NUMA; chiplet; multi-die; NIC;
  optical; co-packaged; in-memory; analog; 1-bit; ternary; `unverified`.
- **Memory protection + isolation:** IOMMU; DMA remapping; ACS; SR-IOV; VFIO; PASID; ATS;
  PCIe; CXL; protection domains; `rkey`; `lkey`; `mkey`; `qkey`; `pkey`; RDMA verbs;
  `IBV_ACCESS_*`; `ibv_reg_mr`; `ibv_dereg_mr`; `ibv_alloc_pd`; remote read; remote
  write; remote atomic; access revocation; lifetime; shared memory; peer memory; pinned
  memory; GPUDirect; NVSHMEM; checkpoint; KV; CXL; disaggregated; pooled; `unverified`.
- **Side-channel + physical + microarchitecture attacks:** Spectre; Meltdown; L1TF; MDS;
  Foreshadow; RDCL; cache side channel; timing; power; EM; acoustic; thermal; row hammer;
  RAMBleed; DRAMA; cross-VM; cross-tenant; cross-process; cross-core; cross-die; NUMA;
  shared cache; shared memory; shared NIC; shared HBM; memory bandwidth; scheduling;
  prefetch; DVFS; branch prediction; speculative execution; JTAG; debug; probe; fault
  injection; tamper; RMA; check mitigations + perf + availability + serviceability.
- **Cloud provider security + trusted computing + adoption + roadmap:** AWS; Azure; Google
  Cloud; Oracle; IBM; Alibaba; Tencent; Huawei; confidential VM; confidential container;
  confidential GPU; trusted execution; attestation; secure boot; memory encryption;
  customer-managed keys; KMS; HSM; secret manager; key provisioning; tenant isolation;
  secure sandbox; instance type; GPU SKU; MIG; CXL; memory pool; NIC; DPU; optical;
  checkpoint; model serving; agentic; shipping vs. preview vs. planned vs. `unverified`;
  adoption issues; `reported`; refer to **Major cloud provider adoption + roadmap**.
- **Analog AI compute:** analog in-memory; analog CIM / AIMC; analog MVM; analog dot
  product; crossbar; memristor; ReRAM / RRAM; PCM; FeFET; MRAM; Flash; ECRAM; conductance;
  current accumulation; DAC / ADC; slicing; noise; variation; mismatch; drift; retention;
  endurance; calibration; hardware-aware training; noise-aware training; accuracy vs.
  efficiency; source + shipping vs. research + `unverified`; software implications.
- **In-memory + processing-in-memory + processing-near-memory:** digital CIM; DIMC; PIM;
  PNM; in-situ; in-memory; near-memory; memory-side; SRAM-PIM; DRAM-PIM; HBM-PIM;
  GDDR-PIM; Flash-PIM; ReRAM-PIM; bitwise; SIMD; tensor PIM; sparse PIM; all-bank;
  bank-level; row-level; per-bank; per-die; memory controller; layout; packing; scaling;
  accuracy; reliability; traffic reduction; accelerator; memory; KV; checkpoint; check
  whether arithmetic is inside memory arrays, at bank edge, in base die, in logic chiplet,
  or merely co-packaged; check publicly documented SDKs / programming guides.
- **1-bit + ternary value compute:** binary `{0,1}`; binary `{-1,+1}`; balanced ternary
  `{-1,0,+1}`; unsigned ternary `{0,1,2}`; weight-only vs. full low-precision; BitNet;
  BitNet b1.58; BitNet b1.58 2B4T `reported`; BitNet W1.58A8 `reported`; BitNet W2A8
  `reported`; BinaryConnect; BinaryNet; XNOR-Net; BWN; TWN; TernaryConnect; ternary
  weights; ternary activations; scales; thresholds; absmean; absmax; accumulation;
  multiplierless; XNOR + popcount; XOR + popcount correction; AND + popcount; conditional
  add; conditional subtract; add/sub/skip; zero skipping; sparsity; packing; trit packing;
  bit packing; bit slicing; packed int8 `reported`; layout; transposition; alignment;
  K / M / N; accumulator; output scaling; quantization-aware training; straight-through
  estimator; accuracy; inference-only vs. training; emulation on commodity hardware vs.
  native hardware; software + hardware changes required; systolic-array implications;
  memory + NIC + chiplet implications; not claim hardware speedup without measured proof.
- **CXL memory extension + memory pools + memory disaggregation:** CXL.mem; CXL.cache;
  CXL.io; CXL Type 1 / Type 2 / Type 3; memory expander; attached DRAM; attached HBM;
  attached LPDDR; attached DDR; disaggregated memory; pooled memory; shared memory pool;
  multi-host; multi-tenant; CXL switch; CXL fabric; FAM; memory server; memory appliance;
  **memory extension**; capacity expansion; bandwidth check; latency; NUMA; memory
  placement; page migration; first-touch; interleave; promotion; demotion; memory tiering;
  hot / warm / cold; offload; KV cache; checkpoint; model weights; retrieval; cluster;
  rack; cloud; on-prem; edge; CXL 1.1 / 2.0 / 3.0 / 3.1 / 4.0; source + `unverified`.
- **CXL + Linux + software implications:** `numactl`; `hwloc`; `numa`; `numa_balancing`;
  `mbind`; `set_mempolicy`; `migrate_pages`; `move_pages`; `madvise`; `mmap`; `mlock`;
  `DAX`; `ndctl`; `daxctl`; `cxl`; `memkind`; `memory hotplug`; `memory hot-add`;
  `memory hot-remove`; `malloc`; `numa_alloc_*`; `CUDA`; `ROCm`; checkpoint; checkpoint
  restore; KV; KV-aware routing; disaggregated serving; cluster scheduling; `hwaccel/`.
- **MIG + partitioning schemes + migration matrix:** NVIDIA MIG; supported profiles;
  profile grammar; profile IDs; placements; H100 `1g.10gb`, `1g.10gb+me`, `1g.20gb`,
  `2g.20gb`, `3g.40gb`, `4g.40gb`, `7g.80gb` `reported`; H100 80GB vs. 94GB / H200 /
  GB200 / Blackwell `check`; `nvidia-smi`; NVML; `mig-parted`; Kubernetes `single` /
  `mixed` / `none`; `nvidia.com/gpu`; `nvidia.com/mig-*`; `nvidia.com/mig-1g.10gb`;
  `nvidia.com/gpu.replicas`; `nvidia.com/gpu.sharing-strategy`; `nvidia.com/mig.config`;
  `nvidia.com/mig.config.state`; `nvidia.com/mig.strategy`; `nvidia.com/mig.capable`;
  `all-disabled`, `all-enabled`, `all-balanced`, `all-1g.10gb`, `2x2g.10gb-3x1g.5gb`;
  DRA; `ResourceClaim`; `ResourceClaimTemplate`; reconfiguration; drain; cordon; reboot;
  check `nvidia-smi`, `nvidia-smi -L`, `nvidia-smi mig -lgip`, `nvidia-smi mig -cgi`,
  `nvidia-smi mig -C`, verify syntax. Compare hardware MIG vs. time-slicing vs. MPS vs.
  SR-IOV vs. vGPU vs. cloud sharing vs. **migration**.
- **AMD partitioning matrix:** `SPX`, `DPX`, `TPX`, `QPX`, `CPX`, `NPS1`, `NPS2`, `NPS4`,
  `NPS8`, `XCC`, `XCD`, `XCP`, `AID`, `CU`, `MALL`, `HBM`, `MI300X`, `MI325X`, `MI300A`,
  `MI350X`, `MI355X`, verified combinations `SPX+NPS1`, `DPX+NPS1`, `DPX+NPS2`,
  `QPX+NPS4`, `CPX+NPS1`, `CPX+NPS4`, `CPX+NPS4`; check per-model `reported` + current
  docs; `amd-smi`, `rocm-smi`, `amdgpu`; restart + quiesce; check memory + compute
  dimensions; check `CPX` scheduling + `NPS4` locality + `NPS1` interleave.
- **Other partitioning:** Intel `SNC`, `SNC2`, `SNC3`, `SNC4`, SR-IOV; Google TPU slices;
  TPU7x dual-chiplet; AWS Trainium `LNC`; CPU `cpuset`; `cgroup`; FPGA; memory `NPS`;
  CXL; chiplet; multi-die; physical partitioning vs. logical partitioning; cloud `MIG`
  vs. `migration`.
- **Migration outputs:** `migrate_pages`; `move_pages`; `numa_balancing`; CXL migration;
  checkpoint; checkpoint restore; VM live migration; container migration; Kubernetes pod
  rescheduling; `migration` API; KV transfer; KV migration; memory pool rebalancing;
  model / activation / checkpoint / weight migration; accuracy; ordering; coherence;
  restore time; data locality; hardware compatibility; topology; source + `unverified`.
- **Co-packaged memory next to AI compute:** in-package; on-package; die-stacked; HBM;
  HBM3 / HBM3E / HBM4 `reported`; DRAM; LPDDR; DDR; SRAM; Flash; ReRAM; PCM; memory
  chiplet; compute chiplet; logic die; DRAM base die; HBM base die; interposer; organic
  substrate; 2.5D; 3D; 3.5D; CoWoS; CoWoS-S / L / R; EMIB; Foveros; TSMC SoIC; Samsung
  I-Cube / X-Cube; NV-HBI; NVLink-C2C; Infinity Fabric; UCIe; TSVs; microbumps; hybrid
  bonding; memory controller + PHY placement; CXL vs. co-packaged; NUMA; memory locality;
  cross-die; bandwidth; capacity; latency; power; thermal; reliability; test; repair;
  yield; packaging; cost; supply; deployment; source + `unverified`.
- **Optical interconnects:** electrical vs. optical; optical I/O; optical SerDes
  replacement; CPO; co-packaged optics; on-package optics; in-package optics; in-die
  optics; photonic interposer; 3D photonic interposer; silicon photonics; optical chiplet;
  optical retimer; WDM / DWDM; wavelength routing; OCS; reconfigurable optics; optical
  switching; link scope; chiplet; chip-to-chip; CPU-GPU; GPU-GPU; NIC; switch; rack;
  scale-up; scale-out; NVLink + CPO; InfiniBand + CPO; Ethernet + CPO; Spectrum-X;
  Ultra Ethernet; NVIDIA CPO; Broadcom; Marvell; Ayar Labs; Lightmatter; Celestial AI;
  Intel; Broadcom; Google OCS; TPU OCS; Huawei UB-Mesh `reported`; lasers; modulators;
  photodetectors; SerDes; FEC; coupling; insertion loss; thermal; packaging; reliability;
  aging; testing; telemetry; diagnostics; failure modes; replacement; serviceability;
  interoperability; standards; supply chain; cost; power; latency; reach; bandwidth;
  energy/bit; whether transport / RDMA / collective protocols change; source + `unverified`.
- **Datacenter vs. on-prem vs. edge + embedded:** classify physical hardware + deployment
  + ownership + workload + form factor + power + memory + networking + software + cost;
  datacenter / cloud; on-prem; private cloud; edge; embedded; microcontroller; NPU; FPGA;
  SoC; AI PC; automotive; robotics; industrial; sensor; battery; real-time; hybrid;
  check `agentic-ecosystem/`, `hwaccel/`, `tensorverify/`.
- **Embedded performance requirements:** explicitly include **Performance**,
  **Performance/Watt**, **Performance/Area**; perf/$; accuracy; latency; throughput;
  silicon die area; package area; board area; system footprint; memory area; I/O area;
  thermal / mechanical keep-outs; active + idle + peak + average power; sleep / active
  duty cycle; battery; thermal throttling; target workload; accuracy at target precision;
  quantization; pruning; sparsity; 1-bit / ternary; model size; supported ops; compiler;
  runtime; memory; form factor; cost; BOM; volume; reliability; OTA; checkpoint `reported`
  vs. `estimate` vs. `unverified`; don't use datacenter perf/W or perf/rack in place of
  embedded perf/area + perf/W.
- **Hardware → software implications matrix:** for every hardware design, required + reused
  + blocked software; kernels; kernel-family coverage; substitution; AI-assisted authoring;
  native vs. emulated; ISA; instruction shapes; layout; numerics; scaling; accuracy;
  synchronization; async; barriers; memory; DMA; TMA; cache; scratchpad; NUMA; chiplet;
  multi-die; communication; NIC; optical transport; in-network; compiler; runtime; driver;
  firmware; framework; verification; testing; profiling; performance; perf/W; perf/area;
  perf/$; deployment; cloud provider; on-prem; edge; datacenter; source; `hwaccel/`;
  `tensorverify/`; `agentic-ecosystem/`; `unverified`.
- **Master memory-technology comparison + pros / cons table:** NVMe; NVMe-oF; NVMe SSD;
  **DRAM**; DDR4; DDR5; registered + ECC; **LPDDR**; LPDDR4 / LPDDR4X; LPDDR5 / LPDDR5X;
  LPDDR6 `check`; **SRAM**; embedded SRAM; scratchpad; cache; accumulator; **Z-Angle
  Memory (ZAM)**; vertically stacked DRAM; Intel + SAIMEMORY `check`; **not shipping**;
  **HBM**; HBM2 / HBM3 / HBM3E / HBM4 `check`; **GDDR**; GDDR6 / GDDR7 `check`; **eDRAM**;
  **Flash**; NAND; NOR; SLC / MLC / TLC / QLC; 3D NAND; **Z-NAND**; Flash checkpoint;
  **NVDIMM**; persistent memory; SCM; **PCM**; PCMS; **3D XPoint**; **Optane**; **MRAM**;
  STT-MRAM; SOT-MRAM; eMRAM; **ReRAM / RRAM**; memristor; ECRAM; **FeRAM**; **FeFET**;
  **Z-RAM**; Linux `zram`; `zswap`; **not ZAM**; **CXL attached + pooled memory**; CXL.mem;
  DRAM + LPDDR + HBM + GDDR + Flash `check`; **Hybrid Memory Cube**; **Racetrack**;
  **DNA**; **other exotic**; pros + cons per type; capacity; bandwidth; latency; access;
  read + write + erase; granularity; refresh; retention; endurance; ECC; RAS; temperature;
  power; idle + active + peak + sustained; area + cost + yield + packaging + NRE + volume;
  process + node + controller + interface + protocol + package + OS + driver + runtime +
  compiler + kernel + accelerator + cloud + edge + datacenter + embedded; coherence +
  ordering + atomicity + checkpoint + restore + migration + security + backup + recovery;
  accuracy + reliability + scaling + shipping + research + preview + planned + `reported`
  + `estimate` + `unverified`; source + date + revision.
- **Master performance-counter type comparison across hardware:** **CPU core**; **CPU
  uncore**; memory controller; NUMA; cache; TLB; branch; stall; PMU; **GPU CUDA / ROCm**;
  SM + CU; XCD + AID; warp + wave; occupancy; tensor; MMA; FP4 + FP8 + BF16 + FP16 +
  TF32 + FP32 + FP64 + INT; cache + LDS + scratchpad + accumulator + HBM + NVLink + PCIe
  + Xid + ECC + Fabric + power + thermal; **systolic**; **dataflow**; **in-memory + PIM +
  PNM**; **analog CIM**; **1-bit + ternary**; **NIC + SmartNIC + DPU + RDMA**; switch +
  CPO + optical + FEC + BER + link + congestion + retransmission + drop + loss + flapping;
  **SRAM + DRAM + LPDDR + HBM + NVMe + Flash**; **CXL + memory pool + disaggregated**;
  **chiplet + multi-die + NUMA**; **embedded + edge + FPGA + NPU**; **cloud VM + container
  + Kubernetes + MIG + SR-IOV + multi-tenant**; **RAS + acceptance testing + reliability +
  recovery**; event + alias + code + umask + filter + unit + formula + source + destination
  + scope + granularity + sampling + multiplexing + scaling + overflow + reset + timestamp
  + synchronization + accuracy + reliability + availability + permissions + cloud + MIG +
  SR-IOV + version + vendor + tools + formula + verification + source + `reported` /
  `estimate` / `research` / `unverified`; **interactive master table** + sortable + filter +
  per-hardware + per-die + per-chiplet + per-event + per-kernel + per-process + per-node +
  per-tenant + source + checkpoint + accuracy + reliability + perf + perf/W + perf/area +
  perf/$ + perf/rack + cloud + on-prem + edge + embedded + datacenter. Required perf
  counter fields: **event name; event class; hardware vs. software; source component;
  destination; scope; per-thread + per-core + per-process + per-CPU + per-kernel + per-GPU +
  per-SM + per-CU + per-die + per-chiplet + per-NUMA + per-node + per-NIC + per-memory +
  per-link + per-tenant + per-MIG + per-SR-IOV + per-cloud; units; formula; derived
  metric; aggregation; sample + count + trace; sampling period; event filters; event
  scheduling; multiplexing + scaling; `time_running` + `time_enabled`; reset + overflow +
  wrap; snapshot + synchronization; timestamp + clock + epoch; availability; permissions;
  privilege; virtualization + cloud + MIG + SR-IOV + Kubernetes + cgroup + namespace;
  accuracy + precision + reliability + perturbation; event name + formula + scope verified
  against current vendor docs; source + evidence + verification.**
- **Logic-cell + foundry + physical-design + manufacturing + reliability matrix:** cell
  type; variant; high-performance `HP`; `HPC`; `HPC+`; `UHP`; `HS`; `HF`; speed; `LVT`;
  `ULVT`; `RVT`; `SVT`; `HVT`; `UHVT`; `eHVT`; `cHVT`; `ELVT`; low-power `LP`; `ULP`;
  `ULL`; `ULV`; low-Vdd; `low-Vt`; `high-Vt`; `multi-Vt`; `multi-drive`; `multi-track`;
  `multi-bit`; `retention`; `scan`; `clock-gate`; `isolation`; `level shifter`; `power
  switch`; `always-on`; `filler`; `IO`; `analog`; `RF`; `SerDes`; `PHY`; `custom`;
  **hard macro**; **soft macro**; **memory macro**; **standard-cell library**; **foundation
  IP**; **memory compiler**; cell height + track + CPP + metal pitch + drive + fanout +
  load + slew + noise + Vdd + Vt + speed + power + leakage + density + thermal + area +
  process + node + PDK + foundry + vendor + corner + PVT + shipping + research + check +
  **TSMC**; **HD**; **HC**; **HPC**; **N2X**; **N3X** `check`; **Intel**; **Intel 18A**;
  **Intel 18A-P**; **180 HP**; **160 HD**; **Power Boost W3P** `check`; **Samsung**;
  **GlobalFoundries**; **UMC**; **SMIC**; **Tower**; **X-FAB**; **open PDK**; **other**;
  source + verified + `reported` / `estimate` / `unverified`. **Pros + cons** for each.
- **Thermal + power + density + reticle + reliability + manufacturing + package + verification
  design-challenge analysis:** hotspots; heat flux; thermal + junction + die + case +
  package + board temperature; thermal resistance + conductivity + gradient + runaway;
  cooling + liquid + air + heat sink + TIM + cold plate + immersion + fans + vapor chamber;
  temperature + frequency + voltage + current + DVFS + throttling + safe operating area +
  power; dynamic + leakage + static + switching + idle + active + peak + sustained +
  checkpoint + recovery; `dI/dt`; `dV/dt`; IR drop + EM + PDN + ground + noise + ESD +
  package inductance + signal + power integrity + stress + CTE + warpage; **Power**;
  **Performance**; **Performance/Watt**; **Performance/Area**; perf/$; perf/rack;
  **density**; transistor + logic + chip + track + cell + CPP + metal + floorplan + pin +
  bump + package + I/O + memory + bandwidth; **reticle size**; reticle field + printed +
  exposed + scanner + shot + pitch + EUV + OPC + maximum die + reticle-limited + chiplet
  + multi-die + hybrid bonding + 3D + packaging + KGD + test + verification + reliability;
  chiplets `check`; **manufacturing yield**; gross + net + final + die + wafer + package +
  tested + shipped; D0 + killer + systematic + random + clustered + patterned + particle +
  contamination + lithography + etch + CMP + alignment + overlay + CD + process window +
  variation + mismatch + DFM + DRC + LVS + ERC + timing + hold + setup + antenna + signoff;
  **reliability**; test + DFT + ATPG + scan + BIST + repair + spare + remapping + KGD +
  burn-in + screens + wafer-sort + FT + AEC `check`; aging; NBTI + PBTI + HCI + TDDB +
  EM + stress migration + thermal cycling + SRAM + soft + hard + transient + SEU + SET +
  SER + SDC + silent + poison + Xid + MCE + CPER + RAS + ECC + scrub + remap + replacement
  + checkpoint + restore + accuracy + recovery + reset + failover + FRU + RMA + DPPM +
  FIT + MTBF + MTTF + MTTR + errata + stepping + reliability + incident + source +
  `unverified`.
- **Master comparison table:** hwaccel-style master comparison, plus `aihw` hardware
  features; one row per accelerator / hardware design / chiplet / memory / NIC / optical /
  packaging / numeric / analog / in-memory / 1-bit / ternary option; columns for target
  workload; systolic array; tensor core; MMA; dataflow; analog; in-memory; co-packaged
  memory; 1-bit; ternary; numerics; memory controller; caches; scratchpads; HBM; DDR;
  LPDDR; CXL; NUMA; NIC; RDMA; InfiniBand; RoCE; NVLink; NVSwitch; CPO; optical; UCIe;
  chiplets; multi-die; scale-up; scale-out; ISA; compiler; runtime; driver; software;
  **coherence**; **memory ordering**; **data exclusivity**; **CPU-device bandwidth**;
  **PCIe**; **other interconnects**; **link bandwidth**; **device-device bandwidth**;
  **memory pools**; **memory extension**; **RAS**; **security**; **confidentiality**;
  **page size**; **large pages**; **huge pages**; **address translation**; **TLB**;
  **page migration**; **migration granularity**; **fragmentation**;
  kernels; accuracy; perf; perf/W; perf/area; perf/$; power; area; thermal; reliability;
  packaging; datacenter; on-prem; edge; embedded; evidence; source. Keep `—` for no
  dedicated support, `via …` for delegated support, `emulated`, `unsupported`,
  `unverified`, `reported`, `estimate`, `research`, `planned`, `shipping`, `deprecated`;
  sortable / filterable where practical; same table should anchor per-hardware sections.
- **Vendor / hardware matrix:** compare architectures on systolic arrays; tensor cores;
  numerics; memory controller; memory; caches; NOC; NICs; NUMA; chiplets; multi-die;
  interconnects; scale-up; scale-out; software; evidence confidence; source.
- **ISA / programming-model crosswalk:** what hardware features are exposed; what is hidden;
  instruction shapes; synchronization; memory; layout; scheduling; kernel implications;
  references to `tensorverify/`; verification gaps; `hwaccel/` software dispatch.
- **Deployment crosswalk:** references to `agentic-ecosystem/`; rack / cluster designs;
  CPU / GPU / accelerator; memory; NICs; NUMA; chiplets; power; cooling; KV; MoE;
  agentic workloads; cost; confidence.
- **Major cloud provider adoption + roadmap matrix:** AWS; Microsoft Azure; Google Cloud;
  Oracle Cloud; IBM Cloud; Alibaba Cloud; Tencent Cloud; Huawei Cloud; hyperscaler;
  neocloud; on-prem; private cloud; sovereign; edge cloud; shipping; preview; planned;
  research; canceled; discontinued; GA; production; `reported`; `estimate`; `unverified`;
  hardware + software + packaging + memory + NIC + optical + CPO + chiplets + multi-die +
  analog + in-memory + 1-bit + ternary + FP4 + FP8 + MXFP4 + MXFP8 + NVFP4 + KV + MoE +
  dataflow + systolic + co-packaged + memory pools + CXL; roadmap horizon; target date;
  source; checked date.
- **Adoption issue log + vendor claims audit:** provider; product; vendor; claimed
  advantage; adoption blocker; issue type; workload; named customer `reported`; evidence
  limits; actual vs. vendor-claimed; conservative reading; independent verification;
  bake-off; accuracy; performance; perf/W; perf/area; perf/$; perf/rack; TCO; latency;
  memory; networking; reliability; packaging; memory; HBM; supply; thermal; power;
  software; kernels; compiler; runtime; driver; firmware; ecosystem; migration; security;
  trusted computing; confidentiality; cloud lock-in; current status; `open` / `fixed` /
  `historical` / `disputed` / `reported` / `unverified`; source; checked date.
- **Provider + product SWOT + claims audit + roadmap + adoption issues:** strengths;
  weaknesses; opportunities; threats; named deployments; reported outcomes; provider
  priorities; dependency chain; concentration risk; custom silicon; benchmark scepticism;
  what breaks; red team; scenarios; monitoring signals; tests; no-regret moves; refer to
  `agentic-ecosystem/`.
- **Bugs, issues, errata, claims needing verification table:** where found (vendor doc /
  paper / tool / kernel / inference / press / Hot Chips); component; claim; potential
  severity; likelihood; evidence; recommended check; status.
- **ISA comparison table:** instruction / primitive; vendor; matrix shape; data types;
  accumulator; memory operands; synchronization; scaling; notes; source. Include data
  movement, compute, synchronization, memory, cache / scratchpad, vector, scalar, sparsity,
  quantization, attention-related, collective / DMA, NIC, chiplet die-to-die where public.
- **Code samples** where useful: CUDA / PTX / CUTLASS; ROCm / HIP / MFMA; AMX intrinsics;
  Arm SME; TPU Pallas; NKI; CSL; TT-Metalium; Cerebras; Hexagon HVX; Linux NUMA;
  `numactl`; `hwloc`; `nvidia-smi topo`; `ibv_*`; DPDK; NCCL test; RDMA test; check
  exact instruction / API names against current vendor references.
- **References.** List all references with title, authors / vendor, institution, link,
  document number / revision, publication / access date, hardware target, type, and key
  claims supported; separate normative vendor docs from secondary analysis and marketing.
- **Reference / paper summary.** Summarize each reference with title, authors, institution,
  link, 5 bullet-point summary and top 3 images / figures of interest; add a subsection
  header for each paper / article / vendor document visible from the outline. Note which
  images are reproduced vs. referenced, captions, licensing, evidence status.
- **Findings appendix:** hardware manuals & programming guides found; Hot Chips slides;
  SemiAnalysis; Chips and Cheese; Tom's Hardware; other sources; gaps; `reported` /
  `estimate` / `unverified`; what was checked and what could not be checked.

## Other notes and hints

- **Shared scaffolding.** Follow [REPORTING.md](../REPORTING.md); preserve all local
  additions and stricter checks below. Match `tensorverify/`, `hwaccel/`, `agentic-ecosystem/`,
  `llm/`, and shared research style where useful; refer to sibling repositories rather than
  duplicating full prompts.
- **Figure labels.** Apply shared caption + numbering rules; number figures, code blocks,
  tables, and infographics according to section. `agentic-ecosystem/` uses section-based
  labels. Keep visible captions/labels for tables, charts, code blocks, mermaid diagrams,
  infographics, comparison tables.
- **Self-contained findings.** `findings-MODELNAME.html` must embed all required runtime
  content inline; no external assets. External links are references, not required runtime
  assets. CDN use should be avoided unless explicitly allowed. Keep shared embedded
  content, outline, search, filters, interactive detail, and caption requirements.
- **Executive-summary infographic.** Create a large interactive infographic in the executive
  summary showing salient hardware mechanisms and bottlenecks; make all infographics
  meaningful visual representations, not just lists / cards / grids of text.
- **Per-section infographics.** Add an interactive infographic for each section illustrating
  main ideas; include data-movement, systolic-array, memory-hierarchy, cache, HBM,
  NUMA-topology, NIC, scale-up / scale-out, chiplet, multi-die, packaging, interconnect,
  power, numeric-format, deployment, and vendor-comparison figures. Include bottleneck /
  payload / latency annotations, tagged `estimate` when not measured. Flow diagrams should
  include size-of-transfer and latency estimates where relevant. All charts need captions,
  readable labels, correct aspect ratio, no overlap; mouseover / click / focus reveals
  full reasoning, source notes, confidence tags; pie charts need visible labels,
  percentages, captions, mouseover; sortable / filterable tables where practical.
- **Takeaways boxes.** Ensure each section has a takeaways box with 3 bullet points.
- **Evidence tags.** Use `reported`, `estimate`, `unverified`; define `reported` =
  explicitly stated in a named source; `estimate` = inferred or numerically approximate;
  `unverified` = claimed but not checked against authoritative evidence. Keep vendor
  claims neutral; no supplier is the default answer; verify dated / marketing claims;
  note evidence limits; current snapshot date.
- **Systolic-array details.** Explain systolic arrays from first principles; show worked
  matrix multiplication accumulation; PE dataflow; skewing; weight-stationary vs.
  output-stationary vs. input-stationary; relation to tensor cores; FP8 / FP4 scaling;
  memory bandwidth vs. compute bound; hardware implications; compare TPU, NVIDIA, AMD,
  Intel AMX, Arm SME, Trainium, Cerebras, Groq, Tenstorrent, Graphcore, SambaNova,
  CPU, GPU; references; `tensorverify/`.
- **Memory-controller details.** Show request lifetime; queueing; bank conflict; row
  buffer; scheduling; refresh; ECC; HBM channel; NUMA locality; cache miss; page fault;
  memory registration; DMA; checkpoint; measurement methodology; don't invent timing
  numbers; label `estimate`.
- **NUMA diagnostics.** Include `numactl -H`, `hwloc-ls`, `lstopo`, `numastat`, Linux
  `numa(7)`, NUMA memory policy, `numa_balancing`, CPU affinity, memory binding,
  first-touch, interleave, huge pages, GPU topology, NIC affinity, XCD / AID, NPS / SNC,
  CXL, GPU NUMA, NUMA-aware scheduling; check exact syntax against current docs.
- **NIC diagnostics.** Include `ibv_devinfo`, `ibstat`, `rdma link`, `rdma dev`, `ip
  link`, `ethtool`, `lspci`, `numactl`, `hwloc`, `nvidia-smi topo -m`, `amd-smi`,
  `rocm-smi`, `perftest`, `ib_write_bw`, `ib_read_bw`, `ib_send_lat`, `ib_write_lat`,
  `fi_pingpong`, `fi_info`, `dpdk-testpmd`, `ping`, `traceroute`, `tcpdump`, `mlnx_perf`,
  `nccl-tests`, `all_reduce_perf`, `sendrecv`, congestion / PFC / ECN counters; check
  exact syntax; don't imply measured results.
- **Chiplet diagnostics.** Include topology; cache; NUMA; XCD / AID; NPS / SNC; die
  locality; cross-die bandwidth / latency; memory locality; partitioning; packaging
  diagrams; `nvidia-smi`, `amd-smi`, `rocm-smi`, `hwloc`, `numactl`, `perf`; mark
  inferred details `unverified`; check vendor docs for proprietary internals.
- **Math infographic.** Show worked examples where useful: GEMM accumulation; systolic
  skew; MAC pipeline; quantization scale; block scaling; FP8 / FP4 error; roofline;
  arithmetic intensity; bandwidth vs. FLOPS; memory latency; NUMA remote penalty;
  chiplet cross-die penalty; NIC latency; bandwidth-delay product; all-reduce cost;
  ring / tree / NVLS complexity; KV cache size; KV transfer; HBM capacity; ECC overhead;
  power roofline; happens-before orderings only if relevant.
- **Hardware verification challenges.** List what is difficult to verify in hardware:
  SASS correctness; microarchitectural scheduling; memory ordering; coherence; NUMA
  behavior; chiplet cross-die; systolic numeric accuracy; FP8 / FP4; sparsity; memory
  controller timing; ECC; silicon errata; driver interactions; vendor opacity; unreleased
  hardware; claims in marketing; check `tensorverify/` verification notes where relevant.
- **Reference sources to check:** official vendor PDFs; generated vendor PDFs; current
  errata; revision history; SDK version matching hardware; Linux kernel version; firmware;
  driver version; CPU microcode; BIOS / UEFI settings; NUMA settings; IOMMU; SR-IOV;
  BAR; power limits; cooling; HBM; NIC firmware; NIC driver; switch firmware; topology;
  cluster scheduler; runtime; compiler; checkpoint.
- **Per-article notes.** Save detailed notes on each article / paper / vendor manual in
  `notes/ARTICLENAME.html`; include abstract if a paper; context / method / findings;
  contributions; evidence status; top figures; relevance to aihw; caveats.
- **Full-text copies.** Save an HTML copy of full text for each article / document in
  `references/ARTICLENAME.html` where licensing permits; for proprietary vendor documents,
  save notes + links + permitted excerpts instead of mirroring; record inaccessible /
  member-only / NDA / paywalled / generated-PDF / bot-checked sources honestly.
- **Parallel subagents + checkpointing.** Apply shared workflow in [REPORTING.md](../REPORTING.md):
  at most **3 subagents and one main agent**, per-agent context below 64k tokens, disjoint
  scope, partial-results persistence, merge at end. Checkpoint notes, references, findings,
  source drafts, tables, figures, `PROGRESS.md`, output after each section/reference/source/
  subagent/chapter; checkpoint `PROGRESS.md` contents listed in shared scaffolding. Do not
  let subagents invent vendor facts; require URLs + evidence tags + checked-vs-unverified.
  Suggested topic splits: systolic / tensor cores + numerics; memory controllers +
  HBM / DDR / CXL; NICs + interconnects + in-network; NUMA + chiplets + multi-die;
  vendor docs + Hot Chips + SemiAnalysis + Chips and Cheese + Tom's Hardware.
- **AI-generated disclaimer.** Apply shared floating disclaimer; choose lower-left or
  bottom-right consistently. In addition to shared verification, check cited vendor manuals,
  papers, errata, Hot Chips slides, SemiAnalysis, Chips and Cheese, Tom's Hardware, and
  other original sources. Keep it visible on every tab / page if applicable.
- **Review.** Apply shared reviewer scaffolding in [REPORTING.md](../REPORTING.md);
  also verify instruction names, hardware names, numeric shapes, memory sizes, bandwidth
  units, NUMA claims, chiplet counts, NIC speeds, revision numbers, source status,
  required sections, no invented vendor facts, evidence tags, links, checkpoint restore,
  accuracy, reliability, and perf/W + perf/area + perf/$ + perf/rack tradeoffs. When a
  test or check fails, fix it honestly; don't hide failure.
- **Dates / versions.** Check current hardware docs as of generation date. If web access
  is unavailable, say which links could not be checked. If exact vendor details are not
  public, say “not publicly documented” rather than guessing. If hardware revision,
  silicon stepping, firmware, driver, BIOS, SDK, OS, compiler, or cloud SKU matters,
  record it; mark `reported`, `estimate`, or `unverified`.
- **Scope.** Keep the focus on AI hardware itself. Use `hwaccel/`, `tensorverify/`, and
  `agentic-ecosystem/` as supporting cross-references; don't turn `aihw` into a software
  kernel-mining report, a pure ISA proof project, or only a rack deployment report.

## Suggested README-to-output checklist

- [ ] Follow shared scaffolding in [REPORTING.md](../REPORTING.md); create
      `findings-MODELNAME.html`, self-contained, interactive, academic style.
- [ ] Research actual vendor hardware manuals + programming guides, not just whitepapers.
- [ ] Include Hot Chips full proceedings + key slides; SemiAnalysis; Chips and Cheese;
      Tom's Hardware; other sources; academic papers; industry analysis.
- [ ] Cover systolic arrays; tensor cores; MMA; numerics; vector; scalar; on-chip memory;
      caches; scratchpads; memory controllers; HBM; DDR; LPDDR; CXL; NUMA; NICs; RDMA;
      InfiniBand; RoCE; GPUDirect; NVLink; NVSwitch; NVLink-C2C; SHARP; NVLS; DPU;
      SmartNIC; CPO; scale-up; scale-out; chiplets; multi-die; UCIe; CoWoS; EMIB;
      Foveros; NV-HBI; Infinity Fabric; XCD / AID; Blackwell dual-die; Ironwood
      dual-chiplet; HBM stacks; packaging; power; cooling; reliability; deployments.
- [ ] Discuss coherence + memory ordering + data exclusivity + atomicity + shared / private
      memory + exclusive ownership + cache scope + invalidation + snoop / directory +
      CPU-GPU + chiplet + NUMA + CXL + NVLink + DMA + scratchpad + verification.
- [ ] Discuss page sizes + large pages + huge pages + address translation + TLB + page
      migration + granularity + fragmentation + memory bloat + sparse vs. streaming +
      hardware + software coherence + CPU 4 KiB base `check` + x86 2 MiB / 1 GiB `check` +
      Arm page granules `check` + NVIDIA GPU prefer 2 MiB or larger `check` + verified
      CUDA `cudaMalloc*` / `cudaMallocManaged` GPU-resident 2 MB `check` + CPU-resident
      system page + `cudaMallocHost` + `cudaHostRegister` + `cudaMallocAsync` + `cuMem*` +
      `madvise` + `mmap` + `numactl` + `hwloc` + `hugepages` + THP + NUMA + KV +
      checkpoint + accuracy + performance + perf/W + perf/area + perf/$.
- [ ] Discuss limited CPU-device + device-device link bandwidth + PCIe + PCIe lane /
      speed / width + shared root complex + CPU lanes + NIC + NVMe + H2D + D2H + P2P +
      NIC-GPU + GPUDirect + pinned + zero-copy + async + overlap + serialization +
      packing + quantization + compression + batching + congestion + NUMA + topology +
      NVLink + NVLink-C2C + Infinity Fabric + CXL + UCIe + optical + CPO + other
      interconnects + mitigation + measured bottleneck.
- [ ] Create **Master memory-technology comparison + pros/cons**; cover NVMe; NVMe-oF; NVMe
      SSD; DRAM; DDR4 + DDR5; LPDDR; LPDDR4 / LPDDR4X / LPDDR5 / LPDDR5X / LPDDR6 `check`;
      SRAM; **Z-Angle Memory (ZAM)**; verify Intel + SAIMEMORY + vertical DRAM + reported
      schedule + prototype + commercialization + shipping + independent tests; HBM; GDDR;
      eDRAM; Flash + NAND + NOR + QLC + TLC + 3D + Z-NAND; persistent + NVDIMM + SCM;
      PCM + PCMS + 3D XPoint + Optane; MRAM + STT + SOT + eMRAM; ReRAM + memristor + ECRAM;
      FeRAM + FeFET; Z-RAM + zram + zswap; CXL; pooled + disaggregated; HMC; Racetrack;
      DNA; carbon + molecular + photonic + spin + quantum + exotic `check`; for **every
      type**, pros + cons + architecture + cell + packaging + interface + protocol + capacity
      + bandwidth + latency + read + write + erase + granularity + refresh + retention +
      endurance + ECC + RAS + power + idle + active + peak + sustained + thermal + area +
      cost + NRE + volume + yield + packaging + scaling + ecosystem + OS + driver + runtime
      + compiler + accelerator + NIC + NUMA + chiplet + CXL + cloud + on-prem + edge +
      embedded + datacenter + checkpoint + restore + accuracy + reliability + security +
      verification + source + `reported` / `estimate` / `research` / `planned` + `shipping`
      + `unverified`; explicitly distinguish NVMe storage + `zram` + Z-RAM + ZAM + CXL
      transport + underlying memory cells.
- [ ] Create **Master performance-counter type comparison across hardware**; CPU + uncore +
      memory + cache + TLB + NUMA; GPU; tensor + MMA; systolic; dataflow; in-memory + PIM +
      PNM; analog; 1-bit + ternary; NIC + SmartNIC + DPU + RDMA + NIC; switch + CPO +
      optical + FEC + BER + link + congestion + retransmission + drop + flapping; SRAM +
      DRAM + LPDDR + HBM + NVMe + Flash; CXL + pool; chiplet + multi-die + NUMA; embedded
      + edge + FPGA + NPU; cloud + VM + container + Kubernetes + MIG + SR-IOV + multi-
      tenant; RAS + acceptance testing + reliability + checkpoint + restore + accuracy;
      counter + event + type + class + hardware + software + scope + per-die + per-chiplet
      + per-thread + per-process + per-kernel + per-GPU + per-node + per-cloud + per-tenant
      + per-NIC + per-memory + per-link + unit + formula + derived + sample + count + trace
      + period + filter + event + scheduling + multiplexing + scaling + `time_enabled` +
      `time_running` + reset + overflow + snapshot + synchronization + timestamp + clock +
      accuracy + reliability + profiling perturbation + permissions + privilege + cloud +
      MIG + SR-IOV + version + hardware + vendor + formula + scope + availability + tool +
      source + verification + `reported` + `estimate` + `unverified`; interactive sortable +
      filterable + per-hardware + per-kernel + per-process + per-node + perf + perf/W +
      perf/area + perf/$ + perf/rack + cloud + on-prem + edge + embedded + datacenter.
- [ ] Add **performance counters + profiling + instrumentation discussion**; hardware +
      software events; PMU + uncore + accelerator + NIC + memory + link + RAS + power +
      thermal + reliability + security; event availability + permissions + version + cloud +
      restrictions; **multiplexing + sampling + scaling + overflow + reset + timestamp +
      synchronization + scope + attribution + accuracy + reliability + profiling overhead**;
      formula `IPC`, `CPI`, cache + TLB + memory + bandwidth + FLOPS + tensor + stall +
      occupancy + network + checkpoint + accuracy + recovery + perf/W + perf/area + perf/$;
      **Linux `perf` + `perf_event_open` + `perf list/stat/record/report` + `bpftrace` +
      `ftrace` + PAPI + LIKWID + Intel VTune + AMD μProf + Arm Streamline + Apple
      Instruments**; **NVIDIA Nsight Compute `ncu` + Nsight Systems `nsys` + CUPTI + NVTX
      + DCGM + `nvidia-smi`**; **AMD `rocprof` + `rocprofv3` + `rocprofiler-sdk` + RGP +
      `amd-smi` + `rocm-smi` + `RDC`**; Gaudi + TPU + Trainium + FPGA + embedded + other
      vendor `check`; `hwaccel/`; `tensorverify/`; `agentic-ecosystem/`; verification +
      checkpoint + restore + accuracy + source + `unverified`.
- [ ] Create **Logic-cell + foundry + physical-design + manufacturing + reliability matrix**;
      logic cells; NAND + NOR + inverter + buffer + MUX + XOR + XNOR + AOI + OAI + complex
      + latch + flip-flop + scan + multi-bit + retention + always-on + clock + isolation +
      level shifter + power switch + filler + tap + IO + analog + macro + custom; high-
      performance + regular + low-power + low-leakage + fast + slow + high-density + multi-
      Vt + drive + track + height + skew + speed + density + area + power + leakage +
      thermal + verification; **TSMC HD + HC + HPC + N2X + N3X `check`**; **Intel 18A +
      18A-P + 180 HP + 160 HD + Power Boost W3P `check`**; **Intel**; **Samsung**;
      **GlobalFoundries**; **UMC**; **SMIC**; **Tower**; **X-FAB**; **open PDK**; other
      vendor + foundry + process + node + PDK + revision + license; `reported`, `estimate`,
      `unverified`; pros + cons.
- [ ] Discuss **thermal + power + density + reticle size + reliability + yield**; hotspots;
      heat flux; junction + package + board + ambient; thermal resistance + conductivity +
      gradient + runaway; cooling + liquid + heat sink + TIM + packaging + CTE + warpage;
      temperature + frequency + voltage + current + power + leakage + `dI/dt` + `dV/dt` +
      IR drop + EM + PDN + noise + ESD + signal + power integrity + checkpoint + recovery;
      **Performance**; **Performance/Watt**; **Performance/Area**; perf/$; perf/rack;
      transistor + logic + chip + cell + track + CPP + metal + area + floorplan + pin +
      package + I/O + memory + bandwidth density; **maximum reticle field + printed +
      exposed + scanner + shot + pitch + EUV + OPC + reticle-limited die + reticle
      stepping + non-rectangular + chiplet + multi-die + 3D + KGD + test + verification +
      packaging + assembly + cost + schedule**; process + printed + exposed; don't assume
      universal dimensions; check per foundry + node + PDK + design rules + OEM + OCP;
      **PVT + FF + TT + SS + FS + SF + FFG + SSG + corner + margin + variation + mismatch
      + process window + DFM + DRC + LVS + ERC + antenna + hold + setup + slew + fanout +
      timing + IR + EM + signoff**; **D0 + killer + random + systematic + clustered +
      spatial + patterned + particle + contamination + lithography + etch + CMP + metal +
      via + contact + implant + alignment + overlay + CD + yield + learning + ramp +
      clustering + scrap + rework + KGD + FT + WS + burn-in + screens + DFT + ATPG + scan
      + BIST + test coverage + test escape + DPM + marginality + repair + spare + remap +
      redundancy + DPPM + KGD + PPM + FIT + MTBF + MTTF + MTTR + RMA + FRU + replacement
      + field return + errata + stepping + incident**; **aging + NBTI + PBTI + HCI + TDDB
      + stress migration + thermal cycling + SRAM + soft + hard + SEU + SET + SER + SDC +
      silent + poison + Xid + MCE + CPER + RAS + ECC + scrub + checkpoint + restore +
      accuracy + replay + reset + recovery + reliability + source + verification +
      `check`.
- [ ] List + test hardware-failure + acceptance tools: `nvbandwidth`; NCCL Tests
      `all_reduce_perf`, `all_gather_perf`, `reduce_scatter_perf`, `alltoall_perf`,
      `broadcast_perf`, `sendrecv_perf`, correctness + performance; RCCL tests; NVIDIA
      DCGM `dcgmi diag`, `dcgmi health`, `dcgmi stats`, `dcgmi nvlink`, `nvidia-smi`,
      ECC, `ROW_REMAPPER`, Xid, NVLink, PCIe, memory, thermal, power, Fabric Manager;
      GPU Burn; `compute-sanitizer`, `memcheck`, `racecheck`, `synccheck`, `initcheck`;
      `memtest86`, `memtest86+`, `memtester`, `stressapptest`, `stress-ng`, `mcelog`,
      `rasdaemon`, `EDAC`, `ipmitool`, `BMC`, `fio`, `badblocks`, `smartctl`,
      `nvme self-test`, `numactl`, `hwloc`, NUMA, CXL `cxl`, `ndctl`, `daxctl`; NIC
      tests `perftest`, `ib_write_bw`, `ib_read_bw`, `ib_send_bw`, `ib_send_lat`,
      `ib_write_lat`, `ib_read_lat`, `ib_atomic_*`, `rping`, `fi_pingpong`, `fi_info`,
      `ucx_perftest`, `ibv_devinfo`, `ibstat`, `iblinkinfo`, `ibnetdiscover`,
      `ibqueryerrors`, `ibping`, `perfquery`, `ibdiagnet`, `ibdiag`, `ibsysstat`,
      `iperf3`, `netperf`, `sockperf`, `ethtool`, `ethtool -S`, `ethtool -t`, `ethtool
      -m`, FEC, BER, PRBS, BERT, OTDR, `mlnx_perf`, `mst`, `mstflint`, `mlxlink`, DOCA;
      **OSU Micro-Benchmarks**, Intel MPI Benchmarks, HPL, HPL-MxP, HPCG, DGEMM, STREAM;
      **AMD RVS**, `rocm_bandwidth_test`, **RDC**, `amd-smi`, `rocm-smi`, **RCCL**;
      **Intel Gaudi `hl_qual`**, `hl-smi`, `xpu-smi`, `xpumcli`; **OCP**, OCP-Diag;
      OEM; cloud; checkpoint + restore + accuracy + memory + network + fabric + CPU +
      storage + thermal + power + reliability + soak + burn-in + stress + scrub +
      remapping + silent corruption + silent numerical error + link flapping + hangs +
      Xid + reset + recovery + checkpoint validity + fault injection `safe only` +
      failure injection `safe only` + replacement + RMA; check current tool + version +
      syntax + permissions + production safety + `unverified`.
- [ ] Crosswalk to `hwaccel/`, `tensorverify/`, `agentic-ecosystem/`.
- [ ] Include per-reference summaries, notes, full-text copies where permitted, progress.
- [ ] Keep every claim tagged `reported`, `estimate`, `unverified`; keep unchecked vendor
      claims honest; include errata / issue table; list gaps; list exact document revision
      and source URL for key facts.

## Steering — user directives (append-only)

- 2026-12-14 (user): Classify **all Hot Chips talks from the last 30 years (~1996–2026)** into the
  report's taxonomy categories; add new categories where the existing ones do not fit. Coverage
  must be verifiable (per-year/per-talk census, gaps marked honestly).
- 2026-12-14 (user): Add **arXiv 2210.04055** — Reuther et al., "AI and ML Accelerator Survey and
  Trends" (IEEE HPEC 2022) — as a source; integrate its taxonomy/numbers where relevant.
- 2026-12-14 (user): Master memory-technology comparison: add an **infographic showing how each
  memory technology works** (in addition to the table) — per-technology working-principle figures
  (DRAM cells/banks, HBM stack/TSV, GDDR, SRAM cell arrays, HMM/3D-stacked, CXL-attached, NVM/PIM).
- 2026-12-14 (user): All **web source links must be clickable** — every web source URL in shipped
  pages must be a real anchor (verified with a probe, not just source inspection).
- 2026-12-14 (user): Page theme should be **consistent with the root page** palette (Light/Dark/Auto
  values aligned; per-page accent may differ only where the palette family requires it).
- 2026-12-23 (user): aihw interconnect — discuss signalling (NRZ, PAM4, coherent,
  forwarded-clock), symbol rate / Nyquist frequency, and number of parallel bits per
  interconnect generation (topic 26).
- 2026-12-23 (user): AI-assisted design economics — AI makes design inexpensive but may
  incur higher validation cost; lay out what must be done for AI-assisted design to be
  trustworthy (topic 27: verification paradox, trust stack).
