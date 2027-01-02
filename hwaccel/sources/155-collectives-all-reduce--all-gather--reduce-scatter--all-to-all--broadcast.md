# Collectives (all-reduce / all-gather / reduce-scatter / all-to-all / broadcast) [#](#collectives-all-reduce--all-gather--reduce-scatter--all-to-all--broadcast)
Canonical doc: [`collectives.md`](docs/collectives.html) — this section cross-references rather than duplicating it. Source-present collective device code: NCCL (`prims_ll.h` LL protocol, `prims_simple.h`, symmetric kernels), RCCL (ROCm fork — `prims_ll.h` differs from NCCL's), MSCCL (Microsoft, ring/tree device code), DeepEP (expert-parallel dispatch/combine), llama.cpp allreduce (intra-node), PyTorch/DeepSpeed comm. Backend + topology + message-size + latency/bandwidth details live in `collectives.md`; reduction-numeric ordering is the key correctness concern recorded there.

<a id="coll-1-nccl-ll-protocol-primitives-prims_llh--readllstorell"></a>
## COLL-1. NCCL LL protocol primitives (`prims_ll.h` — readLL/storeLL) [#](#coll-1-nccl-ll-protocol-primitives-prims_llh--readllstorell)
**Provenance:** nccl @ `351f33fd` · `src/device/prims_ll.h` L102–L160 (`readLL`/`storeLL`/`load`/`store`, abridged) · license Apache-2.0 w/ NVIDIA terms · language CUDA C++ (device) · backend CUDA (also ROCm via RCCL) · status verified-source, abridged.

The NCCL Low-Latency (LL) protocol: each 8-byte payload word is paired with a 4-byte flag (`ncclLLFifoLine`), and `readLL` spin-waits on the flag via `ld.volatile.global.v4.u32` inline PTX. This flag-in-line protocol avoids a separate fence per message (the latency/bandwidth tradeoff is documented in `collectives.md`). The `readLLBeginAll`/`readLLFinish` batch variants reduce spin overhead. RCCL's `prims_ll.h` differs (see COLL-2).

<pre><code>  <span class="tok-kw">__device__</span> <span class="tok-type">uint64_t</span> <span class="tok-fn">readLL</span>(<span class="tok-type">int</span> offset, <span class="tok-type">int</span> i) {
    <span class="tok-kw">union</span> ncclLLFifoLine<span class="tok-op">*</span> src <span class="tok-op">=</span> <span class="tok-fn">recvPtr</span>(i) <span class="tok-op">+</span> offset;
    <span class="tok-type">uint32_t</span> flag <span class="tok-op">=</span> <span class="tok-fn">recvFlag</span>(i);
    <span class="tok-type">uint32_t</span> data1, flag1, data2, flag2;
    <span class="tok-type">int</span> spins <span class="tok-op">=</span> <span class="tok-num">0</span>;
    <span class="tok-kw">do</span> {
      <span class="tok-kw">asm</span> <span class="tok-kw">volatile</span>(<span class="tok-str">"ld.volatile.global.v4.u32 &#123;%#123;%0,%1,%2,%3}, [%4];"</span>
                   <span class="tok-op">:</span> <span class="tok-str">"=r"</span>(data1), <span class="tok-str">"=r"</span>(flag1), <span class="tok-str">"=r"</span>(data2), <span class="tok-str">"=r"</span>(flag2)
                   <span class="tok-op">:</span> <span class="tok-str">"l"</span>(<span class="tok-op">&</span>src<span class="tok-op">-></span>i4)
                   <span class="tok-op">:</span> <span class="tok-str">"memory"</span>);
      <span class="tok-kw">if</span> (<span class="tok-fn">checkAbort</span>(abort, <span class="tok-num">1</span>, spins)) <span class="tok-kw">break</span>;
    } <span class="tok-kw">while</span> ((flag1 <span class="tok-op">!=</span> flag) <span class="tok-op">||</span> (flag2 <span class="tok-op">!=</span> flag));
    <span class="tok-type">uint64_t</span> val64 <span class="tok-op">=</span> data1 <span class="tok-op">+</span> (((<span class="tok-type">uint64_t</span>)data2) <span class="tok-op"><<</span> <span class="tok-num">32</span>);
    <span class="tok-kw">return</span> val64;
  }

  <span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-type">int</span> BeginIx<span class="tok-op">></span>
  <span class="tok-kw">__device__</span> <span class="tok-type">void</span> <span class="tok-fn">readLLBeginAll</span>(<span class="tok-type">int</span> offset, <span class="tok-fn">ncclLLFifoLine</span> (<span class="tok-op">&</span>line)[MaxRecv <span class="tok-op">?</span> MaxRecv <span class="tok-op">:</span> <span class="tok-num">1</span>]) {
    NVCC_PRAGMA_UNROLL_AUTO
    <span class="tok-kw">for</span> (<span class="tok-type">int</span> i <span class="tok-op">=</span> BeginIx; i <span class="tok-op"><</span> MaxRecv; i<span class="tok-op">++</span>) {
      <span class="tok-com">// Yes, for some template arguments this code will be unreachable.  That's fine.</span>
      <span class="tok-com">// coverity[dead_error_line]</span>
      <span class="tok-kw">if</span> (i <span class="tok-op"><</span> fan.<span class="tok-fn">nrecv</span>()) {
        <span class="tok-kw">union</span> ncclLLFifoLine<span class="tok-op">*</span> src <span class="tok-op">=</span> <span class="tok-fn">recvPtr</span>(i) <span class="tok-op">+</span> offset;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Collective: LL protocol; flag-in-line; volatile spin; reduction-numeric ordering per collectives.md.</p>

**Annotations:**

- Flag-in-line: payload+flag in one 16-byte line; spin on flag.- Inline PTX `ld.volatile.global.v4.u32` for the volatile read.- Batch variants (BeginAll/Finish) for multi-recv.- Cross-ref `collectives.md` for topology/message-size/bandwidth.
<a id="coll-2-rccl-ll-primitives-rocm-fork--differs-from-nccl"></a>
## COLL-2. RCCL LL primitives (ROCm fork — differs from NCCL) [#](#coll-2-rccl-ll-primitives-rocm-fork--differs-from-nccl)
**Provenance:** rccl @ `57e58688` · `src/device/prims_ll.h` L102–L160 (`abridged`) · license MIT (Modifications) · language HIP C++ (device) · backend ROCm · status verified-source, abridged.

RCCL is AMD's ROCm fork of NCCL; its `prims_ll.h` differs from NCCL's (`diff -q` confirms divergence). The LL protocol structure is the same family, but ROCm-specific memory ordering/synchronization details differ. Recorded so the ROCm collectives row is source-backed; `collectives.md` carries the canonical comparison.

<pre><code>  }

  <span class="tok-kw">inline</span> <span class="tok-kw">__device__</span> <span class="tok-type">void</span> <span class="tok-fn">waitSend</span>(<span class="tok-type">int</span> nbytes) {
<span class="tok-pre">#if</span> <span class="tok-fn">defined</span>(ENABLE_NPKIT) <span class="tok-op">&&</span> <span class="tok-fn">defined</span>(ENABLE_NPKIT_EVENT_PRIM_LL_WAIT_SEND_ENTRY)
    <span class="tok-kw">if</span> (tid <span class="tok-op">==</span> <span class="tok-num">0</span>) {
      NpKit<span class="tok-op">::</span><span class="tok-fn">CollectGpuEvent</span>(NPKIT_EVENT_PRIM_LL_WAIT_SEND_ENTRY, nbytes, <span class="tok-num">0</span>, <span class="tok-fn">NPKIT_GET_GPU_TIMESTAMP</span>(),
          ncclShmem.comm.npKitEventCollectContexts <span class="tok-op">+</span> npKitCtxIdx);
    }
<span class="tok-pre">#endif</span>
    <span class="tok-kw">if</span> (sendConnHeadPtr) {
      <span class="tok-type">int</span> spins <span class="tok-op">=</span> <span class="tok-num">0</span>;
      <span class="tok-kw">while</span> (sendConnHeadCache <span class="tok-op">+</span> NCCL_STEPS <span class="tok-op"><</span> sendConnHead <span class="tok-op">+</span> <span class="tok-num">1</span>) {
        <span class="tok-fn">__builtin_amdgcn_s_sleep</span>(<span class="tok-num">1</span>);
        sendConnHeadCache <span class="tok-op">=</span> <span class="tok-fn">atomicAdd</span>((<span class="tok-type">unsigned</span> <span class="tok-type">long</span> <span class="tok-type">long</span> <span class="tok-op">*</span>)sendConnHeadPtr, <span class="tok-num">0</span>);
        <span class="tok-kw">if</span> (<span class="tok-fn">checkAbort</span>(abort, <span class="tok-num">1</span>, spins)) <span class="tok-kw">break</span>;
      }
      <span class="tok-kw">if</span> (sendConnFifo) {
        <span class="tok-type">int</span> size <span class="tok-op">=</span> ((sendConnHead <span class="tok-op">&</span> NCCL_LL_CLEAN_MASK) <span class="tok-op">==</span> NCCL_LL_CLEAN_MASK) <span class="tok-op">?</span> stepLines<span class="tok-op">*</span><span class="tok-kw">sizeof</span>(<span class="tok-kw">union</span> ncclLLFifoLine) <span class="tok-op">:</span> nbytes;
        sendConnFifo[sendConnHead<span class="tok-op">%</span>NCCL_STEPS].size <span class="tok-op">=</span> size;
      }
      sendConnHead <span class="tok-op">+=</span> <span class="tok-num">1</span>;
    }
    <span class="tok-fn">barrier</span>();
<span class="tok-pre">#if</span> <span class="tok-fn">defined</span>(ENABLE_NPKIT) <span class="tok-op">&&</span> <span class="tok-fn">defined</span>(ENABLE_NPKIT_EVENT_PRIM_LL_WAIT_SEND_EXIT)
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Collective: ROCm LL fork; differs from NCCL.</p>

**Annotations:**

- Fork of NCCL LL; file differs from NCCL (verified via diff).- ROCm memory-ordering differences (not detailed here; cross-ref collectives.md).- Not checked: divergence details.
<a id="coll-3-msccl-ring-all-reduce-device-code-all_reduceh"></a>
## COLL-3. MSCCL ring all-reduce device code (`all_reduce.h`) [#](#coll-3-msccl-ring-all-reduce-device-code-all_reduceh)
**Provenance:** msccl @ `ed4d30a8` · `src/collectives/device/all_reduce.h` L15–L100 (`runRing`, abridged) + `prims_ll.h` L9+ + `src/collectives/device/all_reduce.cu` (inventory) · license MIT + NVIDIA contributions · language CUDA C++ (device) · backend CUDA · status verified-source, abridged.

MSCCL (Microsoft Collective Communication Library) ships hand-written ring/tree all-reduce device code: `runRing` (L15) implements the ring algorithm with chunked send/recv; `runTreeUpDown`/`runTreeSplit` (L103/L183) the tree variants. The `Primitives` template (`prims_ll.h` L9) mirrors NCCL's primitive abstraction. Recorded for the CUDA collectives row; `collectives.md` carries the canonical treatment.

<pre><code>  <span class="tok-kw">__device__</span> <span class="tok-kw">__forceinline__</span> <span class="tok-type">void</span> <span class="tok-fn">runRing</span>(ncclWorkElem <span class="tok-op">*</span>args) {
    <span class="tok-kw">const</span> <span class="tok-type">int</span> tid <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> nthreads <span class="tok-op">=</span> args<span class="tok-op">-></span>header.nWarps<span class="tok-op">*</span>WARP_SIZE;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> bid <span class="tok-op">=</span> args<span class="tok-op">-></span>bid;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> nChannels <span class="tok-op">=</span> args<span class="tok-op">-></span>nChannels;
    ncclRing <span class="tok-op">*</span>ring <span class="tok-op">=</span> <span class="tok-op">&</span>ncclShmem.channel.ring;
    <span class="tok-type">int</span> ringIx <span class="tok-op">=</span> ring<span class="tok-op">-></span>index;
    <span class="tok-kw">const</span> <span class="tok-type">ssize_t</span> chunkSize <span class="tok-op">=</span> <span class="tok-type">int</span>(Proto<span class="tok-op">::</span><span class="tok-fn">calcBytePerStep</span>()<span class="tok-op">/</span><span class="tok-kw">sizeof</span>(T) <span class="tok-op">*</span> (Proto<span class="tok-op">::</span>Id <span class="tok-op">==</span> NCCL_PROTO_SIMPLE <span class="tok-op">?</span> ALLREDUCE_CHUNKSTEPS <span class="tok-op">:</span> <span class="tok-num">1</span>));
    <span class="tok-kw">const</span> <span class="tok-type">int</span> nranks <span class="tok-op">=</span> ncclShmem.comm.nRanks;
    <span class="tok-kw">const</span> <span class="tok-type">ssize_t</span> loopSize <span class="tok-op">=</span> nChannels<span class="tok-op">*</span>nranks<span class="tok-op">*</span>chunkSize;
    <span class="tok-kw">const</span> <span class="tok-type">ssize_t</span> size <span class="tok-op">=</span> args<span class="tok-op">-></span>count;

    <span class="tok-fn">NPKIT_GPU_SYNC_TIME</span>(bid, tid);

    <span class="tok-type">int</span> minChunkSize;
    <span class="tok-kw">if</span> (Proto<span class="tok-op">::</span>Id <span class="tok-op">==</span> NCCL_PROTO_LL)
      minChunkSize <span class="tok-op">=</span> nthreads<span class="tok-op">*</span>(Proto<span class="tok-op">::</span><span class="tok-fn">calcBytePerGrain</span>()<span class="tok-op">/</span><span class="tok-kw">sizeof</span>(T));
    <span class="tok-kw">if</span> (Proto<span class="tok-op">::</span>Id <span class="tok-op">==</span> NCCL_PROTO_LL128) {
      <span class="tok-com">// We should not need the final /2 but it makes performance much, much smoother. Might be a bug somewhere.</span>
      minChunkSize <span class="tok-op">=</span> nthreads<span class="tok-op">*</span>(Proto<span class="tok-op">::</span><span class="tok-fn">calcBytePerGrain</span>()<span class="tok-op">/</span><span class="tok-kw">sizeof</span>(T))<span class="tok-op">/</span><span class="tok-num">2</span>;
    }
    Primitives<span class="tok-op"><</span>T, RedOp, FanSymmetric<span class="tok-op"><</span><span class="tok-num">1</span><span class="tok-op">></span>, <span class="tok-num">1</span>, Proto, <span class="tok-num">0</span><span class="tok-op">></span> <span class="tok-fn">prims</span>
      (tid, nthreads, <span class="tok-op">&</span>ring<span class="tok-op">-></span>prev, <span class="tok-op">&</span>ring<span class="tok-op">-></span>next, args<span class="tok-op">-></span>sendbuff, args<span class="tok-op">-></span>recvbuff, args<span class="tok-op">-></span>redOpArg);

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Collective: ring/tree all-reduce; MSCCL device code.</p>

**Annotations:**

- Ring + tree (up-down, split) all-reduce device code.- Primitives template mirrors NCCL abstraction.- Cross-ref collectives.md.
<a id="coll-4-deepep-expert-parallel-dispatchcombine-dispatchcuh--combinecuh"></a>
## COLL-4. DeepEP expert-parallel dispatch/combine (`dispatch.cuh` + `combine.cuh`) [#](#coll-4-deepep-expert-parallel-dispatchcombine-dispatchcuh--combinecuh)
**Provenance:** deep-ep @ `091d5083` · `deep_ep/include/deep_ep/impls/ep/dispatch.cuh` L17–L90 (`dispatch_impl`, abridged) + `combine.cuh` + `hybrid_dispatch.cuh`/`hybrid_combine.cuh` + `csrc/kernels/ep/*.hpp` (host launchers) + `csrc/kernels/comm/symmetric.hpp` · license MIT · language CUDA C++ · backend CUDA (NVLink/RDMA) · status verified-source, abridged.

DeepEP's expert-parallel dispatch/combine kernels: `dispatch_impl` (templated on `kIsScaleupNVLink`, thread layout with notify warps + dispatch warps, shared-memory token buffers) scatters tokens to experts; `combine.cuh` gathers/reduces results back. The hybrid variants add NVLink+RDMA hierarchical paths. This is the MoE all-to-all collective; `collectives.md` and `kernels.md` carry the canonical rows. The `csrc/kernels/ep/dispatch.hpp` host launcher sets `.cooperative = true` (L130).

<code><span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-kw">bool</span> kIsScaleupNVLink,
          <span class="tok-kw">bool</span> kDoCPUSync,
          <span class="tok-kw">bool</span> kReuseSlotIndices,
          <span class="tok-type">int</span> kNumSMs,
          <span class="tok-type">int</span> kNumNotifyWarps, <span class="tok-type">int</span> kNumDispatchWarps,
          <span class="tok-type">int</span> kNumRanks,
          <span class="tok-type">int</span> kNumHiddenBytes, <span class="tok-type">int</span> kNumSFPacks,
          <span class="tok-type">int</span> kNumMaxTokensPerRank,
          <span class="tok-type">int</span> kNumExperts, <span class="tok-type">int</span> kNumTopk, <span class="tok-type">int</span> kExpertAlignment,
          <span class="tok-type">int</span> kNumQPs, <span class="tok-type">int64_t</span> kNumTimeoutCycles,
          <span class="tok-type">int</span> kNumNotifyThreads <span class="tok-op">=</span> kNumNotifyWarps <span class="tok-op">*</span> <span class="tok-num">32</span>,
          <span class="tok-type">int</span> kNumDispatchThreads <span class="tok-op">=</span> kNumDispatchWarps <span class="tok-op">*</span> <span class="tok-num">32</span>,
          <span class="tok-type">int</span> kNumThreads <span class="tok-op">=</span> kNumNotifyThreads <span class="tok-op">+</span> kNumDispatchThreads,
          <span class="tok-kw">typename</span> team_t <span class="tok-op">=</span> std<span class="tok-op">::</span>conditional_t<span class="tok-op"><</span>kIsScaleupNVLink, ncclTeamTagLsa, ncclTeamTagWorld<span class="tok-op">>></span>
<span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-kw">__launch_bounds__</span>(kNumThreads, <span class="tok-num">1</span>)
<span class="tok-fn">dispatch_impl</span>(
    <span class="tok-type">void</span><span class="tok-op">*</span> x, sf_pack_t<span class="tok-op">*</span> sf, topk_idx_t<span class="tok-op">*</span> topk_idx, <span class="tok-type">float</span><span class="tok-op">*</span> topk_weights,
    <span class="tok-type">int</span><span class="tok-op">*</span> cumulative_local_expert_recv_stats,
    <span class="tok-type">int</span><span class="tok-op">*</span> psum_num_recv_tokens_per_scaleup_rank,
    <span class="tok-type">int</span><span class="tok-op">*</span> psum_num_recv_tokens_per_expert,
    <span class="tok-type">int</span><span class="tok-op">*</span> num_unaligned_recv_tokens_per_expert,
    <span class="tok-type">int</span><span class="tok-op">*</span> dst_buffer_slot_idx,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> num_tokens,
    <span class="tok-kw">const</span> <span class="tok-type">int</span> sf_token_stride, <span class="tok-kw">const</span> <span class="tok-type">int</span> sf_hidden_stride,
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Collective/EP: dispatch+combine; NVLink/RDMA; cooperative launch.</p>

**Annotations:**

- Notify warps + dispatch warps split; smem token buffers.- Hybrid NVLink+RDMA variants.- Cooperative launch (host-side L130).- Cross-ref collectives.md / kernels.md.
<a id="coll-5-llamacpp-cuda-intra-node-all-reduce-allreducecu"></a>
## COLL-5. llama.cpp CUDA intra-node all-reduce (`allreduce.cu`) [#](#coll-5-llamacpp-cuda-intra-node-all-reduce-allreducecu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/allreduce.cu` L110–L180 (`ggml_cuda_ar_kernel`, abridged) + L211 (`ggml_cuda_ar_add_kernel`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

llama.cpp's custom intra-node all-reduce (the `GGML_CUDA_NCCL` feature switch in kernels.md gates an NCCL path; this file is the custom path). Two kernels: `ggml_cuda_ar_kernel` (reduce) and `ggml_cuda_ar_add_kernel` (add). Recorded for the CUDA collectives row; the RCCL/NCCL/oneCCL/XCCL/Gloo/MPI comparison lives in `collectives.md`.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">ggml_cuda_ar_kernel</span>(
        <span class="tok-kw">const</span> T_dst  <span class="tok-op">*</span>              sendbuf,
        T_dst        <span class="tok-op">*</span>              recvbuf,
        T_wire       <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> host_mine,
        <span class="tok-kw">const</span> T_wire <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> host_other,
        <span class="tok-type">int</span>                         count,
        <span class="tok-type">int</span> <span class="tok-op">*</span>                       arrival_mine,
        <span class="tok-type">int</span> <span class="tok-op">*</span>                       arrival_other,
        <span class="tok-type">int</span>                         token) {

    <span class="tok-com">// Vector unit for the wire type, sized to the arch's widest single-instruction</span>
    <span class="tok-com">// copy (16 B on Volta+).  Each phase-1 iter writes one vector to host memory;</span>
    <span class="tok-com">// each phase-3 iter reads one and produces ELEMS_PER_VEC sums.</span>
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> ELEMS_PER_VEC <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_get_max_cpy_bytes</span>() <span class="tok-op">/</span> <span class="tok-kw">sizeof</span>(T_wire);
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> ARRIVAL_INTS  <span class="tok-op">=</span> (<span class="tok-type">int</span>)(GGML_CUDA_AR_ARRIVAL_STRIDE <span class="tok-op">/</span> <span class="tok-kw">sizeof</span>(<span class="tok-type">int</span>));

    <span class="tok-kw">const</span> <span class="tok-type">int</span> tid       <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> nt        <span class="tok-op">=</span> <span class="tok-kw">blockDim</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> bid       <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> gtid      <span class="tok-op">=</span> bid <span class="tok-op">*</span> nt <span class="tok-op">+</span> tid;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> gnt       <span class="tok-op">=</span> <span class="tok-kw">gridDim</span>.x <span class="tok-op">*</span> nt;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> count_vec <span class="tok-op">=</span> count <span class="tok-op">/</span> ELEMS_PER_VEC;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> tail      <span class="tok-op">=</span> count_vec <span class="tok-op">*</span> ELEMS_PER_VEC;

... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Collective: intra-node all-reduce; custom + NCCL path.</p>

**Annotations:**

- Custom all-reduce (reduce + add kernels).- NCCL path gated by GGML_CUDA_NCCL (kernels.md).- Cross-ref collectives.md.
<a id="coll-6-collectives-on-other-backends-no-snippet-found--delegated"></a>
## COLL-6. Collectives on other backends (no-snippet-found / delegated) [#](#coll-6-collectives-on-other-backends-no-snippet-found--delegated)
**Provenance:** various — WebGPU: no collectives in clone (`no-snippet-found`); TFLite CL: no collectives; MPS: nonblocking isend/irecv (findings.md `9311fd559`); Triton: `triton_kernels/distributed.py` (all_gather/reduce_scatter, inventory); Gloo/MPI/UCC: PyTorch/DeepSpeed host-side (not kernel source); HCCL: CANN vendor (Ascend); Gaudi CCL: Habana vendor.

Per README step 13, collectives are cross-referenced to `collectives.md` rather than duplicated. This row records the backend coverage status: CUDA (NCCL/RCCL/MSCCL/DeepEP/llama.cpp), ROCm (RCCL), Triton (distributed.py), CPU (Gloo/MPI host-side), NPU (HCCL vendor), HPU (Gaudi vendor). WebGPU and TFLite CL have no collective device code in the clones.

*No code block — see notes.*

**Family fields:** See collectives.md; backend coverage status.

**Annotations:**

- Canonical collective treatment: `collectives.md`.- Backend coverage status recorded here; no duplication.
