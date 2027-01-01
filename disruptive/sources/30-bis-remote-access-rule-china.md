# The BIS remote-access rule (Nov 2026) and the China market realignment it accelerated

**Problem statement.** Until late 2026, export control leaked through a side door: advanced US chips lawfully exported to overseas data centers could be *rented* to Chinese companies as remote compute. The Nov 19 2026 BIS interim final rule (IFR) closed that door with an end-use license requirement (§744.24) plus destination licenses for five transit hubs (§742.6), while Congress moved again in December (Export Controls Modernization Act of 2026). This chapter records the rule mechanics, the measured China-market realignment they accelerated, and the global supply-chain effects — with every figure tied to a dated source.

## How it works (mechanism, quantified)

**The rule.** The IFR (published Federal Register Nov 19 2026; comments open to Jan 19 2027) amends the EAR two ways: (1) §744.24 — no license-free export/reexport/in-country transfer of advanced SI items to *any* data center worldwide that provides or will provide access to more than **12,000,000 aggregate total processing performance (TPP)** to or for companies headquartered in Country Group D:5 (China) or Macau; (2) §742.6 — destination-based license requirements for **Indonesia, Malaysia, Singapore, Thailand, Brazil**, with an exclusion for US-headquartered customers conditioned on monthly reporting. CSIS converts the threshold: 12M TPP ≈ **750 H200-class GPUs** or ~42 Vera Rubin NVL72 racks. The "knowledge" standard shifts compliance burden onto exporters: to disclaim knowledge you must hold KYC information about the foreign data center's customers; a refusal to provide it is a presumptive red flag. Data centers already serving D:5 above the threshold got a **90-day grace period (to Feb 17 2027)**; activity starting after Nov 19 2026 has none.

**The December escalation.** On Dec 21 2026 Congress passed the Export Controls Modernization Act of 2026: geographic verification mechanisms in exported chips, higher penalties for violations, and further curbs on ASML equipment access (EU expressed regret); it awaited presidential signature at the time of writing. Days earlier (Dec 15), Trump said at a Miami dinner that the US was willing to export more chips; Treasury Secretary Bessent outlined a proposed line — H200 and less powerful chips sellable to China, more advanced processors not (Caixin). The rule thus landed inside a faster-moving policy environment than any prior control round.

## Current state of the market (2026, measured)

**China share collapse.** IDC (via Reuters, Oct 13 2026): Nvidia shipped 678,000 AI accelerators into China in H1 2026, **down 44% YoY**, share **34%**; Huawei shipped 572,000, share **28%**. Nomura (via Caixin, Nov 30): domestic suppliers reach ~two-thirds of China shipments in 2026; Nvidia 55% (2025) → ~34% (2026). Reuters (Dec 1-2 2026): Tencent, Alibaba and ByteDance are redirecting part of their 2027 Nvidia budgets to domestic alternatives (Tencent may redirect up to half). Huawei: >1M Ascend chips shipped in 2026, computing revenue >100B yuan; DeepSeek reports its Ascend 950DT deployment handling substantial real-world inference traffic, and V4.1-Flash jointly trained on Nvidia GPUs **and** Ascend — the first documented domestic participation in frontier training (Caixin, Dec 21). UBS forecasts domestic accelerators at 83% of China's market in 2027 and 88% in 2028, with supply shortfalls of 20%/30%. China Mobile's 26.6B-yuan procurement package shortlisted seven bidders, all Ascend partners; its 2027 compute budget is 100B yuan.

**Global effects.** TrendForce (Dec 23 2026) cut global AI-server shipment growth to **28–29% YoY in 2027** and ~8% in 2028, citing the remote-access rule among three factors. Bloomberg (Dec 10 2026): China black-market chip prices **+30%** after the curbs. CNBC (Dec 3 + Dec 18 2026): GPUs once intended for Chinese renters remarketed to other buyers; Nvidia now asks neoclouds to vet downstream customers and report suspected violations, with expected shipment delays. TSMC suspended some previously permitted orders for Chinese designers after the rule (CNA, Dec 9).

**China's counter-move.** Oct 2026: China added 23 AI technologies — including large models, agent technologies, and AI/memory chip design technology — to its own export-restriction catalog (CRS R48642, Dec 3 2026). MOFCOM (Dec 22 2026) warned of countermeasures against "frantic" US restrictions; antitrust reviews have reportedly scuttled US semiconductor deals in China (CRS).

