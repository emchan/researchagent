[← Back to main report](#main)

Red-teaming is adversarial planning: assume the bad thing happens, then work out who benefits, who loses, and what the rational pre-position is. This chapter covers seven catastrophic frames — bubble burst, credit crunch, local-AI demand destruction, efficiency shock, export/supply shock, power/grid failure, and regulatory shock. Likelihood and impact figures here are judgmental and tagged <span class="tag tag-estimate">estimate</span> throughout; they are ordinals (Low/Medium/High) rather than probabilities, because assigning precise probabilities to catastrophic scenarios without a base rate is false precision.

The red-team verdict column is the actionable output: for each scenario, the option that survives being wrong. Note the asymmetry running through all seven: most catastrophic scenarios are survivable for buyers with portable workloads and diversified suppliers, and unsurvivable-as-written-for for buyers with sole-sourced, deeply-integrated, pre-paid capacity. The scenarios are frames, not fortunes.

## Red-team scenario table

Ch 29 / Red-team scenario table

| Scenario | Likelihood (estimate) | Trigger signals | Rack impact | Companies that benefit | Companies that lose | Verdict / red-team option |
|---|---|---|---|---|---|---|
| 1. AI bubble burst (demand air-pocket) | estimate Medium over 24 months; partial in 2026 already (Microsoft guidance churn, 162k–210k tech cuts) | Capex guidance cuts spreading across hyperscalers; GPU rental spot prices falling; neocloud credit spreads widening; AI-cited layoffs spreading beyond tech (already 142,393 across industries per Challenger) | estimate Oversupply of H100/H200/B200-class capacity; rental price collapse 30–60% (estimate, pattern from prior compute cycles); new rack orders deferred, not cancelled | Buyers with short contracts (spot leverage); efficiency-focused vendors; second-hand capacity buyers | Leveraged neoclouds (CoreWeave $35.1B debt); pre-paid committed buyers; memory suppliers at peak contracts | Keep exit clauses; avoid prepayment; treat backlog headlines as sentiment. Bust is survivable for flexible buyers — that is the whole point of Ch 27. |
| 2. Credit crunch (neocloud funding freeze) | estimate Medium; conditions already visible (CoreWeave debt/revenue ~13–15x annualized; interest $640M/qtr) | Neocloud bond spreads gapping; equity raises diluting; anchor customers renegotiating commitments (Nebius Meta $15B option structure); depreciation-policy scrutiny | estimate Capacity delivery delays; stranded orders at tier-2 neoclouds; hyperscaler capture of distressed contracts | Hyperscalers with investment-grade balance sheets; buyers able to step into distressed contracts | Tier-2 neoclouds (Nscale, Lambda — disclosure thin); leveraged builders | Diversify providers; negotiate step-in rights and escrow before concentration bites; read filings, not press releases. |
| 3. Local-AI demand destruction (buyer-side efficiency) | estimate Medium-high; partially observed (Anthropic study: ~2/3 of 58 interviewed companies said AI reduced hiring; Microsoft HR roles 24 of 2,321) | Buyer-side headcount freezes attributed to AI; on-prem inference refresh cycles stretching; token prices falling faster than volume grows | estimate Enterprise on-prem racks (Ch 15 Design D) shrink or consolidate; CPU-heavy sandbox racks grow relative to GPU racks; utilization targets rise on installed base | CPU/sandbox host vendors (Intel Clearwater Forest, Graviton5); efficiency software layers; used-GPU market | Premium inference-only vendors; buyers who over-built for projected token growth | Buy flexibility (memory headroom, interconnect) over peak FLOPs; re-benchmark quarterly as efficiency compounds. |
| 4. Efficiency shock (algorithmic step-change) | estimate Medium; arrives in steps, not smoothly | Sudden tokens-per-dollar improvement (2x+ in a release cycle); memory downgrades becoming the norm (MI450X 288 GB pattern); KV-offload tiers spreading | estimate Installed racks reused harder; marginal rack demand dips for 2–4 quarters then re-accelerates at higher density; power-per-token becomes the sales metric | Vendors selling tokens-per-dollar honestly; software/efficiency layers; buyers with flexible memory configs | Vendors whose roadmap advantage is pure FLOPs; buyers locked into fixed-memory SKUs | Contract efficiency roadmaps as options; prefer vendors publishing sustained (not peak) specs (Ch 25 protocol). |
| 5. Export/supply shock (memory + controls) | estimate Medium-high; supply tension already priced (DDR5 +451% Oct 2025→Sep 2026; HBM ASP +121–122% YoY 2027F) | HBM4 allocation rationing; new control lists; CXMT ramp either breaking or failing the supercycle; China two-stack divergence widening (Ch 6) | estimate Regional SKU fragmentation; lead times extending; rack designs needing re-qualification per region; spares markets emerging | Multi-supplier vendors; domestic stack vendors (Ch 6); memory suppliers during allocation | Sole-source buyers; regions cut off from both stacks; vendors with single-foundry dependence | Hedge memory with adjustment clauses both directions; qualify alternative stacks before they are needed, not after. |
| 6. Power/grid failure (interconnection stall) | estimate High in constrained markets (ERCOT realization ~7%; PJM capacity caps binding at $325–333/MW-day) | Queue realization rates staying low; capacity prices hitting caps; local moratoria on data-center load; bridge-power costs rising | estimate Rack deployments delayed 12–36 months in worst markets; 800 VDC designs (Kyber-class) arriving to facilities not ready for them; air-cooled fallback designs proliferating | Owners of energized queue position; on-site generation developers; air-cooled dense-CPU designs (Ch 15 Design E) | Developers without power positions; liquid-cooled-first vendors in air-cooled facilities; neoclouds with power-contingent contracts | Acquire or lease queue position early; it is the appreciating asset. Design racks that survive both 120 kW liquid and derated air modes. |
| 7. Regulatory shock (antitrust + AI law) | estimate Medium; probes already live (NVIDIA DOJ antitrust reported Sept 10, 2026; EU AI Act phases in) | DOJ remedy proposals; NVLink licensing mandates; regional AI-law enforcement accelerating; procurement restrictions on vendor origin | estimate Forced interop (NVLink Fusion widening); regional compliance racks duplicating capacity (Ch 7); audit/logging overhead becoming a rack-design constraint | Compliance-tooling vendors; second-source suppliers benefiting from forced interop; portable-stack buyers | Moat-dependent vendors under remedy; sole-source integrators; vendors slow on residency compliance | Build for interop and portability now; regulatory shock rewards buyers who can move and punishes those who cannot. |

## Risk bubble chart: judgmental likelihood vs impact

Ch 29 / Risk bubble chart

<div class="chart-wrap" style="height:320px"><canvas id="ch29-risk-bubble" aria-label="Bubble chart of catastrophic scenarios by judgmental likelihood and impact; bubble size indicates severity"></canvas></div>

Bubble positions are ordinal judgments by the writer, not measured frequencies: "High" likelihood for power/grid failure reflects observed queue-realization gaps (ERCOT ~7% vs PJM ~49%), not a forecast. Bubbles that overlap (1 and 2; 5 and 6) are the ones most likely to arrive together — a credit crunch typically follows a demand air-pocket, and supply shocks compound power stalls. The chart's value is in the ordering, not the coordinates.

## Red-team scenarios: 7-card infographic

Ch 29 / Red-team scenarios infographic

<div class="cards" role="list" aria-label="Red-team scenarios">
<div class="card" role="listitem" tabindex="0" data-detail="Winners: flexible buyers, efficiency vendors, used-GPU market. Losers: leveraged neoclouds, pre-paid buyers, peak-contract memory buyers. Likelihood Medium / Impact Catastrophic (estimate). Full row: spot leverage wins; committed pre-payment loses; verdict — exit clauses always.">### 1. Bubble burst <span class="tag tag-estimate">estimate</span>**Winners:** spot buyers. **Losers:** leveraged neoclouds.
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Winners: investment-grade hyperscalers, step-in buyers. Losers: tier-2 neoclouds (Nscale, Lambda — thin disclosure), leveraged builders. Likelihood Medium / Impact Catastrophic (estimate). Full row: credit freeze delays capacity 12–24 months in worst cases; verdict — diversify providers now.">### 2. Credit crunch <span class="tag tag-estimate">estimate</span>**Winners:** hyperscalers. **Losers:** tier-2 neoclouds.
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Winners: CPU/sandbox host vendors (Clearwater Forest, Graviton5), efficiency software, used-GPU market. Losers: premium inference-only vendors, over-built enterprises. Likelihood Medium-high / Impact Major (estimate). Full row: Anthropic study (58 interviews): ~2/3 of companies said AI reduced hiring; Microsoft HR roles 24 of 2,321.">### 3. Local-AI demand destruction <span class="tag tag-estimate">estimate</span>**Winners:** host-CPU vendors. **Losers:** premium inference-only.
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Winners: tokens-per-dollar sellers, flexible-memory buyers. Losers: FLOPs-roadmap vendors, fixed-SKU lock-ins. Likelihood Medium / Impact Severe (estimate). Full row: arrives in steps; 2–4 quarter marginal-rack dip then re-acceleration at higher density.">### 4. Efficiency shock <span class="tag tag-estimate">estimate</span>**Winners:** efficiency sellers. **Losers:** pure-FLOPs roadmaps.
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Winners: multi-supplier vendors, domestic stacks, memory suppliers in allocation. Losers: sole-source buyers, single-foundry vendors. Likelihood Med-high / Impact Severe (estimate). Full row: DDR5 +451% in 11 months is the preview; HBM ASP +121–122% YoY 2027F.">### 5. Export/supply shock <span class="tag tag-estimate">estimate</span>**Winners:** diversified stacks. **Losers:** sole-source buyers.
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Winners: queue-position owners, on-site generation, dense air-cooled CPU designs. Losers: power-contingent contracts, liquid-first vendors in air facilities. Likelihood High in constrained markets / Impact Severe (estimate). Full row: ERCOT realization ~7% vs PJM ~49%; PJM caps $325–333/MW-day.">### 6. Power/grid failure <span class="tag tag-estimate">estimate</span>**Winners:** queue owners. **Losers:** power-contingent contracts.
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Winners: compliance tooling, second sources under forced interop, portable-stack buyers. Losers: moat-dependent vendors under remedy, slow compliance adapters. Likelihood Medium / Impact Major (estimate). Full row: NVIDIA DOJ probe reported Sept 10, 2026; NVLink Fusion as pre-emptive interop.">### 7. Regulatory shock <span class="tag tag-estimate">estimate</span>**Winners:** portable buyers. **Losers:** moat-dependent vendors.
</div>
</div>

The seven cards share one structural lesson: every catastrophic scenario transfers value from committed, sole-sourced, pre-paid positions to flexible, diversified, portable ones. That is not a market prediction; it is the definition of what "catastrophic" means for a buyer of capacity. Red-team planning is cheap precisely because the transfer happens whether or not you plan for it.

<div style="border:2px solid var(--line, #2a3550);border-radius:10px;padding:12px 16px;margin:1em 0;">
<strong>Takeaways — Ch 29</strong>

- <span class="tag tag-estimate">estimate</span> Power/grid failure rates High likelihood in constrained markets (ERCOT ~7% vs PJM ~49% realization); queue position is the appreciating asset — acquire or lease it early.
- <span class="tag tag-estimate">estimate</span> Scenarios 1+2 and 5+6 arrive together more often than apart (credit crunch follows demand air-pocket; supply shocks compound power stalls) — hedge the pairs, not the singles.
- <span class="tag tag-estimate">estimate</span> All likelihood/impact figures are judgmental ordinals, not probabilities; the red-team exercise is useful for ordering options, not for pricing them.

</div>
<div class="takeaways"><strong>Takeaways — Ch 29</strong>

- Red-teaming works by assuming the bad outcome and tracing who benefits, who loses, and what pre-positioning survives being wrong.
- The shared structural lesson is that catastrophic outcomes transfer value from committed, sole-sourced, pre-paid positions toward flexible, diversified, and portable ones.
- Adverse scenarios tend to arrive in compounding pairs, so hedges should be designed for combinations rather than isolated events.
- Judgemental likelihood and impact ordering is useful for ranking options and sequencing preparation, not for pricing risk precisely.
</div>
;</section>
<section class="chapter" id="appA" data-part="Appendices">
