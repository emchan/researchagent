#!/usr/bin/env python3
"""Generate sources/98-kernel-academy.md plus assets/fig-*.svg.

The Academy is an undergraduate-level companion to hwaccel/docs/kernels.md. One section per
kernel family in the master comparison explains what the kernel computes, shows a
concept diagram and a short reference implementation, and records why it matters,
substitutes, and whether it is compute- or memory-bound.

Usage:  python3 academy/helpers/make_kernel_academy.py
"""
import glob
import html
import os
import re
import sys
import textwrap

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))  # academy/
sys.path.insert(0, os.path.normpath(os.path.join(BASE, "..", "hwaccel", "helpers")))
from make_findings_html import heading_slug, parse_md_table

HB_DOCS = os.path.normpath(os.path.join(BASE, "..", "hwaccel", "docs"))  # kernels.md input (hwaccel)
OUT = os.path.join(BASE, "sources", "98-kernel-academy.md")
FIGDIR = os.path.join(BASE, "assets")


# ---------------------------------------------------------------------------
# Knowledge base: one entry per family in the kernels.md master table.
# The text is deliberately undergraduate-level; the code is reference code,
# not a tuned implementation.
# ---------------------------------------------------------------------------
KERNELS = [
    dict(
        title="Dense GEMM (FP16/BF16)",
        slug="dense-gemm",
        what="Dense GEMM computes C = A × B: every output element is the dot product of one row of A "
             "and one column of B. It is the workhorse behind linear layers, Q/K/V projections, "
             "attention output projections and the MLP blocks in a transformer.",
        why="GEMM dominates the floating-point work in training and prefill. Its arithmetic intensity "
            "(useful FLOPs per byte moved) is high, so a fast GEMM keeps tensor cores busy and is the "
            "single biggest lever on model throughput.",
        code="""
        def gemm(A, B):
            # A: M x K, B: K x N, C: M x N
            M, K = len(A), len(A[0])
            N = len(B[0])
            C = [[0.0] * N for _ in range(M)]
            for i in range(M):
                for k in range(K):
                    a = A[i][k]
                    for j in range(N):
                        C[i][j] += a * B[k][j]
            return C
        """,
        subs=[
            "cuBLAS / rocBLAS / oneDNN / MPSGraph / DirectML GEMM primitives",
            "CUTLASS and SYCL TLA tile templates (tensor-core mainloops plus epilogues)",
            "Triton `tl.dot` matmul kernels and PyTorch `torch.matmul`",
            "im2col + GEMM for convolution, or BLAS `sgemm`/`dgemm` as a fallback",
        ],
        bound="Compute-bound for large square/tall matrices. Small or very skinny matrices can become "
              "memory- or launch-bound because there is not enough work to hide data movement.",
        hardware="Tensor cores (CUDA), matrix cores (ROCm), XMX (Intel), AMX (CPU), systolic arrays "
                 "(TPU) and SME (Arm) all accelerate this pattern. Tiling keeps A and B tiles in "
                 "shared memory or cache; the optimal tile depends on register file, shared-memory and "
                 "cache sizes.",
        diagram=("matrix", ["A\nM×K", "B\nK×N", "C = A·B\nM×N"]),
    ),
    dict(
        title="Quantized mat-vec / matmul",
        slug="quantized-matvec",
        what="Weights are stored at low precision (4 or 8 bits) with a scale and sometimes a zero point "
             "per group of columns. The kernel dequantizes a weight on the fly, multiplies it by the "
             "activation, and accumulates in FP16/FP32.",
        why="At batch size 1, inference is dominated by reading model weights rather than doing math. "
            "Four-bit weights shrink that traffic roughly 4× versus FP16, which is why quantized "
            "matvec is the key kernel for local LLM inference.",
        code="""
        def dequant(q, scale, zero, bits=4):
            return (q - zero) * scale

        def quantized_matvec(qW, scales, zeros, x, group=32):
            # qW: rows of packed integer weights, x: one activation vector
            y = []
            for r, row in enumerate(qW):
                acc = 0.0
                for c, q in enumerate(row):
                    g = c // group
                    acc += dequant(q, scales[r][g], zeros[r][g]) * x[c]
                y.append(acc)
            return y
        """,
        subs=[
            "llama.cpp Q4_0 / Q4_K / Q6_K vector kernels (scalar, NEON, AVX, Metal, Vulkan, SYCL)",
            "bitsandbytes 4-bit/8-bit matmul and GPTQ / AWQ / EXL2 dequant kernels",
            "oneDNN low-precision (int8/bf16) matmul, MPSGraph quantized ops, DirectML quantized GEMM",
            "Unquantized FP16/BF16 GEMM when memory bandwidth is not the bottleneck",
        ],
        bound="Memory-bandwidth-bound at small batch (the kernel streams weights), moving toward "
              "compute-bound as batch size grows and each dequantized weight is reused more times.",
        hardware="Performance tracks memory bandwidth and cache behaviour, not peak FLOPs. Packed "
                 "integer dot products (DP4A, VNNI, Neon dotprod, SME) help; on GPUs the win comes "
                 "from reading fewer bytes. Group size trades accuracy against scale overhead.",
        diagram=("flow", ["packed 4-bit\nweights", "dequantize\nscales + zeros", "dot with\nactivations",
                          "FP16/BF16\noutput"]),
    ),
    dict(
        title="Grouped / MoE GEMM",
        slug="moe-gemm",
        what="A mixture-of-experts layer routes each token to a small set of experts. Each expert is a "
             "pair of GEMMs, so the kernel batches tokens by expert and runs several GEMMs (a grouped "
             "GEMM) instead of one dense GEMM.",
        why="MoE models scale parameter count without scaling per-token compute. The grouped GEMM is "
            "where the routing decision becomes real work; poor grouping wastes tensor-core cycles on "
            "small or imbalanced expert batches.",
        code="""
        def moe_layer(x, experts, gate, top_k=2):
            # experts[e] = (W1, W2); gate[t] = router scores for token t
            y = [[0.0] * len(x[0]) for _ in x]
            for t, row in enumerate(x):
                chosen = sorted(range(len(gate[t])), key=lambda e: -gate[t][e])[:top_k]
                for e in chosen:
                    h = [max(0.0, v) for v in matvec(experts[e][0], row)]
                    out = matvec(experts[e][1], h)
                    for j in range(len(y[t])):
                        y[t][j] += gate[t][e] * out[j]
            return y
        """,
        subs=[
            "CUTLASS grouped GEMM and Triton grouped-matmul kernels",
            "DeepGEMM / DeepSeek expert kernels and Megablocks block-sparse GEMM",
            "Dense GEMM with a one-hot gate (simple but wastes compute)",
            "Vendor sparse/blocked GEMM libraries or a per-expert Python loop for correctness",
        ],
        bound="Usually compute-bound once expert batches are large enough; can be memory- or "
              "launch-bound when many experts receive only a few tokens.",
        hardware="Needs enough parallel work per expert to fill tensor cores. Routing balance matters "
                 "more than raw peak FLOPs; grouped launches reduce kernel-launch overhead on GPUs, "
                 "while CPU/NPU backends often fall back to a loop over experts.",
        diagram=("flow", ["tokens", "router\ntop-k", "expert GEMMs\n(grouped)", "weighted\ncombine"]),
    ),
    dict(
        title="Flash/prefill attention",
        slug="prefill-attention",
        what="Attention compares every query with every key: S = Q·Kᵀ, softmax over the keys, then "
             "O = P·V. Prefill runs this over all prompt tokens at once. Flash attention tiles the "
             "calculation so the full T×T score matrix is never written to memory.",
        why="Prefill is the compute-heavy phase of LLM serving and the T×T intermediate is huge for "
            "long prompts. Fusing softmax with the QK and PV products cuts memory traffic and is the "
            "difference between fitting a long context and running out of memory.",
        code="""
        def attention(Q, K, V, causal=True):
            import math
            T, d = len(Q), len(Q[0])
            O = [[0.0] * len(V[0]) for _ in range(T)]
            for i, q in enumerate(Q):
                scores = [sum(q[x] * K[j][x] for x in range(d)) / math.sqrt(d)
                          for j in range(len(K))]
                if causal:
                    for j in range(i + 1, len(scores)):
                        scores[j] = -1e9
                m = max(scores)
                ex = [math.exp(s - m) for s in scores]
                z = sum(ex)
                for j, p in enumerate(ex):
                    for x in range(len(V[0])):
                        O[i][x] += (p / z) * V[j][x]
            return O
        """,
        subs=[
            "FlashAttention / xFormers memory-efficient attention / PyTorch scaled_dot_product_attention",
            "SageAttention (quantized attention) and Triton fused-attention kernels",
            "Vendor SDPA (cuDNN, MIOpen, oneDNN, MPSGraph) or a naive matmul + softmax pipeline",
            "Chunked/streaming attention when the sequence does not fit in one tile",
        ],
        bound="Compute-bound for long sequences (the T² score work dominates); memory-bound for short "
              "sequences or small head dimensions, where loading Q/K/V costs more than the math.",
        hardware="Tensor cores accelerate QKᵀ and PV. Flash-style kernels rely on large shared memory "
                 "and register tiles; on non-CUDA hardware the same tiling maps to matrix cores, "
                 "vector engines or CPU AMX/SME tiles.",
        diagram=("flow", ["Q, K, V\nblocks", "S = Q·Kᵀ\n(tile)", "online\nsoftmax", "O = P·V\n(accumulate)"]),
    ),
    dict(
        title="Decode attention",
        slug="decode-attention",
        what="During generation the model has one new query token per step but must attend to the whole "
             "KV cache. The kernel computes q·Kᵀ for a single row, softmaxes it, and forms the "
             "weighted sum of cached values.",
        why="Decode is the latency-critical phase of chat and agent workloads. Each token reads the "
            "entire KV cache, so decode performance is usually limited by cache bandwidth rather than "
            "arithmetic.",
        code="""
        def decode_attention(q, K_cache, V_cache):
            import math
            d = len(q)
            scores = [sum(q[x] * k[x] for x in range(d)) / math.sqrt(d) for k in K_cache]
            m = max(scores)
            ex = [math.exp(s - m) for s in scores]
            z = sum(ex)
            out = [0.0] * len(V_cache[0])
            for j, p in enumerate(ex):
                for x in range(len(V_cache[0])):
                    out[x] += (p / z) * V_cache[j][x]
            return out
        """,
        subs=[
            "PagedAttention (vLLM), FlashDecoding and TensorRT-LLM fused decode kernels",
            "Multi-query / grouped-query attention (MQA/GQA) to shrink the KV cache",
            "Speculative decoding to amortize one weight read over several tokens",
            "A plain matvec + softmax + matvec sequence for reference correctness",
        ],
        bound="Memory-bandwidth-bound: one query does O(T·d) reads for O(T·d) math, so the KV cache "
              "traffic dominates. Batching several requests raises arithmetic intensity.",
        hardware="The critical resource is cache/memory bandwidth and capacity, not peak FLOPs. Keeping "
                 "KV pages contiguous, using FP8/INT8 caches, and splitting the sequence across SMs "
                 "(flash-decoding) are the main hardware levers.",
        diagram=("flow", ["1 new query\nq_t", "read KV\ncache", "scores +\nsoftmax", "weighted\nsum"]),
    ),
    dict(
        title="Paged / KV-cache attention",
        slug="paged-attention",
        what="Instead of one contiguous KV tensor per request, the cache is split into fixed-size "
             "blocks. A per-sequence block table maps logical token positions to physical blocks, and "
             "the attention kernel gathers the pages it needs.",
        why="Serving many requests creates fragmented, variable-length caches. Paging removes "
            "fragmentation, allows sharing blocks between requests, and makes memory use predictable "
            "so more sequences fit on the same device.",
        code="""
        def paged_attention(q, block_table, blocks, block_size=16):
            # block_table[i] is the physical block holding logical tokens
            # i*block_size .. (i+1)*block_size-1
            keys = []
            for phys in block_table:
                keys.extend(blocks[phys])
            return decode_attention(q, keys, keys)  # values follow the same page map
        """,
        subs=[
            "vLLM PagedAttention and SGLang RadixAttention (prefix-shared pages)",
            "TensorRT-LLM paged KV cache and Hugging Face `attention_mask` + contiguous cache",
            "Copying/gathering a contiguous KV view before calling a vendor SDPA kernel",
            "Sliding-window or streaming caches when old tokens can be discarded",
        ],
        bound="Memory-bandwidth-bound: the kernel is dominated by gathering and reading KV pages. "
              "Page-table lookups add a small amount of integer work.",
        hardware="Benefits from large memory capacity, high bandwidth and efficient small gathers. "
                 "Page size should match the device's cache line and the kernel's tile size; CPU and "
                 "NPU backends may prefer contiguous buffers because gather is relatively expensive.",
        diagram=("flow", ["logical KV\nblocks", "block table\n→ physical", "gather pages", "attention\noutput"]),
    ),
    dict(
        title="Softmax",
        slug="softmax",
        what="Softmax turns a vector of logits into a probability distribution: subtract the maximum "
             "for numerical stability, exponentiate, then divide by the sum.",
        why="Softmax is the normalizer inside attention and the final step of classification. It is "
            "cheap arithmetic but touches every score, so fusing it with the producer avoids a full "
            "round trip through memory.",
        code="""
        def softmax(x):
            import math
            m = max(x)
            ex = [math.exp(v - m) for v in x]
            z = sum(ex)
            return [v / z for v in ex]
        """,
        subs=[
            "Online/streaming softmax (used by flash attention) to avoid storing all scores",
            "Fused softmax+matmul epilogues in cuDNN, oneDNN, MIOpen and MPSGraph",
            "Vendor `softmax` primitives or a numerically stable exp/sum loop",
            "Sigmoid or sparsemax when a full probability distribution is not required",
        ],
        bound="Memory-bound: one read and one write per element, with only a handful of FLOPs per "
              "element. The reduction for the max and sum adds synchronization.",
        hardware="Bandwidth and reduction throughput matter. Vector units and warp/wave reductions "
                 "handle the max/sum; on accelerators the kernel is usually fused into attention or "
                 "the preceding GEMM epilogue.",
        diagram=("flow", ["logits\nx", "subtract\nmax", "exp(x)", "divide by\nsum"]),
    ),
    dict(
        title="RMSNorm / LayerNorm",
        slug="norm",
        what="Normalization rescales each token's activations. LayerNorm subtracts the mean and divides "
             "by the standard deviation; RMSNorm skips the mean and divides by the root-mean-square, "
             "then applies a learned scale (and sometimes a shift).",
        why="Normalization keeps activations in a stable range so deep transformers train reliably. It "
            "runs at every block, so even a cheap kernel becomes a meaningful fraction of latency.",
        code="""
        def rms_norm(x, weight, eps=1e-6):
            ms = sum(v * v for v in x) / len(x)
            inv = 1.0 / ((ms + eps) ** 0.5)
            return [v * inv * w for v, w in zip(x, weight)]

        def layer_norm(x, weight, bias, eps=1e-5):
            mean = sum(x) / len(x)
            var = sum((v - mean) ** 2 for v in x) / len(x)
            inv = 1.0 / ((var + eps) ** 0.5)
            return [(v - mean) * inv * w + b for v, w, b in zip(x, weight, bias)]
        """,
        subs=[
            "Fused residual + norm kernels (Apex, FlashAttention's LayerNorm, Triton norms)",
            "oneDNN/MIOpen/MPSGraph normalization primitives",
            "PyTorch `F.rms_norm` / `F.layer_norm` as the reference path",
            "BatchNorm or GroupNorm in convolutional models where token statistics differ",
        ],
        bound="Memory-bound: each element is read once, combined in a reduction, and written once. "
              "The reduction is the only synchronization point.",
        hardware="Needs fast reductions and enough parallelism to hide the two passes over the token. "
                 "Fusing the following scale/shift or residual add saves another memory round trip on "
                 "all backends.",
        diagram=("flow", ["activations\nx", "mean / var\n(RMS)", "normalize", "scale (+ shift)"]),
    ),
    dict(
        title="RoPE / positional",
        slug="rope",
        what="Rotary position embedding rotates pairs of query/key dimensions by an angle proportional "
             "to the token position. The dot product of two rotated vectors then depends on their "
             "relative distance.",
        why="Transformers have no inherent order; RoPE injects position information and is used by "
            "most modern LLMs. Applying it to Q and K before attention is cheap but must be correct "
            "for long-context extrapolation.",
        code="""
        def rope(x, position, base=10000.0):
            import math
            out = list(x)
            for i in range(0, len(x), 2):
                theta = position / (base ** (i / len(x)))
                c, s = math.cos(theta), math.sin(theta)
                a, b = x[i], x[i + 1]
                out[i] = a * c - b * s
                out[i + 1] = a * s + b * c
            return out
        """,
        subs=[
            "ALiBi (linear distance bias) and learned absolute position embeddings",
            "YaRN / NTK-aware / linear scaling variants for longer contexts",
            "Fused RoPE inside attention kernels (FlashAttention, xFormers, llama.cpp)",
            "No positional encoding in pure state-space or relative-bias models",
        ],
        bound="Memory-bound: a few multiplies/adds per element but a full read/write pass. Fusing RoPE "
              "with the Q/K projection or attention avoids that pass.",
        hardware="Vector math and table lookups for sin/cos; on GPUs the kernel is trivially parallel. "
                 "Long-context variants change the angle calculation, not the memory pattern.",
        diagram=("flow", ["q, k\nvectors", "position\nangle θ", "rotate\npairs", "q', k'"]),
    ),
    dict(
        title="GeGLU / SiLU / GLU",
        slug="glu",
        what="Gated linear units split a projection into a gate and an up branch, apply a nonlinearity "
             "to the gate, multiply the branches elementwise, then project back down. GeGLU uses GELU; "
             "SwiGLU uses SiLU/Swish.",
        why="Gated MLPs improve quality per parameter and are standard in modern LLMs. The activation "
            "is cheap, but it sits between two large GEMMs, so fusing it with the epilogue saves "
            "memory traffic.",
        code="""
        def silu(x):
            import math
            return x / (1.0 + math.exp(-x))

        def swiglu(x, W_gate, W_up, W_down):
            gate = matvec(W_gate, x)
            up = matvec(W_up, x)
            hidden = [silu(g) * u for g, u in zip(gate, up)]
            return matvec(W_down, hidden)
        """,
        subs=[
            "ReLU, GELU, GeGLU or squared-ReLU variants (quality/throughput trade-off)",
            "Fused SwiGLU MLP kernels in PyTorch Inductor, Triton and llama.cpp",
            "Vendor activation + elementwise primitives, or oneDNN post-ops",
            "Approximate sigmoid/tanh when the hardware has fast exponentials",
        ],
        bound="Memory-bound: elementwise work with very low arithmetic intensity. The surrounding "
              "GEMMs are compute-bound, so fusing the activation into their epilogue is the main win.",
        hardware="Fast transcendental units or lookup tables help. The dominant cost is reading the "
                 "gate/up tensors and writing the product, so vector width and cache locality matter "
                 "more than peak math throughput.",
        diagram=("flow", ["x", "gate = W₁x", "up = W₃x", "act(gate) ⊙ up", "W₂ · result"]),
    ),
    dict(
        title="get_rows / embedding",
        slug="get-rows",
        what="A token id selects one row from an embedding table. The kernel is a gather: for each id "
             "it copies d contiguous values from the table into the output activation.",
        why="Embeddings are the first and sometimes the largest memory-resident table in an LLM. "
            "Gathers are irregular, so their speed depends on cache behaviour rather than arithmetic.",
        code="""
        def get_rows(table, ids):
            # table: [vocab, d], ids: [T]
            return [list(table[i]) for i in ids]
        """,
        subs=[
            "`torch.index_select` / `torch.gather` and NumPy fancy indexing",
            "llama.cpp `ggml_get_rows` and vendor gather/scatter primitives",
            "Embedding-bag kernels for variable-length sequences",
            "Table sharding or on-the-fly dequantization when the table does not fit in memory",
        ],
        bound="Memory-bound and latency-sensitive: very little math per byte, with random access "
              "patterns that can defeat caches. Throughput depends on how many rows are reused.",
        hardware="Cache size, memory latency and gather throughput dominate. Coalescing ids and sorting "
                 "them before the gather improves locality; CPU backends may prefer contiguous rows.",
        diagram=("flow", ["token ids\n[3, 17, 2]", "embedding\ntable", "gather rows", "activations\n[T, d]"]),
    ),
    dict(
        title="Argmax / argsort / top-k",
        slug="top-k",
        what="These kernels rank values. Argmax returns the index of the largest value; top-k returns "
             "the k largest values and indices; argsort returns a full ordering.",
        why="Sampling, beam search, MoE routing and evaluation all need the best candidates without "
            "sorting the entire vocabulary. Top-k over a 100k+ vocabulary is a real latency cost.",
        code="""
        def top_k(values, k):
            # Simple selection sort for clarity; production kernels use partial/radix select.
            pairs = list(enumerate(values))
            for i in range(k):
                best = i
                for j in range(i + 1, len(pairs)):
                    if pairs[j][1] > pairs[best][1]:
                        best = j
                pairs[i], pairs[best] = pairs[best], pairs[i]
            return pairs[:k]
        """,
        subs=[
            "Partial sort / heap select / radix select (CUB DeviceSelect, oneDNN, thrust)",
            "Vendor top-k primitives or a fused softmax+top-k sampling kernel",
            "Full sort when k is close to the vocabulary size",
            "Greedy argmax when sampling temperature is zero",
        ],
        bound="Memory-bound for large vocabularies (one pass to read scores) with a compute-heavy "
              "selection step. Full argsort is O(V log V); top-k should be O(V).",
        hardware="Parallel reductions and warp-level ballots help; radix select is common on GPUs. "
                 "On CPUs, partial sorting and SIMD comparisons are effective. The cost scales with "
                 "vocabulary size and batch size.",
        diagram=("flow", ["logits\n[V]", "partial\nselect", "top-k\nvalues/ids", "sample / route"]),
    ),
    dict(
        title="Cumsum / scans",
        slug="scan",
        what="A prefix scan replaces each element with the sum (or another associative operation) of "
             "all elements up to and including it. A cumsum is the addition case.",
        why="Scans appear in sampling, attention masks, state-space models and any sequential "
            "accumulation that must be parallelized. Doing it naively serializes the sequence.",
        code="""
        def cumsum(x):
            out = []
            total = 0
            for v in x:
                total += v
                out.append(total)
            return out

        def parallel_scan(x):
            # Hillis-Steele: log2(n) parallel steps
            out = list(x)
            step = 1
            while step < len(out):
                prev = list(out)
                for i in range(step, len(out)):
                    out[i] = prev[i] + prev[i - step]
                step *= 2
            return out
        """,
        subs=[
            "CUB `DeviceScan`, thrust `inclusive_scan`, oneDNN/oneMKL primitives",
            "Parallel scan / Blelloch tree scan inside SSM or linear-attention kernels",
            "Serial loop for short sequences or as a correctness reference",
            "Matrix multiplication with a triangular matrix for very small scans",
        ],
        bound="Memory-bound: O(n) reads and writes with O(log n) dependency depth in a parallel scan. "
              "The serial version is latency-bound by the loop-carried dependency.",
        hardware="Needs efficient intra-block and inter-block communication. GPUs use warp shuffles "
                 "and shared memory; CPUs use SIMD prefix instructions; accelerators may expose a "
                 "dedicated scan primitive.",
        diagram=("flow", ["x₀ x₁ x₂ x₃", "up-sweep\npartial sums",
                          "down-sweep\nprefix sums", "y₀ y₁ y₂ y₃"]),
    ),
    dict(
        title="Conv2D / Conv3D",
        slug="conv",
        what="Convolution slides a learned filter over an input volume. At each position it multiplies "
             "the filter by the overlapping input patch and sums the products into one output value.",
        why="Convolution is the core of vision models and image/video front-ends. It has high reuse, "
            "so it maps well to matrix units, but the im2col expansion and padding add memory traffic.",
        code="""
        def conv2d(image, kernel, stride=1, pad=0):
            H, W = len(image), len(image[0])
            KH, KW = len(kernel), len(kernel[0])
            out = []
            for y in range(0, H - KH + 1, stride):
                row = []
                for x in range(0, W - KW + 1, stride):
                    acc = 0.0
                    for ky in range(KH):
                        for kx in range(KW):
                            acc += image[y + ky][x + kx] * kernel[ky][kx]
                    row.append(acc)
                out.append(row)
            return out
        """,
        subs=[
            "im2col + GEMM (the classic library implementation)",
            "Winograd / FFT convolution for small filters and large feature maps",
            "cuDNN, MIOpen, oneDNN, MPSGraph and DirectML convolution primitives",
            "Direct convolution or implicit-GEMM kernels that avoid materializing patches",
        ],
        bound="Compute-bound for large channel counts and big batches; memory-bound for small "
              "channels, depthwise convolution, or when im2col dominates the traffic.",
        hardware="Matrix/tensor cores accelerate the GEMM view; AMX and SIMD help CPUs. Depthwise and "
                 "small-channel convolutions need different layouts (NHWC/NCHW) and often become "
                 "bandwidth-bound, so layout conversion can cost more than the math.",
        diagram=("window", ["3×3 filter slides\nover the input", "one output\npixel"]),
    ),
    dict(
        title="Pooling",
        slug="pooling",
        what="Pooling reduces each spatial window to one value: max pooling keeps the strongest "
             "activation, average pooling averages the window. It shrinks the feature map between "
             "convolution stages.",
        why="Pooling lowers resolution and cost while adding small translation invariance. It is "
            "simple but touches every element, and is often fused with the preceding convolution.",
        code="""
        def max_pool(x, size=2, stride=2):
            H, W = len(x), len(x[0])
            out = []
            for y in range(0, H - size + 1, stride):
                row = []
                for xx in range(0, W - size + 1, stride):
                    row.append(max(x[y + dy][xx + dx]
                                   for dy in range(size) for dx in range(size)))
                out.append(row)
            return out
        """,
        subs=[
            "Strided convolution with the same window (learned downsampling)",
            "Adaptive/global pooling for classification heads",
            "Vendor pool primitives (cuDNN, MIOpen, oneDNN, MPSGraph, DirectML)",
            "Blur/subsample or token-merging layers in modern vision transformers",
        ],
        bound="Memory-bound: one read per input element and one write per output element, with only a "
              "comparison or add per value.",
        hardware="Bandwidth and vector width dominate. Max pooling benefits from SIMD max instructions; "
                 "average pooling from fast adds. Layout (NCHW vs NHWC) changes coalescing.",
        diagram=("window", ["2×2 window", "max / average"]),
    ),
    dict(
        title="im2col / col2im",
        slug="im2col",
        what="im2col copies every receptive field of an image into a column of a matrix, turning "
             "convolution into a single GEMM. col2im reverses the transformation to accumulate "
             "gradients back into the image layout.",
        why="The transformation lets convolution reuse a tuned GEMM, but it duplicates input pixels "
            "and can blow up memory for large kernels or strides. It is a classic bandwidth/capacity "
            "trade-off.",
        code="""
        def im2col(image, kernel_size):
            H, W = len(image), len(image[0])
            cols = []
            for y in range(H - kernel_size + 1):
                for x in range(W - kernel_size + 1):
                    patch = []
                    for ky in range(kernel_size):
                        for kx in range(kernel_size):
                            patch.append(image[y + ky][x + kx])
                    cols.append(patch)
            return cols  # [patches, kernel_size*kernel_size]
        """,
        subs=[
            "Implicit GEMM / direct convolution (no materialized columns)",
            "Winograd or FFT convolution to reduce arithmetic",
            "Vendor convolution primitives that choose the layout internally",
            "Channels-last layouts to make the patch copy more coalesced",
        ],
        bound="Memory-bound and capacity-sensitive: it performs no arithmetic, only copies, and can "
              "expand the input by a factor of kernel_height × kernel_width.",
        hardware="The cost is pure data movement; shared memory or an on-chip scratch buffer helps. "
                 "Avoiding the materialization (implicit GEMM) is often faster on bandwidth-limited "
                 "accelerators.",
        diagram=("window", ["image patches", "columns / matrix"]),
    ),
    dict(
        title="Quantize / dequantize",
        slug="quantize",
        what="Quantization maps floating-point values to a small integer grid using a scale (and often "
             "a zero point); dequantization maps them back. The affine formula is "
             "q = round(x / scale) + zero, and x ≈ (q − zero) × scale.",
        why="Quantized weights and activations cut memory traffic and can use faster integer math. "
            "The conversion kernels sit at the boundary between FP and INT domains, so their speed "
            "and accuracy directly affect the whole model.",
        code="""
        def quantize(x, scale, zero=0, qmin=-128, qmax=127):
            return [max(qmin, min(qmax, round(v / scale) + zero)) for v in x]

        def dequantize(q, scale, zero=0):
            return [(v - zero) * scale for v in q]
        """,
        subs=[
            "Per-tensor / per-channel / group-wise quantization with different scale granularity",
            "GPTQ, AWQ, SmoothQuant and bitsandbytes calibration + packing kernels",
            "oneDNN reorder, MPSGraph quantized tensors, DirectML quantized operators",
            "Quantization-aware training (QAT) instead of post-training conversion",
        ],
        bound="Memory-bound: a linear pass over the tensor with a few integer/floating operations per "
              "element. Packing/unpacking 4-bit values adds bit manipulation.",
        hardware="Integer vector units (VNNI, DP4A, Neon dotprod) make quantized math fast; the "
                 "conversion itself is bandwidth-bound. Scale/zero-point layout should match the "
                 "consumer kernel to avoid a reorder.",
        diagram=("flow", ["FP32\nvalues", "scale + zero\npoint", "round to\nINT8/INT4", "packed\nweights"]),
    ),
    dict(
        title="Copy / convert / cast",
        slug="copy-cast",
        what="These kernels move data between buffers and/or change its representation: FP32→FP16, "
             "NCHW→NHWC, contiguous↔strided, or a plain device-to-device copy.",
        why="Every backend boundary needs a common layout. Copies are easy to overlook, but a chain of "
            "casts and layout conversions can consume more time than the math they feed.",
        code="""
        def cast_copy(src, dtype=float):
            # One element at a time; real kernels vectorize and specialize per dtype.
            return [dtype(v) for v in src]

        def nchw_to_nhwc(x):
            C, H, W = len(x), len(x[0]), len(x[0][0])
            return [[[x[c][h][w] for c in range(C)] for w in range(W)] for h in range(H)]
        """,
        subs=[
            "`memcpy` / `cudaMemcpy` / `hipMemcpy` / USM memcpy for same-layout copies",
            "Vendor reorder/cast primitives (oneDNN reorder, MPSGraph cast, DirectML cast)",
            "Fusing the conversion into the producer or consumer kernel",
            "Keeping one canonical layout end-to-end to eliminate the copy",
        ],
        bound="Memory-bound: no useful arithmetic, so time is bytes moved divided by bandwidth. "
              "Strided or transposed copies can be much slower than contiguous copies.",
        hardware="Bandwidth, alignment and coalescing are everything. Vectorized 128-bit loads/stores "
                 "and pinned host memory help; unnecessary device↔host copies are especially costly.",
        diagram=("flow", ["source\nbuffer", "dtype / layout\nconvert", "destination\nbuffer"]),
    ),
    dict(
        title="Elementwise add/mul/scale",
        slug="elementwise",
        what="Pointwise kernels apply the same operation to every element: add two tensors, multiply by "
             "a scalar, apply a mask, or combine several tensors in one expression.",
        why="Transformers are full of residual adds, scaling and masks. Each is trivial alone, but "
            "together they account for many memory round trips; fusing them is a major optimization.",
        code="""
        def elementwise(a, b, scale=1.0, bias=0.0):
            # out = (a + b) * scale + bias
            return [(x + y) * scale + bias for x, y in zip(a, b)]
        """,
        subs=[
            "Fused pointwise kernels (PyTorch Inductor, Triton, oneDNN post-ops)",
            "Vendor elementwise/vector primitives with broadcast support",
            "In-place operations to avoid an extra output allocation",
            "Fusing into the preceding GEMM epilogue or following normalization",
        ],
        bound="Memory-bound: arithmetic intensity is O(1), so performance is set by bytes read and "
              "written, not FLOPs. Fusion reduces the number of passes.",
        hardware="Vector width and bandwidth dominate. On GPUs, coalesced accesses and enough threads "
                 "to saturate memory are key; on CPUs, SIMD and non-temporal stores help.",
        diagram=("flow", ["A", "op\n(+ × scale)", "B", "C"]),
    ),
    dict(
        title="Reductions (sum/mean/argmax)",
        slug="reductions",
        what="A reduction combines a vector into a scalar or a smaller vector: sum, mean, max, min or "
             "argmax. Parallel implementations use a tree so many lanes work at once.",
        why="Reductions are hidden inside softmax, normalization, loss functions and sampling. They "
            "are bandwidth-bound but introduce synchronization, which can limit small kernels.",
        code="""
        def tree_sum(x):
            level = list(x)
            while len(level) > 1:
                nxt = []
                for i in range(0, len(level) - 1, 2):
                    nxt.append(level[i] + level[i + 1])
                if len(level) % 2:
                    nxt.append(level[-1])
                level = nxt
            return level[0]
        """,
        subs=[
            "CUB `DeviceReduce`, thrust `reduce`, oneDNN/oneMKL reductions",
            "Warp-shuffle / shared-memory tree reductions in custom kernels",
            "Two-pass reduction (partial sums, then final combine) for very large inputs",
            "Serial loop as a correctness reference for short vectors",
        ],
        bound="Memory-bound: one pass over the input, with O(log n) synchronization depth. Argmax also "
              "carries an index, which can add a comparison/select per element.",
        hardware="Needs fast inter-thread communication: warp shuffles, shared memory, or SIMD "
                 "horizontal adds. Large reductions are usually split into per-block partials and a "
                 "second kernel to combine them.",
        diagram=("tree", ["x₀", "x₁", "x₂", "x₃"]),
    ),
    dict(
        title="Linear attention (GDN / SSM / WKV / GLA)",
        slug="linear-attention",
        what="Linear attention replaces the T×T attention matrix with a recurrent state. Each new token "
             "updates a fixed-size state matrix, and the output is read from that state, giving O(T) "
             "work instead of O(T²).",
        why="Long contexts make quadratic attention expensive. Gated linear attention, state-space "
            "models (Mamba), RWKV/WKV and GLA trade some expressiveness for linear-time inference and "
            "constant-size state.",
        code="""
        def linear_attention_step(x_t, state, W_k, W_v, W_q, decay=0.99):
            # state is a d_k x d_v running memory
            k = matvec(W_k, x_t)
            v = matvec(W_v, x_t)
            q = matvec(W_q, x_t)
            for i in range(len(state)):
                for j in range(len(state[0])):
                    state[i][j] = decay * state[i][j] + k[i] * v[j]
            return matvec(state, q)
        """,
        subs=[
            "Chunked parallel scan / associative scan formulations for training",
            "Mamba selective SSM, RWKV WKV, RetNet and GLA kernels",
            "Hybrid models that keep a few full-attention layers for quality",
            "Standard quadratic attention when the sequence is short",
        ],
        bound="Memory-bound at decode (state update + read per token) and compute-bound for long "
              "training sequences where the chunked scan does more work. State size is constant in T.",
        hardware="The state must stay on-chip or in fast memory across steps; recurrence limits "
                 "parallelism during decode. Training uses chunked scans to expose parallelism. "
                 "Cache residency and scan primitives matter more than peak FLOPs.",
        diagram=("flow", ["token x_t", "state S_{t-1}", "update S_t", "output y_t"]),
    ),
    dict(
        title="Collectives (all-reduce / all-gather)",
        slug="collectives",
        what="Collectives move data between devices. **All-reduce** combines a buffer across ranks "
             "(usually a sum) and gives the result to every rank. **All-gather** concatenates each "
             "rank's shard onto every rank. **Reduce-scatter** reduces and then scatters one reduced "
             "chunk per rank. **All-to-all** sends a distinct chunk to every other rank, and "
             "**all-to-all-v** allows a different count per destination. **Broadcast** distributes "
             "one rank's buffer, and **send/recv** moves data point to point. Training uses "
             "all-reduce for data-parallel gradients, all-gather plus reduce-scatter for ZeRO/FSDP "
             "parameter sharding, all-gather/all-reduce at tensor-parallel layer boundaries, and "
             "send/recv between pipeline stages. Inference uses many small all-reduces for "
             "tensor-parallel decode. Mixture-of-experts (MoE) adds a data-dependent all-to-all-v: "
             "each token is dispatched to the ranks that own its top-k experts, then combined back.",
        why="Data-, tensor-, pipeline- and expert-parallel training spend a large fraction of time "
            "in collectives, and at decode time a small all-reduce sits on the critical path of "
            "every transformer layer. In MoE models such as DeepSeek-V2/V3, the router sends each "
            "token to top-k experts that may live on other ranks, so every MoE layer performs an "
            "all-to-all dispatch and an all-to-all combine; DeepEP provides high-throughput "
            "(prefill/training) and low-latency (decode) kernels for exactly this pattern. On "
            "non-CUDA hardware the available interconnect and collective library often determine "
            "whether multi-device training or MoE serving is practical at all.",
        code="""
        def ring_all_reduce(rank, world, shards):
            # Simplified: each rank sends one shard around the ring, accumulating as it goes.
            buf = list(shards[rank])
            for step in range(world - 1):
                send_to = (rank + 1) % world
                recv_from = (rank - 1) % world
                buf = [a + b for a, b in zip(buf, shards[recv_from])]
                shards[send_to] = list(buf)
            return buf

        def moe_all_to_all(tokens, route, world, expert_fn):
            # Conceptual: route[i] = (token, owner_rank, gate_weight). Dispatch sends each
            # token to the rank that owns its expert; combine sends the expert output back.
            inbox = [[] for _ in range(world)]
            for origin, (token, owner, weight) in enumerate(route):
                inbox[owner].append((origin, token, weight))
            result = [0.0] * len(tokens)
            for owner in range(world):
                for origin, token, weight in inbox[owner]:
                    result[origin] += weight * expert_fn(owner, token)
            return result
        """,
        subs=[
            "NCCL (CUDA), RCCL (ROCm), MSCCL (CUDA custom algorithms), oneCCL/XCCL (Intel), "
            "HCCL (Huawei Ascend), Habana CCL (Gaudi), Gloo (CPU), MPI and UCC",
            "DeepEP, NVSHMEM and rocSHMEM for expert-parallel dispatch/combine and one-sided memory",
            "Tree, ring, hierarchical and NVLS/symmetric-memory algorithms chosen by message size",
            "Custom all-reduce or all-gather kernels (vLLM, SGLang) for small decode messages",
            "Sharding and local SGD to reduce how often a global collective is needed",
        ],
        bound="Bandwidth- or latency-bound, not compute-bound. Small decode messages are latency-bound; "
              "large gradients and prefill all-to-alls are interconnect-bandwidth-bound. MoE "
              "all-to-all is data-dependent and frequently imbalanced, so the slowest expert rank "
              "sets the layer time.",
        hardware="Depends on NVLink/PCIe/InfiniBand/RoCE, GPUDirect/RDMA, symmetric memory and the "
                 "library's topology awareness. CUDA has NCCL, MSCCL, DeepEP and NVSHMEM; ROCm has "
                 "RCCL, rocSHMEM and MoRI; Intel has oneCCL/XCCL; Huawei has HCCL; AWS Neuron and "
                 "Google TPU have vendor paths; CPU uses Gloo/MPI. Metal, Vulkan, OpenCL, DirectML "
                 "and WebGPU have no dedicated collective kernels in this survey, which forces CPU "
                 "fallback or makes multi-device training unsupported.",
        extra="**Providers and frameworks.** NVIDIA provides NCCL (ring/tree/CollNet/NVLS, LL/LL128/"
              "Simple protocols); AMD provides RCCL (a NCCL fork with AINIC, DMABUF and rocSHMEM "
              "all-to-all); Microsoft provides MSCCL/MSCCL++ for custom XML/MSCCLang algorithms; "
              "Intel provides oneCCL and the XCCL backend used by TGI on XPU; Huawei provides HCCL "
              "on Ascend; Meta provides Gloo; the MPI implementations and UCC cover host-first "
              "stacks; DeepSeek provides DeepEP for MoE dispatch/combine, and NVSHMEM/rocSHMEM "
              "provide the one-sided memory underneath it. Frameworks consume these through "
              "PyTorch c10d process groups (NCCL/RCCL/Gloo/MPI/UCC) in PyTorch, DeepSpeed, "
              "Transformers, Diffusers, vLLM and SGLang; through XLA Collectives in TensorFlow and "
              "JAX; through XCCL in TGI XPU; and through vendor runtimes on Ascend, Gaudi and "
              "Neuron. vLLM and SGLang add their own custom all-reduce/all-gather kernels for "
              "latency-sensitive decode, and use DeepEP for expert parallelism.",
        diagram=("ring", ["GPU 0", "GPU 1", "GPU 2", "GPU 3"]),
    ),
    dict(
        title="Optimizer step (Adam / AdamW)",
        slug="optimizer",
        what="The optimizer updates parameters from gradients. Adam keeps a running mean and variance "
             "of past gradients and applies a bias-corrected, per-parameter step; AdamW decouples "
             "weight decay from the gradient update.",
        why="Training is not just forward/backward: the optimizer touches every parameter and its two "
            "moment buffers each step. At large model sizes this state is a major memory cost and the "
            "update can be bandwidth-bound.",
        code="""
        def adamw_step(params, grads, m, v, lr=1e-3, beta1=0.9, beta2=0.999,
                       eps=1e-8, weight_decay=0.01, t=1):
            for i in range(len(params)):
                m[i] = beta1 * m[i] + (1 - beta1) * grads[i]
                v[i] = beta2 * v[i] + (1 - beta2) * grads[i] ** 2
                m_hat = m[i] / (1 - beta1 ** t)
                v_hat = v[i] / (1 - beta2 ** t)
                params[i] -= lr * (m_hat / (v_hat ** 0.5 + eps) + weight_decay * params[i])
            return params
        """,
        subs=[
            "SGD with momentum (less state, often enough for CNNs)",
            "Fused Adam/AdamW kernels (Apex, PyTorch foreach, Triton) to cut memory passes",
            "8-bit / paged optimizers and ZeRO/FSDP sharding to reduce state memory",
            "LAMB/LION or Adafactor for large-batch or memory-constrained training",
        ],
        bound="Memory-bandwidth-bound: each step reads parameters, gradients and two moment buffers, "
              "then writes parameters and moments. There is little arithmetic per byte.",
        hardware="The bottleneck is memory capacity and bandwidth. Keeping optimizer state on the "
                 "device, sharding it across ranks, or using lower-precision moments are the main "
                 "levers; non-CUDA backends need efficient fused updates to avoid many small launches.",
        diagram=("flow", ["params θ", "grads g", "moments m, v", "θ ← θ − η·update"]),
    ),
]