## Key players / vendors

| Player | Position after the rule | Evidence |
|---|---|---|
| Nvidia | China share 34% (H1 2026, -44% YoY units); compliance program now audits neocloud downstream customers | IDC/Reuters; CNBC |
| Huawei (Ascend) | 28% China share; >1M chips in 2026; first domestic chips in frontier training (DeepSeek V4.1-Flash) | IDC/Reuters; Caixin |
| Tencent/Alibaba/ByteDance | redirecting 2027 budgets to domestic chips | Reuters Dec 1-2 2026 |
| SE Asia + Brazil DCs | lose Chinese offtakers above 12M TPP; remarket capacity | TrendForce; CNBC |
| SMIC/CXMT/domestic litho | the 2028 self-sufficiency path (expanded SMIC production, CXMT HBM, domestic machines) | Caixin cover story |

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| Remote-access threshold | 12M aggregate TPP ≈ 750 H200s / ~42 Vera Rubin NVL72 | CSIS; BIS FAQ |
| Grace period to Feb 17 2027 | existing D:5 remote access >threshold | BIS FAQ |
| Destination-license countries | Indonesia, Malaysia, Singapore, Thailand, Brazil | §742.6; Arnold & Porter |
| Nvidia China share H1 2026 | 34% (678k units, -44% YoY) | IDC via Reuters |
| Huawei China share H1 2026 | 28% (572k units) | IDC via Reuters |
| Domestic share forecast | 83% (2027), 88% (2028); shortfalls 20%/30% | UBS via Caixin |
| Black-market price effect | +30% | Bloomberg Dec 10 2026 |
| 2027 AI-server growth cut | 28–29% YoY (from prior forecast) | TrendForce Dec 23 2026 |
| China Mobile procurement | 26.6B yuan, 7/7 bidders Ascend partners | Caixin/chinadaily |

## Gaps and open questions

- The Export Controls Modernization Act's final text (geographic verification, ASML curbs) was pending signature at writing; its operational effect on H1 2027 supply is unmeasured.
- Bessent's proposed H200-and-below line for China is a proposal, not a rule; no effective date published.
- Ascend training parity (V4.1-Flash joint training) is vendor/press-reported; independent benchmark parity vs Blackwell remains open (Omdia: Ascend ~two generations behind on leading-edge fabrication access).

## Takeaways

