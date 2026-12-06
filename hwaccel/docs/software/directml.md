# Findings — directml

Generated from [`findings.db`](../../findings.db) — 20 findings across 1 backend. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `dml` | 20 | `8700779fe7a0` (2026-04-27) | Harden the buffer size and strides calculation against numerical overflow (#734) |
| **all** | **20** | | |

## Findings

### 1. Use custom heaps by default for cache-coherent UMA devices (#580)

- **Commit:** `6a5919ceca099063113eed446293b3201a897ef8`
- **Author / Date:** Justin Stoecker (2024-04-30)
- **File:** `DxDispatch/src/dxdispatch/Device.h`
- **Backend:** `dml`
- **Notes:** DxDispatch now allocates DML buffers from custom L0/WRITE_COMBINE heaps by default when D3D12_FEATURE_ARCHITECTURE1 reports UMA && CacheCoherentUMA, so Upload memcpys straight into the mapped buffer and Download maps it directly instead of using staging upload/readback copies; adds --disable_custom_heaps and checks ComputeOnlyCustomHeapSupported for CORE/GENERIC feature-level adapters.

### 2. Enable fast DML resource allocation and residency management. (#160)

- **Commit:** `8baf9fd3c1cfe11f389d4b6fae61f077b5ed0da7`
- **Author / Date:** Bryan B (2021-11-12)
- **File:** `Python/src/util.h`
- **Backend:** `dml`
- **Notes:** Replaces raw CreateCommittedResource paths in the Python DML device with gpgmm::d3d12::ResourceAllocator + ResidencyManager, feeding D3D12_FEATURE_DATA_ARCHITECTURE.IsUMA and ResourceHeapTier into ALLOCATOR_DESC and wrapping every ExecuteCommandLists in a ResidencySet for fast suballocation/residency (authored by an Intel engineer).

### 3. Fix implementation of DMLCalcBufferTensorSize for buffers of size >4GB (#296)

- **Commit:** `4e48e631bb0ca60947e5e49d2c70f94df8282d01`
- **Author / Date:** Adrian Tsai (2022-09-20)
- **File:** `Libraries/DirectMLX.h`
- **Backend:** `dml`
- **Notes:** Fixes DMLCalcBufferTensorSize in DirectMLX so tensors larger than 4 GB are sized correctly: the stride-less path now seeds the product from sizes[0] instead of 1 (avoiding a wasted multiply) and the strided path casts indexOfLastElement to UINT64 before multiplying by element size, preventing 32-bit overflow on big weights/buffers.

### 4. Harden the buffer size and strides calculation against numerical overflow (#734)

- **Commit:** `8700779fe7a09ea7a007cf3d7ab4293c78e41017`
- **Author / Date:** Chai Chaoweeraprasit (2026-04-27)
- **File:** `Libraries/DirectMLX.h`
- **Backend:** `dml`
- **Notes:** Hardens DirectMLX tensor-size math with explicit UINT64 add/multiply overflow predicates in DMLCalcBufferTensorSize, throwing std::overflow_error (or abort() when exceptions are disabled) instead of silently returning a truncated/zero size; also returns 0 for dimensionCount==0 or any zero dimension.

### 5. Add int4 support to DMLX (#572)

- **Commit:** `68d3ab6cbd32de391b68767d0221842d9dd03461`
- **Author / Date:** Patrice Vignola (2024-03-29)
- **File:** `Libraries/DirectMLX.h`
- **Backend:** `dml`
- **Notes:** Adds int4/uint4 DML_TENSOR_DATA_TYPE support to DirectMLX by converting DMLCalcBufferTensorSize from elementSizeInBytes to elementSizeInBits (4-bit types gated behind DML_TARGET_VERSION >= 0x6300) and rounding sub-byte sizes up to 4-byte alignment, enabling quantized 4-bit weight tensors.

### 6. Add ConvolutionInteger & QuantizedLinearConvolution to DirectMLX.h (#283)

- **Commit:** `d1bb24b314ebda43c76cc61a7ce6621c552530eb`
- **Author / Date:** Carson Swope (2022-08-22)
- **File:** `Libraries/DirectMLX.h`
- **Backend:** `dml`
- **Notes:** Implements previously TODO DMLX operators ConvolutionInteger and QuantizedLinearConvolution (with optional input/filter zero-point tensors, strides, dilations, padding, groupCount and explicit output sizes), exposing DirectML's integer/quantized convolution metacommand-friendly operator descriptors.

### 7. Add MVN2 and Dequantize support (#591)

- **Commit:** `4d65cad0be33712d078ff00709359cca7391fd11`
- **Author / Date:** Patrice Vignola (2024-06-07)
- **File:** `Libraries/DirectMLX.h`
- **Backend:** `dml`
- **Notes:** Adds DML_OPERATOR_MEAN_VARIANCE_NORMALIZATION2 (separate UseMean/UseVariance flags, gated on DML_TARGET_VERSION >= 0x6300 with fallback to MVN1) and a full Dequantize() helper taking quantizationParameters plus DML_QUANTIZATION_TYPE to DirectMLX.

### 8. User/chrila/enable graph compile (#606)

- **Commit:** `61a1a5085aa24b857841ffd99ca4af3003ca5561`
- **Author / Date:** Christian Larson (2024-07-12)
- **File:** `DxDispatch/src/model/Model.h`
- **Backend:** `dml`
- **Notes:** Teaches DxDispatch DmlDispatchable to build a DML_GRAPH_DESC around a single operator node and call IDMLDevice1::CompileGraph instead of CompileOperator (new DmlCompileType model option), including the required difference that optional unbound tensors must be omitted from the graph rather than bound as DML_BINDING_TYPE_NONE.

### 9. Add DmlSerialized Dispatchable to DxDispatch (#601)

- **Commit:** `32e3d12955588c18c2365919f9233b6de9c7d5e2`
- **Author / Date:** Bereket Nigussie (2024-08-20)
- **File:** `DxDispatch/src/model/Model.h`
- **Backend:** `dml`
- **Notes:** Adds a DmlSerialized dispatchable to DxDispatch that deserializes a flatbuffer DML graph (DML 1.14.2 serialization helpers + flatbuffers dependency) into an IDMLCompiledOperator, letting serialized/precompiled graphs be dispatched without rebuilding operator descs in JSON.

### 10. Fix debug callback not showing output (#581)

- **Commit:** `1c3ade672811471453dccc796c8c39eaeead76ae`
- **Author / Date:** Justin Stoecker (2024-05-01)
- **File:** `DxDispatch/src/dxdispatch/Device.cpp`
- **Backend:** `dml`
- **Notes:** Fixes DxDispatch's debug-layer callback, which passed the callback context instead of the message string to fmt::format and passed nullptr as the callback context (so no output was ever logged); now passes the logger and filters D3D12_MESSAGE_ID_META_COMMAND_UNSUPPORTED_PARAMS because DML internally probes unsupported metacommands.

### 11. Add missing call to reset D3D command allocator (#86)

- **Commit:** `0cc4cf4073925d5f61c328e5e69f8bec5439b87d`
- **Author / Date:** Justin Stoecker (2021-03-17)
- **File:** `Samples/HelloDirectML/main.cpp`
- **Backend:** `dml`
- **Notes:** Fixes a D3D12 synchronization bug in the HelloDirectML sample: the command list/allocator were reset immediately after ExecuteCommandLists, before the fence signaled, which can corrupt in-flight GPU work or hang; the Reset calls now happen after WaitForSingleObjectEx on the fence.

### 12. compute queue for core/ml adapters only (#635)

- **Commit:** `1c6427aa666e39c2b76ed4ad1acf795ff05309ef`
- **Author / Date:** Justin Stoecker (2024-08-21)
- **File:** `Samples/DirectML_ESRGAN/helpers.cpp`
- **Backend:** `dml`
- **Notes:** ESRGAN DML sample now queries D3D12_FEATURE_FEATURE_LEVELS across GENERIC/CORE/11_0/12_1 and uses a COMPUTE queue only for CORE-or-lower adapters (NPU/compute-only), switching to a DIRECT queue on graphics-capable adapters that report a higher feature level.

### 13. Add deferred binding and core adapter (#515)

- **Commit:** `ac9f01c2cd69dcc5d05879c8f91b3ba11d657756`
- **Author / Date:** Christian Larson (2023-10-19)
- **File:** `DxDispatch/src/model/Model.h`
- **Backend:** `dml`
- **Notes:** Adds deferred binding plus DxCore adapter support to DxDispatch: buffers marked useDeferredBinding have their size/shape resolved only after execution (DML deferred resource allocation), and command-list type is chosen dynamically from DxCoreAdapterFeatures instead of hardcoded, with zero-size buffers skipped.

### 14. Add sample showing how to enumerate NPU devices (#552)

- **Commit:** `da3abe62d6e22084d24a291389011991af3444b8`
- **Author / Date:** Sheil Kumar (2024-03-14)
- **File:** `Samples/DirectMLNpuInference/pch.h`
- **Backend:** `dml`
- **Notes:** New DirectMLNpuInference sample enumerating NPUs via DXCore (DXCore.dll factory, DXCORE_ADAPTER_ATTRIBUTE_D3D12_CORE_COMPUTE filter excluding GRAPHICS adapters), then creates the D3D12/DML device and runs mobilenetv2-7-fp16 on it.

### 15. Add code for creating Generic ML devices to NPU starter sample (#599)

- **Commit:** `46f3e141a0937ca4d17c1af9ed19b0c210c566e1`
- **Author / Date:** Zu-shi (2024-06-25)
- **File:** `Samples/DirectMLNpuInference/main.cpp`
- **Backend:** `dml`
- **Notes:** Extends the NPU starter sample with a forceGenericMLDevice path that selects adapters supporting DXCORE_ADAPTER_ATTRIBUTE_D3D12_GENERIC_ML (the Generic ML device class used by NPUs) in addition to the existing CORE_COMPUTE/graphics filtering.

### 16. For NPU Sample, add flexibility in device creation options and fix Generic ML Device logic (#624)

- **Commit:** `94fafe580e31ad6b3a83b343205b5ddfcae08745`
- **Author / Date:** Zu-shi (2024-10-22)
- **File:** `Samples/DirectMLNpuInference/main.cpp`
- **Backend:** `dml`
- **Notes:** Reworks NPU sample device creation to enumerate via CreateAdapterList(DXCORE_ADAPTER_ATTRIBUTE_D3D12_GENERIC_ML) with required/disallowed adapter-attribute filtering, drops to D3D_FEATURE_LEVEL_1_0_GENERIC when needed, creates the device under COMPUTE if no CORE adapter exists, and was tested on Intel NPU hardware.

### 17. Support enumerating graphics adapters based on a given GPU preference (#217)

- **Commit:** `1e6b2d872331e7ed78f2ac6ddcc4338824fe8525`
- **Author / Date:** mingmingtasd (2022-04-20)
- **File:** `Python/src/device.cpp`
- **Backend:** `dml`
- **Notes:** Python DML device creation now accepts DXGI_GPU_PREFERENCE and enumerates adapters with IDXGIFactory6::EnumAdapterByGpuPreference, explicitly skipping WARP/Microsoft Basic Render Driver (vendor 0x1414, device 0x8c or SOFTWARE flag) so the requested discrete/integrated GPU is actually selected.

### 18. Dxdispatch: option to clear D3D shader caches (#441)

- **Commit:** `70b0af99726df3b3819a2b4bb4f400bc7b43b1d7`
- **Author / Date:** Justin Stoecker (2023-04-19)
- **File:** `DxDispatch/src/dxdispatch/Device.h`
- **Backend:** `dml`
- **Notes:** Adds a --clear_shader_caches option to DxDispatch that calls ID3D12Device::ShaderCacheControl(D3D12_SHADER_CACHE_CONTROL_FLAG_CLEAR) for IMPLICIT_D3D_CACHE_FOR_DRIVER, IMPLICIT_D3D_CONVERSIONS, IMPLICIT_DRIVER_MANAGED and APPLICATION_MANAGED caches, for reproducible DML shader-compilation perf measurements.

### 19. Use DML_TENSOR_DATA_TYPE_UINT8 for ONNX_TENSOR_ELEMENT_DATA_TYPE_BOOL (#651)

- **Commit:** `e6e559746b1dd68a255293ce0ab8c2a7222a1977`
- **Author / Date:** Indy Zhu (2024-10-10)
- **File:** `DxDispatch/src/dxdispatch/OnnxDispatchable.cpp`
- **Backend:** `dml`
- **Notes:** Fixes a type-mapping bug in DxDispatch's ONNX path where ONNX_TENSOR_ELEMENT_DATA_TYPE_BOOL mapped to DML_TENSOR_DATA_TYPE_UNKNOWN, producing invalid DML tensors; it now maps to DML_TENSOR_DATA_TYPE_UINT8 (1 byte) and asserts no remaining UNKNOWN mappings.

### 20. Remove single-node graph optimization (#69)

- **Commit:** `6fed953ec96cc6e67f06e7a74de3dd2711b2947c`
- **Author / Date:** Justin Stoecker (2021-01-04)
- **File:** `Libraries/DirectMLX.h`
- **Backend:** `dml`
- **Notes:** Removes the DirectMLX single-node shortcut that bypassed graph creation and called IDMLDevice::CompileOperator directly, so even one-node graphs go through IDMLDevice::CompileGraph (DML_GRAPH_DESC) enabling graph-level fusion and consistent compilation/flag behavior.

