# aihw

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
final report.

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
  - `docs/collectives.md`, `docs/academy.md`, `docs/callgraph.md`, `docs/dependencies.md`,
    `findings.db`, `index.html`.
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
   reference `hwaccel/`, `tensorverify/`, and `agentic-ecosystem/` but keep hardware mechanisms
   central.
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
     Blackwell consumer where relevant, Vera Rubin planning; CUDA Tensor Cores, NVLink,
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
7. **Analyze co-packaged memory next to AI compute.** Cover:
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
8. **Analyze CXL memory extension, memory pools, and memory disaggregation.** Cover:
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
     CXL 3.1 evaluation copy
     <https://computeexpresslink.org/wp-content/uploads/2024/02/CXL-3.1-Specification.pdf>;
     CXL 4.0 evaluation copy
     <https://computeexpresslink.org/wp-content/uploads/2026/02/CXL-Specification_rev4p0_ver1p0_2026February26_clean_evalcopy_v2.pdf>;
     Linux NUMA `numa(7)`; NUMA Memory Policy; `numactl`; `hwloc`; Linux CXL docs;
     `cxl(8)`; `ndctl`; `daxctl`; `memkind`; `DAX`; Samsung CMM-D; Samsung HBM-PNM;
     Samsung CXL memory; Micron CXL; SK Hynix CXL; JEDEC; PCIe; UCIe; vendor CXL
     memory-expander docs; check what is publicly released.
9. **Analyze NICs and network fabrics.** Cover:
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
10. **Analyze optical interconnects.** Cover electrical vs. optical and which links actually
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
11. **Analyze NUMA.** Cover:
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
12. **Analyze MIG + partitioning schemes + migration.** Cover hardware partitioning,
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
13. **Analyze chiplets and multi-die designs.** Cover:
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
14. **Analyze RAS + memory failures + network link flapping + other hardware failure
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
     `nvidia-smi -q -d PAGE_RETIREMENT`; `nvidia-smi -q -d MEMORY`; `nvidia-smi reset`;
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
15. **Analyze security, trusted computing, confidentiality, and integrity.** Cover hardware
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
16. **Derive software implications for every hardware design.** Do not stop at hardware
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
17. **Crosswalk hardware → ISA / programming model.** Refer to `tensorverify/` for ISA depth;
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
18. **Survey major cloud provider adoption + roadmap.** Check current shipping, preview,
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
19. **Crosswalk hardware → deployment.** Refer to `agentic-ecosystem/`; evaluate:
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
20. **Find actual vendor hardware manuals and programming guides.** Prefer primary vendor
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
- **PTX ISA** — <https://docs.nvidia.com/cuda/parallel-thread-execution/>;
  PDF <https://docs.nvidia.com/cuda/pdf/ptx_isa_9.4.pdf>; check newest PTX ISA version.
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
- **AMD RDNA / CDNA / GCN ISA docs**; Radeon vs. Instinct distinctions; `gfx942`, `gfx950`,
  `gfx1200`, `gfx1201`, `gfx90a`, `gfx908`, `gfx1030`, `gfx1100` target names; verify target
  names against ROCm.
- **AMD GPU ISA manuals as Markdown** community conversions only as secondary references;
  prefer AMD PDFs.

**ROCm + optimization**
- **ROCm documentation** — <https://rocm.docs.amd.com/>;
  ROCm hardware / GPU architecture <https://rocm.docs.amd.com/en/latest/reference/gpu-arch-specs.html>;
  ROCm GPU architecture docs; MI300X; MI300A; MI325X; MI350X; MI355X; MI400; MI450;
  CDNA3; CDNA4; CDNA5; MFMA; LDS; caches; HBM; NUMA; XCD / AID; memory partitioning;
  compute partitioning.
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
- **AMD Helios** reference rack; MI455X planning in `agentic-ecosystem/`; verify whether
  hardware docs are public, vendor-shared, or `unverified`.
