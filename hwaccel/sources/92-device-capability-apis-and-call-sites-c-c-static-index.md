# Device-capability APIs and call sites (C/C++, static index) [#](#device-capability-apis-and-call-sites-cc-static-index)
<div class="tablewrap">
| Repo | API | Definition (file:line) | Caller line | Caller file:line |
|---|---|---|---|---|
| llama-cpp | ggml_backend_dev_supports_op | ggml/include/ggml-backend.h:199 | [op&#93;((ggml_backend_dev_t simple_dev) { return ggml_backend_dev_supports_op(simple | ggml/src/ggml-backend-meta.cpp:163 |
| llama-cpp | ggml_backend_dev_supports_op | ggml/include/ggml-backend.h:199 | return ggml_backend_dev_supports_op(backend->device, op); | ggml/src/ggml-backend.cpp:823 |
| llama-cpp | ggml_backend_dev_supports_op | ggml/include/ggml-backend.h:199 | bool ggml_backend_dev_supports_op(ggml_backend_dev_t device, const struct ggml_t | ggml/src/ggml-backend.cpp:1042 |
| llama-cpp | ggml_backend_dev_supports_op | ggml/include/ggml-backend.h:199 | bool op_supported = ggml_backend_dev_supports_op(dev, op_tensor); | src/llama-model-loader.cpp:1156 |
| llama-cpp | ggml_backend_supports_buft | ggml/include/ggml-backend.h:114 | bool ggml_backend_supports_buft(ggml_backend_t backend, ggml_backend_buffer_type | ggml/src/ggml-backend.cpp:826 |
| llama-cpp | ggml_backend_supports_buft | ggml/include/ggml-backend.h:114 | if (ggml_backend_supports_buft(sched->backends[i], buffer->buft) && | ggml/src/ggml-backend.cpp:1327 |
| llama-cpp | ggml_backend_supports_buft | ggml/include/ggml-backend.h:114 | return buft != NULL && ggml_backend_supports_buft(sched->backends[backend_id], b | ggml/src/ggml-backend.cpp:1486 |
| llama-cpp | ggml_backend_supports_buft | ggml/include/ggml-backend.h:114 | GGML_ASSERT(ggml_backend_supports_buft(backends[b], sched->bufts[b])); | ggml/src/ggml-backend.cpp:2433 |
| llama-cpp | ggml_backend_dev_init | ggml/include/ggml-backend.h:194 | simple_backends.push_back(ggml_backend_dev_init(simple_dev, params)); | ggml/src/ggml-backend-meta.cpp:2047 |
| llama-cpp | ggml_backend_dev_init | ggml/include/ggml-backend.h:194 | return ggml_backend_dev_init(dev, params); | ggml/src/ggml-backend-reg.cpp:378 |
| llama-cpp | ggml_backend_dev_init | ggml/include/ggml-backend.h:194 | return ggml_backend_dev_init(dev, params); | ggml/src/ggml-backend-reg.cpp:386 |
| llama-cpp | ggml_backend_dev_init | ggml/include/ggml-backend.h:194 | return ggml_backend_dev_init(dev, nullptr); | ggml/src/ggml-backend-reg.cpp:396 |
| pytorch | at::cuda::getCurrentCUDAStream | aten/src/ATen/cuda/CUDAApplyUtils.cuh:377 | return at::cuda::getCurrentCUDAStream(); | aten/src/ATen/cuda/CUDABlas.cpp:164 |
| pytorch | at::cuda::getCurrentCUDAStream | aten/src/ATen/cuda/CUDAApplyUtils.cuh:377 | auto current_stream = at::cuda::getCurrentCUDAStream(); | aten/src/ATen/cuda/CUDABlas.cpp:205 |
| pytorch | at::cuda::getCurrentCUDAStream | aten/src/ATen/cuda/CUDAApplyUtils.cuh:377 | auto stream = at::cuda::getCurrentCUDAStream(); | aten/src/ATen/cuda/CUDABlas.cpp:325 |
| pytorch | at::cuda::getCurrentCUDAStream | aten/src/ATen/cuda/CUDAApplyUtils.cuh:377 | auto stream = at::cuda::getCurrentCUDAStream(); | aten/src/ATen/cuda/CUDABlas.cpp:1677 |
| pytorch | getCurrentCUDAStream | aten/src/ATen/cuda/CUDAApplyUtils.cuh:377 | return at::cuda::getCurrentCUDAStream(); | aten/src/ATen/cuda/CUDABlas.cpp:164 |
| pytorch | getCurrentCUDAStream | aten/src/ATen/cuda/CUDAApplyUtils.cuh:377 | auto current_stream = at::cuda::getCurrentCUDAStream(); | aten/src/ATen/cuda/CUDABlas.cpp:205 |
| pytorch | getCurrentCUDAStream | aten/src/ATen/cuda/CUDAApplyUtils.cuh:377 | auto stream = at::cuda::getCurrentCUDAStream(); | aten/src/ATen/cuda/CUDABlas.cpp:325 |
| pytorch | getCurrentCUDAStream | aten/src/ATen/cuda/CUDAApplyUtils.cuh:377 | auto stream = at::cuda::getCurrentCUDAStream(); | aten/src/ATen/cuda/CUDABlas.cpp:1677 |
| directml | CompileGraph | DxDispatch/src/dxdispatch/DmlDispatchable.cpp:386 | m_logger->LogInfo("Compiling op using IDMLDevice1::CompileGraph"); | DxDispatch/src/dxdispatch/DmlDispatchable.cpp:410 |
| directml | CompileGraph | DxDispatch/src/dxdispatch/DmlDispatchable.cpp:386 | THROW_IF_FAILED(m_device->DML()->CompileGraph(&dmlGraphDesc, dmlDesc.executionFl | DxDispatch/src/dxdispatch/DmlDispatchable.cpp:472 |
| directml | CompileGraph | DxDispatch/src/dxdispatch/DmlDispatchable.cpp:386 | DMLX_THROW_IF_FAILED(device1->CompileGraph(&graphDesc, flags, IID_PPV_ARGS(&comp | Libraries/DirectMLX.h:935 |
| directml | D3D12GetInterface | DxDispatch/src/dxdispatch/DxModules.cpp:77 | decltype(&D3D12GetInterface) m_d3d12SDKConfiguration = nullptr; | DxDispatch/src/dxdispatch/DxModules.h:83 |
| sycl-compiler | urDeviceGetInfo | sycl/source/backend/opencl.cpp:50 | Adapter.call<UrApiKind::urDeviceGetInfo>( | sycl/source/detail/allowlist.cpp:397 |
| sycl-compiler | urDeviceGetInfo | sycl/source/backend/opencl.cpp:50 | getAdapter().call_nocheck<UrApiKind::urDeviceGetInfo>( | sycl/source/detail/context_impl.cpp:593 |
| sycl-compiler | urDeviceGetInfo | sycl/source/backend/opencl.cpp:50 | Adapter.call<UrApiKind::urDeviceGetInfo>( | sycl/source/detail/device_image_impl.hpp:1451 |
| sycl-compiler | urDeviceGetInfo | sycl/source/backend/opencl.cpp:50 | return getAdapter().call_nocheck<UrApiKind::urDeviceGetInfo>( | sycl/source/detail/device_impl.hpp:148 |
| sycl-compiler | hipDeviceGetAttribute | unified-runtime/source/adapters/hip/device.cpp:22 | UR_CHECK_ERROR(hipDeviceGetAttribute( | unified-runtime/source/adapters/hip/device.cpp:75 |
| sycl-compiler | hipDeviceGetAttribute | unified-runtime/source/adapters/hip/device.cpp:22 | UR_CHECK_ERROR(hipDeviceGetAttribute(&MaxX, hipDeviceAttributeMaxBlockDimX, | unified-runtime/source/adapters/hip/device.cpp:89 |
| sycl-compiler | hipDeviceGetAttribute | unified-runtime/source/adapters/hip/device.cpp:22 | UR_CHECK_ERROR(hipDeviceGetAttribute(&MaxY, hipDeviceAttributeMaxBlockDimY, | unified-runtime/source/adapters/hip/device.cpp:93 |
| sycl-compiler | hipDeviceGetAttribute | unified-runtime/source/adapters/hip/device.cpp:22 | UR_CHECK_ERROR(hipDeviceGetAttribute(&MaxZ, hipDeviceAttributeMaxBlockDimZ, | unified-runtime/source/adapters/hip/device.cpp:97 |
| nccl | cudaDeviceGetAttribute | src/allocator.cc:345 | CUDACHECK(cudaDeviceGetAttribute(&memoryPoolsSupported, cudaDevAttrMemoryPoolsSu | src/init.cc:640 |
| nccl | cudaDeviceGetAttribute | src/allocator.cc:345 | CUDACHECKGOTO(cudaDeviceGetAttribute(&maxSharedMem, cudaDevAttrMaxSharedMemoryPe | src/init.cc:2245 |
| nccl | cudaDeviceGetAttribute | src/allocator.cc:345 | CUDACHECKGOTO(cudaDeviceGetAttribute(&archMajor, cudaDevAttrComputeCapabilityMaj | src/init.cc:2246 |
| nccl | cudaDeviceGetAttribute | src/allocator.cc:345 | CUDACHECKGOTO(cudaDeviceGetAttribute(&archMinor, cudaDevAttrComputeCapabilityMin | src/init.cc:2247 |
| rccl | hipDeviceGetAttribute | src/enqueue.cc:106 | CUDACHECK(hipDeviceGetAttribute(&managed, hipDeviceAttributeDirectManagedMemAcce | src/include/alloc.h:189 |
| rccl | hipDeviceGetAttribute | src/enqueue.cc:106 | CUDACHECK(hipDeviceGetAttribute(&comm->WarpSize, hipDeviceAttributeWarpSize, com | src/init.cc:816 |
| rccl | hipDeviceGetAttribute | src/enqueue.cc:106 | CUDACHECK(hipDeviceGetAttribute(&managed, hipDeviceAttributeDirectManagedMemAcce | src/init.cc:1558 |
| rccl | hipDeviceGetAttribute | src/enqueue.cc:106 | CUDACHECK(hipDeviceGetAttribute((int*)&req.curr_hdp_reg, hipDeviceAttributeHdpMe | src/transport/net.cc:337 |
| rccl | cudaDeviceGetAttribute | src/init.cc:2145 | CUDACHECKGOTO(cudaDeviceGetAttribute(&archMajor, cudaDevAttrComputeCapabilityMaj | src/init.cc:2146 |
| rccl | cudaDeviceGetAttribute | src/init.cc:2145 | CUDACHECKGOTO(cudaDeviceGetAttribute(&archMinor, cudaDevAttrComputeCapabilityMin | src/init.cc:2147 |
| rccl | cudaDeviceGetAttribute | src/init.cc:2145 | if (cudaDeviceGetAttribute(&ccMajor, cudaDevAttrComputeCapabilityMajor, cudaDev) | src/misc/utils.cc:21 |
| rccl | cudaDeviceGetAttribute | src/init.cc:2145 | if (cudaDeviceGetAttribute(&ccMinor, cudaDevAttrComputeCapabilityMinor, cudaDev) | src/misc/utils.cc:22 |
| msccl | cudaDeviceGetAttribute | src/init.cc:439 | if (cudaDeviceGetAttribute(&ccMajor, cudaDevAttrComputeCapabilityMajor, cudaDev) | src/misc/utils.cc:17 |
| msccl | cudaDeviceGetAttribute | src/init.cc:439 | if (cudaDeviceGetAttribute(&ccMinor, cudaDevAttrComputeCapabilityMinor, cudaDev) | src/misc/utils.cc:18 |
| msccl | cudaDeviceGetAttribute | src/init.cc:439 | CUDACHECK(cudaDeviceGetAttribute(&attr, cudaDevAttrGPUDirectRDMASupported, cudaD | src/net.cc:210 |</div>
