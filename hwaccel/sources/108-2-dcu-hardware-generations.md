# 2. DCU hardware generations [#](#2-dcu-hardware-generations)
- Commercialization timeline: 深算一号 2021, 深算二号 2023, 深算三号 2025,
**深算四号 (DCU-4G) announced 2026-12-14/15 at HAIC 2026** (engineering samples to key customers; no scaled revenue yet).

- DCU-4G flagship S4000: ~290B transistors (vs ~75B on DCU-3G), multi-chiplet
(chiplet) architecture, 288 GB memory at 7.2 TB/s bandwidth, TDP up to 3000 W (was 800 W per Caixin), native FP16/FP8 plus new **MXFP4/NVFP4**, **double-precision units dropped** vs 深算三号 (low-precision focus), HBM and LPDDR memory variants planned (domestic LPDDR version slated 2027).

- Superpod (192 cards, DCU-4G): one-level full interconnect, 1.2 EFLOPS FP4, 55.3 TB
unified-addressed memory, 1.38 PB/s aggregate bandwidth; P/D (prefill/decode) disaggregated deployment over HSL coherent CPU interconnect.

- Performance positioning: Caixin reports 42–64% of Nvidia B300 performance; Tom's
Hardware reports Hygon claiming up to 70% of GB300 "at the cost of efficiency" (Nvidia ~6.49x perf/W lead in FP4). Hygon's stated strategy: single-die parity is process-limited, so close the gap with multi-die interconnect and system-level co-design (chiplet + superpod + cluster).

- Board/marketing identifiers that do not map 1:1 to chip generations in public docs
(keep both naming sets): Z100 / Z100L / 8100, K100 / K100-AI, BW1000 / BW series (BW accelerator observed as gfx936, 80 CUs, 64 GB in field reports).
