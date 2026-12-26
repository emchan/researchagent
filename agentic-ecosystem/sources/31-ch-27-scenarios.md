[← Back to main report](#main)

Scenarios are not forecasts. They are structured "what if" frames that let buyers and financiers test whether their procurement and financing decisions survive being wrong about the future. The six scenarios below — AI boom, AI bust, custom silicon, efficiency shock, supply shock, and financing shock — are drawn from the forces documented in Ch 2 (market forces) and the physical constraints in Ch 10–14. Each scenario is internally consistent; none requires predicting the future, only specifying what observations would confirm it.

The method: for each scenario, state what it looks like in observable terms, what buyers should do, and what vendors should do. Then the 6-card matrix below reveals the full row (observable signals, buyer moves, vendor moves, hedge) on hover, click, or keyboard focus. Scenario likelihoods are deliberately not stated as point probabilities in this chapter; the judgmental likelihood-vs-impact view lives in Ch 29 / Risk bubble chart, tagged estimate.

## Scenario strategic moves table

Ch 27 / Scenario strategic moves table

| Scenario | What it looks like | Buyers should | Vendors should |
|---|---|---|---|
| AI boom (sustained) | estimate Hyperscaler capex holds at $630–740B+ (Ch 21); neocloud backlogs convert (CoreWeave $104B); grid queues partially clear (PJM realization ~49% vs ERCOT ~7%, Ch 10 research); Rubin/Helios ship on cadence; memory prices keep climbing (HBM ASP +121–122% YoY 2027F) | Lock multi-year capacity with delivery penalties; pre-pay for HBM4-constrained SKUs; secure power interconnections early (queue position is an asset); qualify two accelerator stacks to preserve leverage | Convert backlog to delivered revenue without slipping; manage allocation fairly to avoid burning customers; expand cooling/facility supply chain ahead of demand |
| AI bust (demand air-pocket) | estimate Capex guidance cut repeatedly (as Microsoft already did twice in 2026: lease reclassification + delivery delays); neocloud debt stress (CoreWeave $35.1B debt, $640M/qtr interest, Ch 23); GPU rental prices fall; layoffs spread beyond tech (Ch 26: AI-cited cuts already 142,393 across industries) | Keep contracts short with exit clauses; avoid prepayment; treat vendor backlog announcements as sentiment; buy spot/elastic capacity over committed; watch neocloud credit spreads as the leading indicator | Shift from growth to cash-flow discipline; discount idle capacity; consolidate SKUs; survive on maintenance/renewal revenue |
| Custom silicon wins share | estimate Hyperscaler custom accelerators (TPU, Trainium3 external sales from 2027, Maia status unverified) take 20–30% of inference share; Graviton-class CPUs become default sandbox hosts; NVIDIA/AMD respond with price compression | Design for portability now (Ch 20 stacks): containerized serving, engine-agnostic KV paths, dual-sourcing; negotiate most-favored pricing clauses; treat custom silicon as a pricing lever even if you never use it | Deepen ecosystem moats (CUDA, ROCm); offer interoperability (NVLink Fusion) before customers are forced to leave; bundle software to raise switching costs |
| Efficiency shock | estimate Model/architecture advances (distillation, quantization, MoE, KV-cache efficiency) cut tokens-per-dollar faster than capacity is added; demand for new racks slows while existing racks get reused harder; memory downgrade trend (MI450X 288 GB vs 432 GB) becomes the norm | Over-provision flexibility, not FLOPs: prioritize memory headroom and interconnect for bursty agentic fan-out; buy efficiency roadmaps as contract options; re-benchmark quarterly (efficiency gains compound) | Sell tokens-per-dollar, not racks; publish efficiency curves honestly (Ch 25 audit applies); segment offerings into decode-optimized (SRAM/LPU) and throughput-optimized (HBM) SKUs |
| Supply shock (memory/export) | estimate HBM4 allocation tightens (3–4x wafer area per bit-equivalent; TSV capacity share 23%→29%); export controls tighten further (Ch 6 two-stack market); DDR5 prices already +451% Oct 2025→Sep 2026; CXMT ramp either breaks or fails to break the supercycle | Hedge memory exposure into contracts (price-adjustment clauses); qualify domestic/alternative stacks (Ch 6); hold spares; prefer vendors with multi-supplier HBM agreements | Secure HBM supply with LTAs (Samsung asking $4.5–4.9/Gb for 2027); diversify packaging (CoWoS alternatives); navigate export controls with regional SKUs (China Groq line precedent) |
| Financing shock (credit) | estimate Neocloud debt markets tighten (CoreWeave/Nebius debt-to-revenue ~13–15x annualized, Ch 23); anchor-customer concentration (~67% CoreWeave) becomes a repricing event; depreciation-policy divergence (6yr vs 4yr) hides margin gaps until it doesn't | Diversify across neoclouds and hyperscalers; read filings not press releases (depreciation policy, customer concentration); negotiate step-in rights and data/portability escrow | Term out debt before windows close; convert commitments to contracted revenue; disclose depreciation policy clearly to keep comparability |

## Scenario matrix: 6-card interactive infographic

Ch 27 / Scenario matrix infographic

<div class="cards" role="list" aria-label="Scenario matrix">
<div class="card" role="listitem" tabindex="0" data-detail="AI BOOM — Observable signals: capex guidance raised again; HBM ASP keeps climbing (+121–122% YoY 2027F per TrendForce); neocloud backlog conversion accelerates; grid queues partially clear. Buyer moves: multi-year locks with delivery penalties; pre-pay for constrained SKUs; secure queue position. Vendor moves: deliver on cadence; manage allocation. Hedge: even in boom, keep a bust clause — guidance has already been cut twice in 2026 (Microsoft).">### AI boom <span class="tag tag-estimate">estimate</span>Signals: capex up, memory prices up, backlog converts. Moves: lock capacity, secure power. Hedge: keep exit clauses.
</div>
<div class="card" role="listitem" tabindex="0" data-detail="AI BUST — Observable signals: repeated guidance cuts; neocloud credit spreads widen; GPU rental prices fall; AI-cited layoffs spread to non-tech (already 142,393 across industries per Challenger). Buyer moves: short contracts, exit clauses, spot over committed, no prepayment. Vendor moves: cash-flow discipline, discount idle capacity. Hedge: bust is partially priced already — Microsoft's FY26 guidance moved $110–190B across the year on definitions, not demand alone.">### AI bust <span class="tag tag-estimate">estimate</span>Signals: guidance cuts, credit stress, rental price falls. Moves: short contracts, spot buying. Hedge: definitions ≠ demand.
</div>
<div class="card" role="listitem" tabindex="0" data-detail="CUSTOM SILICON WINS — Observable signals: Trainium3 external sales ship (2027); TPU share grows in inference; Graviton-class CPUs dominate sandbox hosts; NVIDIA/AMD price-compress. Buyer moves: portability by design (Ch 20), dual-sourcing, MFN clauses. Vendor moves: ecosystem moats, NVLink Fusion interop, software bundling. Hedge: custom silicon share gains are slow when software maturity lags — watch compiler/runtime evidence, not announcements.">### Custom silicon <span class="tag tag-estimate">estimate</span>Signals: external Trainium sales, TPU share, ARM host dominance. Moves: portability, dual-source. Hedge: software maturity gates share.
</div>
<div class="card" role="listitem" tabindex="0" data-detail="EFFICIENCY SHOCK — Observable signals: tokens-per-dollar improves faster than rack counts grow; memory downgrades become normal (MI450X 288 GB); KV offload to cheap tiers spreads. Buyer moves: buy memory headroom and interconnect flexibility, not peak FLOPs; re-benchmark quarterly. Vendor moves: sell tokens-per-dollar; honest efficiency curves; decode vs throughput SKU split. Hedge: efficiency compounds — a 2x/year software gain erases hardware roadmap advantages within two years.">### Efficiency shock <span class="tag tag-estimate">estimate</span>Signals: $/token falls faster than racks grow. Moves: flexibility over FLOPs. Hedge: compounding software gains.
</div>
<div class="card" role="listitem" tabindex="0" data-detail="SUPPLY SHOCK — Observable signals: HBM4 allocation tightens; DDR5 keeps inflating (+451% already); export controls expand; CXMT ramp stalls or surges. Buyer moves: price-adjustment clauses, alternative stacks (Ch 6), spares, multi-supplier vendors. Vendor moves: LTAs (Samsung $4.5–4.9/Gb 2027 asking), packaging diversification, regional SKUs. Hedge: memory is the pacing item — every rack design in Ch 15 assumes memory availability that is not guaranteed.">### Supply shock <span class="tag tag-estimate">estimate</span>Signals: HBM/DDR prices, export controls. Moves: hedge memory, qualify alternatives. Hedge: memory gates every design.
</div>
<div class="card" role="listitem" tabindex="0" data-detail="FINANCING SHOCK — Observable signals: neocloud debt repricing (CoreWeave $35.1B debt, $640M/qtr interest; Nebius $8.5B); concentration disclosures (CoreWeave ~67%); depreciation-policy divergence (6yr vs 4yr) surfaces margin gaps. Buyer moves: diversify providers, read filings, escrow/portability clauses. Vendor moves: term out debt early, convert commitments, disclose policy. Hedge: neocloud failure is survivable for buyers with portable workloads — which is exactly why portability clauses matter before, not after.">### Financing shock <span class="tag tag-estimate">estimate</span>Signals: credit repricing, concentration disclosure. Moves: diversify, escrow. Hedge: portability before failure.
</div>
</div>

## Scenario detail: build/avoid and fund/stop

Ch 27 / Scenario detail tables

| Decision | Build into the plan | Avoid / stop | Rationale |
|---|---|---|---|
| Capacity commitment | estimate Shorter terms with delivery penalties and step-in rights; dual-vendor qualification (e.g., Rubin + Helios) before volume commitment | Multi-year prepayment for unreleased silicon (Kyber/NVL576 specs "in flux"; no official 2026 spec sheet) | Survives bust and financing shock; costs a premium that is cheaper than stranded capacity |
| Power and facilities | estimate Queue position acquisition (interconnection rights are appreciating assets in constrained markets: PJM capacity caps $325–333/MW-day) | Assuming queue = power (ERCOT realization ~7% vs PJM ~49% — market-dependent) | Power, not chips, is the pacing item in several markets (Ch 10 research) |
| Memory strategy | estimate Memory headroom in host configs (CXL/DDR5 tiers for KV offload); price-adjustment clauses in RFPs | Fixed-price long contracts denominated in HBM-heavy SKUs without adjustment clauses | HBM ASP forecast +121–122% YoY into 2027; DDR5 +451% in 11 months — fixed memory pricing is a vendor option you are selling cheap |
| Vendor financing exposure | estimate Diversify neoclouds; monitor debt/revenue (~13–15x annualized for CoreWeave/Nebius) and concentration (~67%) | Sole-source dependence on a single leveraged neocloud for production traffic | Ch 23 / Bust exposure table: High-rated rows are where systemic risk concentrates |
| Software portability | estimate Engine-agnostic serving (vLLM/SGLang/TensorRT-LLM abstraction), containerized sandboxes, portable KV paths (Ch 20) | Deep proprietary integration before a second stack is qualified | Portability is the only hedge that works across all six scenarios simultaneously |

## Vendor scenarios: 10-card grid

Ch 27 / Vendor scenarios infographic

<div class="cards" role="list" aria-label="Vendor scenarios grid">
<div class="card" role="listitem" tabindex="0" data-detail="NVIDIA — most positive scenario: sustained boom; Rubin ships on cadence; Groq decode line captures low-latency niche; NVLink Fusion becomes the interop standard. Most negative: Kyber slips to 2028 + DOJ structural remedy + memory costs compress customer budgets toward AMD/custom. No-regret move (NVIDIA): keep shipping volume while the moat holds.">### NVIDIA+/− and no-regret view
</div>
<div class="card" role="listitem" tabindex="0" data-detail="AMD — most positive: Helios ships at OpenAI/Meta scale in 2026–2027, ROCm reaches parity for target workloads, MI500 keeps cadence, warrants convert. Most negative: bandwidth/spec discrepancies erode trust; ROCm stays a generation behind; anchor deals prove to be hedges not commitments. No-regret move (AMD): publish sustained (not peak) specs and independent benchmark access.">### AMD+/− and no-regret view
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Intel — most positive: Clearwater Forest wins the sandbox/host CPU market as ARM share grows (TrendForce: ARM taking 'much larger share'); Crescent Island fills the low-power inference niche; SambaNova split ships. Most negative: 18A yield issues; GPU line credibility never recovers after Falcon Shores cancellation. No-regret move (Intel): win the CPU host role regardless of accelerator winner.">### Intel+/− and no-regret view
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Arm/AWS — most positive: Graviton5 becomes default host; Trainium3 external sales open a silicon business (&gt;$25B run-rate base); Trainium3SR defines SRAM decode. Most negative: vendor-adjacent efficiency claims fail customer workloads; external Trainium sales stall; ARM software gaps (no SME) cap on-CPU inference. No-regret move (AWS): Nitro/Graviton integration deepens regardless of accelerator outcome.">### Arm / AWS+/− and no-regret view
</div>
<div class="card" role="listitem" tabindex="0" data-detail="CoreWeave — most positive: backlog ($104B) converts, credit markets stay open, concentration resolves into investment-grade terms. Most negative: debt service ($640M/qtr interest) outruns backlog conversion; customers multi-home away. No-regret move (buyer): negotiate step-in rights and portability escrow before concentration bites.">### CoreWeave+/− and no-regret view
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Nebius — most positive: Meta ($27B incl. $15B option) and MSFT (~$19.4B) commitments convert; Vineland 300MW builds on time. Most negative: $8.5B debt against $190M quarterly loss; option structures prove one-sided. No-regret move (buyer): diversify across CoreWeave/Nebius/Nscale.">### Nebius+/− and no-regret view
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Hyperscalers (MSFT/AMZN/GOOG/META) — most positive: capex ($630–740B combined) buys durable cost advantage via custom silicon + owned capacity. Most negative: guidance cuts prove demand fragility; stranded assets if efficiency shock arrives. No-regret move (buyer): hyperscaler commitments are a pricing benchmark even when you buy elsewhere.">### Hyperscalers+/− and no-regret view
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Memory suppliers (SK Hynix/Samsung/Micron) — most positive: HBM ASP +121–122% YoY, HBM4 mainstream 2027 (51% of shipments). Most negative: CXMT ramp breaks the supercycle; 2027 price gains narrow quarter by quarter (TrendForce). No-regret move (buyer): LTAs with price-adjustment clauses in both directions.">### Memory suppliers+/− and no-regret view
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Neocloud tier-2 (Nscale $103.4B contracted, Lambda ~$50B press-reported) — most positive: contracted value converts, credit opens. Most negative: disclosure is thin (debt/revenue unknown), so a sector repricing hits them first. No-regret move (buyer): demand filings-equivalent disclosure before commitment.">### Tier-2 neoclouds+/− and no-regret view
</div>
<div class="card" role="listitem" tabindex="0" data-detail="Coverage gap — what this grid cannot tell you: Microsoft Maia 2 and OpenAI Titan (Talomon) custom-silicon status were not researched in this pass (Ch 21 open questions); job-posting mixes for AMD/Intel/Arm directly were not read (Ch 26 caveat); Lambda/Nscale debt figures are unverified. A complete scenario analysis needs these filled before financing decisions.">### Coverage gapUnresolved: Maia 2, OpenAI Titan, tier-2 neocloud debt, AMD/Intel posting mixes
</div>
</div>

The vendor grid above is a decision aid, not a prediction market. Its purpose is to force the question "what would I do if this vendor's negative scenario arrived?" — and the honest answer for most rows is the same: portability, diversification, and contract terms written before leverage is needed, not after.

<div style="border:2px solid var(--line, #2a3550);border-radius:10px;padding:12px 16px;margin:1em 0;">
<strong>Takeaways — Ch 27</strong>

- <span class="tag tag-estimate">estimate</span> Portability is the only hedge that works across all six scenarios; every other hedge (short terms, diversification, power queue position) protects one scenario family.
- <span class="tag tag-reported">reported</span> Two 2026 events already demonstrate scenario friction inside the year: Microsoft's capex guidance moved ~$110–190B on definition changes, and memory prices inflated +451% (DDR5) in 11 months — write adjustment clauses accordingly.
- <span class="tag tag-unverified">unverified</span> Coverage gaps remain: Maia 2 / OpenAI Titan status, tier-2 neocloud debt, and AMD/Intel/Arm posting mixes could not be checked in this pass and are flagged in the coverage-gap card.

</div>
<div class="takeaways"><strong>Takeaways — Ch 27</strong>

- Scenarios are structured what-if frames for testing decisions, not forecasts to be believed or traded on directly.
- The frames span boom and bust conditions alongside custom-silicon shifts, efficiency shocks, supply shocks, and financing shocks.
- Portability is the hedge that works across the scenario set, while narrower hedges mainly protect against particular families of disruption.
- The vendor grid forces the practical question of what to do when a supplier's negative scenario arrives, and contract terms written early are the reliable answer.
</div>
;</section>
<section class="chapter" id="ch28">
