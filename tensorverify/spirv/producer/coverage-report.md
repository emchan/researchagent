# ggml flash-attention SPIR-V coverage vs TensorLean `Op`

Produced by `coverage.py`.

| module | SPIR-V | bound | instructions | modelled | decl | gap |
|---|---|---|---|---|---|---|
| fa_scalar_fp32.spv | 1.5 | 3820 | 5686 | 4376 | 1032 | 278 |
| fa_scalar_f16.spv | 1.5 | 3844 | 5714 | 4395 | 1035 | 284 |
| fa_dot2_f16.spv | 1.5 | 3826 | 5699 | 4379 | 1038 | 282 |
| fa_mmq_int8.spv | 1.5 | 4545 | 6604 | 5076 | 1164 | 364 |
| fa_cm2_f16.spv | 1.6 | 2292 | 3470 | 2199 | 993 | 278 |

## Union: opcodes by class

### Modelled (Op constructor exists)

| opcode | total | note |
|---|---|---|
| OpLoad | 5303 | load |
| OpLabel | 2412 | label |
| OpStore | 2051 | store |
| OpBranch | 1503 | branch |
| OpAccessChain | 1462 | accessChain |
| OpVariable | 1426 | variable |
| OpIAdd | 1235 | ibin.add |
| OpIMul | 727 | ibin.mul |
| OpBranchConditional | 631 | branchConditional |
| OpSelectionMerge | 410 | selectionMerge |
| OpTypePointer | 326 | typePointer |
| OpULessThan | 324 | icmp.ult |
| OpUDiv | 311 | ibin.udiv |
| OpConstant | 299 | constantInt/constantFloat |
| OpShiftRightLogical | 294 | ibin.shr (subset: one shr convention) |
| OpLoopMerge | 246 | loopMerge |
| OpBitcast | 142 | bitcast |
| OpCompositeConstruct | 133 | compositeConstruct |
| OpUMod | 109 | ibin.umod |
| OpUConvert | 105 | uconvert |
| OpControlBarrier | 100 | controlBarrier |
| OpTypeArray | 99 | typeArray |
| OpFAdd | 99 | fbin.add |
| OpExtInst | 89 | extInst (27/21) / fclamp (43) |
| OpUGreaterThan | 60 | icmp.ugt |
| OpIEqual | 48 | icmp.eq |
| OpTypeVector | 47 | typeVector |
| OpFMul | 45 | fbin.mul |
| OpFSub | 44 | fbin.sub |
| OpCompositeExtract | 40 | compositeExtract |
| OpINotEqual | 39 | icmp.ne |
| OpLogicalNot | 32 | logicalNot |
| OpUGreaterThanEqual | 31 | icmp.uge |
| OpTypeInt | 26 | typeInt |
| OpISub | 25 | ibin.sub |
| OpReturn | 21 | return |
| OpShiftLeftLogical | 21 | shl |
| OpLogicalAnd | 20 | logicalAnd |
| OpSConvert | 17 | sconvert |
| OpShiftRightArithmetic | 12 | ibin.shr (subset: one shr convention) |
| OpTypeFloat | 10 | typeFloat |
| OpSelect | 10 | select |
| OpLogicalOr | 9 | logicalOr |
| OpULessThanEqual | 8 | icmp.ule |
| OpFDiv | 7 | fbin.div |
| OpTypeVoid | 5 | typeVoid |
| OpTypeBool | 5 | typeBool |
| OpGroupNonUniformAll | 4 | groupAll |
| OpSLessThan | 2 | icmp.slt |
| OpSDot | 1 | sdot |

### Declarative / structural (decoder skip)

| opcode | total | note |
|---|---|---|
| OpName | 2055 | - |
| OpDecorate | 793 | - |
| OpMemberDecorate | 504 | - |
| OpSpecConstantOp | 466 | - |
| OpMemberName | 394 | - |
| OpFunctionParameter | 238 | - |
| OpTypeStruct | 173 | - |
| OpTypeRuntimeArray | 116 | - |
| OpSpecConstant | 86 | - |
| OpFunction | 83 | - |
| OpFunctionEnd | 83 | - |
| OpSourceExtension | 71 | - |
| OpTypeFunction | 68 | - |
| OpCapability | 48 | - |
| OpConstantComposite | 20 | - |
| OpTypeForwardPointer | 12 | - |
| OpTypeCooperativeMatrixKHR | 10 | - |
| OpExtension | 6 | - |
| OpExtInstImport | 5 | - |
| OpMemoryModel | 5 | - |
| OpEntryPoint | 5 | - |
| OpSource | 5 | - |
| OpSpecConstantComposite | 5 | - |
| OpExecutionMode | 4 | - |
| OpTypeTensorLayoutNV | 3 | - |
| OpTypeTensorViewNV | 2 | - |
| OpExecutionModeId | 1 | - |
| OpConstantFalse | 1 | - |

### GAPS (semantic, no Op constructor)

