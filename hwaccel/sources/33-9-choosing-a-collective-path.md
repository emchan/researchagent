# 9. Choosing a collective path [#](#9-choosing-a-collective-path)
A rough decision guide:

- **Single node, tensor parallel, small messages** — use NCCL/RCCL LL or LL128; if the framework
ships a custom all-reduce (vLLM, SGLang), prefer it for decode-sized buffers.

- **Single node, large gradients** — ring or NVLS/NVSwitch-accelerated all-reduce; bucket to
overlap with backward.

- **Multi-node, large messages** — hierarchical all-reduce: reduce inside the node, then across
nodes; keep the inter-node message count low.

- **FSDP/ZeRO** — reduce-scatter plus all-gather; prefetch the next layer's shard.- **MoE training or prefill** — high-throughput DeepEP dispatch/combine over NVLink + RDMA;
plan expert placement with EPLB-style balancing.

- **MoE decode** — low-latency DeepEP path; keep the number of SMs and queue pairs small; capture
the layer in a CUDA graph if the framework supports it.

- **Pipeline parallel** — send/recv, not a collective; use a schedule that overlaps stage
transfer with compute.

- **CPU or mixed CPU/GPU** — Gloo/MPI/oneCCL; avoid pretending a GPU collective library will
handle host buffers efficiently.

Tuning knobs that recur across the surveyed stacks:

- **Protocol/algorithm selection** — NCCL's `NCCL_ALGO` (Ring/Tree/CollNet/NVLS) and
`NCCL_PROTO` (LL/LL128/Simple); RCCL mirrors these and adds AMD-specific tuning tables.

- **Transport** — `NCCL_IB_*`, `NCCL_NET_GDR_LEVEL`, `NCCL_P2P_LEVEL`, `NCCL_SHM_*`; RCCL adds
`RCCL_*` and DMABUF/AINIC switches.

- **Topology** — `NCCL_TOPO_FILE`, `NCCL_TOPO_DUMP_FILE`; place ranks so NVLink domains and rails
are respected.

- **Graphs** — capture collectives only after warm-up and with stable buffer addresses; NCCL's CE
batch copies and DeepEP's graph support are the enablers.

- **Symmetric memory** — NVSHMEM/rocSHMEM windows avoid per-call registration and enable
device-initiated transfers; DeepEP and SGLang use them.

- **Message size** — benchmark LL vs LL128 vs Simple at the actual bucket size; the crossover is
hardware- and topology-specific.
