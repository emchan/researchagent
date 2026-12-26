[← Back to main report](#main)

Every vendor number in this book began as a headline. Headlines are optimized for launch events, not for procurement. This chapter audits the major 2026 claims by placing the headline figure next to the most conservative defensible reading, explaining why the headline is bigger, and giving a verdict a buyer can act on. The method is simple: for each claim, ask (1) what exactly is being measured, (2) at what precision, batch, and utilization, (3) whether the comparison baseline is matched, and (4) whether an independent party has reproduced it.

The claim multiplier chart below uses a log scale because the spread between headline and conservative readings spans more than an order of magnitude for some claims and less than 2x for others. A multiplier of 1.0 means the headline equals the most conservative defensible reading; multipliers above 3 should trigger independent verification before any purchase decision.

## Claim multiplier chart: headline vs conservative reading

Ch 25 / Claim multiplier chart

<div class="chart-wrap" style="height:320px"><canvas id="ch25-multiplier" aria-label="Log-scale chart of headline vs conservative reading multipliers for major 2026 vendor claims"></canvas></div>

Reading the chart: the Groq 3 LPU "~150 TB/s vs Rubin HBM 22 TB/s" comparison (~6.8x) is the largest apparent multiplier, but it compares SRAM bandwidth to HBM bandwidth — different memory classes serving different roles, not a like-for-like win. The DDR5 price inflation bar (5.5x, $8.70 → $48 per 16Gb chip, Oct 2025 → Sep 2026) is a market fact rather than a vendor claim, but vendors use it to justify price increases; the conservative reading is that it reflects a supply cycle that TrendForce expects to narrow quarter by quarter into 2027. The MI455X bandwidth bar (1.19x, 23.3 vs 19.6 TB/s) is small but matters: it is an unresolved discrepancy inside AMD's own coverage.

## Claim patterns
Vendor claims fail in recurring, detectable ways. The table below names the patterns, gives a detection test a buyer can run, the matched reading the test should produce, and — the column buyers rarely see — where vendors are *understated*: claims that understate real capability because the vendor's own framing hides the win. The final column is included because an audit that only discounts claims mis-prices the vendors who deserve credit; Ch 25's job is symmetric accuracy, not skepticism theater.

<span class="figure-label">Ch 25 / Claim patterns table (pattern, detection test, matched reading, where vendors are understated)</span>
| Pattern | How to detect it (detection test) | Matched reading | Where vendors are understated |
|---|---|---|---|
| Best-figure selection (sparse/peak headline numbers) | Demand the same precision, batch, and sequence-length distribution as the headline; re-run at dense sustained settings | Usable throughput scales with achieved MFU (commonly 30–50% for large-model serving); sparse-peak EF figures shrink toward dense sustained numbers | Memory-capacity plays: a vendor whose advantage is GB/accelerator (not FLOPs) is understated by FLOPs-first framing — capacity decides which models fit, and fit is binary |
| Substituted bandwidth (spec-sheet TB/s vs measured) | Run a memory-bandwidth benchmark (STREAM-class or HBM-specific) on the delivered part, at the delivered clock, and compare to the spec sheet | Measured bandwidth typically lands below spec-sheet peak; the ratio is the number to carry into decode-throughput models | Dense E-core CPU hosts with many memory channels: aggregate host bandwidth can beat a single-socket spec-sheet comparison because channel count is hidden in per-socket framing |
| Unloaded-system numbers (no contention, single tenant) | Re-benchmark at production concurrency, with noisy neighbors, over a 24 h profile including burst events | Throughput per watt and p99 latency degrade under contention; the unloaded figure is an upper bound, not a planning value | Sandbox density per watt: vendors selling "cores per rack" understate sessions-per-kW at SLA, which is the metric that matters to agent platforms (Ch 16) |
| GW headline vs shipped racks | Classify per Ch 3 / Evidence discipline table: announced vs shipped vs measured; demand registration-statement-class disclosure or shipping dates | Committed power ≠ delivered silicon ≠ metered load; the three numbers diverge by years, not months | Audited disclosures (Cerebras-class): a company that publishes MW in a registration statement is stating a stronger claim than a press release — discount it upward, not downward |
| Peak vs sustained power/throughput | Instrument a sustained 24 h run: power draw, thermal steady-state, throughput decay over hours | Sustained figures sit below peak by the duty-cycle and thermal-throttle delta; rack design must use the sustained figure | Efficiency-optimized parts (e.g., HBM claims of +20% power efficiency): marketing frames them as a feature, but the compounding effect on $/token at scale is the real claim — vendors understate their own economics when they lead with watts instead of dollars |
| Definition shopping (backlog, capex, "deployment") | Demand written definitions: what counts as committed, what ships when, what is recognized as revenue/capex | Definitions move the number more than performance does; two vendors with identical reality can differ 2× on definition | Neocloud liquidity: a neocloud that defines commitments conservatively looks smaller than peers and can be acquired or contracted at a discount — the understatement is a buying opportunity, and the risk is covenant opacity (Ch 23 bust-exposure table) |

## Claim-by-claim audit table

Ch 25 / Claim-by-claim audit table

| Claim | Headline | Why bigger | Matched/independent reading | Verdict |
|---|---|---|---|---|
| NVIDIA Rubin rack FP4 throughput | reported "3.6 EF FP4 per rack, 3.3x GB300 NVL72" (NVIDIA, late 2026) | EF FP4 assumes sparse FP4 peak at 100% accelerator utilization in a synthetic benchmark; real agentic workloads are memory- and latency-bound, not FLOPs-bound | estimate Conservative reading: usable throughput scales with achieved MFU (commonly 30–50% for large-model serving); the 3.3x holds only if GB300 baseline is also measured at the same precision and batch — mixed-precision comparisons inflate ratios | Use the 3.3x as an upper bound for planning only; require a matched-precision bake-off (Ch 22 / Benchmarks for purchase table) before treating it as delivered performance |
| Groq 3 LPU bandwidth advantage | reported "~150 TB/s SRAM bandwidth vs Rubin HBM 22 TB/s" (Groq/NVIDIA materials, 2026) | Compares SRAM aggregate bandwidth to HBM per-GPU bandwidth across different memory hierarchies; ignores capacity (500 MB vs 288 GB) and model-fit constraints | estimate Matched reading: LPU wins decode latency for models that fit its SRAM footprint or a chunked deployment; Rubin wins capacity-bound serving. The two are complements, which is precisely why NVIDIA acquired Groq | Do not read as "LPU beats Rubin"; read as "decode and throughput are separate SKUs" — negotiate both as options (see Ch 21) |
| AWS Graviton5 efficiency | reported "2.3x efficiency vs x86" and "60 TB/s memory bandwidth" (AWS-adjacent coverage) | "Efficiency" undefined (perf/W? perf/$?); 60 TB/s likely aggregates across a multi-instance fleet or mixes cache levels | unverified No independent matched workload found in this research pass; Graviton5 GA spec (192 cores, DDR5 8800 MT/s) implies per-socket bandwidth far below 60 TB/s | Tag unverified; require AWS to define the metric and reproduce it on your workload before relying on it |
| Trainium3SR decode speed | reported "2,200 tok/s/user, 5x vs Trainium3" (AWS re:Invent 2026 preview) | Measured on a specific 1.1T "Ergo" model with SRAM-resident weights — the configuration that maximizes the advantage; preview status means not independently reproducible yet | estimate Conservative reading: 5x is a hardware-class advantage for SRAM-resident decode, not a general serving advantage; capacity-bound workloads fall back to HBM/DDR tiers where the gap narrows | Treat as promising preview; re-test at GA with your model; do not build latency SLAs on preview numbers |
| AMD MI455X memory bandwidth | reported "Up to 23.3 TB/s per GPU" (AMD via Aquanode) vs "19.6 TB/s" (Metirai coverage) | "Up to" language; possible peak-vs-sustained or per-package-vs-per-die counting differences | unverified Discrepancy unresolved in this research pass; both figures come from secondary sources citing AMD materials | Flag in RFPs: require AMD to state sustained bandwidth at production clock; verify with independent benchmark before volume commitment |
| Hyperscaler 2026 capex | reported "Combined $630–740B" (multiple trackers) | Trackers mix guidance vintages, finance leases vs cash capex, and fiscal-year boundaries; Microsoft's figure alone moved $110–190B across the year | estimate Conservative reading: use company guidance with stated definitions, not tracker composites; Microsoft's two cuts (lease reclassification, delivery delays) show headline capex can fall without demand weakness | Cite ranges with definitions (Ch 5 / Market/capex estimates chart); never a single point number |
| Neocloud backlog quality | reported CoreWeave backlog ~$104B; Lambda reportedly ~$50B; Nscale $103.4B contracted | "Backlog" and "contracted value" are company-defined; may include options, terminable contracts, and counterparty-concentrated revenue (CoreWeave ~67% concentration per one source) | unverified Lambda figure is a press report not verified here; comparability further affected by GPU depreciation policy (CoreWeave 6yr vs Nebius 4yr) | Weight backlog by counterparty diversification and depreciation policy; treat neocloud backlog as an estimate of demand, not a guarantee of delivery |
| NVIDIA "~$1T in orders through 2027" | reported Huang, GTC 2026 | Order visibility statements typically include framework agreements, options, and multi-year allocations that may be renegotiated; no audited definition published | estimate Conservative reading: treat as demand sentiment, not booked revenue; cross-check against hyperscaler capex guidance ($630–740B combined) — the two cannot both be exact | Use as a directional demand signal; reconcile against customer-side capex before financing decisions |

## Bake-off protocol: how to convert claims into evidence

The audit above is only useful if it changes behavior. The bake-off protocol is: (1) pick the two claims that most affect your purchase; (2) define the matched measurement (same precision, same batch, same sequence length, same KV policy); (3) run it on both vendors' reference racks with your own agentic trace; (4) record sustained, not peak, numbers; (5) write the result into the contract as an acceptance criterion. Vendors who refuse matched bake-offs are telling you something — tag it and price the risk.

This protocol is deliberately boring. Boring is the point: every inflated headline in the table above became a problem for someone because someone accepted it without a matched measurement. The bake-off converts marketing into an acceptance test.

## What to use: working values for planning

Ch 25 / What to use table

| Quantity | Working value | Basis |
|---|---|---|
| Rubin rack inference throughput for capacity planning | estimate Use 3.6 EF FP4 only as a peak ceiling; plan capacity at 30–50% achieved MFU until bake-off results exist | estimate Writer planning arithmetic from reported peak spec and typical large-model serving MFU ranges; not measured |
| MI455X sustained memory bandwidth | unverified Plan at the lower cited figure (19.6 TB/s) until AMD states sustained bandwidth officially | Conservative reading of the 23.3 vs 19.6 TB/s discrepancy (Ch 25 / Claim-by-claim audit table) |
| Hyperscaler 2026 capex | estimate Use ranges with definitions: Amazon $200–220B, Alphabet $175–205B, Microsoft ~$120–190B, Meta $115–145B; combined $630–740B | Multiple trackers with differing definitions (Ch 21 / Next steps by player table); never a point value |
| Neocloud credit exposure | estimate Underwrite CoreWeave/Nebius debt-to-revenue at ~13–15x annualized as High exposure; diversify and negotiate SLA penalties | Ch 23 / Bust exposure table; company results via trackers |
| Decode-latency SKU strategy | estimate Negotiate Groq 3 LPU / Trainium3SR-class decode as contract options alongside throughput racks; do not pre-commit volume | Ch 21 writer framing; SRAM decode is a complement to HBM throughput, not a replacement |
| HBM/DDR cost trajectory for TCO | estimate Use Appendix E calculator with memory line item flexed ±50%; TrendForce expects 2027 price gains to narrow quarter by quarter | TrendForce HBM bulletin 2026-11-19; DDR5 price path Oct 2025–Sep 2026 (+451%) |

<div style="border:2px solid var(--line, #2a3550);border-radius:10px;padding:12px 16px;margin:1em 0;">
<strong>Takeaways — Ch 25</strong>

- <span class="tag tag-estimate">estimate</span> Headline multipliers above 3x (Rubin 3.3x, Groq bandwidth ~6.8x, AWS 2.3x, Trainium3SR 5x) all compare mismatched baselines; require matched-precision bake-offs before treating any as delivered performance.
- <span class="tag tag-unverified">unverified</span> Two spec discrepancies remain open in this research pass: MI455X bandwidth (23.3 vs 19.6 TB/s) and Crescent Island memory (160 vs 480 GB LPDDR5X); plan at conservative values until vendors publish datasheets.
- <span class="tag tag-estimate">estimate</span> Capex and backlog headlines are definition-dependent; use ranges with stated definitions and underwrite neocloud exposure at ~13–15x debt-to-revenue until filings are checked.

</div>
<div class="takeaways"><strong>Takeaways — Ch 25</strong>

- Headline vendor numbers are optimised for launch events rather than procurement, so they need to be read against the most conservative defensible interpretation.
- Large gaps between headline and conservative readings usually signal mismatched baselines, and matched bake-offs are needed before treating any claim as delivered performance.
- Where specifications disagree between sources, planning should stay at conservative values until vendors publish authoritative datasheets.
- A disciplined bake-off protocol converts claims into evidence, and the resulting working values are what planning should actually use.
</div>
;</section>
<section class="chapter" id="ch26">
