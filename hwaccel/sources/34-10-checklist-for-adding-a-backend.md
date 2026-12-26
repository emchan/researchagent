# 10. Checklist for adding a backend [#](#10-checklist-for-adding-a-backend)
- Does the vendor ship a collective library, or only point-to-point copies?- Is there a PyTorch/XLA process-group plugin, or only a standalone C API?- Which collectives are native (all-reduce, all-gather, reduce-scatter, all-to-all) and which are
emulated?

- Is there a device-initiated path (NVSHMEM/rocSHMEM-style), or must the host post every transfer?- Can the library be captured in a CUDA/HIP graph, or does it allocate on every call?- Does it support variable-size all-to-all for MoE, or only fixed-size buffers?- What is the fallback when the interconnect is PCIe/Ethernet instead of NVLink/IB?- Are there topology-aware algorithms, or only a flat ring?- Does the framework's MoE path (DeepEP, MoRI, custom) have a backend implementation?- Is there a profiling/tracing hook (NPKit, NCCL debug, rocprof) to find the straggler?
