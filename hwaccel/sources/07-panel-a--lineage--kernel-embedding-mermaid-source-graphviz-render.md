# Panel A — lineage & kernel embedding (Mermaid source, Graphviz render) [#](#panel-a--lineage--kernel-embedding-mermaid-source-graphviz-render)
Read the arrows as "depends on / embeds". Dotted arrows are shared-codebase lineage (forks): CUTLASS → **sycl-tla**, NCCL → **rccl**, ThunderKittens → **megakernels**, LLVM/MLIR → **triton / sycl-compiler / cuda-tile**.

<code><span class="tok-kw">graph</span> TD
  classDef fork fill:#7f4f24,color:#fff,stroke:#3e2712,stroke-width:2px
  classDef lib fill:#1f3b5c,color:#fff,stroke:#0d1b2a
  classDef serv fill:#2d6a4f,color:#fff,stroke:#143225
  classDef base fill:#5a189a,color:#fff,stroke:#2d0a54

  LLVM[<span class="tok-str">"LLVM / MLIR"</span>]:::base
  CUTLASS[<span class="tok-str">"CUTLASS&lt;br/&gt;CuTe C++ templates"</span>]:::fork
  NCCL[<span class="tok-str">"NCCL&lt;br/&gt;LL / LL128 / Simple / symmetric"</span>]:::fork
  TK[<span class="tok-str">"ThunderKittens&lt;br/&gt;tile primitives"</span>]:::fork

  SYCLC[<span class="tok-str">"sycl-compiler&lt;br/&gt;(intel/llvm)"</span>]:::base
  TRITON[<span class="tok-str">"Triton&lt;br/&gt;nvidia + amd backends"</span>]:::base
  CTILE[<span class="tok-str">"CUDA Tile IR"</span>]:::base
  STLA[<span class="tok-str">"SYCL-TLA&lt;br/&gt;CUTLASS → SYCL/Xe"</span>]:::fork
  RCCL[<span class="tok-str">"RCCL&lt;br/&gt;NCCL → ROCm"</span>]:::fork
  DGEMM[<span class="tok-str">"DeepGEMM&lt;br/&gt;SM90/SM100 FP8/FP4"</span>]:::fork
  FA[<span class="tok-str">"FlashAttention&lt;br/&gt;FA2/FA3/FA4"</span>]:::fork
  XF[<span class="tok-str">"xFormers"</span>]:::lib
  SAGE[<span class="tok-str">"SageAttention&lt;br/&gt;INT8/FP8/FP4"</span>]:::lib
  MK[<span class="tok-str">"MegaKernels&lt;br/&gt;persistent kernel"</span>]:::lib
  DEEPEP[<span class="tok-str">"DeepEP&lt;br/&gt;EP dispatch/combine"</span>]:::lib
  MSCCL[<span class="tok-str">"MSCCL&lt;br/&gt;XML/MSCCLang custom algorithms"</span>]:::lib

  PT[<span class="tok-str">"PyTorch"</span>]:::serv
  TF[<span class="tok-str">"TensorFlow"</span>]:::serv
  JAX[<span class="tok-str">"JAX"</span>]:::serv
  DS[<span class="tok-str">"DeepSpeed"</span>]:::serv
  HF[<span class="tok-str">"Transformers"</span>]:::serv
  DIF[<span class="tok-str">"Diffusers"</span>]:::serv
  VLLM[<span class="tok-str">"vLLM"</span>]:::serv
  SGL[<span class="tok-str">"SGLang"</span>]:::serv
  TGI[<span class="tok-str">"TGI"</span>]:::serv
  LLAMA[<span class="tok-str">"llama.cpp / ggml"</span>]:::serv
  DML[<span class="tok-str">"DirectML"</span>]:::serv

  LLVM <span class="tok-op">--></span> TRITON
  LLVM <span class="tok-op">--></span> SYCLC
  LLVM <span class="tok-op">--></span> CTILE
  CUTLASS -. <span class="tok-str">"fork"</span> .-> STLA
  NCCL -. <span class="tok-str">"fork"</span> .-> RCCL
  TK -. <span class="tok-str">"submodule"</span> .-> MK
  CUTLASS <span class="tok-op">--></span> DGEMM
  CUTLASS <span class="tok-op">--></span> FA
  CUTLASS <span class="tok-op">--></span> PT
  CUTLASS <span class="tok-op">--></span> VLLM
  CUTLASS <span class="tok-op">--></span> SGL
  CUTLASS <span class="tok-op">--></span> XF
  NCCL <span class="tok-op">--></span> DEEPEP
  NCCL <span class="tok-op">--></span> MSCCL
  NCCL <span class="tok-op">--></span> PT
  NCCL <span class="tok-op">--></span> DS
  TRITON <span class="tok-op">--></span> PT
  TRITON <span class="tok-op">--></span> VLLM
  TRITON <span class="tok-op">--></span> SGL
  TRITON <span class="tok-op">--></span> DS
  TRITON <span class="tok-op">--></span> JAX
  SYCLC <span class="tok-op">--></span> STLA
  FA <span class="tok-op">--></span> PT
  FA <span class="tok-op">--></span> VLLM
  FA <span class="tok-op">--></span> HF
  XF <span class="tok-op">--></span> VLLM
  SAGE <span class="tok-op">--></span> SGL
  DEEPEP <span class="tok-op">--></span> VLLM
  DEEPEP <span class="tok-op">--></span> SGL
  DGEMM <span class="tok-op">--></span> SGL
  DGEMM <span class="tok-op">--></span> HF
  PT <span class="tok-op">--></span> TF
  PT <span class="tok-op">--></span> HF
  PT <span class="tok-op">--></span> VLLM
  PT <span class="tok-op">--></span> SGL
  PT <span class="tok-op">--></span> TGI
  PT <span class="tok-op">--></span> DS
  PT <span class="tok-op">--></span> DIF
  PT <span class="tok-op">--></span> XF
  PT <span class="tok-op">--></span> FA
  PT <span class="tok-op">--></span> SAGE
  PT <span class="tok-op">--></span> DEEPEP
  PT <span class="tok-op">--></span> MK
  HF <span class="tok-op">--></span> DIF
  HF <span class="tok-op">--></span> VLLM
  HF <span class="tok-op">--></span> SGL
  HF <span class="tok-op">--></span> TGI
  DS <span class="tok-op">--></span> HF</code></pre>
