#!/usr/bin/env bash
# Reproduce the ggml flash-attention SPIR-V artifacts and the coverage report.
#
# Pipeline (mirrors ggml's vulkan-shaders-gen `string_to_spv` recipe):
#   pinned glslang -> pinned ggml shader sources -> 5 FA variants -> coverage.py
#
# Deviations from ggml's own build (recorded, coverage-neutral):
#   * glslangValidator stands in for glslc (shaderc): same Glslang front-end;
#     glslc only adds driver conveniences (implicit include support, spirv-opt).
#   * no `-O` (spirv-opt is not shipped in the glslang release): instruction
#     COUNTS are pre-optimization, the OPCODE SET is unaffected.
#   * `#extension GL_GOOGLE_include_directive : require` is injected after
#     `#version` (glslc enables #include implicitly; glslang requires the
#     extension declared). Preprocessor-only: no effect on the SPIR-V.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE"

GGML_PIN=9be313313c8ecb9488911bd64550190e3ed80f38     # ggml flash_attn sources
SPIRV_HEADERS_PIN=ce4f29cd5a7b                        # grammar JSONs
GLSLANG_VER=16.7.0
RAW=https://raw.githubusercontent.com

# --- 1. pinned glslang toolchain ------------------------------------------
if [ ! -x toolchain/bin/glslangValidator ]; then
  mkdir -p toolchain
  curl -fsSL -o toolchain/glslang.tar.gz \
    "https://github.com/KhronosGroup/glslang/releases/download/$GLSLANG_VER/glslang-$GLSLANG_VER-linux-x86_64-release.tar.gz"
  tar xzf toolchain/glslang.tar.gz -C toolchain
  rm -f toolchain/glslang.tar.gz
fi
GLSLANG="$HERE/toolchain/bin/glslangValidator"

# --- 2. pinned SPIR-V grammar (opcode names / enumerants for coverage.py) --
mkdir -p grammar
for f in spirv.core.grammar.json extinst.glsl.std.450.grammar.json; do
  [ -s "grammar/$f" ] || curl -fsSL -o "grammar/$f" \
    "$RAW/KhronosGroup/SPIRV-Headers/$SPIRV_HEADERS_PIN/include/spirv/unified1/$f"
done

# --- 3. pinned ggml shader sources ----------------------------------------
mkdir -p src
SHADERS="vulkan-shaders/flash_attn.comp vulkan-shaders/flash_attn_cm2.comp
vulkan-shaders/types.glsl vulkan-shaders/dot_product_funcs.glsl
vulkan-shaders/flash_attn_base.glsl vulkan-shaders/flash_attn_dequant.glsl
vulkan-shaders/mul_mmq_shmem_types.glsl vulkan-shaders/flash_attn_mmq_funcs.glsl
vulkan-shaders/dequant_funcs_cm2.glsl"
for f in $SHADERS; do
  b=$(basename "$f")
  [ -s "src/$b" ] || curl -fsSL -o "src/$b" \
    "$RAW/ggml-org/ggml/$GGML_PIN/src/ggml-vulkan/$f"
done
# glslang include-extension injection (see header)
for f in flash_attn.comp flash_attn_cm2.comp; do
  sed '1a #extension GL_GOOGLE_include_directive : require' \
    "src/$f" > "src/${f%.comp}_gi.comp"
done

# --- 4. compile the five FA variants --------------------------------------
# Define sets are the fa_base_dict/... maps from vulkan-shaders-gen.cpp
# (string_to_spv calls around lines 682-716) for fp16/f16acc=false and
# fp32 respectively; target-env per the `name.find("_cm2")` rule; -O omitted
# (see header).
F16=(-DFLOAT_TYPE=float16_t -DFLOAT_TYPEV2=f16vec2 -DFLOAT_TYPEV4=f16vec4
     -DFLOAT16=1 "-DFLOAT_TYPE_MAX=float16_t(65504.0)"
     -DACC_TYPE=float -DACC_TYPEV2=vec2 -DACC_TYPEV4=vec4
     -DQ_TYPE=float -DD_TYPE=float -DD_TYPEV4=vec4)
F32=(-DFLOAT_TYPE=float -DFLOAT_TYPEV2=vec2 -DFLOAT_TYPEV4=vec4
     -DACC_TYPE=float -DACC_TYPEV2=vec2 -DACC_TYPEV4=vec4
     -DQ_TYPE=float -DD_TYPE=float -DD_TYPEV4=vec4)
mkdir -p spv
$GLSLANG --target-env vulkan1.2 -S comp -o spv/fa_scalar_fp32.spv "${F32[@]}" src/flash_attn_gi.comp
$GLSLANG --target-env vulkan1.2 -S comp -o spv/fa_scalar_f16.spv  "${F16[@]}" src/flash_attn_gi.comp
$GLSLANG --target-env vulkan1.2 -S comp -o spv/fa_dot2_f16.spv    "${F16[@]}" -DDOT2_F16=1 src/flash_attn_gi.comp
$GLSLANG --target-env vulkan1.2 -S comp -o spv/fa_mmq_int8.spv    "${F16[@]}" -DMMQ=1 -DFA_MMQ_MIXED=1 src/flash_attn_gi.comp
$GLSLANG --target-env vulkan1.3 -S comp -o spv/fa_cm2_f16.spv     "${F16[@]}" src/flash_attn_cm2_gi.comp

# --- 5. coverage report ----------------------------------------------------
python3 coverage.py spv/fa_scalar_fp32.spv spv/fa_scalar_f16.spv \
  spv/fa_dot2_f16.spv spv/fa_mmq_int8.spv spv/fa_cm2_f16.spv \
  > coverage-report.md
echo "wrote coverage-report.md"