| opcode | total | note |
|---|---|---|
| OpBitwiseAnd | 380 |  |
| OpReturnValue | 218 |  |
| OpConvertUToF | 206 |  |
| OpFunctionCall | 166 |  |
| OpFConvert | 112 |  |
| OpVectorTimesScalar | 81 |  |
| OpPhi | 62 |  |
| OpConvertSToF | 40 |  |
| OpSwitch | 25 |  |
| OpBitwiseOr | 22 |  |
| OpGroupNonUniformShuffleXor | 20 |  |
| OpVectorShuffle | 20 |  |
| OpUnreachable | 14 |  |
| OpCooperativeMatrixPerElementOpEXT | 14 |  |
| OpBitwiseXor | 12 |  |
| OpFOrdGreaterThan | 10 |  |
| OpFOrdLessThanEqual | 10 |  |
| OpFOrdEqual | 9 |  |
| OpTensorLayoutSliceNV | 8 |  |
| OpCooperativeMatrixLoadTensorNV | 7 |  |
| OpCreateTensorLayoutNV | 6 |  |
| OpTensorLayoutSetDimensionNV | 6 |  |
| OpCooperativeMatrixReduceEXT | 6 |  |
| OpTensorLayoutSetStrideNV | 5 |  |
| OpAll | 4 |  |
| OpCooperativeMatrixMulAddKHR | 3 |  |
| OpCooperativeMatrixLengthKHR | 3 |  |
| OpFDot2MixAcc32VALVE | 2 |  |
| OpCreateTensorViewNV | 2 |  |
| OpTensorLayoutSetBlockSizeNV | 2 |  |
| OpFNegate | 2 |  |
| OpVectorExtractDynamic | 2 |  |
| OpGroupNonUniformFMax | 1 |  |
| OpFUnordNotEqual | 1 |  |
| OpConvertFToS | 1 |  |
| OpGroupNonUniformFAdd | 1 |  |
| OpMatrixTimesScalar | 1 |  |
| OpTensorLayoutSetClampValueNV | 1 |  |
| OpCooperativeMatrixStoreTensorNV | 1 |  |

## Operand-level detail

- `OpExtInst`: `Exp` ×23, `FAbs` ×1, `FClamp` ×3, `FMax` ×38, `Fma` ×8, `Pow` ×5, `Round` ×1, `Tanh` ×5, `UMin` ×5

## Capabilities / extensions demanded

- capabilities: `CooperativeMatrixBlockLoadsNV`, `CooperativeMatrixConversionsNV`, `CooperativeMatrixDecodeVectorNV`, `CooperativeMatrixKHR`, `CooperativeMatrixPerElementOperationsEXT`, `CooperativeMatrixReductionsEXT`, `CooperativeMatrixTensorAddressingNV`, `DotProduct`, `DotProductFloat16AccFloat32VALVE`, `DotProductInput4x8BitPacked`, `Float16`, `GroupNonUniform`, `GroupNonUniformClustered`, `GroupNonUniformShuffle`, `GroupNonUniformVote`, `Int16`, `Int8`, `PhysicalStorageBufferAddresses`, `Shader`, `StorageBuffer16BitAccess`, `StorageBuffer8BitAccess`, `TensorAddressingNV`, `VulkanMemoryModel`
- extensions: `SPV_KHR_cooperative_matrix`, `SPV_KHR_integer_dot_product`, `SPV_NV_cooperative_matrix2`, `SPV_NV_cooperative_matrix_decode_vector`, `SPV_NV_tensor_addressing`, `SPV_VALVE_mixed_float_dot_product`

## Capabilities / extensions demanded (per module)

- **fa_scalar_fp32.spv**: caps `GroupNonUniform`, `GroupNonUniformShuffle`, `GroupNonUniformVote`, `Int8`, `Shader`, `StorageBuffer16BitAccess`
- **fa_scalar_f16.spv**: caps `Float16`, `GroupNonUniform`, `GroupNonUniformShuffle`, `GroupNonUniformVote`, `Int8`, `Shader`, `StorageBuffer16BitAccess`
- **fa_dot2_f16.spv**: caps `DotProductFloat16AccFloat32VALVE`, `Float16`, `GroupNonUniform`, `GroupNonUniformShuffle`, `GroupNonUniformVote`, `Int8`, `Shader`, `StorageBuffer16BitAccess`; ext `SPV_VALVE_mixed_float_dot_product`
- **fa_mmq_int8.spv**: caps `DotProduct`, `DotProductInput4x8BitPacked`, `Float16`, `GroupNonUniform`, `GroupNonUniformClustered`, `GroupNonUniformShuffle`, `GroupNonUniformVote`, `Int16`, `Int8`, `Shader`, `StorageBuffer16BitAccess`; ext `SPV_KHR_integer_dot_product`
- **fa_cm2_f16.spv**: caps `CooperativeMatrixBlockLoadsNV`, `CooperativeMatrixConversionsNV`, `CooperativeMatrixDecodeVectorNV`, `CooperativeMatrixKHR`, `CooperativeMatrixPerElementOperationsEXT`, `CooperativeMatrixReductionsEXT`, `CooperativeMatrixTensorAddressingNV`, `Float16`, `Int16`, `Int8`, `PhysicalStorageBufferAddresses`, `Shader`, `StorageBuffer16BitAccess`, `StorageBuffer8BitAccess`, `TensorAddressingNV`, `VulkanMemoryModel`; ext `SPV_KHR_cooperative_matrix`, `SPV_NV_cooperative_matrix2`, `SPV_NV_cooperative_matrix_decode_vector`, `SPV_NV_tensor_addressing`

