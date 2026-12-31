# Vector, Scalar, Control, Sparsity, Attention, KV-Cache Hardware
      
      <div class="takeaways">
        ### Key Takeaways
        
          - Vector units (SIMD) accelerate element-wise operations; scalar units handle control flow and address computation; control flow divergence penalizes SIMT/SIMD architectures.
          - Sparsity support varies: NVIDIA A100/H100 structured sparsity (2:4); TPU Ironwood has 4 SparseCores per chip; sparse matmul requires specialized hardware or software kernels.
          - Attention and KV-cache hardware are emerging: KV transfer, KV-aware routing, memory/KV path optimization, DPU/IPU offload are active research areas (see agentic-ecosystem/ Part IV).
        
      </div>

      ## Hardware vs. Software Features
      <div class="tablewrap scrollmax freeze-first">
      | Feature | Hardware Support | Software Implementation | Performance Impact |
|---|---|---|---|
| Vector / SIMD | AVX-512 (Intel), SVE/SVE2 (Arm), GPU SIMT | Compiler auto-vectorization, intrinsics | 2–16x throughput for element-wise ops |
| Scalar | General-purpose registers | Control flow, address calculation | Bottleneck for irregular workloads |
| Control flow | Branch predictors, warp schedulers | Branch divergence handling | Divergent branches reduce SIMT efficiency |
| Sparsity | NVIDIA 2:4 structured sparsity; TPU SparseCores | Pruning, sparse kernels, gather/scatter | Up to 2x throughput for sparse matmul |
| Attention | Tensor cores (GEMM-based attention) | FlashAttention, tiled attention, KV-cache management | Memory-bandwidth bound; tiling reduces HBM accesses |
| KV-cache | HBM, CXL-attached memory (emerging) | KV transfer, KV-aware routing, cache eviction | Large models require 100s of GB; transfer latency dominates |
</div>
      Table VS.1: Hardware vs. software features for vector, scalar, control, sparsity, attention, and KV-cache acceleration.

      ## KV-Cache Hardware Considerations
      
        - **Where is KV cache stored?** HBM (default), SRAM (scratchpad), CXL-attached memory (emerging), host DRAM (offload), remote (disaggregated).
        - **KV transfer:** NVLink (GPU-GPU), PCIe (CPU-GPU), network (multi-node). Transfer size, serialization, packing, quantization, compression, alignment affect latency.
        - **KV-aware routing:** Agentic workloads route requests based on KV-cache locality; DPU/IPU offload manages KV path (see agentic-ecosystem/ Part IV).
        - **Memory hierarchy:** KV cache competes with model weights, activations, optimizer state for HBM capacity; paging, eviction, compression reduce footprint.