<figure>
<svg role="img" aria-label="Project lineage tree: Graphviz render of the Mermaid source above" style="max-width:100%;height:auto"
 viewBox="0.00 0.00 1906.40 669.40" xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">
<g id="graph0" class="graph" transform="scale(1 1) rotate(0) translate(7.2 662.2)">
<title>G</title>
<polygon fill="white" stroke="transparent" points="-7.2,7.2 -7.2,-662.2 1899.2,-662.2 1899.2,7.2 -7.2,7.2"/>
<!-- LLVM -->
<g id="node1" class="node">
<title>LLVM</title>
<path fill="#5a189a" stroke="#2d0a54" stroke-width="1.2" d="M1626,-655C1626,-655 1522,-655 1522,-655 1516,-655 1510,-649 1510,-643 1510,-643 1510,-631 1510,-631 1510,-625 1516,-619 1522,-619 1522,-619 1626,-619 1626,-619 1632,-619 1638,-625 1638,-631 1638,-631 1638,-643 1638,-643 1638,-649 1632,-655 1626,-655"/>
<text text-anchor="middle" x="1574" y="-632.6" font-family="DejaVu Sans" font-size="18.00" fill="white">LLVM / MLIR</text>
</g>
<!-- CUTLASS -->
<g id="node2" class="node">
<title>CUTLASS</title>
<path fill="#7f4f24" stroke="#3e2712" stroke-width="1.2" d="M908,-578C908,-578 722,-578 722,-578 716,-578 710,-572 710,-566 710,-566 710,-538 710,-538 710,-532 716,-526 722,-526 722,-526 908,-526 908,-526 914,-526 920,-532 920,-538 920,-538 920,-566 920,-566 920,-572 914,-578 908,-578"/>
<text text-anchor="middle" x="815" y="-557.6" font-family="DejaVu Sans" font-size="18.00" fill="white">CUTLASS</text>
<text text-anchor="middle" x="815" y="-537.6" font-family="DejaVu Sans" font-size="18.00" fill="white">CuTe C++ templates</text>
</g>
<!-- LLVM&#45;&gt;CUTLASS -->
<!-- SYCLC -->
<g id="node5" class="node">
<title>SYCLC</title>
<path fill="#5a189a" stroke="#2d0a54" stroke-width="1.2" d="M1578.5,-578C1578.5,-578 1461.5,-578 1461.5,-578 1455.5,-578 1449.5,-572 1449.5,-566 1449.5,-566 1449.5,-538 1449.5,-538 1449.5,-532 1455.5,-526 1461.5,-526 1461.5,-526 1578.5,-526 1578.5,-526 1584.5,-526 1590.5,-532 1590.5,-538 1590.5,-538 1590.5,-566 1590.5,-566 1590.5,-572 1584.5,-578 1578.5,-578"/>
<text text-anchor="middle" x="1520" y="-557.6" font-family="DejaVu Sans" font-size="18.00" fill="white">sycl&#45;compiler</text>
<text text-anchor="middle" x="1520" y="-537.6" font-family="DejaVu Sans" font-size="18.00" fill="white">(intel/llvm)</text>
</g>
<!-- LLVM&#45;&gt;SYCLC -->
<g id="edge7" class="edge">
<title>LLVM&#45;&gt;SYCLC</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1562.81,-618.8C1556.29,-608.77 1547.86,-595.82 1540.21,-584.07"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1542.17,-582.58 1536.3,-578.05 1538.06,-585.25 1542.17,-582.58"/>
</g>
<!-- TRITON -->
<g id="node6" class="node">
<title>TRITON</title>
<path fill="#5a189a" stroke="#2d0a54" stroke-width="1.2" d="M1868,-471C1868,-471 1658,-471 1658,-471 1652,-471 1646,-465 1646,-459 1646,-459 1646,-431 1646,-431 1646,-425 1652,-419 1658,-419 1658,-419 1868,-419 1868,-419 1874,-419 1880,-425 1880,-431 1880,-431 1880,-459 1880,-459 1880,-465 1874,-471 1868,-471"/>
<text text-anchor="middle" x="1763" y="-450.6" font-family="DejaVu Sans" font-size="18.00" fill="white">Triton</text>
<text text-anchor="middle" x="1763" y="-430.6" font-family="DejaVu Sans" font-size="18.00" fill="white">nvidia + amd backends</text>
</g>
<!-- LLVM&#45;&gt;TRITON -->
<g id="edge6" class="edge">
<title>LLVM&#45;&gt;TRITON</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1584.39,-618.76C1598.6,-596 1625.69,-555.39 1655,-526 1673.82,-507.13 1697.35,-489.17 1717.63,-475.07"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1719.16,-476.99 1723.54,-471.01 1716.38,-472.95 1719.16,-476.99"/>
</g>
<!-- CTILE -->
<g id="node7" class="node">
<title>CTILE</title>
<path fill="#5a189a" stroke="#2d0a54" stroke-width="1.2" d="M1790.5,-570C1790.5,-570 1679.5,-570 1679.5,-570 1673.5,-570 1667.5,-564 1667.5,-558 1667.5,-558 1667.5,-546 1667.5,-546 1667.5,-540 1673.5,-534 1679.5,-534 1679.5,-534 1790.5,-534 1790.5,-534 1796.5,-534 1802.5,-540 1802.5,-546 1802.5,-546 1802.5,-558 1802.5,-558 1802.5,-564 1796.5,-570 1790.5,-570"/>
<text text-anchor="middle" x="1735" y="-547.6" font-family="DejaVu Sans" font-size="18.00" fill="white">CUDA Tile IR</text>
</g>
<!-- LLVM&#45;&gt;CTILE -->
<g id="edge8" class="edge">
<title>LLVM&#45;&gt;CTILE</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1608.72,-618.84C1621.14,-612.65 1635.23,-605.57 1648,-599 1663.95,-590.8 1681.46,-581.58 1696.55,-573.57"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1697.83,-575.66 1702.86,-570.21 1695.53,-571.34 1697.83,-575.66"/>
</g>
<!-- NCCL -->
<g id="node3" class="node">
<title>NCCL</title>
<path fill="#7f4f24" stroke="#3e2712" stroke-width="1.2" d="M955,-471C955,-471 675,-471 675,-471 669,-471 663,-465 663,-459 663,-459 663,-431 663,-431 663,-425 669,-419 675,-419 675,-419 955,-419 955,-419 961,-419 967,-425 967,-431 967,-431 967,-459 967,-459 967,-465 961,-471 955,-471"/>
<text text-anchor="middle" x="815" y="-450.6" font-family="DejaVu Sans" font-size="18.00" fill="white">NCCL</text>
<text text-anchor="middle" x="815" y="-430.6" font-family="DejaVu Sans" font-size="18.00" fill="white">LL / LL128 / Simple / symmetric</text>
</g>
<!-- CUTLASS&#45;&gt;NCCL -->
<!-- STLA -->
<g id="node8" class="node">
<title>STLA</title>
<path fill="#7f4f24" stroke="#3e2712" stroke-width="1.2" d="M1609,-471C1609,-471 1431,-471 1431,-471 1425,-471 1419,-465 1419,-459 1419,-459 1419,-431 1419,-431 1419,-425 1425,-419 1431,-419 1431,-419 1609,-419 1609,-419 1615,-419 1621,-425 1621,-431 1621,-431 1621,-459 1621,-459 1621,-465 1615,-471 1609,-471"/>
<text text-anchor="middle" x="1520" y="-450.6" font-family="DejaVu Sans" font-size="18.00" fill="white">SYCL&#45;TLA</text>
<text text-anchor="middle" x="1520" y="-430.6" font-family="DejaVu Sans" font-size="18.00" fill="white">CUTLASS → SYCL/Xe</text>
</g>
<!-- CUTLASS&#45;&gt;STLA -->
<g id="edge9" class="edge">
<title>CUTLASS&#45;&gt;STLA</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" stroke-dasharray="5,2" d="M920.2,-547.76C1063.59,-542.52 1312.57,-530.22 1400,-506 1425.44,-498.95 1451.87,-486.39 1473.43,-474.57"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1474.74,-476.65 1479.66,-471.1 1472.35,-472.37 1474.74,-476.65"/>
<text text-anchor="middle" x="1452.5" y="-494.8" font-family="Times,serif" font-size="14.00">fork</text>
</g>
<!-- DGEMM -->
<g id="node10" class="node">
<title>DGEMM</title>
<path fill="#7f4f24" stroke="#3e2712" stroke-width="1.2" d="M1698.5,-257C1698.5,-257 1509.5,-257 1509.5,-257 1503.5,-257 1497.5,-251 1497.5,-245 1497.5,-245 1497.5,-217 1497.5,-217 1497.5,-211 1503.5,-205 1509.5,-205 1509.5,-205 1698.5,-205 1698.5,-205 1704.5,-205 1710.5,-211 1710.5,-217 1710.5,-217 1710.5,-245 1710.5,-245 1710.5,-251 1704.5,-257 1698.5,-257"/>
<text text-anchor="middle" x="1604" y="-236.6" font-family="DejaVu Sans" font-size="18.00" fill="white">DeepGEMM</text>
<text text-anchor="middle" x="1604" y="-216.6" font-family="DejaVu Sans" font-size="18.00" fill="white">SM90/SM100 FP8/FP4</text>
</g>
<!-- CUTLASS&#45;&gt;DGEMM -->
<g id="edge12" class="edge">
<title>CUTLASS&#45;&gt;DGEMM</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M892.53,-525.88C911.1,-519.61 930.82,-512.74 949,-506 1170.18,-423.95 1426.72,-311.44 1542.15,-259.88"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1543.15,-262.11 1548.54,-257.02 1541.15,-257.64 1543.15,-262.11"/>
</g>
<!-- FA -->
<g id="node11" class="node">
<title>FA</title>
<path fill="#7f4f24" stroke="#3e2712" stroke-width="1.2" d="M857.5,-257C857.5,-257 730.5,-257 730.5,-257 724.5,-257 718.5,-251 718.5,-245 718.5,-245 718.5,-217 718.5,-217 718.5,-211 724.5,-205 730.5,-205 730.5,-205 857.5,-205 857.5,-205 863.5,-205 869.5,-211 869.5,-217 869.5,-217 869.5,-245 869.5,-245 869.5,-251 863.5,-257 857.5,-257"/>
<text text-anchor="middle" x="794" y="-236.6" font-family="DejaVu Sans" font-size="18.00" fill="white">FlashAttention</text>
<text text-anchor="middle" x="794" y="-216.6" font-family="DejaVu Sans" font-size="18.00" fill="white">FA2/FA3/FA4</text>
</g>
<!-- CUTLASS&#45;&gt;FA -->
<g id="edge13" class="edge">
<title>CUTLASS&#45;&gt;FA</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M743.38,-525.93C677.53,-498.21 585.49,-446.25 554,-364 545.74,-342.42 540.49,-330.75 554,-312 572.92,-285.75 649.54,-263.22 711.19,-248.82"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="711.98,-251.15 718.25,-247.19 710.88,-246.38 711.98,-251.15"/>
</g>
<!-- XF -->
<g id="node12" class="node">
<title>XF</title>
<path fill="#1f3b5c" stroke="#0d1b2a" stroke-width="1.2" d="M379.5,-249C379.5,-249 298.5,-249 298.5,-249 292.5,-249 286.5,-243 286.5,-237 286.5,-237 286.5,-225 286.5,-225 286.5,-219 292.5,-213 298.5,-213 298.5,-213 379.5,-213 379.5,-213 385.5,-213 391.5,-219 391.5,-225 391.5,-225 391.5,-237 391.5,-237 391.5,-243 385.5,-249 379.5,-249"/>
<text text-anchor="middle" x="339" y="-226.6" font-family="DejaVu Sans" font-size="18.00" fill="white">xFormers</text>
</g>
<!-- CUTLASS&#45;&gt;XF -->
<g id="edge17" class="edge">
<title>CUTLASS&#45;&gt;XF</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M709.88,-531.26C562.41,-501.18 306.01,-439.33 252,-364 224.71,-325.94 272.45,-279.97 307.32,-253.55"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="309.07,-255.31 313.23,-249.17 306.15,-251.37 309.07,-255.31"/>
</g>
<!-- PT -->
<g id="node17" class="node">
<title>PT</title>
<path fill="#2d6a4f" stroke="#143225" stroke-width="1.2" d="M1181.5,-356C1181.5,-356 1116.5,-356 1116.5,-356 1110.5,-356 1104.5,-350 1104.5,-344 1104.5,-344 1104.5,-332 1104.5,-332 1104.5,-326 1110.5,-320 1116.5,-320 1116.5,-320 1181.5,-320 1181.5,-320 1187.5,-320 1193.5,-326 1193.5,-332 1193.5,-332 1193.5,-344 1193.5,-344 1193.5,-350 1187.5,-356 1181.5,-356"/>
<text text-anchor="middle" x="1149" y="-333.6" font-family="DejaVu Sans" font-size="18.00" fill="white">PyTorch</text>
</g>
<!-- CUTLASS&#45;&gt;PT -->
<g id="edge14" class="edge">
<title>CUTLASS&#45;&gt;PT</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M873.86,-525.87C905.82,-511.34 945.52,-491.85 979,-471 1033.79,-436.87 1092.05,-388.7 1124.14,-360.97"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1126.14,-362.48 1129.82,-356.04 1122.93,-358.78 1126.14,-362.48"/>
</g>
<!-- VLLM -->
<g id="node23" class="node">
<title>VLLM</title>
<path fill="#2d6a4f" stroke="#143225" stroke-width="1.2" d="M815,-36C815,-36 773,-36 773,-36 767,-36 761,-30 761,-24 761,-24 761,-12 761,-12 761,-6 767,0 773,0 773,0 815,0 815,0 821,0 827,-6 827,-12 827,-12 827,-24 827,-24 827,-30 821,-36 815,-36"/>
<text text-anchor="middle" x="794" y="-13.6" font-family="DejaVu Sans" font-size="18.00" fill="white">vLLM</text>
</g>
<!-- CUTLASS&#45;&gt;VLLM -->
<g id="edge15" class="edge">
<title>CUTLASS&#45;&gt;VLLM</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M709.64,-550.63C509.15,-549.09 87.66,-541.61 32,-506 6.54,-489.71 0,-476.22 0,-446 0,-446 0,-446 0,-94 0,-17.5 591.69,-17.19 753.52,-18.53"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="753.87,-20.99 760.89,-18.6 753.92,-16.09 753.87,-20.99"/>
</g>
<!-- SGL -->
<g id="node24" class="node">
<title>SGL</title>
<path fill="#2d6a4f" stroke="#143225" stroke-width="1.2" d="M1190,-36C1190,-36 1124,-36 1124,-36 1118,-36 1112,-30 1112,-24 1112,-24 1112,-12 1112,-12 1112,-6 1118,0 1124,0 1124,0 1190,0 1190,0 1196,0 1202,-6 1202,-12 1202,-12 1202,-24 1202,-24 1202,-30 1196,-36 1190,-36"/>
<text text-anchor="middle" x="1157" y="-13.6" font-family="DejaVu Sans" font-size="18.00" fill="white">SGLang</text>
</g>
<!-- CUTLASS&#45;&gt;SGL -->
<g id="edge16" class="edge">
<title>CUTLASS&#45;&gt;SGL</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M709.97,-547.26C500.56,-538.4 51,-511.73 51,-446 51,-446 51,-446 51,-283.5 51,-187.67 37.73,-136.3 113,-77 115.46,-75.06 893.49,-33.15 1104.65,-21.81"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1105.06,-24.24 1111.92,-21.42 1104.8,-19.35 1105.06,-24.24"/>
</g>
<!-- TK -->
<g id="node4" class="node">
<title>TK</title>
<path fill="#7f4f24" stroke="#3e2712" stroke-width="1.2" d="M411.5,-364C411.5,-364 276.5,-364 276.5,-364 270.5,-364 264.5,-358 264.5,-352 264.5,-352 264.5,-324 264.5,-324 264.5,-318 270.5,-312 276.5,-312 276.5,-312 411.5,-312 411.5,-312 417.5,-312 423.5,-318 423.5,-324 423.5,-324 423.5,-352 423.5,-352 423.5,-358 417.5,-364 411.5,-364"/>
<text text-anchor="middle" x="344" y="-343.6" font-family="DejaVu Sans" font-size="18.00" fill="white">ThunderKittens</text>
<text text-anchor="middle" x="344" y="-323.6" font-family="DejaVu Sans" font-size="18.00" fill="white">tile primitives</text>
</g>
<!-- NCCL&#45;&gt;TK -->
<!-- RCCL -->
<g id="node9" class="node">
<title>RCCL</title>
<path fill="#7f4f24" stroke="#3e2712" stroke-width="1.2" d="M707.5,-364C707.5,-364 578.5,-364 578.5,-364 572.5,-364 566.5,-358 566.5,-352 566.5,-352 566.5,-324 566.5,-324 566.5,-318 572.5,-312 578.5,-312 578.5,-312 707.5,-312 707.5,-312 713.5,-312 719.5,-318 719.5,-324 719.5,-324 719.5,-352 719.5,-352 719.5,-358 713.5,-364 707.5,-364"/>
<text text-anchor="middle" x="643" y="-343.6" font-family="DejaVu Sans" font-size="18.00" fill="white">RCCL</text>
<text text-anchor="middle" x="643" y="-323.6" font-family="DejaVu Sans" font-size="18.00" fill="white">NCCL → ROCm</text>
</g>
<!-- NCCL&#45;&gt;RCCL -->
<g id="edge10" class="edge">
<title>NCCL&#45;&gt;RCCL</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" stroke-dasharray="5,2" d="M773.8,-418.85C748.68,-403.52 716.49,-383.86 690.33,-367.89"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="691.41,-365.68 684.16,-364.13 688.86,-369.87 691.41,-365.68"/>
<text text-anchor="middle" x="754.5" y="-387.8" font-family="Times,serif" font-size="14.00">fork</text>
</g>
<!-- DEEPEP -->
<g id="node15" class="node">
<title>DEEPEP</title>
<path fill="#1f3b5c" stroke="#0d1b2a" stroke-width="1.2" d="M659,-185C659,-185 475,-185 475,-185 469,-185 463,-179 463,-173 463,-173 463,-145 463,-145 463,-139 469,-133 475,-133 475,-133 659,-133 659,-133 665,-133 671,-139 671,-145 671,-145 671,-173 671,-173 671,-179 665,-185 659,-185"/>
<text text-anchor="middle" x="567" y="-164.6" font-family="DejaVu Sans" font-size="18.00" fill="white">DeepEP</text>
<text text-anchor="middle" x="567" y="-144.6" font-family="DejaVu Sans" font-size="18.00" fill="white">EP dispatch/combine</text>
</g>
<!-- NCCL&#45;&gt;DEEPEP -->
<g id="edge18" class="edge">
<title>NCCL&#45;&gt;DEEPEP</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M678.42,-418.92C592.35,-394.5 491.07,-347.23 456,-257 447.63,-235.46 443.09,-224.17 456,-205 460.01,-199.05 464.95,-193.89 470.51,-189.41"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="472.09,-191.28 476.25,-185.15 469.17,-187.35 472.09,-191.28"/>
</g>
<!-- MSCCL -->
<g id="node16" class="node">
<title>MSCCL</title>
<path fill="#1f3b5c" stroke="#0d1b2a" stroke-width="1.2" d="M1067.5,-364C1067.5,-364 756.5,-364 756.5,-364 750.5,-364 744.5,-358 744.5,-352 744.5,-352 744.5,-324 744.5,-324 744.5,-318 750.5,-312 756.5,-312 756.5,-312 1067.5,-312 1067.5,-312 1073.5,-312 1079.5,-318 1079.5,-324 1079.5,-324 1079.5,-352 1079.5,-352 1079.5,-358 1073.5,-364 1067.5,-364"/>
<text text-anchor="middle" x="912" y="-343.6" font-family="DejaVu Sans" font-size="18.00" fill="white">MSCCL</text>
<text text-anchor="middle" x="912" y="-323.6" font-family="DejaVu Sans" font-size="18.00" fill="white">XML/MSCCLang custom algorithms</text>
</g>
<!-- NCCL&#45;&gt;MSCCL -->
<g id="edge19" class="edge">
<title>NCCL&#45;&gt;MSCCL</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M838.23,-418.85C851.93,-404.02 869.36,-385.16 883.83,-369.49"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="885.67,-371.11 888.62,-364.31 882.07,-367.79 885.67,-371.11"/>
</g>
<!-- NCCL&#45;&gt;PT -->
<g id="edge20" class="edge">
<title>NCCL&#45;&gt;PT</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M913.44,-418.97C966.82,-404.55 1033.64,-385.12 1092,-364 1096.37,-362.42 1100.88,-360.66 1105.36,-358.84"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1106.36,-361.07 1111.88,-356.12 1104.48,-356.55 1106.36,-361.07"/>
</g>
<!-- DS -->
<g id="node20" class="node">
<title>DS</title>
<path fill="#2d6a4f" stroke="#143225" stroke-width="1.2" d="M1460,-249C1460,-249 1360,-249 1360,-249 1354,-249 1348,-243 1348,-237 1348,-237 1348,-225 1348,-225 1348,-219 1354,-213 1360,-213 1360,-213 1460,-213 1460,-213 1466,-213 1472,-219 1472,-225 1472,-225 1472,-237 1472,-237 1472,-243 1466,-249 1460,-249"/>
<text text-anchor="middle" x="1410" y="-226.6" font-family="DejaVu Sans" font-size="18.00" fill="white">DeepSpeed</text>
</g>
<!-- NCCL&#45;&gt;DS -->
<g id="edge21" class="edge">
<title>NCCL&#45;&gt;DS</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M967.1,-422.92C1040.58,-410.22 1129.24,-391.14 1206,-364 1271.59,-340.81 1288.04,-331.95 1345,-292 1360.84,-280.89 1376.84,-266.18 1388.99,-254.11"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1390.76,-255.8 1393.96,-249.11 1387.29,-252.35 1390.76,-255.8"/>
</g>
<!-- MK -->
<g id="node14" class="node">
<title>MK</title>
<path fill="#1f3b5c" stroke="#0d1b2a" stroke-width="1.2" d="M629.5,-257C629.5,-257 480.5,-257 480.5,-257 474.5,-257 468.5,-251 468.5,-245 468.5,-245 468.5,-217 468.5,-217 468.5,-211 474.5,-205 480.5,-205 480.5,-205 629.5,-205 629.5,-205 635.5,-205 641.5,-211 641.5,-217 641.5,-217 641.5,-245 641.5,-245 641.5,-251 635.5,-257 629.5,-257"/>
<text text-anchor="middle" x="555" y="-236.6" font-family="DejaVu Sans" font-size="18.00" fill="white">MegaKernels</text>
<text text-anchor="middle" x="555" y="-216.6" font-family="DejaVu Sans" font-size="18.00" fill="white">persistent kernel</text>
</g>
<!-- TK&#45;&gt;MK -->
<g id="edge11" class="edge">
<title>TK&#45;&gt;MK</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" stroke-dasharray="5,2" d="M361.87,-311.75C371.6,-299.68 384.59,-285.93 399,-277 417.92,-265.28 440,-256.5 461.51,-249.98"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="462.44,-252.26 468.46,-247.93 461.06,-247.55 462.44,-252.26"/>
<text text-anchor="middle" x="438.5" y="-280.8" font-family="Times,serif" font-size="14.00">submodule</text>
</g>
<!-- LLAMA -->
<g id="node26" class="node">
<title>LLAMA</title>
<path fill="#2d6a4f" stroke="#143225" stroke-width="1.2" d="M249,-249C249,-249 101,-249 101,-249 95,-249 89,-243 89,-237 89,-237 89,-225 89,-225 89,-219 95,-213 101,-213 101,-213 249,-213 249,-213 255,-213 261,-219 261,-225 261,-225 261,-237 261,-237 261,-243 255,-249 249,-249"/>
<text text-anchor="middle" x="175" y="-226.6" font-family="DejaVu Sans" font-size="18.00" fill="white">llama.cpp / ggml</text>
</g>
<!-- TK&#45;&gt;LLAMA -->
<!-- SYCLC&#45;&gt;STLA -->
<g id="edge27" class="edge">
<title>SYCLC&#45;&gt;STLA</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1520,-525.85C1520,-511.67 1520,-493.79 1520,-478.55"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1522.45,-478.31 1520,-471.31 1517.55,-478.31 1522.45,-478.31"/>
</g>
<!-- TRITON&#45;&gt;PT -->
<g id="edge22" class="edge">
<title>TRITON&#45;&gt;PT</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1645.75,-421.3C1641.44,-420.52 1637.19,-419.75 1633,-419 1475.87,-390.91 1289.39,-361.07 1200.76,-347.1"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1201.07,-344.67 1193.77,-346 1200.31,-349.51 1201.07,-344.67"/>
</g>
<!-- JAX -->
<g id="node19" class="node">
<title>JAX</title>
<path fill="#2d6a4f" stroke="#143225" stroke-width="1.2" d="M1880,-356C1880,-356 1850,-356 1850,-356 1844,-356 1838,-350 1838,-344 1838,-344 1838,-332 1838,-332 1838,-326 1844,-320 1850,-320 1850,-320 1880,-320 1880,-320 1886,-320 1892,-326 1892,-332 1892,-332 1892,-344 1892,-344 1892,-350 1886,-356 1880,-356"/>
<text text-anchor="middle" x="1865" y="-333.6" font-family="DejaVu Sans" font-size="18.00" fill="white">JAX</text>
</g>
<!-- TRITON&#45;&gt;JAX -->
<g id="edge26" class="edge">
<title>TRITON&#45;&gt;JAX</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1797,-418.84C1804.55,-412.68 1812.29,-405.87 1819,-399 1830.09,-387.65 1840.97,-373.63 1849.36,-362.01"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1851.45,-363.29 1853.51,-356.17 1847.46,-360.45 1851.45,-363.29"/>
</g>
<!-- TRITON&#45;&gt;DS -->
<g id="edge25" class="edge">
<title>TRITON&#45;&gt;DS</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1721.12,-418.85C1650.71,-376.56 1509.91,-292 1444.67,-252.82"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1445.86,-250.68 1438.59,-249.17 1443.33,-254.88 1445.86,-250.68"/>
</g>
<!-- TRITON&#45;&gt;VLLM -->
<g id="edge23" class="edge">
<title>TRITON&#45;&gt;VLLM</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1766.26,-418.79C1770.93,-371.33 1774.03,-267.88 1723,-205 1624.65,-83.82 1547.8,-113.28 1396,-77 1288.59,-51.33 951.26,-28.69 834.36,-21.43"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="834.45,-18.98 827.31,-20.99 834.15,-23.87 834.45,-18.98"/>
</g>
<!-- TRITON&#45;&gt;SGL -->
<g id="edge24" class="edge">
<title>TRITON&#45;&gt;SGL</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1777.2,-418.98C1787.63,-398.23 1800,-367.61 1800,-339 1800,-339 1800,-339 1800,-94 1800,-30.56 1294.61,-46.25 1232,-36 1224.54,-34.78 1216.7,-33.26 1209.03,-31.65"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1209.4,-29.22 1202.04,-30.14 1208.36,-34.01 1209.4,-29.22"/>
</g>
<!-- HF -->
<g id="node21" class="node">
<title>HF</title>
<path fill="#2d6a4f" stroke="#143225" stroke-width="1.2" d="M1372,-113C1372,-113 1258,-113 1258,-113 1252,-113 1246,-107 1246,-101 1246,-101 1246,-89 1246,-89 1246,-83 1252,-77 1258,-77 1258,-77 1372,-77 1372,-77 1378,-77 1384,-83 1384,-89 1384,-89 1384,-101 1384,-101 1384,-107 1378,-113 1372,-113"/>
<text text-anchor="middle" x="1315" y="-90.6" font-family="DejaVu Sans" font-size="18.00" fill="white">Transformers</text>
</g>
<!-- DGEMM&#45;&gt;HF -->
<g id="edge36" class="edge">
<title>DGEMM&#45;&gt;HF</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1520.17,-204.99C1503,-199.05 1485.22,-192.3 1469,-185 1456.91,-179.56 1391.77,-141.39 1350.18,-116.83"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1351.24,-114.62 1343.97,-113.17 1348.75,-118.83 1351.24,-114.62"/>
</g>
<!-- DGEMM&#45;&gt;SGL -->
<g id="edge35" class="edge">
<title>DGEMM&#45;&gt;SGL</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1577.35,-204.86C1539.82,-170.83 1467.92,-110.52 1396,-77 1387.46,-73.02 1277.01,-46.94 1209.28,-31.14"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1209.43,-28.66 1202.06,-29.45 1208.32,-33.43 1209.43,-28.66"/>
</g>
<!-- FA&#45;&gt;PT -->
<g id="edge28" class="edge">
<title>FA&#45;&gt;PT</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M837,-257.14C856.12,-269.82 879.12,-284.14 902,-292 987.74,-321.44 1017.29,-289.06 1105,-312 1110.37,-313.4 1115.87,-315.25 1121.14,-317.3"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1120.25,-319.59 1127.66,-320 1122.13,-315.06 1120.25,-319.59"/>
</g>
<!-- FA&#45;&gt;HF -->
<g id="edge30" class="edge">
<title>FA&#45;&gt;HF</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M869.56,-215.19C890.09,-211.5 912.35,-207.8 933,-205 1029.41,-191.93 1057.89,-213.23 1151,-185 1177.34,-177.02 1240.96,-140.42 1280.77,-116.72"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1282.19,-118.72 1286.95,-113.03 1279.68,-114.51 1282.19,-118.72"/>
</g>
<!-- FA&#45;&gt;VLLM -->
<g id="edge29" class="edge">
<title>FA&#45;&gt;VLLM</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M794,-204.97C794,-164.07 794,-83.44 794,-43.13"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="796.45,-43.09 794,-36.09 791.55,-43.09 796.45,-43.09"/>
</g>
<!-- XF&#45;&gt;VLLM -->
<g id="edge31" class="edge">
<title>XF&#45;&gt;VLLM</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M354.32,-212.95C374.38,-191.54 411.56,-154.96 450,-133 551.73,-74.88 687.48,-40.99 753.93,-26.84"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="754.56,-29.21 760.91,-25.37 753.55,-24.41 754.56,-29.21"/>
</g>
<!-- SAGE -->
<g id="node13" class="node">
<title>SAGE</title>
<path fill="#1f3b5c" stroke="#0d1b2a" stroke-width="1.2" d="M1127,-185C1127,-185 1003,-185 1003,-185 997,-185 991,-179 991,-173 991,-173 991,-145 991,-145 991,-139 997,-133 1003,-133 1003,-133 1127,-133 1127,-133 1133,-133 1139,-139 1139,-145 1139,-145 1139,-173 1139,-173 1139,-179 1133,-185 1127,-185"/>
<text text-anchor="middle" x="1065" y="-164.6" font-family="DejaVu Sans" font-size="18.00" fill="white">SageAttention</text>
<text text-anchor="middle" x="1065" y="-144.6" font-family="DejaVu Sans" font-size="18.00" fill="white">INT8/FP8/FP4</text>
</g>
<!-- SAGE&#45;&gt;SGL -->
<g id="edge32" class="edge">
<title>SAGE&#45;&gt;SGL</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1081.66,-132.83C1098.75,-107.01 1125.11,-67.18 1141.69,-42.13"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1143.86,-43.29 1145.68,-36.1 1139.78,-40.58 1143.86,-43.29"/>
</g>
<!-- DEEPEP&#45;&gt;VLLM -->
<g id="edge33" class="edge">
<title>DEEPEP&#45;&gt;VLLM</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M607.85,-132.99C651.31,-106.37 719.3,-64.74 759.97,-39.84"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="761.32,-41.88 766.01,-36.14 758.76,-37.71 761.32,-41.88"/>
</g>
<!-- DEEPEP&#45;&gt;SGL -->
<g id="edge34" class="edge">
<title>DEEPEP&#45;&gt;SGL</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M671.12,-133.47C798.12,-103.55 1007.83,-54.14 1104.82,-31.29"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1105.63,-33.62 1111.89,-29.63 1104.51,-28.85 1105.63,-33.62"/>
</g>
<!-- PT&#45;&gt;FA -->
<g id="edge45" class="edge">
<title>PT&#45;&gt;FA</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1104.19,-320.38C1096.2,-317.13 1087.95,-314.08 1080,-312 992.29,-289.06 962.74,-321.44 877,-292 856.8,-285.06 836.51,-273.09 820.83,-261.65"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="821.91,-259.4 814.84,-257.14 818.96,-263.31 821.91,-259.4"/>
</g>
<!-- PT&#45;&gt;XF -->
<g id="edge44" class="edge">
<title>PT&#45;&gt;XF</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1115.65,-319.92C1108.06,-316.73 1099.9,-313.83 1092,-312 989.3,-288.2 722.58,-305.35 618,-292 541.41,-282.22 454.68,-262.11 398.54,-247.88"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="398.89,-245.44 391.51,-246.08 397.68,-250.19 398.89,-245.44"/>
</g>
<!-- PT&#45;&gt;SAGE -->
<g id="edge46" class="edge">
<title>PT&#45;&gt;SAGE</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1140.79,-319.71C1126.76,-290.14 1097.97,-229.46 1080.19,-192"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1082.21,-190.56 1077,-185.29 1077.79,-192.66 1082.21,-190.56"/>
</g>
<!-- PT&#45;&gt;MK -->
<g id="edge48" class="edge">
<title>PT&#45;&gt;MK</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1115.64,-319.95C1108.05,-316.76 1099.89,-313.85 1092,-312 905.28,-268.31 845.26,-345.13 661,-292 638.18,-285.42 614.98,-273.07 596.13,-261.27"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="597.13,-259 589.91,-257.3 594.49,-263.13 597.13,-259"/>
</g>
<!-- PT&#45;&gt;DEEPEP -->
<g id="edge47" class="edge">
<title>PT&#45;&gt;DEEPEP</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1114.98,-319.91C1107.57,-316.81 1099.65,-313.94 1092,-312 924.03,-269.39 857.27,-341.53 706,-257 677.47,-241.06 680.38,-224.29 654,-205 645.97,-199.13 637.07,-193.59 628.11,-188.54"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="629.22,-186.36 621.91,-185.12 626.86,-190.65 629.22,-186.36"/>
</g>
<!-- TF -->
<g id="node18" class="node">
<title>TF</title>
<path fill="#2d6a4f" stroke="#143225" stroke-width="1.2" d="M1056,-249C1056,-249 958,-249 958,-249 952,-249 946,-243 946,-237 946,-237 946,-225 946,-225 946,-219 952,-213 958,-213 958,-213 1056,-213 1056,-213 1062,-213 1068,-219 1068,-225 1068,-225 1068,-237 1068,-237 1068,-243 1062,-249 1056,-249"/>
<text text-anchor="middle" x="1007" y="-226.6" font-family="DejaVu Sans" font-size="18.00" fill="white">TensorFlow</text>
</g>
<!-- PT&#45;&gt;TF -->
<g id="edge37" class="edge">
<title>PT&#45;&gt;TF</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1125.38,-319.99C1113.79,-311.61 1099.63,-301.32 1087,-292 1069.86,-279.35 1050.77,-265.04 1035.54,-253.57"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1036.75,-251.42 1029.69,-249.16 1033.8,-255.33 1036.75,-251.42"/>
</g>
<!-- PT&#45;&gt;DS -->
<g id="edge42" class="edge">
<title>PT&#45;&gt;DS</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1193.62,-328.54C1227.52,-321.23 1274.83,-309.14 1314,-292 1337.78,-281.6 1362.58,-265.96 1381.01,-253.25"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1382.67,-255.09 1387,-249.07 1379.86,-251.07 1382.67,-255.09"/>
</g>
<!-- PT&#45;&gt;HF -->
<g id="edge38" class="edge">
<title>PT&#45;&gt;HF</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1189.32,-319.94C1202.61,-312.82 1216.62,-303.48 1227,-292 1273.61,-240.41 1299,-160.04 1309.36,-120.15"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1311.78,-120.57 1311.12,-113.18 1307.03,-119.37 1311.78,-120.57"/>
</g>
<!-- DIF -->
<g id="node22" class="node">
<title>DIF</title>
<path fill="#2d6a4f" stroke="#143225" stroke-width="1.2" d="M1335,-36C1335,-36 1257,-36 1257,-36 1251,-36 1245,-30 1245,-24 1245,-24 1245,-12 1245,-12 1245,-6 1251,0 1257,0 1257,0 1335,0 1335,0 1341,0 1347,-6 1347,-12 1347,-12 1347,-24 1347,-24 1347,-30 1341,-36 1335,-36"/>
<text text-anchor="middle" x="1296" y="-13.6" font-family="DejaVu Sans" font-size="18.00" fill="white">Diffusers</text>
</g>
<!-- PT&#45;&gt;DIF -->
<g id="edge43" class="edge">
<title>PT&#45;&gt;DIF</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1157.8,-319.74C1161.83,-311.47 1166.47,-301.36 1170,-292 1205.15,-198.84 1180.46,-161.58 1233,-77 1241.56,-63.22 1254.27,-50.64 1266.04,-40.76"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1267.85,-42.45 1271.72,-36.12 1264.75,-38.65 1267.85,-42.45"/>
</g>
<!-- PT&#45;&gt;VLLM -->
<g id="edge39" class="edge">
<title>PT&#45;&gt;VLLM</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1111.16,-319.9C1104.8,-317.17 1098.24,-314.44 1092,-312 1022.37,-284.74 990.78,-304.46 933,-257 914.13,-241.5 836.97,-99.39 806.48,-42.44"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="808.63,-41.27 803.17,-36.25 804.31,-43.58 808.63,-41.27"/>
</g>
<!-- PT&#45;&gt;SGL -->
<g id="edge40" class="edge">
<title>PT&#45;&gt;SGL</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1149.43,-319.9C1150.76,-266.84 1154.84,-104.87 1156.39,-43.19"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1158.84,-43.24 1156.57,-36.18 1153.94,-43.12 1158.84,-43.24"/>
</g>
<!-- TGI -->
<g id="node25" class="node">
<title>TGI</title>
<path fill="#2d6a4f" stroke="#143225" stroke-width="1.2" d="M1451,-36C1451,-36 1421,-36 1421,-36 1415,-36 1409,-30 1409,-24 1409,-24 1409,-12 1409,-12 1409,-6 1415,0 1421,0 1421,0 1451,0 1451,0 1457,0 1463,-6 1463,-12 1463,-12 1463,-24 1463,-24 1463,-30 1457,-36 1451,-36"/>
<text text-anchor="middle" x="1436" y="-13.6" font-family="DejaVu Sans" font-size="18.00" fill="white">TGI</text>
</g>
<!-- PT&#45;&gt;TGI -->
<g id="edge41" class="edge">
<title>PT&#45;&gt;TGI</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1182.81,-319.87C1188.5,-317.15 1194.39,-314.43 1200,-312 1223.11,-302 1232.05,-305.96 1253,-292 1275.78,-276.82 1374.69,-149.59 1396,-113 1409.19,-90.34 1420.49,-62.5 1427.68,-43.02"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1430.05,-43.67 1430.14,-36.25 1425.45,-42 1430.05,-43.67"/>
</g>
<!-- DS&#45;&gt;HF -->
<g id="edge53" class="edge">
<title>DS&#45;&gt;HF</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1396.09,-212.69C1389.55,-204.41 1381.74,-194.3 1375,-185 1359.22,-163.23 1342.17,-137.73 1330.29,-119.62"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1332.04,-117.82 1326.16,-113.3 1327.94,-120.5 1332.04,-117.82"/>
</g>
<!-- HF&#45;&gt;DIF -->
<g id="edge49" class="edge">
<title>HF&#45;&gt;DIF</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1310.69,-76.98C1308.16,-66.98 1304.91,-54.18 1302.12,-43.16"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1304.45,-42.39 1300.36,-36.21 1299.7,-43.6 1304.45,-42.39"/>
</g>
<!-- HF&#45;&gt;VLLM -->
<g id="edge50" class="edge">
<title>HF&#45;&gt;VLLM</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1245.82,-84.04C1135.43,-68.15 922.9,-37.56 834.31,-24.8"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="834.42,-22.34 827.14,-23.77 833.72,-27.19 834.42,-22.34"/>
</g>
<!-- HF&#45;&gt;SGL -->
<g id="edge51" class="edge">
<title>HF&#45;&gt;SGL</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1279.15,-76.98C1255.49,-65.75 1224.4,-50.99 1199.5,-39.17"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1200.36,-36.87 1192.98,-36.08 1198.26,-41.3 1200.36,-36.87"/>
</g>
<!-- HF&#45;&gt;TGI -->
<g id="edge52" class="edge">
<title>HF&#45;&gt;TGI</title>
<path fill="none" stroke="#64748b" stroke-width="1.1" d="M1342.46,-76.98C1360.25,-65.95 1383.54,-51.52 1402.43,-39.81"/>
<polygon fill="#64748b" stroke="#64748b" stroke-width="1.1" points="1403.99,-41.72 1408.65,-35.95 1401.41,-37.56 1403.99,-41.72"/>
</g>
<!-- DML -->
<g id="node27" class="node">
<title>DML</title>
<path fill="#2d6a4f" stroke="#143225" stroke-width="1.2" d="M212.5,-113C212.5,-113 137.5,-113 137.5,-113 131.5,-113 125.5,-107 125.5,-101 125.5,-101 125.5,-89 125.5,-89 125.5,-83 131.5,-77 137.5,-77 137.5,-77 212.5,-77 212.5,-77 218.5,-77 224.5,-83 224.5,-89 224.5,-89 224.5,-101 224.5,-101 224.5,-107 218.5,-113 212.5,-113"/>
<text text-anchor="middle" x="175" y="-90.6" font-family="DejaVu Sans" font-size="18.00" fill="white">DirectML</text>
</g>
<!-- LLAMA&#45;&gt;DML -->
</g>
</svg>
<figcaption>Graphviz render of the Mermaid lineage source above — same node/edge list drawn by <code>dot</code> (pipeline documented in <a href="#how-this-was-rendered">How this was rendered</a>).</figcaption>
</figure>
<a id="what-the-tree-says"></a>
## What the tree says [#](#what-the-tree-says)
- **CUTLASS is the spine.** `pytorch` (vendored `third_party/cutlass`), `xformers`,
<p>`flash-attention`, `vllm` and `sglang` (`nvidia-cutlass-dsl`) all embed it, and `sycl-tla` is a literal fork retargeted to SYCL/Xe — the clearest "CUDA library → non-CUDA hardware" lineage in the set (`sycl-tla` findings `055a0427` rebase-to-Intel-first, `d54352df` Crescent Island import, `f69bcdfb` BMG G31 support).

