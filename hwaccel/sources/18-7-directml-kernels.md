# 7. DirectML kernels [#](#7-directml-kernels)
- `directml/Libraries/DirectMLX.h` — header-only C++ operator DSL (kernels as DML operators).- `directml/DxDispatch/` — device/queue/buffer abstraction (custom cache-coherent UMA heaps,
heap-selection work; findings `6a5919cec`, `8baf9fd3c`, `1c6427aa6`, `ac9f01c2c`).

- `directml/Python/` — Python bindings, vendored `gpgmm` allocator and `pybind11`.- `directml/Samples/` — operator/shader-level samples: `HelloDirectML`, `DirectML_ESRGAN`,
`DirectMLSuperResolution`, `DirectMLNpuInference`, `yolov4` (NPU / Generic-ML paths).

- `directml/PyTorch/`, `directml/TensorFlow/` — DirectML-backed torch (`torch_directml`) and TF
integration (operator kernels executed on D3D12 compute).

- Actual operator kernels (conv, matmul, normalization, quantized ops) are emitted by the
closed-source `DirectML.dll` compiler as DML graphs/metacommands; recorded work: `IDMLDevice1::CompileGraph` (`61a1a5085`), serialized graph flatbuffer (`32e3d1295`), `ConvolutionInteger`/`QuantizedLinearConvolution` (`d1bb24b31`), MVN2+Dequantize (`4d65cad0b`), int4 (`68d3ab6cb`), metacommand probe filtering (`1c3ade672`).

<hr>
