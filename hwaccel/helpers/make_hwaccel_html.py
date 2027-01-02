#!/usr/bin/env python3
"""Thin generator: renders <subproject>/sources/*.md into index.html via pagegen."""
import os
import re
import sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(BASE))
import pagegen as pg

PAGE_CSS = r"""
:root{--bg:#f6f8fc;--fg:#17203a;--mut:#5b6a86;--line:#d6deef;--blue:#0b63d6;--green:#2d6a4f;--panel:#ffffff;--panel2:#e8eef5;--thead:#eef3f8;--ink:#17203a;--theadhover:#dde8f3;--zebra:#fbfdff;--rowhover:#fff3c4;--rowhoverline:#e0b400;--ink2:#334155;--link:#1d4ed8;--btnline:#b9c6d4;--hitbg:#eaf3fb;--focusring:#9cc2e8;--tipbg:#17203a;--tipink:#ffffff;--tipaccent:#9ecbff;--prebg:#f6f8fc;--codebg:#eef2f7;--tok-kw:#cf222e;--tok-str:#0a3069;--tok-com:#6e7781;--tok-num:#0550ae;--tok-purple:#8250df;--tok-type:#953800;--cov-cuda:#cfe2f6;--cov-non:#d9f0df;--cov-cpu:#fdf0d0;--cov-tot:#e2e8f0;--aif-bg:#fff7ed;--aif-ink:#7c2d12;--aif-line:#d97706;--aif-line2:#b45309;--aif-b:#9a3412;--soft:#1e293b;--callout-bg:#f2f8f5;--lane1:#f6f8fc;--lane2:#ffffff;--na-bg:#f8fafc;--svgline:#e3e9f0;--onaccent:#ffffff;--ev-source-ink:#2d6a4f;--ev-source-bg:#eef7f1;--ev-binary-ink:#b3261e;--ev-binary-bg:#fdeeec;--ev-closed-ink:#6d28d9;--ev-closed-bg:#f3eefd;--ev-inferred-ink:#b45309;--ev-inferred-bg:#fdf3e3;--ev-unchecked-ink:#64748b;--ev-unchecked-bg:#f1f5f9;--brand1:#0b63d6;--brand2:#2d6a4f;--headink:#ffffff;--navchip:#ffffff;}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--fg);font:14px/1.5 -apple-system,BlinkMacSystemFont,"Segoe UI",DejaVu Sans,Arial,sans-serif}
header{background:linear-gradient(120deg,var(--brand1),var(--brand2));color:var(--headink);padding:18px 24px}
header h1{margin:0;font-size:24px}header p{margin:4px 0 0;opacity:.9}
nav{display:flex;gap:6px;flex-wrap:wrap;padding:10px 24px;background:var(--panel2);border-bottom:1px solid var(--line)}
#findbar{padding:10px 24px 0;position:relative}
#find{max-width:680px;position:relative}
#sectionq{width:100%;padding:9px 12px;border:1px solid var(--line);border-radius:8px;background:var(--panel);color:var(--fg);font-size:14px}
#sectionq:focus{outline:2px solid var(--focusring);outline-offset:1px}
#sectionhits{position:absolute;left:0;right:0;top:calc(100% + 5px);z-index:50;margin:0;padding:5px;list-style:none;background:var(--panel);border:1px solid var(--line);border-radius:8px;box-shadow:0 10px 28px rgba(15,23,42,.18);max-height:360px;overflow:auto}
#sectionhits[hidden]{display:none}
#sectionhits button{display:flex;width:100%;gap:14px;align-items:baseline;justify-content:space-between;border:0;background:none;padding:7px 10px;border-radius:6px;text-align:left}
#sectionhits button:hover,#sectionhits button.on{background:var(--hitbg)}
#sectionhits .tab{flex:0 0 auto;color:var(--mut);font-size:11px;text-transform:uppercase;letter-spacing:.04em}
#sectionhits .none{padding:9px 10px;color:var(--mut);font-size:13px}
button{font:inherit;cursor:pointer;border:1px solid var(--btnline);background:var(--panel);color:var(--fg);padding:6px 12px;border-radius:6px}
button.on{background:var(--blue);border-color:var(--blue);color:var(--onaccent)}
main{padding:14px 24px 40px}.panel{display:none}.panel.on{display:block}
.controls{display:flex;gap:10px;flex-wrap:wrap;align-items:center;margin:8px 0 12px}
input,select{font:inherit;padding:6px 9px;border:1px solid var(--line);border-radius:6px;background:var(--panel);color:var(--fg)}
input#q{min-width:280px}
table{border-collapse:collapse;width:100%;background:var(--panel);font-size:13px}
th,td{border:1px solid var(--line);padding:5px 8px;text-align:left;vertical-align:top}
thead th{background:var(--thead);position:sticky;top:0;cursor:pointer;user-select:none;white-space:nowrap}
thead th:hover{background:var(--theadhover)}thead th::after{content:" ⇅";opacity:.45;font-size:10px}
tbody tr:nth-child(even){background:var(--zebra)}
tbody tr:hover{background:var(--rowhover);outline:1px solid var(--rowhoverline)}
td.notes{max-width:420px;color:var(--ink2)}td.file{font-family:ui-monospace,monospace;font-size:12px;color:var(--ink2)}
td.hash{font-family:ui-monospace,monospace;font-size:12px;color:var(--link)}td.num{color:var(--mut)}
.backend{font-weight:700}.backend[data-b]::before{content:attr(data-b);font-size:11px}
#tip{position:fixed;z-index:99;max-width:520px;background:var(--tipbg);color:var(--tipink);padding:9px 12px;border-radius:7px;
     font-size:12.5px;box-shadow:0 6px 20px #0004;pointer-events:none;display:none}
#count{color:var(--mut);margin-left:auto}
.imgbox{margin:10px 0;border:1px solid var(--line);background:var(--panel);padding:10px;border-radius:8px}
figure{margin:18px 0;text-align:center}figcaption{font-size:12px;color:var(--mut);margin-top:6px}
.figcap{display:block;text-align:center;font-size:12px;color:var(--mut);margin-top:6px}
.imgbox img{max-width:100%;height:auto;display:block;margin:auto}
.panel>h1{color:var(--blue);margin:4px 0 12px;scroll-margin-top:12px}
.perma{color:var(--mut);text-decoration:none;font-weight:400;margin-left:6px;opacity:.6}
.perma:hover,.perma:focus{color:var(--blue);opacity:1}
.doc{max-width:1200px;background:var(--panel);padding:18px 24px;border:1px solid var(--line);border-radius:8px}
.backlink{margin:0 0 12px}.backlink a{font-weight:600}
.doc h1,.doc h2,.doc h3{color:var(--blue)}.doc table{width:auto;margin:10px 0}
.doc code{background:var(--codebg);padding:1px 4px;border-radius:3px}
.doc code,.doc a{overflow-wrap:anywhere}
.doc pre code{overflow-wrap:normal}
.doc pre{background:var(--prebg);color:var(--fg);padding:12px;border:1px solid var(--line);border-radius:6px;overflow:auto;line-height:1.5}
.doc pre code{background:none;padding:0;border-radius:0;color:inherit}
.doc pre .tok-kw{color:var(--tok-kw);font-weight:600}.doc pre .tok-str{color:var(--tok-str)}
.doc pre .tok-com{color:var(--tok-com);font-style:italic}.doc pre .tok-num{color:var(--tok-num)}
.doc pre .tok-bi{color:var(--tok-purple)}.doc pre .tok-fn{color:var(--tok-purple)}.doc pre .tok-op{color:var(--tok-kw)}
.doc pre .tok-type{color:var(--tok-type)}.doc pre .tok-pre{color:var(--tok-purple);font-weight:600}
.doc pre .tok-reg{color:var(--tok-type)}
/* Unscoped fallbacks: the static tok-* spans inside code samples live in plain
   sections (no .doc wrapper); without these they render in default ink. */
.tok-op{color:var(--tok-kw)}.tok-type{color:var(--tok-type)}
.tok-pre{color:var(--tok-purple);font-weight:600}.tok-reg{color:var(--tok-type)}
.tok-bi{color:var(--tok-purple)}
.doc img,.doc svg,.panel img,.panel svg{max-width:100%;height:auto}
.tablewrap{overflow-x:auto;max-width:100%;margin:10px 0}
.tablewrap>table{margin:0}
.doc{overflow-wrap:anywhere}
.doc pre{overflow-wrap:normal}
.doc figure{max-width:100%}
#dispatch .doc{max-width:1720px}
.doc figure{margin:18px 0;text-align:center}.doc figure img{max-width:100%;height:auto;border:1px solid var(--line);border-radius:8px;background:var(--panel)}.doc figcaption{font-size:12px;color:var(--mut);margin-top:6px}
#ai-notice{pointer-events:none;position:fixed;right:16px;bottom:16px;z-index:60;max-width:320px;padding:9px 12px;border:1px solid var(--aif-line);border-left:5px solid var(--aif-line2);border-radius:8px;background:var(--aif-bg);color:var(--aif-ink);box-shadow:0 8px 24px rgba(15,23,42,.2);font-size:12px;line-height:1.4}
.doc .chainbox{border:1px solid var(--line);border-radius:8px;background:var(--panel);padding:18px 24px;margin:14px 0}
.doc .chainbox h2{color:var(--blue);margin:0 0 6px}.doc .chain-sub{color:var(--mut);font-size:13px;margin:0 0 12px}
.doc .chain-flow{display:flex;flex-direction:column;align-items:stretch}
.doc .chain-node{width:100%;min-width:0;background:var(--prebg);border:1px solid var(--line);border-radius:8px;padding:12px;margin:8px 0}
.doc .chain-flow .chain-node:last-child{margin-bottom:0}
.doc .chain-link{width:2px;height:16px;background:var(--line);margin:0 auto}
.doc .chain-name{color:var(--blue);font-weight:700;margin-bottom:4px}.doc .chain-tag{color:var(--blue);font-size:12px;margin-bottom:6px;font-weight:600}.doc .chain-det{color:var(--mut);font-size:12px;line-height:1.5}.doc .chain-tag a,.doc .chain-det a,.doc .chain-legend a{color:var(--blue)}
.doc .chain-link{width:2px;background:var(--line);min-height:18px}
.doc .chain-legend{color:var(--mut);font-size:12px;margin-top:10px}
#ai-notice b{color:var(--aif-b)}
table.cov{font-size:11px}table.cov th.vert{writing-mode:vertical-rl;height:90px;max-width:28px;padding:3px}
table.cov td{text-align:center}table.cov td.c-cuda{background:var(--cov-cuda)}table.cov td.c-non{background:var(--cov-non)}
table.cov td.c-cpu{background:var(--cov-cpu)}table.cov td.tot{background:var(--cov-tot);font-weight:700}
#svgbox svg{max-width:100%;height:auto}
.exec{max-width:1400px}.exec h1{margin:4px 0 6px;color:var(--blue)}.exec h2{color:var(--blue);margin-top:26px}
.lede{max-width:1100px;color:var(--soft);font-size:15px}
.statgrid{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:10px;margin:14px 0}
.stat{background:var(--panel);border:1px solid var(--line);border-left:4px solid var(--green);border-radius:8px;padding:10px 12px}
.stat b{display:block;font-size:24px;line-height:1.2;color:var(--blue)}
.stat span{color:var(--mut);font-size:12px}
#quickstart td,#swot td{font-size:12.5px}
#quickstart td.vn{font-weight:700;white-space:nowrap}
#swot td.vn{font-weight:700;white-space:normal}
.ev{font-weight:400;color:var(--mut);font-size:11px}
ol.steps{background:var(--panel);border:1px solid var(--line);border-radius:8px;padding:12px 14px 12px 34px;max-width:1200px}
ol.steps li{margin:7px 0}
.tblwrap{overflow:auto;max-height:72vh;border:1px solid var(--line);border-radius:8px}
#mastertbl{font-size:12px;min-width:2200px}
#mastertbl thead th{position:sticky;top:0;z-index:2}
.doc .tblwrap>table{min-width:1400px}
.hint{color:var(--mut);font-size:12px}
ul.swot{margin:0;padding-left:16px}ul.swot li{margin:2px 0}
#swot{table-layout:fixed;min-width:1000px}#swot th:nth-child(1){width:150px}
footer{padding:16px 24px;color:var(--mut);font-size:12px;border-top:1px solid var(--line)}
"""
PAGE_JS = r"""
(function(){
 var LANES=["Framework","Library","Runtime API","Submission / doorbell","Proxy / transport","Driver (KMD)","Hardware / firmware","NIC / fabric","Completion","Interrupt","Wake-up / return"];
 // stage id -> [lane, title, detail, status, src, sec]
 var S={
  fw_gemm:[0,"aten::mm / aten::addmm","TORCH_IMPL_FUNC(addmm_out_cuda) → addmm_out_cuda_impl → CUDABlas heuristic → library call","source","pytorch d2bf5f9 · aten/src/ATen/native/cuda/Blas.cpp:913,556; CUDABlas.cpp:617","1.1"],
  fw_attn:[0,"aten::scaled_dot_product_attention","select_sdp_backend → flash / mem-efficient / cuDNN / math backends","source","pytorch · sdp_utils.cpp:1378; attention.cu:908,942","1.2"],
  fw_conv:[0,"aten::convolution","ConvBackend selection: cudnn vs miopen predicate","source","pytorch · Convolution.cpp:485,1671","1.2"],
  fw_elem:[0,"ATen native elementwise kernel","direct kernel launch, no library layer (ApplyGridUtils grid helpers)","source","pytorch · aten/src/ATen/native/cuda/ApplyGridUtils.cuh","5.4"],
  lib_cublas:[1,"cuBLAS / cuBLASLt","cublasGemmEx / cublasLtMatmul after cublasLtMatmulAlgoGetHeuristic","binary","NVIDIA binary; call sites pytorch CUDABlas.cpp:1260,651,743","2"],
  lib_fmha:[1,"CUTLASS FMHA / cuDNN SDPA","run_mha_fwd template dispatch; cuDNN frontend graph for SDPA","binary","call sites pytorch flash_attn/flash_api.cpp:292; cudnn/MHA.cpp","2"],
  lib_cudnn:[1,"cuDNN frontend conv","cudnnBackendExecute; plan cache + heuristic","binary","pytorch Conv_v8.cpp:423,448","2"],
  lib_elem:[1,"none — direct ATen kernel","elementwise / norm / softmax launch hand-written ATen kernels","source","pytorch · aten/src/ATen/native/cuda/","5.4"],
  lib_hipblaslt:[1,"hipBLASLt → rocBLASLt → Tensile/CK","hipblasLtMatmul; Tensile logic tables; CK instances","source","hipBLASLt 3a609b0 hipblaslt.cpp:444; rocBLAS defce20 library/src/blas3/","2"],
  lib_ckfmha:[1,"CK FMHA / AOTriton","mha_fwd_ck (CK) or AOTriton flash (gfx90a/gfx942/gfx1100)","source","pytorch attention.cu:118-138,1785; transformers/hip/flash_attn/ck/mha_fwd_ck.hip; CK dispatcher/codegen/fmha/","2"],
  lib_miopen:[1,"MIOpen solver → CK/invoker","miopenConvolutionForward; GetSolutions; invokers","source","pytorch native/miopen/Conv_miopen.cpp:914; MIOpen 0697717 src/convolution.cpp:426","2"],
  lib_onednn:[1,"oneDNN / SYCL library path","not traced in this environment","unchecked","—","2"],
  rt_cuda:[2,"cudaLaunchKernel / cuLaunchKernel","user-mode ring: GPFIFO put token + USERD write (policy lives in the closed user-mode driver)","binary","NVIDIA libcuda.so (no source)","3.1"],
  rt_hip:[2,"hipModuleLaunchKernel → HSA AQL","ihipLaunchKernel → ihipModuleLaunchKernel → ihipLaunchKernelCommand → enqueue; AQL packet header/fence scopes; grid/workgroup sizes","source","ROCm/clr 1eb9a9b hip_module.cpp:504,415,354; palkernel.cpp:353-378","3.2"],
  rt_lz:[2,"ze_command_list_append_launch_kernel","Level Zero command-list append","source","compute-runtime 820495d level_zero/api/core/ze_cmdlist_api_entrypoints.cpp","3.3"],
  sub_nv:[3,"GPFIFO / USERD user-space ring","user-mode driver writes put token; KMD maps the page (nvidia_mmap); RM control GPFIFO_SCHEDULE 0xa06f0103 schedules the channel","binary","user-mode write binary only; KMD side open-gpu-kernel-modules f691356 nv.c:269,2649,3005; ctrla06fgpfifo.h:66; kernel_channel.c:3138","3.1"],
  sub_amd:[3,"AQL ring + doorbell store","_mm_sfence(); *(hardware_doorbell_ptr) = value; release-ordered write index; doorbell pages assigned per process","source","ROCR-Runtime ba56a24 amd_aql_queue.cpp:474,463; linux kfd_doorbell.c:31-40","3.2"],
  sub_lz:[3,"ze_command_queue_execute_command_lists","executeCommandLists → NEO submission (deeper path not checked)","source","compute-runtime ze_cmdqueue_api_entrypoints.cpp:35","3.3"],
  drv_nv:[5,"RM ioctl: nvidia_ioctl → rm_ioctl","channel/GPFIFO creation, USERD client-allocated, control-command dispatch","source","open-gpu-kernel-modules kernel-open/nvidia/nv.c:2649,3005; src/nvidia/src/kernel/gpu/fifo/kernel_channel.c:2284-2323","3.1"],
  drv_amd:[5,"AMDKFD ioctls → KFD DQM","AMDKFD_IOC_CREATE_QUEUE/UPDATE/DESTROY; kfd_ioctl_create_queue; MQD/HQD programming","source","ROCR-Runtime libhsakmt/src/queues.c:712; linux 15e8f96 amdkfd/kfd_chardev.c:381,3507; kfd_device_queue_manager_v9.c:47","3.2"],
  drv_lz:[5,"NEO / DRM kernel ioctls","not checked in this environment","unchecked","—","3.3"],
  hw_nv:[6,"host engine / GSP","GSP firmware closed; GSP-RPC message queue visible in KMD source","closed","open-gpu-kernel-modules src/nvidia/src/kernel/gpu/gsp/","4.1"],
  hw_amd:[6,"MEC firmware","consumes AQL packet rings; firmware closed — KMD only programs queue descriptors","closed","linux kfd_device_queue_manager_v9.c:47","4.1"],
  hw_lz:[6,"GPU compute engines","not checked","unchecked","—","4.1"],
  cmp_nv:[8,"device semaphore / timestamp","completion write observed by the user-mode driver; ordering inferred","inferred","—","4.2"],
  cmp_amd:[8,"HSA completion signal → dma_fence","queue completion signal; dma_fence_signal_timestamp_locked","source","linux drivers/dma-buf/dma-fence.c:353; palkernel.cpp:378","4.2"],
  cmp_lz:[8,"completion","not checked","unchecked","—","4.2"],
  int_nv:[9,"RM interrupt handling","ISR / bottom half in RM intr.c; stall + pending-engine queries","source","open-gpu-kernel-modules src/nvidia/src/kernel/gpu/intr/intr.c","4.2"],
  int_amd:[9,"amdgpu_irq_handler → KFD ISR","shared IRQ demux; event_interrupt_isr_v9 (KFD VMIDs only); pasid resolution","source","linux amdgpu/amdgpu_irq.c:235,396; amdkfd/kfd_int_process_v9.c:264,275","4.2"],
  int_lz:[9,"interrupt","not checked","unchecked","—","4.2"],
  wk_nv:[10,"cudaStreamSynchronize","user-mode wait; spin-vs-sleep policy binary only","binary","—","4.3"],
  wk_amd:[10,"eventfd / signal wait → hipStreamSynchronize","HSA signal wait; KFD event wake-up","source","ROCR-Runtime amd_aql_queue.cpp:139-147","4.3"],
  wk_lz:[10,"wait","not checked","unchecked","—","4.3"],
   fw_coll:[0,"ProcessGroupNCCL::all_reduce","c10d entry: operation stream, start/end events, waitForNcclOperation watchdog","source","pytorch d2bf5f9 · ProcessGroupNCCL.cpp:1058,1082,177","9.1"],
   lib_nccl:[1,"ncclAllReduce → ncclEnqueueCheck","ring/tree plan; LL vs Simple protocol; one plan per collective","source","nccl 351f33f · collectives.cc:206,231; enqueue.cc:554,969","9.2"],
   rt_nccl:[2,"ncclLaunchKernel (planner stream)","grid = nChannels; cuLaunchKernelEx, cluster attrs sm90+","source","nccl · enqueue/enqueue.cc:1956,1984","9.2"],
   sub_nccl:[3,"enqueue plan / grouped launch","fifo flags per protocol; groupStart batches collectives","source","pytorch NcclApi.cpp:573 (group); nccl enqueue plan","9.2"],
   prx_nccl:[4,"proxy thread progressOps","CPU proxy threads progress NET ops and poll completions","source","nccl · proxy.cc:801","9.5"],
   drv_nccl:[5,"ibv_post_send → NIC QP","proxy posts RDMA work requests to NIC queue pairs","source","nccl · transport/net_ib/p2p.cc:251","9.4"],
   hw_nccl:[6,"collective kernel (ring steps)","reduce-scatter + all-gather; inner loop not line-traced","source","nccl · enqueue.cc:1956 launch; rings.cc:29","9.4"],
   nic_nccl:[7,"NIC → switch → remote NIC","rail-local NIC (PATH_PXN); fabric internals closed","unchecked","nccl · graph.h:140-142; switch not in source","9.4"],
   cmp_nccl:[8,"stream completion event","launch-completion event joins device + proxy planes","source","nccl · enqueue.cc:1964; pytorch recordEnd :1095","9.5"],
   int_nccl:[9,"proxy CQ polling (no IRQ)","host polls NIC completions; no device interrupt on NET path","inferred","nccl · proxy.cc:801 polling model","9.5"],
   wk_nccl:[10,"WorkNCCL::wait → return","host blocks on end event; timeout revokes comm (watchdog)","source","pytorch · ProcessGroupNCCL.cpp:177,1095","9.5"],
   lib_rccl:[1,"rccl ncclAllReduce_impl","NCCL-API fork; ncclEnqueueCheck planner","source","rccl 57e5868 · collectives.cc:246; enqueue.cc:3027","9.6"],
   rt_rccl:[2,"HIP collective kernel launch","launch lines not traced here — ROCm §3.2 by analogy","inferred","rccl enqueue; HIP path §3.2","9.6"],
   prx_rccl:[4,"RCCL proxy progress","proxy pattern forked; NET plugin internals not traced","inferred","rccl · src/proxy.cc; transport.cc:15-20","9.6"],
   hw_rccl:[6,"collective kernel (XGMI ring)","XGMI edges as NVLink-type links","source","rccl · graph/topo.cc:620","9.6"],
   cmp_rccl:[8,"HIP stream event completion","by ROCm §4.2 analogy; RCCL lines not traced","inferred","§3.2/§4.2 HIP path","9.6"]
 };
 var CHAINS={
  "gemm|cuda":["fw_gemm","lib_cublas","rt_cuda","sub_nv","drv_nv","hw_nv","cmp_nv","int_nv","wk_nv"],
  "attn|cuda":["fw_attn","lib_fmha","rt_cuda","sub_nv","drv_nv","hw_nv","cmp_nv","int_nv","wk_nv"],
  "conv|cuda":["fw_conv","lib_cudnn","rt_cuda","sub_nv","drv_nv","hw_nv","cmp_nv","int_nv","wk_nv"],
  "elem|cuda":["fw_elem","lib_elem","rt_cuda","sub_nv","drv_nv","hw_nv","cmp_nv","int_nv","wk_nv"],
  "gemm|rocm":["fw_gemm","lib_hipblaslt","rt_hip","sub_amd","drv_amd","hw_amd","cmp_amd","int_amd","wk_amd"],
  "attn|rocm":["fw_attn","lib_ckfmha","rt_hip","sub_amd","drv_amd","hw_amd","cmp_amd","int_amd","wk_amd"],
  "conv|rocm":["fw_conv","lib_miopen","rt_hip","sub_amd","drv_amd","hw_amd","cmp_amd","int_amd","wk_amd"],
  "elem|rocm":["fw_elem","lib_elem","rt_hip","sub_amd","drv_amd","hw_amd","cmp_amd","int_amd","wk_amd"],
  "gemm|lz":["fw_gemm","lib_onednn","rt_lz","sub_lz","drv_lz","hw_lz","cmp_lz","int_lz","wk_lz"],
  "attn|lz":["fw_attn","lib_onednn","rt_lz","sub_lz","drv_lz","hw_lz","cmp_lz","int_lz","wk_lz"],
  "conv|lz":["fw_conv","lib_onednn","rt_lz","sub_lz","drv_lz","hw_lz","cmp_lz","int_lz","wk_lz"],
  "elem|lz":["fw_elem","lib_onednn","rt_lz","sub_lz","drv_lz","hw_lz","cmp_lz","int_lz","wk_lz"],
   "allreduce|nccl":["fw_coll","lib_nccl","rt_nccl","sub_nccl","prx_nccl","drv_nccl","hw_nccl","nic_nccl","cmp_nccl","int_nccl","wk_nccl"],
   "allreduce|rccl":["fw_coll","lib_rccl","rt_rccl","prx_rccl","hw_rccl","nic_nccl","cmp_rccl","int_nccl","wk_nccl"]
 };
 var OPS=[["gemm","GEMM / matmul"],["attn","Attention"],["conv","Convolution"],["elem","Elementwise / norm"],["allreduce","All-reduce (collective)"]];
 var BES=[["cuda","CUDA"],["rocm","ROCm"],["lz","Level Zero"],["nccl","NCCL"],["rccl","RCCL"]];
 var STY={source:["var(--ev-source-ink)","var(--ev-source-bg)","source-backed"],binary:["var(--ev-binary-ink)","var(--ev-binary-bg)","binary only"],
          closed:["var(--ev-closed-ink)","var(--ev-closed-bg)","closed firmware"],inferred:["var(--ev-inferred-ink)","var(--ev-inferred-bg)","inferred"],
          unchecked:["var(--ev-unchecked-ink)","var(--ev-unchecked-bg)","not checked"]};
 var curOp="gemm",curBe="cuda";
 var box=document.getElementById('dsw-box'),tip=document.getElementById('dsw-tip');
 function esc(s){return String(s).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;")}
 function wrap(t,n){var w=[],cur="";t.split(/\s+/).forEach(function(word){
   if((cur+" "+word).trim().length>n){if(w.length<2){w.push(cur.trim());cur=word}else{cur+=" ";return}}else cur=(cur+" "+word).trim()});
   if(cur&&w.length<3)w.push(cur);if(w.length===3&&t.split(/\s+/).length>w.join(" ").split(/\s+/).length)w[2]+="…";return w}
 function render(){
   var chain=CHAINS[curOp+"|"+curBe]||[];
   var NW=178,NH=52,RH=62,CW=NW+26,PAD=16,top=34;
   var lanesHtml='<div class="dsw-lanes" style="padding-top:20px">'+LANES.map(function(n,i){
     return '<div class="dsw-lane" style="background:'+(i%2?"var(--lane1)":"var(--lane2)")+'">'+esc(n)+'</div>';}).join('')+'</div>';
   if(!chain.length){
     var naMsg=(curBe==="nccl"||curBe==="rccl")
       ? "N/A — "+curBe.toUpperCase()+" is a collective communication library; select the All-reduce operation"
       : "N/A — no traced dispatch chain for this operation × backend";
     var pw=720,ph=top+LANES.length*RH+10;
     var psvg='<svg width="'+pw+'" height="'+ph+'" viewBox="0 0 '+pw+' '+ph+'" role="img" aria-label="N/A">'
       +'<rect x="0" y="0" width="'+pw+'" height="'+ph+'" style="fill:var(--na-bg)"/>'
       +LANES.map(function(n,i){return '<rect x="0" y="'+(top+i*RH-14)+'" width="'+pw+'" height="'+RH+'" style="fill:'+((i%2)?"var(--lane1)":"var(--na-bg)")+'"/>';}).join('')
       +'<text x="'+(pw/2)+'" y="'+(ph/2-8)+'" text-anchor="middle" font-size="26" font-weight="700" style="fill:var(--ev-unchecked-ink)">N/A</text>'
       +'<text x="'+(pw/2)+'" y="'+(ph/2+22)+'" text-anchor="middle" font-size="13" style="fill:var(--mut)">'+esc(naMsg)+'</text></svg>';
     box.innerHTML=lanesHtml+psvg;
     return;
   }
   var W=PAD+chain.length*CW+16,H=top+LANES.length*RH+10;
   var svg='<svg width="'+W+'" height="'+H+'" viewBox="0 0 '+W+' '+H+'" role="img" aria-label="Dispatch swimlane">';
   svg+='<defs><marker id="dsw-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="#334155"/></marker></defs>';
   LANES.forEach(function(name,i){var y=top+i*RH;
     svg+='<rect x="0" y="'+(y-14)+'" width="'+W+'" height="'+RH+'" style="fill:'+((i%2)?"var(--lane1)":"var(--lane2)")+'"/>';
     svg+='<line x1="0" y1="'+(y-14)+'" x2="'+W+'" y2="'+(y-14)+'" style="stroke:var(--svgline)"/>';});
   var pts=[];
   chain.forEach(function(id,i){var st=S[id];if(!st)return;
     var lane=st[0],x=PAD+i*CW,y=top+lane*RH-14+5;
     pts.push({x:x,y:y,i:i});
     var col=STY[st[3]]||STY.unchecked;
     var lines=wrap(st[1],30);
     svg+='<g class="dsw-node" data-id="'+esc(id)+'" data-sec="'+esc(st[5])+'" style="cursor:pointer">';
     svg+='<rect x="'+x+'" y="'+y+'" width="'+NW+'" height="'+NH+'" rx="8" fill="'+col[1]+'" stroke="'+col[0]+'" stroke-width="2"/>';
     lines.forEach(function(ln,j){svg+='<text x="'+(x+9)+'" y="'+(y+17+j*13)+'" font-size="11" font-weight="600" style="fill:var(--fg)">'+esc(ln)+'</text>'});
     svg+='<text x="'+(x+9)+'" y="'+(y+NH-7)+'" font-size="9.5" fill="'+col[0]+'">'+esc(st[3])+'</text>';
     svg+='</g>';});
   for(var i=0;i<pts.length-1;i++){var a=pts[i],b=pts[i+1];
     var x1=a.x+NW,y1=a.y+NH/2,x2=b.x,y2=b.y+NH/2;
     var mx=(x1+x2)/2;
     svg+='<path d="M'+x1+','+y1+' C'+mx+','+y1+' '+mx+','+y2+' '+x2+','+y2+'" fill="none" style="stroke:var(--ink2)" stroke-width="2" marker-end="url(#dsw-arrow)"/>';}
   svg+='</svg>';
   box.innerHTML=lanesHtml+svg;
   box.querySelectorAll('.dsw-node').forEach(function(g){
     var st=S[g.getAttribute('data-id')];
     g.addEventListener('mouseenter',function(){tip.innerHTML='<b>'+esc(st[1])+'</b> — <i>'+esc(st[3])+'</i><br>'+esc(st[2])+'<br><b>src:</b> '+esc(st[4]);tip.style.display='block'});
     g.addEventListener('mousemove',function(e){var x=Math.min(e.clientX+14,innerWidth-480),y=Math.min(e.clientY+16,innerHeight-120);tip.style.left=Math.max(4,x)+'px';tip.style.top=Math.max(4,y)+'px'});
     g.addEventListener('mouseleave',function(){tip.style.display='none'});
     g.addEventListener('click',function(){jumpTo(st[5])});});
 }
 function jumpTo(sec){
   var panel=document.getElementById('dispatch');if(!panel)return;
   var hs=panel.querySelectorAll('h2,h3,h4');
   for(var i=0;i<hs.length;i++){var t=hs[i].textContent.replace(/\s*#\s*$/,'').trim();
     if(t.indexOf(sec)===0){hs[i].scrollIntoView({block:'start',behavior:'smooth'});
       hs[i].style.transition='background .3s';hs[i].style.background='var(--rowhover)';
       setTimeout(function(){hs[i].style.background=''},1600);return;}}
 }
 function mkBtns(host,items,cur,fn){items.forEach(function(it){var b=document.createElement('button');
   b.type='button';b.textContent=it[1];b.dataset.k=it[0];
   b.addEventListener('click',function(){fn(it[0]);
     host.querySelectorAll('button').forEach(function(x){x.classList.toggle('on',x===b)});});
   host.appendChild(b);});}
 mkBtns(document.getElementById('dsw-op'),OPS,curOp,function(k){curOp=k;render()});
 mkBtns(document.getElementById('dsw-be'),BES,curBe,function(k){curBe=k;render()});
 document.getElementById('dsw-op').querySelector('button').classList.add('on');
 document.getElementById('dsw-be').querySelector('button').classList.add('on');
 var lg=document.getElementById('dsw-legend');
 Object.keys(STY).forEach(function(k){var s=document.createElement('span');s.className='chip';
   s.innerHTML='<span class="sw" style="border-color:'+STY[k][0]+';background:'+STY[k][1]+'"></span>'+STY[k][2];lg.appendChild(s)});
 render();
})();

</script>
<script>

(function(){
 var $=function(s,r){return (r||document).querySelector(s)}, $$=function(s,r){return Array.prototype.slice.call((r||document).querySelectorAll(s))};
 var tip=$('#tip'), body=$$('#grid tbody tr'), q=$('#q'), fp=$('#fp'), fb=$('#fb'), fa=$('#fa'), count=$('#count');
 function filters(){
   var term=(q.value||'').toLowerCase(), p=fp.value, b=fb.value, a=fa.value, n=0;
   body.forEach(function(tr){
     var ok=(!p||tr.dataset.p===p)&&(!b||tr.dataset.b===b)&&(!a||tr.dataset.a===a)&&
            (!term||tr.textContent.toLowerCase().indexOf(term)>=0);
     tr.style.display=ok?'':'none'; if(ok)n++;
   });
   count.textContent=n+' / '+body.length+' rows';
 }
 [q,fp,fb,fa].forEach(function(el){el.addEventListener('input',filters);el.addEventListener('change',filters)});
 $('#reset').addEventListener('click',function(){q.value='';fp.value='';fb.value='';fa.value='';filters()});
 var dir={};
 $$('#grid thead th').forEach(function(th){
   th.addEventListener('click',function(){
     var k=+th.dataset.k, asc=!(dir[k]===1); Object.keys(dir).forEach(function(x){delete dir[x]}); dir[k]=asc?1:-1;
     var tbody=$('#grid tbody');
     var arr=body.slice().sort(function(a,b){
       var x=a.cells[k].textContent.trim(), y=b.cells[k].textContent.trim();
       var nx=parseFloat(x),ny=parseFloat(y);
       if(k===0||k===7){return (nx-ny)*(asc?1:-1)}
       return x.localeCompare(y,undefined,{numeric:true})*(asc?1:-1);
     });
     arr.forEach(function(tr){tbody.appendChild(tr)});
   });
 });
 body.forEach(function(tr){
   tr.addEventListener('mouseenter',function(e){
     tip.textContent=tr.getAttribute('title'); tip.style.display='block'; move(e);
   });
   tr.addEventListener('mousemove',move);
   tr.addEventListener('mouseleave',function(){tip.style.display='none'});
 });
  $$('.chain-node').forEach(function(n){
    n.addEventListener('mouseenter',function(e){tip.textContent=n.getAttribute('data-chain')+': '+n.querySelector('.chain-det').textContent;tip.style.display='block';move(e);});
    n.addEventListener('mousemove',move);
    n.addEventListener('mouseleave',function(){tip.style.display='none'});
  });
 function move(e){var x=Math.min(e.clientX+14,innerWidth-540),y=Math.min(e.clientY+16,innerHeight-110);
   tip.style.left=Math.max(4,x)+'px';tip.style.top=Math.max(4,y)+'px'}
 function activate(key,sync){
   var panel=document.getElementById(key);
   var btn=$$('#tabs button').filter(function(b){return b.dataset.tab===key})[0];
   if(!panel||!btn) return false;
   $$('#tabs button').forEach(function(b){b.classList.toggle('on',b===btn)});
   $$('main .panel').forEach(function(p){p.classList.toggle('on',p===panel)});
   if(sync&&('#'+key)!==location.hash){
     try{history.replaceState(null,'','#'+key)}catch(e){location.hash=key}
   }
   return true;
 }
 $$('#tabs button').forEach(function(btn){
   btn.addEventListener('click',function(){activate(btn.dataset.tab,true)});
 });
 function reveal(key){
   if(activate(key,false)) return true;
   var el=document.getElementById(key);
   if(!el) return false;
   var panel=el.closest?el.closest('.panel'):null;
   if(panel&&panel.id&&activate(panel.id,false)){
     el.scrollIntoView();
     return true;
   }
   return false;
 }
 window.addEventListener('hashchange',function(){
   var key=decodeURIComponent(location.hash.slice(1));
   if(key) reveal(key);
 });
 if(location.hash) reveal(decodeURIComponent(location.hash.slice(1)),false);

 var sq=$('#sectionq'), hitbox=$('#sectionhits'), sectionIndex=[], activeHit=-1;
 function tabLabel(key){
   var b=$$('#tabs button').filter(function(x){return x.dataset.tab===key})[0];
   return b?b.textContent.trim():key;
 }
 function buildSectionIndex(){
   sectionIndex=$$('main h1,main h2,main h3,main h4,main h5,main h6').map(function(h){
     if(!h.id) return null;
     var p=h.closest?h.closest('.panel'):null;
     return {id:h.id,text:h.textContent.replace(/\s*#\s*$/,'').trim(),
             tab:p?p.id:'',lvl:+h.tagName.charAt(1)};
   }).filter(function(x){return x&&x.text;});
 }
 function findSections(term){
   var terms=term.toLowerCase().split(/\s+/).filter(Boolean);
   if(!terms.length) return [];
   return sectionIndex.filter(function(s){
     var hay=(s.text+' '+tabLabel(s.tab)).toLowerCase();
     return terms.every(function(t){return hay.indexOf(t)>=0});
   }).sort(function(a,b){
     return a.lvl-b.lvl||a.text.length-b.text.length||a.text.localeCompare(b.text);
   }).slice(0,40);
 }
 function paintHits(items){
   hitbox.innerHTML=''; activeHit=-1;
   if(!items.length){
     var d=document.createElement('div'); d.className='none';
     d.textContent=sq.value.trim()?'No matching sections':'Type to search all tabs';
     hitbox.appendChild(d); hitbox.hidden=false; return;
   }
   items.forEach(function(s){
     var li=document.createElement('li'), b=document.createElement('button');
     b.type='button'; b.dataset.id=s.id; b.setAttribute('role','option');
     var t=document.createElement('span'); t.textContent=s.text;
     var tag=document.createElement('span'); tag.className='tab'; tag.textContent=tabLabel(s.tab);
     b.appendChild(t); b.appendChild(tag);
     b.addEventListener('click',function(){choose(s.id)});
     li.appendChild(b); hitbox.appendChild(li);
   });
   hitbox.hidden=false;
 }
 function choose(id){
   reveal(id);
   try{history.replaceState(null,'','#'+id)}catch(e){location.hash=id}
   hitbox.hidden=true; sq.value='';
 }
 sq.addEventListener('input',function(){paintHits(findSections(sq.value))});
 sq.addEventListener('keydown',function(e){
   var btns=$$('#sectionhits button');
   if(e.key==='ArrowDown'||e.key==='ArrowUp'){
     if(!btns.length) return;
     e.preventDefault();
     activeHit=(activeHit+(e.key==='ArrowDown'?1:-1)+btns.length)%btns.length;
     btns.forEach(function(b,i){b.classList.toggle('on',i===activeHit)});
     btns[activeHit].scrollIntoView({block:'nearest'});
   }else if(e.key==='Enter'){
     if(btns.length){e.preventDefault();choose(btns[Math.max(0,activeHit)].dataset.id)}
   }else if(e.key==='Escape'){hitbox.hidden=true}
 });
 document.addEventListener('click',function(e){
   if(!$('#find').contains(e.target)) hitbox.hidden=true;
 });
 buildSectionIndex();

 $$('.iv').forEach(function(btn){
   btn.addEventListener('click',function(){
     $$('.iv').forEach(function(b){b.classList.remove('on')});btn.classList.add('on');
     ['png','svg','table','src'].forEach(function(v){$('#v'+v).style.display=(v===btn.dataset.view?'':'none')});
   });
 });
 var mt=$('#mtf'), mtb=$$('#mastertbl tbody tr');
 if(mt){
   mt.addEventListener('input',function(){
     var t=(mt.value||'').toLowerCase();
     mtb.forEach(function(tr){tr.style.display=tr.textContent.toLowerCase().indexOf(t)>=0?'':'none'});
   });
   $$('#mastertbl thead th').forEach(function(th,idx){
     th.addEventListener('click',function(){
       var asc=th.dataset.asc!=='1'; th.dataset.asc=asc?'1':'0';
       var tbody=$('#mastertbl tbody');
       mtb.slice().sort(function(a,b){
         var x=a.cells[idx].textContent.trim(), y=b.cells[idx].textContent.trim();
         return x.localeCompare(y,undefined,{numeric:true})*(asc?1:-1);
       }).forEach(function(tr){tbody.appendChild(tr)});
     });
   });
 }
 filters();
})();
"""
CHROME = r"""<div id=findbar><div id=find>
  <input id=sectionq type=search placeholder="Search all sections (e.g. softmax, SWOT, Metal)" aria-label="Search all sections" autocomplete="off">
  <ul id=sectionhits role=listbox aria-label="Matching sections" hidden></ul>
</div></div>"""
import reader_controls as rc

