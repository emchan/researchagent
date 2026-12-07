# Findings — ascend-pytorch

Generated from [`findings.db`](../../findings.db) — 17 findings across 1 backend. See also [`findings.md`](../findings.md) (all projects) and [`index.html`](../../index.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `hccl` | 17 | `4e0f0de25b51` (2026-12-07) | fix(distributed): use UDI_MAX_LENGTH to truncate hcclUdi in P2P comm config |
| **all** | **17** | | |

## Findings

### 1. fix(distributed): use UDI_MAX_LENGTH to truncate hcclUdi in P2P comm config

- **Commit:** `4e0f0de25b51cf67a29feeb80d18918a7088440b`
- **Author / Date:** Tamaru_DFM (2026-12-07)
- **File:** `torch_npu/csrc/distributed/ProcessGroupHCCL.cpp`
- **Backend:** `hccl`
- **Notes:** fix(distributed): use UDI_MAX_LENGTH to truncate hcclUdi in P2P comm config

### 2. fix(fxrt): preserve view geometry and as_strided storage semantics

- **Commit:** `e7a361bfccf82638f815f6a7d7787d2f090ac1ba`
- **Author / Date:** downsivan (2026-12-04)
- **File:** `fxrt/fxrt/gert_backend/include/exe_graph/graph_builder_utils.h`
- **Backend:** `hccl`
- **Notes:** fix(fxrt): preserve view geometry and as_strided storage semantics

### 3. fix(inductor): partition Ascend950 FA v3 dropout ops out of ACLGraph

- **Commit:** `5615458db7a0284917a933514d4c1620b8fdb20d`
- **Author / Date:** rmch (2026-12-04)
- **File:** `test/_inductor/test_fav3_partition_pass.py`
- **Backend:** `hccl`
- **Notes:** fix(inductor): partition Ascend950 FA v3 dropout ops out of ACLGraph

### 4. fix(distributed): test_gather_coalesced.py和test_scatter_coalesced.py 部分case断言范围收窄

- **Commit:** `e4e192c8efcb14b6e4fc485de0e1d274eff4638e`
- **Author / Date:** ccyyccyyccyycc (2026-12-03)
- **File:** `test/distributed/test_gather_coalesced.py`
- **Backend:** `hccl`
- **Notes:** fix(distributed): test_gather_coalesced.py和test_scatter_coalesced.py 部分case断言范围收窄

### 5. feat(inductor): fix view/pool/copy/constant dump gaps and false FAILs

- **Commit:** `c7a596535611c4a23ed92ddef60b7b2681e534a0`
- **Author / Date:** lv-kaimeng (2026-12-03)
- **File:** `torch_npu/_inductor/codegen/ir_fx.py`
- **Backend:** `hccl`
- **Notes:** feat(inductor): fix view/pool/copy/constant dump gaps and false FAILs

### 6. fix(test): adapt hcclDeterministic UT to A5 log format

- **Commit:** `1f594ad7b649e22229c502365c6a66e935a3e505`
- **Author / Date:** Tamaru_DFM (2026-12-03)
- **File:** `test/distributed/test_hccl_deterministic.py`
- **Backend:** `hccl`
- **Notes:** fix(test): adapt hcclDeterministic UT to A5 log format

### 7. npushmem symmetric memory增加对应文档

- **Commit:** `0198c30dd1d65b6170f45842f303da447ac2b24b`
- **Author / Date:** nicholas_yhr (2026-12-02)
- **File:** `docs/zh/api/environment_variable/memory_management/NPU_SHMEM_SYMMETRIC_SIZE.md`
- **Backend:** `hccl`
- **Notes:** npushmem symmetric memory增加对应文档

### 8. test: add torch.distributed.distributed_c10d.BackendConfig validation cases

- **Commit:** `8de147e5c5f39d7e916de6877f3267bcd78b9043`
- **Author / Date:** gcw_3Gq9cIaX (2026-12-02)
- **File:** `test/distributed/test_c10d_backend_config.py`
- **Backend:** `hccl`
- **Notes:** test: add torch.distributed.distributed_c10d.BackendConfig validation cases

### 9. fix(inductor): preserve Ascend950 LayerNorm and fix BF16 extrema

- **Commit:** `2b8480de0f028e8f7486bae98c33de9b6b86e565`
- **Author / Date:** SorryNaCN (2026-12-01)
- **File:** `test/_inductor/dvm/test_dvm_lowering.py`
- **Backend:** `hccl`
- **Notes:** fix(inductor): preserve Ascend950 LayerNorm and fix BF16 extrema

### 10. 【API看护补齐】test:补齐 backends cuda功能用例

- **Commit:** `c476fd566cd70b16c430f8f20e549510c2821a29`
- **Author / Date:** chanten (2026-11-30)
- **File:** `test/api_supplement/torch/backends/cuda/allow_fp16_bf16_reduction_math_sdp/test_torch_backends_cuda_allow_fp16_bf16_reduction_math_sdp.py`
- **Backend:** `hccl`
- **Notes:** 【API看护补齐】test:补齐 backends cuda功能用例

### 11. fix(distributed): update HCCL Flight Recorder fault injection coverage

- **Commit:** `fb93cb4c00c9edd218280d11bb64187163ce6dcc`
- **Author / Date:** ccyyccyyccyycc (2026-11-28)
- **File:** `test/distributed/flight_recorder/fr_fault_injection.cpp`
- **Backend:** `hccl`
- **Notes:** fix(distributed): update HCCL Flight Recorder fault injection coverage

### 12. refactor(distributed): simplify HCCL diagnostic logging

- **Commit:** `0b17d3827485c0e75a581e59ee7e52c280e248e1`
- **Author / Date:** limuan (2026-11-28)
- **File:** `torch_npu/csrc/distributed/ProcessGroupHCCL.cpp`
- **Backend:** `hccl`
- **Notes:** refactor(distributed): simplify HCCL diagnostic logging

### 13. 【API看护补齐】【分布式多卡】test: 补充 PyTorch 2.15 DDP 手动反向收尾接口功能测试

- **Commit:** `f474e1e8c7eb318ad7d1b773b361c625cd32dc83`
- **Author / Date:** ken0yuan (2026-11-28)
- **File:** `test/api_supplement/torch/nn/parallel/DistributedDataParallel/finalize_backward/test_torch_nn_parallel_DistributedDataParallel_finalize_backward.py`
- **Backend:** `hccl`
- **Notes:** 【API看护补齐】【分布式多卡】test: 补充 PyTorch 2.15 DDP 手动反向收尾接口功能测试

### 14. test: 【API看护补齐】补齐分布式对称内存算子用例

- **Commit:** `4e0462bcc27d79d77f501fe0a042f4001155fc13`
- **Author / Date:** momocloud (2026-11-28)
- **File:** `test/api_supplement/torch/ops/symm_mem/all_to_all_vdev/test_torch_ops_symm_mem_all_to_all_vdev.py`
- **Backend:** `hccl`
- **Notes:** test: 【API看护补齐】补齐分布式对称内存算子用例

### 15. test: 【API看护补齐】补齐分布式进程组与集合通信 API 用例

- **Commit:** `81a19c00e0804995002d7fa83caa408143a2f011`
- **Author / Date:** momocloud (2026-11-28)
- **File:** `test/api_supplement/distributed_test_support.py`
- **Backend:** `hccl`
- **Notes:** test: 【API看护补齐】补齐分布式进程组与集合通信 API 用例

### 16. Revert "fix(distributed): startCoalescing 使用实际本地设备选择 HCCL 通信设备"

- **Commit:** `79dbd013700b7a0ce1ef25198753758983917526`
- **Author / Date:** chansinging (2026-11-27)
- **File:** `test/distributed/test_hccl_coalescing_device.py`
- **Backend:** `hccl`
- **Notes:** Revert "fix(distributed): startCoalescing 使用实际本地设备选择 HCCL 通信设备"

### 17. feat(distributed): add fused_isend_irecv (master)

- **Commit:** `0b5244cf5f1e43057526ae7dafd437937f32850c`
- **Author / Date:** limuan (2026-11-27)
- **File:** `test/distributed/test_npu_fused_isend_irecv.py`
- **Backend:** `hccl`
- **Notes:** feat(distributed): add fused_isend_irecv (master)