- **NCCL forks to AMD.** `rccl` keeps `prims_ll/ll128/simple` and adds ROCm-only `alltoall_gda.h`
(rocSHMEM GPUDirect-Async, `27648b0`), `alltoall_pivot.h`, `msccl_kernel_impl.h`, AINIC (`9f4651f`) and DMABUF handling (`9a443f3`, `3d4813d`). **MSCCL** is the CUDA-side counterpart: it keeps NCCL's primitives and adds an XML/MSCCLang algorithm interpreter (`msccl_interpreter.h`), but has no ROCm/SYCL path, so it is a CUDA communication baseline.

- **Three projects sit on LLVM/MLIR**: `triton` (with `third_party/{nvidia,amd}` backends),
`sycl-compiler` (= `intel/llvm`) and `cuda-tile` (CUDA Tile IR dialect) — the compiler layer where non-CUDA codegen is added.

- **ThunderKittens → MegaKernels** (git submodule): the persistent-megakernel demos are built on
the tile primitives (`megakernels` `f1983a8`).

- **Everything funnels into PyTorch.** `transformers`, `diffusers`, `deepspeed`, `tgi`, `vllm`,
`sglang` all resolve to PyTorch, which is why every vendor's kernel work lands there (`aten/src/ATen/native/{cuda,hip,mps,vulkan,xpu,cpu}` + pinned `third_party/xpu`).