# ---------------------------------------------------------------------------
# Extra Academy sections beyond the kernels.md master table.
#
# "Linux Compute Acceleration Framework (DRM_ACCEL)" was integrated directly
# into this document at commit 87e3c74 (2026-12-06) — originally hwaccel's
# docs/academy.md, now sources/98-kernel-academy.md after the Academy moved
# out of hwaccel (commit 8839fec) — and is not a row of the kernels.md master
# table, so the master-table loop in main() never renders it.
# Keeping it here makes make_kernel_academy.py the single source of truth for the whole
# document: regeneration reproduces the section (including the hand-authored
# concept diagram, embedded verbatim below) instead of dropping it. The section
# text is reproduced byte-for-byte from the integrated content.
# ---------------------------------------------------------------------------
LINUX_DRM_ACCEL_FIG_SVG = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" width="900" height="300" role="img" aria-label="Linux Compute Acceleration Framework (DRM_ACCEL) and AI Accelerator Drivers"><style>text{font-family:Segoe UI,DejaVu Sans,Arial,sans-serif}.t{font-size:15px;font-weight:600;fill:#1f3b5c}.b{font-size:12px;fill:#0f172a}.s{font-size:11px;fill:#475569}.box{fill:#e8f0fb;stroke:#1f3b5c;stroke-width:1.4}.acc{fill:#d8f3e3;stroke:#2d6a4f;stroke-width:1.4}.warn{fill:#fde8d7;stroke:#b45309;stroke-width:1.4}.ln{stroke:#1f3b5c;stroke-width:1.4;fill:none;marker-end:url(#ar)}</style><defs><marker id="ar" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M0,0 L10,5 L0,10 z" fill="#1f3b5c"/></marker></defs><rect x="0" y="0" width="900" height="300" rx="10" fill="#f8fafc" stroke="#dbe3ec"/><text class="t" x="18" y="26">Linux Compute Acceleration Framework (DRM_ACCEL) &amp; AI Accelerator Drivers</text><rect class="box" x="20" y="50" width="180" height="44" rx="8"/><text class="b" x="110" y="72" text-anchor="middle">AI framework (PyTorch, TF, JAX, vLLM…)</text><rect class="box" x="220" y="50" width="160" height="44" rx="8"/><text class="b" x="300" y="72" text-anchor="middle">AI library (NCCL, DeepEP, ROCm…)</text><rect class="box" x="400" y="50" width="150" height="44" rx="8"/><text class="b" x="475" y="72" text-anchor="middle">DRM compute accel driver</text><rect class="acc" x="570" y="50" width="130" height="44" rx="8"/><text class="b" x="635" y="72" text-anchor="middle">AI NPU / GPU</text><line class="ln" x1="200" y1="72" x2="218" y2="72"/><line class="ln" x1="380" y1="72" x2="398" y2="72"/><line class="ln" x1="550" y1="72" x2="568" y2="72"/><text class="s" x="20" y="130">Layer chain: userspace AI framework -> library (collectives / kernels) -></text><text class="s" x="20" y="150">DRM_ACCEL / DRM compute driver -> accelerator hardware (NPU / GPU / TPU).</text><rect class="warn" x="20" y="170" width="860" height="52" rx="8"/><text class="b" x="30" y="198">Frameworks reach hardware either through library-side collective/kernel stacks</text><text class="b" x="30" y="216">or directly through DRM_ACCEL compute devices; the kernel owns scheduling, memory</text><text class="b" x="30" y="234">allocation (GEM / DMA-BUF / HMM) and fault isolation for ML accelerators.</text></svg>
'''

EXTRA_SECTIONS = [
    dict(
        title="Linux Compute Acceleration Framework (DRM_ACCEL)",
        # Caption/aria title of the concept diagram (differs from the heading).
        caption_title="Linux Compute Acceleration Framework (DRM_ACCEL) & AI Accelerator Drivers",
        slug="linux-ai-drivers",
        fig_svg=LINUX_DRM_ACCEL_FIG_SVG,
        what="The Linux kernel exposes a Compute Acceleration Framework (`DRM_ACCEL`) for "
             "machine-learning and deep-learning acceleration devices, integrated into the DRM "
             "subsystem. Drivers for AI/NPUs (AMD AI Engine via `DRM_ACCEL_AMDXDNA`, Intel NPU "
             "via `DRM_ACCEL_IVPU`, Arm Ethos-U via `DRM_ACCEL_ARM_ETHOSU`, Qualcomm Cloud AI "
             "via `DRM_ACCEL_QAIC`, Rocket via `DRM_ACCEL_ROCKET`, HabanaLabs via "
             "`DRM_ACCEL_HABANALABS`) register as acceleration devices behind an `accel/` node "
             "interface, with userspace submitting workloads through IOCTLs and memory through "
             "GEM/shmem.",
        why="Frameworks already sit above libraries (NCCL, DeepEP, DeepGEMM, ROCm, oneDNN, XLA); "
            "the next layer down is the kernel driver that actually owns the compute hardware, "
            "memory and scheduling for AI accelerators. Without a coherent DRM_ACCEL layer, each "
            "AI framework would talk to vendor-specific userspace drivers rather than a shared "
            "kernel compute framework.",
        code="""
        # Userspace dispatch through the Linux DRM/ACCEL compute interface
        # (AMD XDNA NPU example: DRM_ACCEL_AMDXDNA -> module amdxdna -> accel device)
        # The framework provides: allocator, scheduler (DRM_SCHED), GEM/shmem,
        # firmware loader, HMM mirror, IOCTL submission interface.

        driver = drm_get_accelerator("amdxdna")   # module amdxna bound via DRM_ACCEL
        engine = driver.create_engine()
        engine.submit_async(queues=[q0, q1], cmd_buffers=[cmd0, cmd1])
        """,
        subs=[
            "Vendor-specific userspace drivers (vendor SDK → vendor kernel driver without DRM_ACCEL)",
            "Bare-metal/NPU SDKs (e.g. Qualcomm NNAPI, Arm Ethos-Z, Intel NPU SDK) without DRM integration",
            "Full GPU-mode drivers (amdgpu/i915) when acceleration hardware overlaps with graphics",
        ],
        bound="Compute-bound for inference kernels; memory-bandwidth-bound for training/state "
              "movement through DMA-BUF / [HMM](https://docs.kernel.org/mm/hmm.html) "
              "(Heterogeneous Memory Management) device-memory mirroring.",
        hardware="Relevance rises with CPU-integrated NPUs (AMD Ryzen AI, Intel Meteor Lake, Arm "
                 "Ethos-U) and PCIe AI accelerators (Qualcomm Cloud AI, HabanaLabs AIP, Rockchip "
                 "NPU). The DRM_ACCEL framework unifies scheduling, allocation and fault isolation "
                 "across these.",
        catalogued="NVIDIA CUDA (via NVIDIA kernel drivers + NVLink), AMD ROCm (amdgpu + AMD AI "
                   "Engine XDNA), Intel oneAPI (i915 + Intel NPU), Qualcomm/Qualcomm Cloud AI, Arm "
                   "Ethos-U, Habana/Gaudi, Rockchip/Rocket, Moore Threads/MUSA, and other AI "
                   "accelerators",
    ),
]


# ---------------------------------------------------------------------------
# SVG figures
# ---------------------------------------------------------------------------
def esc(s):
    return html.escape(str(s), quote=True)


def _svg_open(title, w, h):
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" '
        f'width="{w}" height="{h}" role="img" aria-label="{esc(title)}">'
        '<style>text{font-family:Segoe UI,DejaVu Sans,Arial,sans-serif}'
        '.t{font-size:15px;font-weight:600;fill:#1f3b5c}'
        '.b{font-size:12px;fill:#0f172a}.s{font-size:11px;fill:#475569}'
        '.box{fill:#e8f0fb;stroke:#1f3b5c;stroke-width:1.4}'
        '.acc{fill:#d8f3e3;stroke:#2d6a4f;stroke-width:1.4}'
        '.warn{fill:#fde8d7;stroke:#b45309;stroke-width:1.4}'
        '.ln{stroke:#1f3b5c;stroke-width:1.4;fill:none;marker-end:url(#ar)}'
        '</style>'
        '<defs><marker id="ar" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" '
        'markerHeight="7" orient="auto"><path d="M0,0 L10,5 L0,10 z" fill="#1f3b5c"/></marker>'
        '</defs>'
        f'<rect x="0" y="0" width="{w}" height="{h}" rx="10" fill="#f8fafc" stroke="#dbe3ec"/>'
        f'<text class="t" x="18" y="26">{esc(title)}</text>'
    )


def _box(x, y, w, h, label, cls="box"):
    lines = str(label).split("\n")
    start = y + h / 2 - (len(lines) - 1) * 8
    text = "".join(
        f'<text class="b" x="{x + w / 2:.1f}" y="{start + i * 16:.1f}" '
        f'text-anchor="middle">{esc(line)}</text>' for i, line in enumerate(lines))
    return f'<rect class="{cls}" x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="8"/>{text}'


def _arrow(x1, y1, x2, y2):
    return f'<line class="ln" x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}"/>'


def flow_svg(title, steps):
    w, h = 900, 190
    n = len(steps)
    gap = 26
    bw = (w - 56 - (n - 1) * gap) / n
    bh, y = 62, 78
    body = []
    for i, step in enumerate(steps):
        x = 28 + i * (bw + gap)
        body.append(_box(x, y, bw, bh, step, "acc" if i == n - 1 else "box"))
        if i:
            body.append(_arrow(x - gap + 4, y + bh / 2, x - 4, y + bh / 2))
    body.append(f'<text class="s" x="28" y="172">Left to right: the data path through the kernel. '
                f'Boxes are stages; arrows are dependencies.</text>')
    return _svg_open(title, w, h) + "".join(body) + "</svg>"


def matrix_svg(title, labels):
    w, h = 900, 220
    bw, bh, y = 190, 78, 88
    xs = [40, 330, 610]
    ops = ["×", "="]
    body = []
    for i, (x, label) in enumerate(zip(xs, labels)):
        body.append(_box(x, y, bw, bh, label, "acc" if i == 2 else "box"))
        if i < 2:
            body.append(f'<text class="t" x="{x + bw + 52}" y="{y + bh / 2 + 6}" '
                        f'text-anchor="middle">{ops[i]}</text>')
    body.append(f'<text class="s" x="40" y="196">Each output element is one row of A times one '
                f'column of B; the inner dimension is reduced.</text>')
    return _svg_open(title, w, h) + "".join(body) + "</svg>"


def tree_svg(title, leaves):
    w, h = 900, 230
    n = len(leaves)
    xs = [110 + i * (680 / (n - 1)) for i in range(n)]
    body = [_box(x, 150, 110, 42, leaf) for x, leaf in zip(xs, leaves)]
    # pair up repeatedly
    level = [(x + 55, 150) for x in xs]
    y = 150
    while len(level) > 1:
        nxt = []
        y -= 52
        for i in range(0, len(level) - 1, 2):
            x1, _ = level[i]
            x2, _ = level[i + 1]
            mx = (x1 + x2) / 2
            body.append(f'<line class="ln" x1="{x1:.1f}" y1="{y + 52:.1f}" x2="{mx:.1f}" y2="{y + 4:.1f}"/>')
            body.append(f'<line class="ln" x1="{x2:.1f}" y1="{y + 52:.1f}" x2="{mx:.1f}" y2="{y + 4:.1f}"/>')
            nxt.append((mx, y))
        if len(level) % 2:
            nxt.append(level[-1])
        level = nxt
    body.append(_box(level[0][0] - 55, 22, 110, 42, "result", "acc"))
    body.append(f'<text class="s" x="20" y="216">A tree reduction combines pairs, then pairs of '
                f'pairs, until one value remains.</text>')
    return _svg_open(title, w, h) + "".join(body) + "</svg>"


def window_svg(title, labels):
    w, h = 900, 260
    body = []
    cell = 30
    ox, oy = 40, 60
    for r in range(4):
        for c in range(4):
            hot = 0 <= r < 2 and 0 <= c < 2
            body.append(f'<rect x="{ox + c * cell}" y="{oy + r * cell}" width="{cell}" height="{cell}" '
                        f'fill="{"#d8f3e3" if hot else "#e8f0fb"}" stroke="#1f3b5c" stroke-width="1"/>')
    body.append(f'<text class="s" x="{ox}" y="{oy - 8}">input / patch grid</text>')
    body.append(_arrow(ox + 4 * cell + 8, oy + 2 * cell, ox + 4 * cell + 80, oy + 2 * cell))
    body.append(_box(ox + 4 * cell + 92, oy + cell - 20, 210, 78, labels[-1], "acc"))
    body.append(f'<text class="b" x="{ox}" y="208">{esc(labels[0].replace(chr(10), " "))}</text>')
    body.append(f'<text class="s" x="{ox}" y="230">Highlighted values are combined into one '
                f'output element.</text>')
    return _svg_open(title, w, h) + "".join(body) + "</svg>"


def ring_svg(title, nodes):
    import math
    w, h = 900, 300
    cx, cy, r = 450, 160, 88
    body = []
    pts = []
    for i, name in enumerate(nodes):
        a = -math.pi / 2 + i * 2 * math.pi / len(nodes)
        x, y = cx + r * math.cos(a), cy + r * math.sin(a)
        pts.append((x, y))
        body.append(_box(x - 52, y - 22, 104, 44, name, "acc"))
    for i in range(len(nodes)):
        x1, y1 = pts[i]
        x2, y2 = pts[(i + 1) % len(nodes)]
        # shorten the line so it does not run through the boxes
        dx, dy = x2 - x1, y2 - y1
        L = math.hypot(dx, dy) or 1
        ux, uy = dx / L, dy / L
        body.append(_arrow(x1 + ux * 56, y1 + uy * 30, x2 - ux * 56, y2 - uy * 30))
    body.append(f'<text class="s" x="20" y="288">Ring collective: each rank sends its shard to '
                f'the next rank and accumulates the incoming shard.</text>')
    return _svg_open(title, w, h) + "".join(body) + "</svg>"


def figure(title, spec):
    kind, args = spec
    if kind == "matrix":
        return matrix_svg(title, args)
    if kind == "tree":
        return tree_svg(title, args)
    if kind == "window":
        return window_svg(title, args)
    if kind == "ring":
        return ring_svg(title, args)
    return flow_svg(title, args)


# ---------------------------------------------------------------------------
# Markdown
# ---------------------------------------------------------------------------
def slugify(text):
    return heading_slug(text)


def code_block(src):
    src = textwrap.dedent(src).strip("\n")
    return "```python\n" + src + "\n```"


def normalize(s):
    return re.sub(r"[`*]", "", s).strip()


def implementations(header, row):
    names = []
    for backend, cell in zip(header[1:], row[1:]):
        cell = re.sub(r"[`*]", "", cell).strip()
        if cell and cell not in ("—", "-", "–", "n/a", "N/A"):
            names.append(backend)
    return names


def main():
    text = open(os.path.join(HB_DOCS, "kernels.md"), errors="replace").read()
    header, rows = parse_md_table(
        text, "## Master comparison — kernel families × backends", "## Backend index")
    by_title = {normalize(k["title"]): k for k in KERNELS}
    missing = [normalize(r[0]) for r in rows if normalize(r[0]) not in by_title]
    if missing:
        raise SystemExit("missing Academy metadata for: " + ", ".join(missing))

    os.makedirs(FIGDIR, exist_ok=True)
    # Only clean this generator's own figures (fig-<kernel-slug>.svg for KERNELS);
    # basics-chapter figures in the same directory must survive regeneration.
    _own = {f"fig-{k['slug']}.svg" for k in KERNELS}
    for name in os.listdir(FIGDIR):
        if name in _own:
            os.remove(os.path.join(FIGDIR, name))

    lines = []
    lines.append("# Kernel Academy — kernel families, from first principles\n")
    lines.append("A guided tour of every kernel family in the hwaccel `docs/kernels.md` master table — the capstone track of the Academy, after the basics chapters. "
                 "Each section explains what the kernel computes, shows a concept diagram and a "
                 "short Python reference implementation, and records why it matters, what can "
                 "substitute for it, and whether it is compute- or memory-bound.\n")
    lines.append("The code is intentionally simple: it favours readability over performance, so it "
                 "is a specification you can check against, not a production kernel. Block/FLOP "
                 "counts and hardware notes are for the kernel in isolation; real models fuse "
                 "several of these stages.\n")
    lines.append("**AI-generated — may have errors.** This guide was produced with AI assistance. "
                 "Verify formulas, reference code and hardware claims against the cited kernels, "
                 "the surveyed source trees and primary vendor documentation before relying on "
                 "them.\n")
    lines.append("## Contents\n")
    for i, row in enumerate(rows, 1):
        title = normalize(row[0])
        lines.append(f"{i}. [{title}](#{i}-{slugify(title)})")
    for j, k in enumerate(EXTRA_SECTIONS, len(rows) + 1):
        title = k["title"]
        lines.append(f"{j}. [{title}](#{j}-{slugify(title)})")
    lines.append("")

    for i, row in enumerate(rows, 1):
        title = normalize(row[0])
        k = by_title[title]
        fig = figure(title, k["diagram"])
        fig_name = f"fig-{k['slug']}.svg"
        open(os.path.join(FIGDIR, fig_name), "w").write(fig)

        impl = implementations(header, row)
        lines.append(f"## {i}. {title}\n")
        lines.append(f"**What it does.** {k['what']}\n")
        lines.append(f"![Concept diagram for {title}](../assets/{fig_name})\n")
        lines.append(f"**Reference code (Python).**\n")
        lines.append(code_block(k["code"]) + "\n")
        lines.append(f"**Why it matters.** {k['why']}\n")
        lines.append("**Substitutes and alternatives.**\n")
        for sub in k["subs"]:
            lines.append(f"- {sub}")
        lines.append("")
        lines.append(f"**Compute or memory bound.** {k['bound']}\n")
        lines.append(f"**Hardware relevance.** {k['hardware']}\n")
        if k.get("extra"):
            lines.append(f"{k['extra']}\n")
        lines.append("**Catalogued in this survey:** " +
                     (", ".join(impl) if impl else "no dedicated kernel found") + ".\n")
        lines.append("---\n")

    # Extra sections beyond the kernels.md master table (see EXTRA_SECTIONS):
    # rendered with the same layout so the document stays uniform.
    for j, k in enumerate(EXTRA_SECTIONS, len(rows) + 1):
        title = k["title"]
        fig_name = f"fig-{k['slug']}.svg"
        open(os.path.join(FIGDIR, fig_name), "w").write(k["fig_svg"])
        lines.append(f"## {j}. {title}\n")
        lines.append(f"**What it does.** {k['what']}\n")
        lines.append(f"![Concept diagram for {k['caption_title']}](../assets/{fig_name})\n")
        lines.append(f"**Reference code (Python).**\n")
        lines.append(code_block(k["code"]) + "\n")
        lines.append(f"**Why it matters.** {k['why']}\n")
        lines.append("**Substitutes and alternatives.**\n")
        for sub in k["subs"]:
            lines.append(f"- {sub}")
        lines.append("")
        lines.append(f"**Compute or memory bound.** {k['bound']}\n")
        lines.append(f"**Hardware relevance.** {k['hardware']}\n")
        lines.append("**Catalogued in this survey:** " + k["catalogued"] + ".\n")
        lines.append("---\n")

    body = "\n".join(lines).rstrip() + "\n"
    open(OUT, "w").write(body)

    print(f"wrote {OUT}: {len(rows)} kernel sections, "
          f"{len(glob.glob(os.path.join(FIGDIR, 'fig-*.svg')))} SVG figures, {len(body)//1024} KB")


if __name__ == "__main__":
    main()
