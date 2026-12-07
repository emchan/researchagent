# Findings — mindspore

Generated from [`findings.db`](../../findings.db) — 17 findings across 1 backend. See also [`findings.md`](../findings.md) (all projects) and [`index.html`](../../index.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `npu` | 17 | `6c6770080556` (2024-07-26) | !72856 cross support broadcast Merge pull request !72856 from qiuzhongya/cross_broad |
| **all** | **17** | | |

## Findings

### 1. !72856 cross support broadcast Merge pull request !72856 from qiuzhongya/cross_broad

- **Commit:** `6c6770080556da122d8295e2dcec090f8cc8fbf7`
- **Author / Date:** i-robot (2024-07-26)
- **File:** `mindspore/ccsrc/frontend/expander/bprop/grad_ops/grad_math_ops.cc`
- **Backend:** `npu`
- **Notes:** !72856 cross support broadcast Merge pull request !72856 from qiuzhongya/cross_broad

### 2. refactor FindAdapter & reduce warning log

- **Commit:** `3ecc23ad148f4f75776e8fc8a27a78256aecfbb7`
- **Author / Date:** yuchaojie (2024-07-23)
- **File:** `mindspore/ccsrc/plugin/device/ascend/hal/device/kernel_select_ascend.cc`
- **Backend:** `npu`
- **Notes:** refactor FindAdapter & reduce warning log

### 3. Fix bug for allgather communicate optimize pass

- **Commit:** `f53e80e805e4b82285ffbdbae45f78a583f99331`
- **Author / Date:** liuluobin (2024-07-23)
- **File:** `mindspore/ccsrc/frontend/parallel/ops_info/flash_attention_score_info.cc`
- **Backend:** `npu`
- **Notes:** Fix bug for allgather communicate optimize pass

### 4. !72690 add flash sp & ring attention using send/recv & eod reset attention mask Merge pull request !72690 from fuhouyu/flashsp_merge_into_master

- **Commit:** `32e941b61f2cbdeaa259b81038bfc1c836b0ac41`
- **Author / Date:** i-robot (2024-07-21)
- **File:** `mindspore/ccsrc/frontend/optimizer/flash_sp.cc`
- **Backend:** `npu`
- **Notes:** !72690 add flash sp & ring attention using send/recv & eod reset attention mask Merge pull request !72690 from fuhouyu/flashsp_merge_into_master

### 5. !72631 a16w8 antiquant_add_mul_matmul_allreduce lite online pass Merge pull request !72631 from huandong1/brmastermc

- **Commit:** `0cb0b6e54ecbbd256dbb3f71ca1575b687132584`
- **Author / Date:** i-robot (2024-07-19)
- **File:** `mindspore/lite/test/config_level0/cropped_size.cfg`
- **Backend:** `npu`
- **Notes:** !72631 a16w8 antiquant_add_mul_matmul_allreduce lite online pass Merge pull request !72631 from huandong1/brmastermc

### 6. fixed 3c8603d from https://gitee.com/xiong-pan/mindspore/pulls/72443 对接reduce_sum_square算子

- **Commit:** `4c6ad964b7816631dd311ab4f8aa23d75d72a5a7`
- **Author / Date:** 熊攀 (2024-07-11)
- **File:** `mindspore/lite/tools/converter/adapter/acl/mapper/reduce_fusion_mapper.cc`
- **Backend:** `npu`
- **Notes:** fixed 3c8603d from https://gitee.com/xiong-pan/mindspore/pulls/72443 对接reduce_sum_square算子

### 7. a16w8 antiquant_add_mul_matmul_allreduce lite online pass

- **Commit:** `ff27ed90cd169f8089f99c4263513fba1594c893`
- **Author / Date:** huandong (2024-07-19)
- **File:** `mindspore/lite/test/config_level0/cropped_size.cfg`
- **Backend:** `npu`
- **Notes:** a16w8 antiquant_add_mul_matmul_allreduce lite online pass

### 8. 对接reduce_sum_square算子

- **Commit:** `3c8603d7681a8426485b2c565b879d6c54767748`
- **Author / Date:** 熊攀 (2024-07-11)
- **File:** `mindspore/lite/tools/converter/adapter/acl/mapper/reduce_fusion_mapper.cc`
- **Backend:** `npu`
- **Notes:** 对接reduce_sum_square算子

### 9. !72504 fix reducesum aclnn Merge pull request !72504 from 胡彬/br_feature_kbk

- **Commit:** `f553d963bdab803308761456346c1d43a9af07f5`
- **Author / Date:** limingqi107 (2024-07-15)
- **File:** `.jenkins/task/config/cann_version.txt`
- **Backend:** `npu`
- **Notes:** !72504 fix reducesum aclnn Merge pull request !72504 from 胡彬/br_feature_kbk

### 10. Fix insert allreduce in globalnorm

- **Commit:** `1e1d40d70270aa66e7652ffada2f02dbe69ea391`
- **Author / Date:** YijieChen (2024-07-12)
- **File:** `mindspore/ccsrc/frontend/parallel/step_parallel.cc`
- **Backend:** `npu`
- **Notes:** Fix insert allreduce in globalnorm

### 11. !72401 adjust_allreduce_reducescatter_pos_master Merge pull request !72401 from yao_yf/adjust_allreduce_reducescatter_pos_master

- **Commit:** `e6416f4bf9e66e14722d780b5931ce7fe7871239`
- **Author / Date:** i-robot (2024-07-11)
- **File:** `mindspore/ccsrc/pipeline/jit/ps/pass.cc`
- **Backend:** `npu`
- **Notes:** !72401 adjust_allreduce_reducescatter_pos_master Merge pull request !72401 from yao_yf/adjust_allreduce_reducescatter_pos_master

### 12. !71937 adjust_allreduce_reducescatter_pos_2.3q1 Merge pull request !71937 from yao_yf/adjust_allreduce_reducescatter_pos_2.3q1

- **Commit:** `ad4975fa87398fab72d387b8eb3da2ed3cecad20`
- **Author / Date:** i-robot (2024-07-09)
- **File:** `mindspore/ccsrc/frontend/parallel/node_check.cc`
- **Backend:** `npu`
- **Notes:** !71937 adjust_allreduce_reducescatter_pos_2.3q1 Merge pull request !71937 from yao_yf/adjust_allreduce_reducescatter_pos_2.3q1

### 13. !72278 reduce info log Merge pull request !72278 from yuchaojie/master4

- **Commit:** `2d977ae9db29370aea709971c1d50852cd3c61e3`
- **Author / Date:** i-robot (2024-07-03)
- **File:** `mindspore/ccsrc/backend/common/pass/add_parallel_group_id_attr.cc`
- **Backend:** `npu`
- **Notes:** !72278 reduce info log Merge pull request !72278 from yuchaojie/master4

### 14. !72177 [AutoParallel]Fix PP multi send recv bug Merge pull request !72177 from lichen/fix_pp_multi_send

- **Commit:** `c6dc518f1d056fd06719be198c2d0280ed020601`
- **Author / Date:** i-robot (2024-06-29)
- **File:** `mindspore/ccsrc/frontend/parallel/pipeline_transformer/pipeline_scheduler.cc`
- **Backend:** `npu`
- **Notes:** !72177 [AutoParallel]Fix PP multi send recv bug Merge pull request !72177 from lichen/fix_pp_multi_send

### 15. remove redudant allreduce when dp=1 and opt_shard is enabled

- **Commit:** `b5529478dd96f6bc5c1e15020940060d676dd0dd`
- **Author / Date:** gengdongjie (2024-06-28)
- **File:** `mindspore/python/mindspore/ops/_grad_experimental/grad_comm_ops.py`
- **Backend:** `npu`
- **Notes:** remove redudant allreduce when dp=1 and opt_shard is enabled

### 16. !72136 Scatter inplace 问题fix Merge pull request !72136 from bantao/scatter

- **Commit:** `fb14af53c69c657e03179036135d8b9d080acdf1`
- **Author / Date:** i-robot (2024-06-28)
- **File:** `mindspore/ccsrc/plugin/device/ascend/kernel/opapi/aclnn/scatter_aclnn_kernel.cc`
- **Backend:** `npu`
- **Notes:** !72136 Scatter inplace 问题fix Merge pull request !72136 from bantao/scatter

### 17. !72007 ReduceMean/ReduceProd/ReduceSum support float16 on cpu Merge pull request !72007 from wang_ziqi/br_reduce_support_fp16

- **Commit:** `48f7dca3d3f610b928c39e16c81aeea0bd99c56a`
- **Author / Date:** i-robot (2024-06-27)
- **File:** `mindspore/ccsrc/plugin/device/cpu/kernel/reduce_cpu_kernel.cc`
- **Backend:** `npu`
- **Notes:** !72007 ReduceMean/ReduceProd/ReduceSum support float16 on cpu Merge pull request !72007 from wang_ziqi/br_reduce_support_fp16

