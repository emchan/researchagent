# Mermaid call graph — Python capability entry points [#](#mermaid-call-graph--python-capability-entry-points)
```
<span class="tok-kw">graph</span> LR
  c0[<span class="tok-str">"get_device_capability()\nsglang · cuda"</span>]
  p0_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c0
  p0_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c0
  p0_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c0
  c1[<span class="tok-str">"get_device_capability()\nsglang · cuda"</span>]
  p1_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c1
  p1_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c1
  p1_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c1
  c2[<span class="tok-str">"get_device_capability()\nsglang · cuda"</span>]
  p2_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c2
  p2_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c2
  p2_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c2
  c3[<span class="tok-str">"get_device_capability()\nsglang · shared"</span>]
  p3_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c3
  p3_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c3
  p3_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c3
  c4[<span class="tok-str">"get_device_capability()\nsglang · shared"</span>]
  p4_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c4
  p4_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c4
  p4_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c4
  c5[<span class="tok-str">"get_device_capability()\nsglang · shared"</span>]
  p5_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c5
  p5_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c5
  p5_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c5
  c6[<span class="tok-str">"get_device_capability()\nsglang · shared"</span>]
  p6_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c6
  p6_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c6
  p6_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c6
  c7[<span class="tok-str">"get_device_capability()\nsglang · rocm"</span>]
  p7_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c7
  p7_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c7
  p7_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c7
  c8[<span class="tok-str">"get_device_capability()\nsglang · xpu"</span>]
  p8_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c8
  p8_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c8
  p8_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c8
  c9[<span class="tok-str">"get_device_capability()\nsglang · cpu"</span>]
  p9_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c9
  p9_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c9
  p9_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c9
  c10[<span class="tok-str">"get_device_capability()\nsglang · cuda"</span>]
  p10_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c10
  p10_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c10
  p10_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c10
  c11[<span class="tok-str">"get_device_capability()\nsglang · shared"</span>]
  p11_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c11
  p11_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c11
  p11_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c11
  c12[<span class="tok-str">"get_device_capability()\nsglang · shared"</span>]
  p12_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c12
  p12_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c12
  p12_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c12
  c13[<span class="tok-str">"get_device_capability()\nsglang · metal"</span>]
  p13_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c13
  p13_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c13
  p13_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c13
  c14[<span class="tok-str">"get_device_capability()\nsglang · npu"</span>]
  p14_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c14
  p14_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c14
  p14_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c14
  c15[<span class="tok-str">"get_device_capability()\nsglang · xpu"</span>]
  p15_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c15
  p15_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c15
  p15_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c15
  c16[<span class="tok-str">"get_device_capability()\nsglang · shared"</span>]
  p16_0[<span class="tok-str">"get_device_info()"</span>] <span class="tok-op">--></span> c16
  p16_1[<span class="tok-str">"is_arch_support_pdl()"</span>] <span class="tok-op">--></span> c16
  p16_2[<span class="tok-str">"_device_supported()"</span>] <span class="tok-op">--></span> c16
  c17[<span class="tok-str">"get_device_properties()\nsglang · shared"</span>]
  p17_0[<span class="tok-str">"_get_compute_capability()"</span>] <span class="tok-op">--></span> c17
  p17_1[<span class="tok-str">"<module>()"</span>] <span class="tok-op">--></span> c17
  p17_2[<span class="tok-str">"<module>()"</span>] <span class="tok-op">--></span> c17
```