- **AMD Infinity Fabric**; Infinity Cache; XGMI; AMD 3D V-Cache; chiplets; Zen chiplets;
  EPYC NUMA; EPYC DDR5; AMD CPU + GPU; Grace-style coherent CPU-GPU alternatives.
- **AMD ROCm communication**; RCCL; ROCm RDMA; `rocSHMEM`; AMD communication libraries;
  MPI; UCC; libfabric; UCX; `RDMAV_FORK_SAFE`; GPU Direct RDMA on AMD; `hipMalloc`;
  `hipHostMalloc`; `hipMallocManaged`; `hipMemAdvise`; `hipMemPool`; `hipExtMalloc`.
- **AMD Pensando** — <https://www.amd.com/en/products/network-interface-cards/pensando.html>;
  **Pollara 400 AI NIC**; **Pollara 400 complete guide** —
  <https://www.amd.com/content/dam/amd/en/documents/pensando-technical-docs/other/pensando-pollara-400-complete-guide.pdf>;
  **UG1801 AI NIC Pollara 400 Adapter Operations and Troubleshooting User Guide** —
  <https://docs.amd.com/r/en-US/ug1801-ai-nic-pollara-400-ops-guide>;
  AI NIC personas; VF creation; congestion; selective retransmission; path-aware congestion
  avoidance; software + hardware programmability; P4; Pensando DSC; DPU; OCP form factor;
  scale-out AI NIC + front-end host NIC; Hot Chips Pollara slides.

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

- **NVIDIA PTX ISA** — <https://docs.nvidia.com/cuda/parallel-thread-execution/>;
  PDF <https://docs.nvidia.com/cuda/pdf/ptx_isa_9.4.pdf>; SASS inspection tools; Hopper
  tuning; Blackwell tuning; `mma.sync`; `wmma`; `wgmma`; `tcgen05`; TMEM; TMA; async
  copy; barriers; `ldmatrix`; `stmatrix`; `cp.async`; `cp.async.bulk`; `cp.async.bulk.tensor`;
  `mbarrier`; `elect.sync`; `fence`; `membar`; `bar.sync`; `barrier.cluster`;
  `mma.sp`; block scaling; `mxfp`; `nvfp4` where documented.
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
- **Master comparison table:** hwaccel-style master comparison, plus `aihw` hardware
  features; one row per accelerator / hardware design / chiplet / memory / NIC / optical /
  packaging / numeric / analog / in-memory / 1-bit / ternary option; columns for target
  workload; systolic array; tensor core; MMA; dataflow; analog; in-memory; co-packaged
  memory; 1-bit; ternary; numerics; memory controller; caches; scratchpads; HBM; DDR;
  LPDDR; CXL; NUMA; NIC; RDMA; InfiniBand; RoCE; NVLink; NVSwitch; CPO; optical; UCIe;
  chiplets; multi-die; scale-up; scale-out; ISA; compiler; runtime; driver; software;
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

- **Style match.** Follow `tensorverify/`, `hwaccel/`, and `agentic-ecosystem/`: match
  their terse research-prompt style, numbered procedure, source grouping, verified-link
  lists, evidence tags, references, notes, progress checkpoints, self-contained interactive
  output, permalinks, outline, tables, infographics, captions, disclaimer, and subagent
  limits. Refer to those repositories rather than duplicating their full prompts.
- **Figure labels.** Label each figure with a number and caption (e.g., “Figure 3. …”),
  numbered sequentially through the document. Same for tables, charts, mermaid diagrams,
  infographics, comparison tables; label by section in the `agentic-ecosystem/` style when
  that repo's convention is selected.
- **Self-contained findings.** `findings-MODELNAME.html` must embed all images, JavaScript,
  tables, styles, data, captions, outline, search, filters, hover / click details, and
  interactive infographics inline; no external assets. External links are references, not
  required runtime assets. CDN use should be avoided unless explicitly allowed.
