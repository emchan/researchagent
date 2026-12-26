# 7. Latency / ordering model (conceptual — no measured numbers) [#](#7-latency--ordering-model-conceptual--no-measured-numbers)
No latency or throughput numbers are presented: nothing was measured on hardware in this environment (`not measured` per the task rule). Conceptual ordering only:

- **Stream-ordered, asynchronous**: framework → library → runtime enqueue. The host returns from
`cudaLaunchKernel`/`hipModuleLaunchKernel` once the work is *enqueued*, not done.

- **Memory visibility points**: AQL packet fence scopes (`ACQUIRE_SYSTEM`/`RELEASE_AGENT`,
`palkernel.cpp:353-359`) and the release-ordered write-index (`amd_aql_queue.cpp:463-466`) establish what the device may observe; on CUDA the equivalent ordering is enforced by the binary runtime (not checked).

- **Host-synchronous points**: `cudaStreamSynchronize` / `hipStreamSynchronize` block until the
completion signal fires; the wake-up path is interrupt-driven on AMD (§4.2) and policy-defined on NVIDIA (binary).

- **Graph capture/replay** collapses per-launch host overhead by batching submission; the per-launch
doorbell/ioctl cost described above is amortized. Mechanism detail for CUDA graphs is binary-only; for HIP it is source-backed in `clr/hipamd/src/hip_graph.cpp` (not traced stage-by-stage here — `not checked` beyond entry point).
