# Collectives (all-reduce / all-gather / reduce-scatter / all-to-all / broadcast) [#](#collectives-all-reduce--all-gather--reduce-scatter--all-to-all--broadcast)
Canonical doc: [`collectives.md`](docs/collectives.html) — this section cross-references rather than duplicating it. Source-present collective device code: NCCL (`prims_ll.h` LL protocol, `prims_simple.h`, symmetric kernels), RCCL (ROCm fork — `prims_ll.h` differs from NCCL's), MSCCL (Microsoft, ring/tree device code), DeepEP (expert-parallel dispatch/combine), llama.cpp allreduce (intra-node), PyTorch/DeepSpeed comm. Backend + topology + message-size + latency/bandwidth details live in `collectives.md`; reduction-numeric ordering is the key correctness concern recorded there.

<a id="coll-1-nccl-ll-protocol-primitives-prims_llh--readllstorell"></a>
## COLL-1. NCCL LL protocol primitives (`prims_ll.h` — readLL/storeLL) [#](#coll-1-nccl-ll-protocol-primitives-prims_llh--readllstorell)
**Provenance:** nccl @ `351f33fd` · `src/device/prims_ll.h` L102–L160 (`readLL`/`storeLL`/`load`/`store`, abridged) · license Apache-2.0 w/ NVIDIA terms · language CUDA C++ (device) · backend CUDA (also ROCm via RCCL) · status verified-source, abridged.

The NCCL Low-Latency (LL) protocol: each 8-byte payload word is paired with a 4-byte flag (`ncclLLFifoLine`), and `readLL` spin-waits on the flag via `ld.volatile.global.v4.u32` inline PTX. This flag-in-line protocol avoids a separate fence per message (the latency/bandwidth tradeoff is documented in `collectives.md`). The `readLLBeginAll`/`readLLFinish` batch variants reduce spin overhead. RCCL's `prims_ll.h` differs (see COLL-2).

&lt;code>  &lt;span class="tok-kw">__device__&lt;/span> &lt;span class="tok-type">uint64_t&lt;/span> &lt;span class="tok-fn">readLL&lt;/span>(&lt;span class="tok-type">int&lt;/span> offset, &lt;span class="tok-type">int&lt;/span> i) {
    &lt;span class="tok-kw">union&lt;/span> ncclLLFifoLine&lt;span class="tok-op">*&lt;/span> src &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-fn">recvPtr&lt;/span>(i) &lt;span class="tok-op">+&lt;/span> offset;
    &lt;span class="tok-type">uint32_t&lt;/span> flag &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-fn">recvFlag&lt;/span>(i);
    &lt;span class="tok-type">uint32_t&lt;/span> data1, flag1, data2, flag2;
    &lt;span class="tok-type">int&lt;/span> spins &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-num">0&lt;/span>;
    &lt;span class="tok-kw">do&lt;/span> {
      &lt;span class="tok-kw">asm&lt;/span> &lt;span class="tok-kw">volatile&lt;/span>(&lt;span class="tok-str">"ld.volatile.global.v4.u32 &#123;%#123;%0,%1,%2,%3}, [%4];"&lt;/span>
                   &lt;span class="tok-op">:&lt;/span> &lt;span class="tok-str">"=r"&lt;/span>(data1), &lt;span class="tok-str">"=r"&lt;/span>(flag1), &lt;span class="tok-str">"=r"&lt;/span>(data2), &lt;span class="tok-str">"=r"&lt;/span>(flag2)
                   &lt;span class="tok-op">:&lt;/span> &lt;span class="tok-str">"l"&lt;/span>(&lt;span class="tok-op">&&lt;/span>src&lt;span class="tok-op">->&lt;/span>i4)
                   &lt;span class="tok-op">:&lt;/span> &lt;span class="tok-str">"memory"&lt;/span>);
      &lt;span class="tok-kw">if&lt;/span> (&lt;span class="tok-fn">checkAbort&lt;/span>(abort, &lt;span class="tok-num">1&lt;/span>, spins)) &lt;span class="tok-kw">break&lt;/span>;
    } &lt;span class="tok-kw">while&lt;/span> ((flag1 &lt;span class="tok-op">!=&lt;/span> flag) &lt;span class="tok-op">||&lt;/span> (flag2 &lt;span class="tok-op">!=&lt;/span> flag));
    &lt;span class="tok-type">uint64_t&lt;/span> val64 &lt;span class="tok-op">=&lt;/span> data1 &lt;span class="tok-op">+&lt;/span> (((&lt;span class="tok-type">uint64_t&lt;/span>)data2) &lt;span class="tok-op"><<&lt;/span> &lt;span class="tok-num">32&lt;/span>);
    &lt;span class="tok-kw">return&lt;/span> val64;
  }

  &lt;span class="tok-kw">template&lt;/span> &lt;span class="tok-op"><&lt;/span>&lt;span class="tok-type">int&lt;/span> BeginIx&lt;span class="tok-op">>&lt;/span>
  &lt;span class="tok-kw">__device__&lt;/span> &lt;span class="tok-type">void&lt;/span> &lt;span class="tok-fn">readLLBeginAll&lt;/span>(&lt;span class="tok-type">int&lt;/span> offset, &lt;span class="tok-fn">ncclLLFifoLine&lt;/span> (&lt;span class="tok-op">&&lt;/span>line)[MaxRecv &lt;span class="tok-op">?&lt;/span> MaxRecv &lt;span class="tok-op">:&lt;/span> &lt;span class="tok-num">1&lt;/span>]) {
    NVCC_PRAGMA_UNROLL_AUTO
    &lt;span class="tok-kw">for&lt;/span> (&lt;span class="tok-type">int&lt;/span> i &lt;span class="tok-op">=&lt;/span> BeginIx; i &lt;span class="tok-op"><&lt;/span> MaxRecv; i&lt;span class="tok-op">++&lt;/span>) {
      &lt;span class="tok-com">// Yes, for some template arguments this code will be unreachable.  That's fine.&lt;/span>
      &lt;span class="tok-com">// coverity[dead_error_line]&lt;/span>
      &lt;span class="tok-kw">if&lt;/span> (i &lt;span class="tok-op"><&lt;/span> fan.&lt;span class="tok-fn">nrecv&lt;/span>()) {
        &lt;span class="tok-kw">union&lt;/span> ncclLLFifoLine&lt;span class="tok-op">*&lt;/span> src &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-fn">recvPtr&lt;/span>(i) &lt;span class="tok-op">+&lt;/span> offset;
... [abridged&lt;span class="tok-op">:&lt;/span> truncated at &lt;span class="tok-num">24&lt;/span> lines of excerpt] ...&lt;/code>&lt;/pre>
&lt;p>**Family fields:** Collective: LL protocol; flag-in-line; volatile spin; reduction-numeric ordering per collectives.md.

**Annotations:**

- Flag-in-line: payload+flag in one 16-byte line; spin on flag.- Inline PTX `ld.volatile.global.v4.u32` for the volatile read.- Batch variants (BeginAll/Finish) for multi-recv.- Cross-ref `collectives.md` for topology/message-size/bandwidth.
<a id="coll-2-rccl-ll-primitives-rocm-fork--differs-from-nccl"></a>
## COLL-2. RCCL LL primitives (ROCm fork — differs from NCCL) [#](#coll-2-rccl-ll-primitives-rocm-fork--differs-from-nccl)
**Provenance:** rccl @ `57e58688` · `src/device/prims_ll.h` L102–L160 (`abridged`) · license MIT (Modifications) · language HIP C++ (device) · backend ROCm · status verified-source, abridged.

RCCL is AMD's ROCm fork of NCCL; its `prims_ll.h` differs from NCCL's (`diff -q` confirms divergence). The LL protocol structure is the same family, but ROCm-specific memory ordering/synchronization details differ. Recorded so the ROCm collectives row is source-backed; `collectives.md` carries the canonical comparison.

&lt;code>  }

  &lt;span class="tok-kw">inline&lt;/span> &lt;span class="tok-kw">__device__&lt;/span> &lt;span class="tok-type">void&lt;/span> &lt;span class="tok-fn">waitSend&lt;/span>(&lt;span class="tok-type">int&lt;/span> nbytes) {
&lt;span class="tok-pre">#if&lt;/span> &lt;span class="tok-fn">defined&lt;/span>(ENABLE_NPKIT) &lt;span class="tok-op">&&&lt;/span> &lt;span class="tok-fn">defined&lt;/span>(ENABLE_NPKIT_EVENT_PRIM_LL_WAIT_SEND_ENTRY)
    &lt;span class="tok-kw">if&lt;/span> (tid &lt;span class="tok-op">==&lt;/span> &lt;span class="tok-num">0&lt;/span>) {
      NpKit&lt;span class="tok-op">::&lt;/span>&lt;span class="tok-fn">CollectGpuEvent&lt;/span>(NPKIT_EVENT_PRIM_LL_WAIT_SEND_ENTRY, nbytes, &lt;span class="tok-num">0&lt;/span>, &lt;span class="tok-fn">NPKIT_GET_GPU_TIMESTAMP&lt;/span>(),
          ncclShmem.comm.npKitEventCollectContexts &lt;span class="tok-op">+&lt;/span> npKitCtxIdx);
    }
&lt;span class="tok-pre">#endif&lt;/span>
    &lt;span class="tok-kw">if&lt;/span> (sendConnHeadPtr) {
      &lt;span class="tok-type">int&lt;/span> spins &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-num">0&lt;/span>;
      &lt;span class="tok-kw">while&lt;/span> (sendConnHeadCache &lt;span class="tok-op">+&lt;/span> NCCL_STEPS &lt;span class="tok-op"><&lt;/span> sendConnHead &lt;span class="tok-op">+&lt;/span> &lt;span class="tok-num">1&lt;/span>) {
        &lt;span class="tok-fn">__builtin_amdgcn_s_sleep&lt;/span>(&lt;span class="tok-num">1&lt;/span>);
        sendConnHeadCache &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-fn">atomicAdd&lt;/span>((&lt;span class="tok-type">unsigned&lt;/span> &lt;span class="tok-type">long&lt;/span> &lt;span class="tok-type">long&lt;/span> &lt;span class="tok-op">*&lt;/span>)sendConnHeadPtr, &lt;span class="tok-num">0&lt;/span>);
        &lt;span class="tok-kw">if&lt;/span> (&lt;span class="tok-fn">checkAbort&lt;/span>(abort, &lt;span class="tok-num">1&lt;/span>, spins)) &lt;span class="tok-kw">break&lt;/span>;
      }
      &lt;span class="tok-kw">if&lt;/span> (sendConnFifo) {
        &lt;span class="tok-type">int&lt;/span> size &lt;span class="tok-op">=&lt;/span> ((sendConnHead &lt;span class="tok-op">&&lt;/span> NCCL_LL_CLEAN_MASK) &lt;span class="tok-op">==&lt;/span> NCCL_LL_CLEAN_MASK) &lt;span class="tok-op">?&lt;/span> stepLines&lt;span class="tok-op">*&lt;/span>&lt;span class="tok-kw">sizeof&lt;/span>(&lt;span class="tok-kw">union&lt;/span> ncclLLFifoLine) &lt;span class="tok-op">:&lt;/span> nbytes;
        sendConnFifo[sendConnHead&lt;span class="tok-op">%&lt;/span>NCCL_STEPS].size &lt;span class="tok-op">=&lt;/span> size;
      }
      sendConnHead &lt;span class="tok-op">+=&lt;/span> &lt;span class="tok-num">1&lt;/span>;
    }
    &lt;span class="tok-fn">barrier&lt;/span>();
&lt;span class="tok-pre">#if&lt;/span> &lt;span class="tok-fn">defined&lt;/span>(ENABLE_NPKIT) &lt;span class="tok-op">&&&lt;/span> &lt;span class="tok-fn">defined&lt;/span>(ENABLE_NPKIT_EVENT_PRIM_LL_WAIT_SEND_EXIT)
... [abridged&lt;span class="tok-op">:&lt;/span> truncated at &lt;span class="tok-num">24&lt;/span> lines of excerpt] ...&lt;/code>&lt;/pre>
&lt;p>**Family fields:** Collective: ROCm LL fork; differs from NCCL.

**Annotations:**

- Fork of NCCL LL; file differs from NCCL (verified via diff).- ROCm memory-ordering differences (not detailed here; cross-ref collectives.md).- Not checked: divergence details.
<a id="coll-3-msccl-ring-all-reduce-device-code-all_reduceh"></a>
## COLL-3. MSCCL ring all-reduce device code (`all_reduce.h`) [#](#coll-3-msccl-ring-all-reduce-device-code-all_reduceh)
**Provenance:** msccl @ `ed4d30a8` · `src/collectives/device/all_reduce.h` L15–L100 (`runRing`, abridged) + `prims_ll.h` L9+ + `src/collectives/device/all_reduce.cu` (inventory) · license MIT + NVIDIA contributions · language CUDA C++ (device) · backend CUDA · status verified-source, abridged.

MSCCL (Microsoft Collective Communication Library) ships hand-written ring/tree all-reduce device code: `runRing` (L15) implements the ring algorithm with chunked send/recv; `runTreeUpDown`/`runTreeSplit` (L103/L183) the tree variants. The `Primitives` template (`prims_ll.h` L9) mirrors NCCL's primitive abstraction. Recorded for the CUDA collectives row; `collectives.md` carries the canonical treatment.

&lt;code>  &lt;span class="tok-kw">__device__&lt;/span> &lt;span class="tok-kw">__forceinline__&lt;/span> &lt;span class="tok-type">void&lt;/span> &lt;span class="tok-fn">runRing&lt;/span>(ncclWorkElem &lt;span class="tok-op">*&lt;/span>args) {
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> tid &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-kw">threadIdx&lt;/span>.x;
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> nthreads &lt;span class="tok-op">=&lt;/span> args&lt;span class="tok-op">->&lt;/span>header.nWarps&lt;span class="tok-op">*&lt;/span>WARP_SIZE;
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> bid &lt;span class="tok-op">=&lt;/span> args&lt;span class="tok-op">->&lt;/span>bid;
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> nChannels &lt;span class="tok-op">=&lt;/span> args&lt;span class="tok-op">->&lt;/span>nChannels;
    ncclRing &lt;span class="tok-op">*&lt;/span>ring &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-op">&&lt;/span>ncclShmem.channel.ring;
    &lt;span class="tok-type">int&lt;/span> ringIx &lt;span class="tok-op">=&lt;/span> ring&lt;span class="tok-op">->&lt;/span>index;
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">ssize_t&lt;/span> chunkSize &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-type">int&lt;/span>(Proto&lt;span class="tok-op">::&lt;/span>&lt;span class="tok-fn">calcBytePerStep&lt;/span>()&lt;span class="tok-op">/&lt;/span>&lt;span class="tok-kw">sizeof&lt;/span>(T) &lt;span class="tok-op">*&lt;/span> (Proto&lt;span class="tok-op">::&lt;/span>Id &lt;span class="tok-op">==&lt;/span> NCCL_PROTO_SIMPLE &lt;span class="tok-op">?&lt;/span> ALLREDUCE_CHUNKSTEPS &lt;span class="tok-op">:&lt;/span> &lt;span class="tok-num">1&lt;/span>));
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> nranks &lt;span class="tok-op">=&lt;/span> ncclShmem.comm.nRanks;
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">ssize_t&lt;/span> loopSize &lt;span class="tok-op">=&lt;/span> nChannels&lt;span class="tok-op">*&lt;/span>nranks&lt;span class="tok-op">*&lt;/span>chunkSize;
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">ssize_t&lt;/span> size &lt;span class="tok-op">=&lt;/span> args&lt;span class="tok-op">->&lt;/span>count;

    &lt;span class="tok-fn">NPKIT_GPU_SYNC_TIME&lt;/span>(bid, tid);

    &lt;span class="tok-type">int&lt;/span> minChunkSize;
    &lt;span class="tok-kw">if&lt;/span> (Proto&lt;span class="tok-op">::&lt;/span>Id &lt;span class="tok-op">==&lt;/span> NCCL_PROTO_LL)
      minChunkSize &lt;span class="tok-op">=&lt;/span> nthreads&lt;span class="tok-op">*&lt;/span>(Proto&lt;span class="tok-op">::&lt;/span>&lt;span class="tok-fn">calcBytePerGrain&lt;/span>()&lt;span class="tok-op">/&lt;/span>&lt;span class="tok-kw">sizeof&lt;/span>(T));
    &lt;span class="tok-kw">if&lt;/span> (Proto&lt;span class="tok-op">::&lt;/span>Id &lt;span class="tok-op">==&lt;/span> NCCL_PROTO_LL128) {
      &lt;span class="tok-com">// We should not need the final /2 but it makes performance much, much smoother. Might be a bug somewhere.&lt;/span>
      minChunkSize &lt;span class="tok-op">=&lt;/span> nthreads&lt;span class="tok-op">*&lt;/span>(Proto&lt;span class="tok-op">::&lt;/span>&lt;span class="tok-fn">calcBytePerGrain&lt;/span>()&lt;span class="tok-op">/&lt;/span>&lt;span class="tok-kw">sizeof&lt;/span>(T))&lt;span class="tok-op">/&lt;/span>&lt;span class="tok-num">2&lt;/span>;
    }
    Primitives&lt;span class="tok-op"><&lt;/span>T, RedOp, FanSymmetric&lt;span class="tok-op"><&lt;/span>&lt;span class="tok-num">1&lt;/span>&lt;span class="tok-op">>&lt;/span>, &lt;span class="tok-num">1&lt;/span>, Proto, &lt;span class="tok-num">0&lt;/span>&lt;span class="tok-op">>&lt;/span> &lt;span class="tok-fn">prims&lt;/span>
      (tid, nthreads, &lt;span class="tok-op">&&lt;/span>ring&lt;span class="tok-op">->&lt;/span>prev, &lt;span class="tok-op">&&lt;/span>ring&lt;span class="tok-op">->&lt;/span>next, args&lt;span class="tok-op">->&lt;/span>sendbuff, args&lt;span class="tok-op">->&lt;/span>recvbuff, args&lt;span class="tok-op">->&lt;/span>redOpArg);

... [abridged&lt;span class="tok-op">:&lt;/span> truncated at &lt;span class="tok-num">24&lt;/span> lines of excerpt] ...&lt;/code>&lt;/pre>
&lt;p>**Family fields:** Collective: ring/tree all-reduce; MSCCL device code.

**Annotations:**

- Ring + tree (up-down, split) all-reduce device code.- Primitives template mirrors NCCL abstraction.- Cross-ref collectives.md.
<a id="coll-4-deepep-expert-parallel-dispatchcombine-dispatchcuh--combinecuh"></a>
## COLL-4. DeepEP expert-parallel dispatch/combine (`dispatch.cuh` + `combine.cuh`) [#](#coll-4-deepep-expert-parallel-dispatchcombine-dispatchcuh--combinecuh)
**Provenance:** deep-ep @ `091d5083` · `deep_ep/include/deep_ep/impls/ep/dispatch.cuh` L17–L90 (`dispatch_impl`, abridged) + `combine.cuh` + `hybrid_dispatch.cuh`/`hybrid_combine.cuh` + `csrc/kernels/ep/*.hpp` (host launchers) + `csrc/kernels/comm/symmetric.hpp` · license MIT · language CUDA C++ · backend CUDA (NVLink/RDMA) · status verified-source, abridged.

DeepEP's expert-parallel dispatch/combine kernels: `dispatch_impl` (templated on `kIsScaleupNVLink`, thread layout with notify warps + dispatch warps, shared-memory token buffers) scatters tokens to experts; `combine.cuh` gathers/reduces results back. The hybrid variants add NVLink+RDMA hierarchical paths. This is the MoE all-to-all collective; `collectives.md` and `kernels.md` carry the canonical rows. The `csrc/kernels/ep/dispatch.hpp` host launcher sets `.cooperative = true` (L130).

&lt;code>&lt;span class="tok-kw">template&lt;/span> &lt;span class="tok-op"><&lt;/span>&lt;span class="tok-kw">bool&lt;/span> kIsScaleupNVLink,
          &lt;span class="tok-kw">bool&lt;/span> kDoCPUSync,
          &lt;span class="tok-kw">bool&lt;/span> kReuseSlotIndices,
          &lt;span class="tok-type">int&lt;/span> kNumSMs,
          &lt;span class="tok-type">int&lt;/span> kNumNotifyWarps, &lt;span class="tok-type">int&lt;/span> kNumDispatchWarps,
          &lt;span class="tok-type">int&lt;/span> kNumRanks,
          &lt;span class="tok-type">int&lt;/span> kNumHiddenBytes, &lt;span class="tok-type">int&lt;/span> kNumSFPacks,
          &lt;span class="tok-type">int&lt;/span> kNumMaxTokensPerRank,
          &lt;span class="tok-type">int&lt;/span> kNumExperts, &lt;span class="tok-type">int&lt;/span> kNumTopk, &lt;span class="tok-type">int&lt;/span> kExpertAlignment,
          &lt;span class="tok-type">int&lt;/span> kNumQPs, &lt;span class="tok-type">int64_t&lt;/span> kNumTimeoutCycles,
          &lt;span class="tok-type">int&lt;/span> kNumNotifyThreads &lt;span class="tok-op">=&lt;/span> kNumNotifyWarps &lt;span class="tok-op">*&lt;/span> &lt;span class="tok-num">32&lt;/span>,
          &lt;span class="tok-type">int&lt;/span> kNumDispatchThreads &lt;span class="tok-op">=&lt;/span> kNumDispatchWarps &lt;span class="tok-op">*&lt;/span> &lt;span class="tok-num">32&lt;/span>,
          &lt;span class="tok-type">int&lt;/span> kNumThreads &lt;span class="tok-op">=&lt;/span> kNumNotifyThreads &lt;span class="tok-op">+&lt;/span> kNumDispatchThreads,
          &lt;span class="tok-kw">typename&lt;/span> team_t &lt;span class="tok-op">=&lt;/span> std&lt;span class="tok-op">::&lt;/span>conditional_t&lt;span class="tok-op"><&lt;/span>kIsScaleupNVLink, ncclTeamTagLsa, ncclTeamTagWorld&lt;span class="tok-op">>>&lt;/span>
&lt;span class="tok-kw">__global__&lt;/span> &lt;span class="tok-type">void&lt;/span> &lt;span class="tok-kw">__launch_bounds__&lt;/span>(kNumThreads, &lt;span class="tok-num">1&lt;/span>)
&lt;span class="tok-fn">dispatch_impl&lt;/span>(
    &lt;span class="tok-type">void&lt;/span>&lt;span class="tok-op">*&lt;/span> x, sf_pack_t&lt;span class="tok-op">*&lt;/span> sf, topk_idx_t&lt;span class="tok-op">*&lt;/span> topk_idx, &lt;span class="tok-type">float&lt;/span>&lt;span class="tok-op">*&lt;/span> topk_weights,
    &lt;span class="tok-type">int&lt;/span>&lt;span class="tok-op">*&lt;/span> cumulative_local_expert_recv_stats,
    &lt;span class="tok-type">int&lt;/span>&lt;span class="tok-op">*&lt;/span> psum_num_recv_tokens_per_scaleup_rank,
    &lt;span class="tok-type">int&lt;/span>&lt;span class="tok-op">*&lt;/span> psum_num_recv_tokens_per_expert,
    &lt;span class="tok-type">int&lt;/span>&lt;span class="tok-op">*&lt;/span> num_unaligned_recv_tokens_per_expert,
    &lt;span class="tok-type">int&lt;/span>&lt;span class="tok-op">*&lt;/span> dst_buffer_slot_idx,
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> num_tokens,
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> sf_token_stride, &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> sf_hidden_stride,
... [abridged&lt;span class="tok-op">:&lt;/span> truncated at &lt;span class="tok-num">24&lt;/span> lines of excerpt] ...&lt;/code>&lt;/pre>
&lt;p>**Family fields:** Collective/EP: dispatch+combine; NVLink/RDMA; cooperative launch.

**Annotations:**

- Notify warps + dispatch warps split; smem token buffers.- Hybrid NVLink+RDMA variants.- Cooperative launch (host-side L130).- Cross-ref collectives.md / kernels.md.
<a id="coll-5-llamacpp-cuda-intra-node-all-reduce-allreducecu"></a>
## COLL-5. llama.cpp CUDA intra-node all-reduce (`allreduce.cu`) [#](#coll-5-llamacpp-cuda-intra-node-all-reduce-allreducecu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/allreduce.cu` L110–L180 (`ggml_cuda_ar_kernel`, abridged) + L211 (`ggml_cuda_ar_add_kernel`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

llama.cpp's custom intra-node all-reduce (the `GGML_CUDA_NCCL` feature switch in kernels.md gates an NCCL path; this file is the custom path). Two kernels: `ggml_cuda_ar_kernel` (reduce) and `ggml_cuda_ar_add_kernel` (add). Recorded for the CUDA collectives row; the RCCL/NCCL/oneCCL/XCCL/Gloo/MPI comparison lives in `collectives.md`.

&lt;code>&lt;span class="tok-kw">static&lt;/span> &lt;span class="tok-kw">__global__&lt;/span> &lt;span class="tok-type">void&lt;/span> &lt;span class="tok-fn">ggml_cuda_ar_kernel&lt;/span>(
        &lt;span class="tok-kw">const&lt;/span> T_dst  &lt;span class="tok-op">*&lt;/span>              sendbuf,
        T_dst        &lt;span class="tok-op">*&lt;/span>              recvbuf,
        T_wire       &lt;span class="tok-op">*&lt;/span> &lt;span class="tok-kw">__restrict__&lt;/span> host_mine,
        &lt;span class="tok-kw">const&lt;/span> T_wire &lt;span class="tok-op">*&lt;/span> &lt;span class="tok-kw">__restrict__&lt;/span> host_other,
        &lt;span class="tok-type">int&lt;/span>                         count,
        &lt;span class="tok-type">int&lt;/span> &lt;span class="tok-op">*&lt;/span>                       arrival_mine,
        &lt;span class="tok-type">int&lt;/span> &lt;span class="tok-op">*&lt;/span>                       arrival_other,
        &lt;span class="tok-type">int&lt;/span>                         token) {

    &lt;span class="tok-com">// Vector unit for the wire type, sized to the arch's widest single-instruction&lt;/span>
    &lt;span class="tok-com">// copy (16 B on Volta+).  Each phase-1 iter writes one vector to host memory;&lt;/span>
    &lt;span class="tok-com">// each phase-3 iter reads one and produces ELEMS_PER_VEC sums.&lt;/span>
    &lt;span class="tok-kw">constexpr&lt;/span> &lt;span class="tok-type">int&lt;/span> ELEMS_PER_VEC &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-fn">ggml_cuda_get_max_cpy_bytes&lt;/span>() &lt;span class="tok-op">/&lt;/span> &lt;span class="tok-kw">sizeof&lt;/span>(T_wire);
    &lt;span class="tok-kw">constexpr&lt;/span> &lt;span class="tok-type">int&lt;/span> ARRIVAL_INTS  &lt;span class="tok-op">=&lt;/span> (&lt;span class="tok-type">int&lt;/span>)(GGML_CUDA_AR_ARRIVAL_STRIDE &lt;span class="tok-op">/&lt;/span> &lt;span class="tok-kw">sizeof&lt;/span>(&lt;span class="tok-type">int&lt;/span>));

    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> tid       &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-kw">threadIdx&lt;/span>.x;
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> nt        &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-kw">blockDim&lt;/span>.x;
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> bid       &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-kw">blockIdx&lt;/span>.x;
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> gtid      &lt;span class="tok-op">=&lt;/span> bid &lt;span class="tok-op">*&lt;/span> nt &lt;span class="tok-op">+&lt;/span> tid;
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> gnt       &lt;span class="tok-op">=&lt;/span> &lt;span class="tok-kw">gridDim&lt;/span>.x &lt;span class="tok-op">*&lt;/span> nt;
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> count_vec &lt;span class="tok-op">=&lt;/span> count &lt;span class="tok-op">/&lt;/span> ELEMS_PER_VEC;
    &lt;span class="tok-kw">const&lt;/span> &lt;span class="tok-type">int&lt;/span> tail      &lt;span class="tok-op">=&lt;/span> count_vec &lt;span class="tok-op">*&lt;/span> ELEMS_PER_VEC;

... [abridged&lt;span class="tok-op">:&lt;/span> truncated at &lt;span class="tok-num">24&lt;/span> lines of excerpt] ...&lt;/code>&lt;/pre>
&lt;p>**Family fields:** Collective: intra-node all-reduce; custom + NCCL path.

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