## Gap detail per module

- **fa_scalar_fp32.spv**: `OpBitwiseAnd` ×75, `OpConvertUToF` ×49, `OpFunctionCall` ×35, `OpReturnValue` ×31, `OpVectorTimesScalar` ×20, `OpFConvert` ×20, `OpPhi` ×14, `OpConvertSToF` ×9, `OpGroupNonUniformShuffleXor` ×5, `OpVectorShuffle` ×4, `OpBitwiseXor` ×3, `OpSwitch` ×3, `OpFOrdEqual` ×2, `OpFOrdGreaterThan` ×2, `OpFOrdLessThanEqual` ×2, `OpBitwiseOr` ×2, `OpAll` ×1, `OpUnreachable` ×1
- **fa_scalar_f16.spv**: `OpBitwiseAnd` ×75, `OpConvertUToF` ×49, `OpFunctionCall` ×35, `OpReturnValue` ×31, `OpFConvert` ×26, `OpVectorTimesScalar` ×20, `OpPhi` ×14, `OpConvertSToF` ×9, `OpGroupNonUniformShuffleXor` ×5, `OpVectorShuffle` ×4, `OpBitwiseXor` ×3, `OpSwitch` ×3, `OpFOrdEqual` ×2, `OpFOrdGreaterThan` ×2, `OpFOrdLessThanEqual` ×2, `OpBitwiseOr` ×2, `OpAll` ×1, `OpUnreachable` ×1
- **fa_dot2_f16.spv**: `OpBitwiseAnd` ×75, `OpConvertUToF` ×49, `OpFunctionCall` ×35, `OpReturnValue` ×31, `OpVectorTimesScalar` ×20, `OpFConvert` ×18, `OpPhi` ×14, `OpConvertSToF` ×9, `OpVectorShuffle` ×8, `OpGroupNonUniformShuffleXor` ×5, `OpBitwiseXor` ×3, `OpSwitch` ×3, `OpFOrdEqual` ×2, `OpFOrdGreaterThan` ×2, `OpFOrdLessThanEqual` ×2, `OpFDot2MixAcc32VALVE` ×2, `OpBitwiseOr` ×2, `OpAll` ×1, `OpUnreachable` ×1
- **fa_mmq_int8.spv**: `OpBitwiseAnd` ×109, `OpReturnValue` ×57, `OpConvertUToF` ×49, `OpFunctionCall` ×32, `OpFConvert` ×24, `OpVectorTimesScalar` ×21, `OpPhi` ×13, `OpSwitch` ×11, `OpConvertSToF` ×10, `OpBitwiseOr` ×9, `OpUnreachable` ×6, `OpGroupNonUniformShuffleXor` ×5, `OpVectorShuffle` ×4, `OpBitwiseXor` ×3, `OpFOrdEqual` ×2, `OpFOrdGreaterThan` ×2, `OpFOrdLessThanEqual` ×2, `OpAll` ×1, `OpGroupNonUniformFMax` ×1, `OpFUnordNotEqual` ×1, `OpConvertFToS` ×1, `OpGroupNonUniformFAdd` ×1
- **fa_cm2_f16.spv**: `OpReturnValue` ×68, `OpBitwiseAnd` ×46, `OpFunctionCall` ×29, `OpFConvert` ×24, `OpCooperativeMatrixPerElementOpEXT` ×14, `OpConvertUToF` ×10, `OpTensorLayoutSliceNV` ×8, `OpCooperativeMatrixLoadTensorNV` ×7, `OpPhi` ×7, `OpBitwiseOr` ×7, `OpCreateTensorLayoutNV` ×6, `OpTensorLayoutSetDimensionNV` ×6, `OpCooperativeMatrixReduceEXT` ×6, `OpTensorLayoutSetStrideNV` ×5, `OpSwitch` ×5, `OpUnreachable` ×5, `OpCooperativeMatrixMulAddKHR` ×3, `OpCooperativeMatrixLengthKHR` ×3, `OpConvertSToF` ×3, `OpCreateTensorViewNV` ×2, `OpTensorLayoutSetBlockSizeNV` ×2, `OpFOrdGreaterThan` ×2, `OpFOrdLessThanEqual` ×2, `OpFNegate` ×2, `OpVectorExtractDynamic` ×2, `OpMatrixTimesScalar` ×1, `OpTensorLayoutSetClampValueNV` ×1, `OpFOrdEqual` ×1, `OpCooperativeMatrixStoreTensorNV` ×1