_HW_DARKV = {**rc.HW_BASE_DARK, **rc.HW_EXTRA_DARK}
# The page CSS keys its component surfaces on the hw-family variable names
# (--prebg/--codebg/--thead/...); family="book" palettes do not define them, so
# under dark mode they stayed light while the text went light (invisible code).
# Feed the shared hw dark set through the switcher's own attribute selectors.
DARK_VARS_CSS = (
    'html[data-theme="dark"]{' + "".join(f"{k}:{v};" for k, v in _HW_DARKV.items()) + "}"
    '@media (prefers-color-scheme:dark){html[data-theme="auto"]{'
    + "".join(f"{k}:{v};" for k, v in _HW_DARKV.items()) + "}}")

SRCS = []
TITLE = "Non-CUDA Hardware Optimization — Interactive Findings"
NAV = "HWACCEL chapters"
SUB = "Real-world acceleration: kernels, deps, call graphs, findings."
SOURCES = os.path.join(BASE, "sources")


def repair_code_blocks(text):
    """Repair migration artifacts: orphaned <code> code blocks.

    The hand->generated migration lost the opening <pre> of some code blocks:
    a line starts with <code> and the block ends with </code></pre>. Rendered
    as-is the browser collapses every newline (inline code) so multi-line
    samples read as one run-on paragraph, and pagegen's tag-depth tracking goes
    negative, swallowing the following markdown as literal text. Outside fences
    re-add the opening tag so each block is a real <pre><code>; inside a ```
    fence the fence itself supplies pre/code, so there the leftover wrapper tags
    are stripped instead (they would otherwise render as literal tag text).
    """
    out = []
    infence = False
    for line in text.splitlines():
        s = line.strip()
        if s.startswith("```"):
            infence = not infence
            out.append(line)
            continue
        if infence:
            t = line
            if t.lstrip().startswith("<code>"):
                t = t.replace("<code>", "", 1)
            t = re.sub(r"(?:</code>|</pre>|</p>)+\s*$", "", t.rstrip())
            out.append(t)
            continue
        if s.startswith("<code>") and "</code>" not in s:
            line = line.replace("<code>", "<pre><code>", 1)
        out.append(line)
    return "\n".join(out)


