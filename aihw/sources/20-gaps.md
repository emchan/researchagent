# Honest Gaps — What Could Not Be Checked

      <div class="takeaways">
        ### Key Takeaways
        
          - The following items remain open as of the 2026-12-08/09 snapshot; they are listed rather than guessed, per the no-invented-specs rule.
          - Discrepancies between sources (China list membership, Groq deal value, HBM market-share vintages) are preserved, not silently resolved.
          - Vendor-flavored claims (Cerebras "350x/5,400x", ZAM "2–3x capacity, half power", SK Hynix "40% efficiency") are treated as targets until independently measured.
        
      </div>

      <div class="tablewrap scrollmax freeze-first">| Gap | Status | What would resolve it |
|---|---|---|
| Microsoft Maia / Meta MTIA production detail (chip specs, deployment scale) | unverified — not in fact base; catalog-level mentions only (agentic-ecosystem Ch 15) | Vendor hardware manuals, Hot Chips sessions, deployment ledgers |
| Z-Angle Memory silicon specs (cell/protocol/timing, ECC, controller, OS support) | unverified — prototype targeted FY2027, commercialization FY2029; TechInsights reports no technical details published | Intel/SAIMEMORY documentation, OCP disclosures, independent silicon analysis, shipping products |
| Rubin spec-cut rumors (HBM4 pin speed 11.7→9.6 Gbps; NVLink changes; Rubin CPX 168 GB Q1 2027) | unverified — single-source social (Instagram spheron.network); no primary confirmation found within search budget | NVIDIA official spec sheets, supply-chain primary reporting, FCC/regulatory filings |
| Helios per-rack kW (facility power per rack) | unverified — rack figures (31 TB HBM4, ~2.9–3 EF FP4) reported, but per-rack power not in fact base | AMD Helios datasheet, deployment-partner disclosures, liquid-cooling vendor specs |
| Groq deal structure and value ($20B vs $17B; license vs acquisition) | reported with discrepancy — multiple trade sources confirm a ~$20B (Senate/Axios) or $17B (Reuters/NYT) non-exclusive license + key hires, announced Dec 24–25 2025; DOJ probe + Senate inquiry (Warren/Blumenthal, 2026-03-20); Groq 3 LPX (256 LPUs/rack) debuted at GTC 2026 | NVIDIA newsroom primary statement; SEC filings; DOJ/FTC outcome |
| China "secure and reliable" list membership (Cambricon / Baidu Kunlunxin in or out) | unverified — Tom's Hardware/SCMP say NOT on list; presenc.ai says Huawei+Cambricon in, NVIDIA out | Official government publication of the list |
| MI455X CDNA-generation label + official ISA doc revision | Partially resolved — CDNA5 ISA reference guide (823 pp, Jul 2026) confirmed live; LLVM target gfx1250 per AMD statements; MI455X = CDNA5-class per ISA doc title | AMD product page revision history; mainline kernel driver docs |
| CXL open-market availability (Type-3 modules) | reported secondary — hyperscaler-allocated through 2026; open market limited to evaluation (cosolvic) | Vendor price lists, OEM product announcements |
| HBM market-share figures differ by vintage (Q2 2026 vs Q2 2025) | Noted, not resolved — SK 50%/Samsung 33%/Micron 18% (Q2 2026, Counterpoint) vs SK 62%/Samsung 17%/Micron 21% (Q2 2025, patsnap) | Consistent-vintage analyst series |
| TPU Ironwood internal register-file/scratchpad capacities; Trainium3 tile shapes; NVIDIA Blackwell/Rubin tensor-core tile shapes | unverified — "not publicly documented" in available sources | Vendor ISA/programming guides (tensorverify corpus), Hot Chips slides |</div>
      Table GP.1: Honest gaps register. This section is part of the deliverable's evidence appendix; items move out of it only when primary sources are checked.