- **Left-side outline.** Add an outline to the left side jumping to sections; deep-linkable
  anchors; responsive keyboard-accessible navigation; search across sections; preserve
  back-button history where possible.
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
- **Parallel subagents.** This analysis is large; launch subagents in parallel, with no
  more than **3 subagents and one main agent** for stability; keep per-agent context below
  64k tokens; assign disjoint topics / sources; persist intermediate results; merge at the
  end. Suggested topic splits: systolic / tensor cores + numerics; memory controllers +
  HBM / DDR / CXL; NICs + interconnects + in-network; NUMA + chiplets + multi-die;
  vendor docs + Hot Chips + SemiAnalysis + Chips and Cheese + Tom's Hardware. Do not let
  subagents invent vendor facts; require URLs + evidence tags + checked-vs-unverified.
- **Write out partial results while processing.** Persist outputs as produced: notes,
  references, section drafts, tables, figures, PROGRESS.md; checkpoint after each section,
  reference, source, subagent, or chapter; never lose work if a step fails.
- **Progress log.** Keep `PROGRESS.md` with completed sources, pending links, checked
  revisions, failed URLs, inferred vs. documented claims, generated sections, validation
  results, and next steps.
- **AI-generated disclaimer.** Add a floating window (lower-left corner, per
  `tensorverify/`, or bottom-right if matching `hwaccel/`; choose one) saying this article
  was AI-generated and may contain mistakes; verify critical claims against cited vendor
  manuals, papers, errata, Hot Chips slides, SemiAnalysis, Chips and Cheese, Tom's
  Hardware, and other original sources. Keep it visible on every tab / page if applicable.
- **Review.** Use a reviewer subagent / checklist: verify citations, links, dates,
  revision numbers, instruction names, hardware names, numeric shapes, memory sizes,
  bandwidth units, NUMA claims, chiplet counts, NIC speeds, source status, section
  presence, figure numbering, captions, tables, interactive infographics, rendering,
  anchors, self-contained assets, AI disclaimer, evidence tags, no invented vendor facts.
  When a test or check fails, fix it honestly; don't hide failure.
- **Dates / versions.** Check current hardware docs as of generation date. If web access
  is unavailable, say which links could not be checked. If exact vendor details are not
  public, say “not publicly documented” rather than guessing. If hardware revision,
  silicon stepping, firmware, driver, BIOS, SDK, OS, compiler, or cloud SKU matters,
  record it; mark `reported`, `estimate`, or `unverified`.
- **Scope.** Keep the focus on AI hardware itself. Use `hwaccel/`, `tensorverify/`, and
  `agentic-ecosystem/` as supporting cross-references; don't turn `aihw` into a software
  kernel-mining report, a pure ISA proof project, or only a rack deployment report.

## Suggested README-to-output checklist

- [ ] Create `findings-MODELNAME.html`, self-contained, interactive, academic style.
- [ ] Research actual vendor hardware manuals + programming guides, not just whitepapers.
- [ ] Include Hot Chips full proceedings + key slides; SemiAnalysis; Chips and Cheese;
      Tom's Hardware; other sources; academic papers; industry analysis.
- [ ] Cover systolic arrays; tensor cores; MMA; numerics; vector; scalar; on-chip memory;
      caches; scratchpads; memory controllers; HBM; DDR; LPDDR; CXL; NUMA; NICs; RDMA;
      InfiniBand; RoCE; GPUDirect; NVLink; NVSwitch; NVLink-C2C; SHARP; NVLS; DPU;
      SmartNIC; CPO; scale-up; scale-out; chiplets; multi-die; UCIe; CoWoS; EMIB;
      Foveros; NV-HBI; Infinity Fabric; XCD / AID; Blackwell dual-die; Ironwood
      dual-chiplet; HBM stacks; packaging; power; cooling; reliability; deployments.
- [ ] Crosswalk to `hwaccel/`, `tensorverify/`, `agentic-ecosystem/`.
- [ ] Include per-reference summaries, notes, full-text copies where permitted, progress.
- [ ] Keep every claim tagged `reported`, `estimate`, `unverified`; keep unchecked vendor
      claims honest; include errata / issue table; list gaps; list exact document revision
      and source URL for key facts.