def main():
    files = sorted(f for f in os.listdir(SOURCES) if f.endswith(".md"))
    if not files:
        raise SystemExit(f"no sources in {SOURCES}")
    secs = []
    for fn in files:
        slug = fn.split("-", 1)[1][:-3]
        text = repair_code_blocks(open(os.path.join(SOURCES, fn), encoding="utf-8").read())
        m = re.search(r"(?m)^#\s+(.+?)\s*$", text)
        label = m.group(1) if m else slug
        # uniform sidebar numbering (directive 2026-12-31): these "N. " prefixes
        # are sub-report-local and restart several times — strip in the nav
        # label only; body headings keep their local numbers
        label = re.sub(r"^\d+\.\s+", "", label)
        body = pg.md_to_html(text)
        if fn.startswith("04-"):
            # canonical master table: give it the id the page JS filters/sorts on
            body = body.replace('<div class="tablewrap"><table>',
                                '<div class="tablewrap"><table id="mastertbl">', 1)
        secs.append((slug, label, body))
    pg.build(BASE, TITLE, NAV, SUB, secs, family="book",
             css=PAGE_CSS, scripts=PAGE_JS, extra_body=CHROME, srcs=SRCS,
             extra_css=(DARK_VARS_CSS +
                         "nav#outline a{display:block;color:var(--ink);text-decoration:none;"
                        "padding:4px 8px;border-radius:6px}"
                        "nav#outline a:hover{background:var(--panel2)}"
                        # Sidebar occlusion fix (user report 2026-12-29): the fixed
                        # outline column must only exist at the widths where main
                        # content is offset for it (margin-left below); below 900px
                        # the sidebar stays in normal flow (NARROW_MENU_CSS also
                        # forces it static there) so it can never cover main text.
                        "@media(min-width:900px){nav#outline{position:fixed;left:0;top:0;"
                        "bottom:0;width:282px;overflow-y:auto;border-right:1px solid "
                        "var(--line);background:var(--panel);padding:14px 12px 40px;"
                        "z-index:60}"
                        "main,header.book,footer.book{margin-left:296px}}"
                        # dispatch-swimlane figure: node fills are always-light
                        # pastels; in dark mode theme vars flip node/lane text
                        # light-on-light. Pin dark text on the light fills.
                        'html[data-theme="dark"] .dsw-lane{color:#0b4f8a}'
                        'html[data-theme="dark"] .dsw-node text{fill:#22304a!important}'
                        'html[data-theme="dark"] .dsw-ctl button.on{color:#0b1b2e}'))
    print(f"wrote {os.path.basename(BASE)}/index.html from {len(secs)} sources")


if __name__ == "__main__":
    main()
