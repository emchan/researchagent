# Sources [#](#sources-4)
- Hygon announcement 2026-051 (cninfo, 2026-12-14): DCU-4G 深算四号 product notice.- Caixin Global (2026-12-15): DCU-4G / S4000 specs, Sugon 192-chip systems, HySwitch 2.0.- Tom's Hardware (2026-12-16): perf/W vs GB300, 6.49x FP4 lead.- The Paper / 澎湃 (2026-12-15): DCU-4G three server classes, double-precision removal,
chiplet + water/diamond cooling, chairman quotes.

- 巨潮资讯 2026 action plan (2026-04): HSL 1.0 opening, 365-model adaptation, 深算三号 commercial.- DTK release notes / manuals (sourcefind.cn): DTK 26.10 (ROCm 7.2 + CUDA 12.9), DTK history.- 光合开发者社区 field guides (2026-08/11/12): DTK stack layers, BW1000 primer, five-layer
environment acceptance, DAS 2.0 / OpenDAS.

- GitHub HYGON-AI/pytorch-das: DTK↔PyTorch version mapping (K100_AI, bw1000).- ACE-Music docs/HYGON_DCU.md: gfx936 BW card field config (DTK 26.10/26.04 matrices).- wilwan01.ai Hygon platform report (2026-09): CPU generations, DCU timeline, HSL vs xGMI
vs PCIe distinction, naming caveats.
</div></section>
<section class="panel" id="dpu-ipu-nic-containers"><div class="doc"><h1 id="bluefield-vs-intel-ipu-vs-amd-nics-with-agentic-containers">BlueField vs Intel IPU vs AMD NICs with agentic containers <a class=perma href="#bluefield-vs-intel-ipu-vs-amd-nics-with-agentic-containers" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
Research note, 2026-12-22. How the three infrastructure vendors' NIC/DPU/IPU products attach to containerized (agent) workloads, and what each vendor's Kubernetes story is. Common frame first, then per vendor, then the agentic mapping.