- The rule converted an end-run (remote rental) into a licensed end-use, pushing compliance down the chain to exporters, neoclouds and cloud providers — and accelerating the China domestic-substitution curve that was already bending (34% Nvidia share by H1 2026).
- China's market is bifurcating: inference migrates to Ascend first, training follows last and slowest; the 2027-2028 domestic-share forecast (83-88%) implies a supply shortfall, not abundance.
- Global supply-chain forecast uncertainty (TrendForce's cut) is now policy-driven, not demand-driven: 2H27-2028 orders hinge on rule text and signature, not on model demand.

## Cross-links

- `isagent` ch17 (ISA feature gaps) and ch28 (cyber models): the compliance/verification burden this rule creates is itself an agent-workload shift.
- `agentomics`: TCO models absorb control-driven price premia (black-market +30%) as a cost lever.
- `disruptive` ch07/ch08 (security of AI code; bug markets): export-driven supply scarcity raises the value of both vulnerability discovery and patching.
- `appendix/11-gvisor-vs-user-mode-linux.md`: isolation substrates are the classical analogue of end-use licensing — boundaries enforced where the trust boundary actually is.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | Federal Register: Addressing Remote Access to Advanced Semiconductors (Nov 19 2026) — https://www.federalregister.gov/documents/2026/11/19/2026-23529/addressing-remote-access-to-advanced-semiconductors | government | §744.24 end-use rule; 12M TPP threshold |
| 2 | BIS: Remote Access Rule FAQ (updated Dec 1 2026) — https://media.bis.gov/media/documents/faq-12.1.2026.pdf | government | 90-day grace to Feb 17 2027; no grace for new activity |
| 3 | CSIS: New Export Controls on Remote Access (Nov 18 2026) — https://www.csis.org/analysis/new-export-controls-remote-access-implications-industry-and-competition-china | analyst | 12M TPP ≈ 750 H200s / ~42 Vera Rubin NVL72; comparison to AI Diffusion rule |
| 4 | Arnold & Porter: BIS IFR advisory (Dec 9 2026) — http://www.arnoldporter.com/en/perspectives/advisories/2026/12/bis-interim-final-rule-restricts-remote-access-to-advanced-semiconductors | law firm | §742.6 country list; KYC/red-flag mechanics |
| 5 | TrendForce: 2027 AI server shipment growth cut (Dec 23 2026) — http://www.trendforce.com/presscenter/news/20261223-13370.html | market | 28–29% (2027), ~8% (2028); three risk factors |
| 7 | CNBC: How the crackdown is reshaping Nvidia's China market (Dec 3 2026) — https://www.cnbc.com/2026/12/03/nvidia-china-chip-access-rules.html | press | remarketing of Chinese-renter capacity |
| 8 | CNBC: Nvidia asks AI cloud firms to vet downstream customers (Dec 18 2026) — https://www.cnbc.com/2026/12/18/nvidia-ai-cloud-compliance.html | press | compliance program; shipment delays |
| 9 | Reuters: Nvidia's China share falls as Huawei closes gap (Oct 13 2026) — https://www.reuters.com/business/retail-consumer/nvidias-china-ai-chip-share-falls-huawei-closes-gap-report-finds-2026-10-13 | press | IDC: 34% vs 28%; 678k vs 572k units |
| 10 | Reuters: Tencent, Alibaba, ByteDance shift budgets to domestic chips (Dec 1-2 2026) — https://reut.rs/4AgjhSN | press | 2027 budget redirection |
| 11 | Reuters: How Nvidia's China turnaround is threatened (Nov 23 2026) — https://www.reuters.com/5f374b32b07b/world/china/how-nvidias-billion-dollar-turnaround-china-is-threatened-by-huangs-exit-2026-11-23 | press | China/HK revenue trajectory; order cancellations |
| 13 | AP: China warns of possible retaliation (Dec 22 2026) — https://apnews.com/article/29ab5417399aa13a38c2d23db64baa0e | press | MOFCOM statement; Export Controls Modernization Act contents |
| 14 | Xinhua: China vows countermeasures (Dec 22 2026) — https://english.news.cn/20261222/b41e6ee68d1e49c3ac4b854b641fe68e/c.html | state press | official countermeasure language |
| 15 | CRS: U.S. Export Controls and China: Advanced Semiconductors (Dec 3 2026) — https://www.congress.gov/crs_external_products/R/PDF/R48642/R48642.10.pdf | government | China's Oct 2026 export-control catalog (+23 AI technologies); antitrust reviews |
| 16 | CNA: Can China remain competitive in AI without advanced chips? (Dec 9 2026) — https://www.channelnewsasia.com/east-asia/us-china-ai-chip-curbs-nvidia-security-6598876 | press | TSMC order suspensions; Nomura two-thirds; Omdia generation gap |
| 17 | China Daily: Developers pivoting to domestic AI chips (Dec 22-23 2026) — https://www.chinadaily.com.cn/a/202612/23/WS6b2b050ce4b03ebf851a3d63.html | state press | Huawei-DeepSeek/Kimi/MiniMax partnerships; China Mobile bids |

### Paywalled

*Full text requires a subscription or payment; kept here for provenance (moved 2027-01-01).*

| # | Reference | Type | What it supports |
|---|---|---|---|
| 6 | Bloomberg: Nvidia chip prices jump 30% in China black market (Dec 10 2026) — http://www.bloomberg.com/news/articles/2026-12-10/nvidia-chip-prices-jump-30-in-china-black-market-after-us-curbs | press | +30% black-market prices |
| 12 | Caixin Global cover story: China races to rebuild its chip supply chain (Dec 21 2026) — https://www.caixinglobal.com/2026-12-21/cover-story-chinas-ai-industry-races-to-rebuild-its-chip-supply-chain-102517386.html | press | Bessent proposed line; Ascend training (V4.1-Flash); UBS 83/88%; China Mobile 26.6B yuan |
| 18 | DigiTimes: CXMT backs plasma light-source developer as Huawei explores DUV multipatterning (Dec 31 2026; headline + dek + lede visible, full article paywalled) — https://www.digitimes.com/news/a20261231PD220/cxmt-huawei-duv-technology-advanced-process.html?chid=10 | trade press | China advanced-process push: CXMT stake in plasma light-source developer Hangzhou Yunqi Jiyao; Huawei2022 metal-interconnect patent read for multipatterning |

