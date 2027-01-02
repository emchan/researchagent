# Systolic Arrays & Matrix Engines
      **Animated figure:** <a href="systolic-array-animation.html">a weight-stationary
      systolic array, animated cycle-by-cycle</a> — stationary weights, the diagonal activation
      wavefront, and per-PE multiply-accumulate (the “systolic” beat).

      
      <div class="takeaways">
        ### Key Takeaways
        
          - Systolic arrays achieve high throughput via regular 2D PE grids with data flowing through in a pipelined fashion; TPU uses 128x128 or 256x256 MXU arrays for BF16 matmul.
          - NVIDIA tensor cores perform warp-level MMA (matrix multiply-accumulate) instructions; tile shapes vary by generation (Hopper: 16x8x16 FP8; Blackwell: larger tiles).
          - Intel AMX and Arm SME provide CPU-resident matrix acceleration: AMX uses 2D tiles (8 per core, 1 KB each); SME uses outer-product instructions with ZA matrix storage.
        
      </div>

      ## Systolic Array Dataflow
      A systolic array is a 2D grid of processing elements (PEs) where data pulses propagate rhythmically ("systolic" = cardiac) through the array. Each PE performs a multiply-accumulate operation and passes results to neighbors. The key advantage is **data reuse**: weights or activations flow through the array, minimizing external memory bandwidth.

      
      <pre><code>// Pseudocode: 2D systolic array for C = A x B
// A: M x K matrix, B: K x N matrix, C: M x N matrix
// PE[i][j] computes C[i][j] += A[i][k] * B[k][j]

for k in range(K):
    // Inject A column into left edge, B row into top edge
    for i in range(M):
        PE[i][0].activate(A[i][k])
    for j in range(N):
        PE[0][j].activate(B[k][j])
    
    // Propagate through array (systolic timing)
    for i in range(1, M):
        for j in range(1, N):
            PE[i][j].compute(PE[i-1][j].partial_sum, PE[i][j-1].partial_sum)

// Result: C[i][j] accumulated in PE[i][j]</code></pre>
      <p class="caption">Code SY.1: Simplified systolic array dataflow. Real implementations (TPU, Groq) use weight-stationary or output-stationary variants to reduce data movement.

      ## Matrix Engine Comparison
      <div class="tablewrap scrollmax freeze-first">
      | Architecture | Engine | Tile Shape | Precision | Peak Throughput | Memory |
|---|---|---|---|---|---|
| Google TPU Ironwood | 2 TensorCores (four 256x256 MXU arrays) | 256x256 BF16 | BF16, FP8 | 2,307 TFLOPS BF16 / 4,614 TFLOPS FP8 per chip | 192 GiB HBM ~7.37 TB/s |
| NVIDIA Hopper H100 | Tensor cores (MMA) | 16x8x16 FP8, 16x8x8 BF16 | FP8, BF16, TF32, FP64 | ~3,960 TFLOPS FP8 (with sparsity) | 80 GB HBM3 ~3.35 TB/s |
| AMD MI300X (CDNA3) | Matrix cores (MFMA) | 16x16x16 FP8/BF16 | FP8, BF16, FP32 | ~2,610 TFLOPS FP8 | 192 GB HBM3 ~5.3 TB/s |
| AMD CDNA5 (MI455X / gfx1250) | WMMA (V_WMMA_*) | 16x16x{4,32,64,128}; sparse V_SWMMAC_* 16x16x{64,128} | FP8/BF8, FP6/BF6, FP4 (block-scaled), BF16, F16, F32 | not publicly documented per-GPU | HBM4 (MI455X) |
| Intel Xeon (AMX) | TMUL (Tile Matrix Multiply Unit) | 8 tiles per core, 1 KB each (16x64 int8/bf16) | INT8, BF16 | ~1 TFLOP per core (est.) | DDR5, L2/L3 cache |
| Arm SME | Outer-product instructions | Scalable vector length (SVL) | BF16, FP16, INT8 | Implementation-dependent | ZA matrix storage, SVE registers |
| AWS Trainium3 | NeuronCore-v3 matrix engines | Not publicly documented | MXFP8, MXFP4, BF16 | 2.52 PFLOPS MXFP8/MXFP4 per chip | 144 GB HBM3e, 4.9 TB/s |
</div>
      Table SY.1: Matrix engine architectures across vendors. Peak throughput values from vendor specs; tile shapes from ISA documentation where available.

      ## Numerics and Precision
      
        - **FP8 (E4M3, E5M2):** NVIDIA Hopper, AMD CDNA3/CDNA4, Google TPU Ironwood. Reduces memory bandwidth and increases throughput 2x vs. BF16.
        - **FP4 / MXFP4:** Emerging in 2026 (AWS Trainium3, NVIDIA Blackwell). Block-scaled formats reduce precision further; require careful quantization and calibration.
        - **BF16:** Universal across all 2026 accelerators; 8-bit exponent, 7-bit mantissa; maintains FP32 dynamic range with reduced precision.
        - **INT8:** Intel AMX, edge NPUs; quantized inference with scale factors; lossless for many workloads.
        - **Ternary / 1-bit:** Microsoft BitNet b1.58 uses {-1, 0, +1} weights (1.58-bit effective); research accelerators exploring lookup-table-based ternary compute (arXiv 2604.25183, BitAcc arXiv 2612.09494).
