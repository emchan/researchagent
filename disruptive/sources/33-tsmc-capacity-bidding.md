# TSMC capacity bidding: who gets rationed, what happens to HBM, and how concentrated the fab stack really is

**Problem statement.** TSMC's leading-edge wafers and CoWoS advanced packaging are the physical substrate of the AI buildout, and access to them is allocated under scarcity. This chapter analyzes how that allocation actually works (it is not quite "bidding"), what each demand scenario does to pricing and access, which vendors get priced out, what happens to HBM supply as the other half of every package, whether the fab stack carries a genuine concentration risk — and which parts of the stack Samsung, Intel, GlobalFoundries and others can actually address versus which parts they cannot.

## How allocation actually works: planning, prepayment, and the chain

**TSMC's stated mechanism is planning, not bidding.** CEO C.C. Wei described a continuous top-down/bottom-up capacity planning process (Q2 2026 call): customers work with TSMC years ahead on multiyear product roadmaps, which TSMC can see through design-in times, and TSMC audits the demand it is shown — checking customers' AI datacenter buildings, locations, and racks to make sure chips will be deployed rather than hoarded into inventory (Q3 2026 call). What TSMC does not publish is the outcome: no customer allocations, no lead times, no packaging prices.

**The buyer side is where it looks like bidding.** NVIDIA's supply-and-capacity commitments reached **$390 billion** in its October 2026 10-Q (mostly memory and manufacturing facilities; $8 billion prepaid assets) — up from $50.3 billion a year earlier, $119 billion in April, and $279 billion in July (NVIDIA 10-Q). TSMC's own balance sheet carried **NT$234.23 billion (~$7.3 billion)** in customer prepayments at end-Q2 2026. Commitments rest on a credible multiyear roadmap, evidence of deployment, and a place in TSMC's plan made long before wafers start — smaller buyers' terms are not public at all.

**The newest lever is prepaying the chain around TSMC.** Because CoWoS is only the middle of the package, capacity is now bought piece by piece, each with its own advance: NVIDIA committed multibillions to substrate makers IBIDEN, Unimicron, Kinsus (3.5× capacity) and Samsung Electro-Mechanics (2.5× substrate capacity over three years), a $1.1 billion advance to tester KYEC, ~$3 billion total to Amkor ($1.5 billion Arizona, $1.3 billion Korea; interposer capacity +300% by end-2028), and multibillion-dollar SPIL Taiwan lines for bumping, interposer fabrication, assembly and test by mid-2029 (NVIDIA releases, July–November 2026). GlobalFoundries agreed to a **$2 billion multi-year deal to make silicon interposers for TSMC's CoWoS ecosystem** in New York (ramp H1 2028). The effect: capacity commitments are distributed across five countries of suppliers, but the design authority and the critical wafers remain at TSMC.

## The 2026–2027 allocation picture (who holds what)

All figures are analyst/trade estimates — TSMC discloses nothing customer-level:

| Customer | 2026 CoWoS (est.) | 2027 CoWoS (est.) | Notes |
|---|---|---|---|
| NVIDIA | ~53–60% (~595–780k wafers) | ~45–49% (987k–1.222M) | Blackwell/Rubin; largest but declining share |
| Broadcom | ~15–22% (~150–300k) | ~484k | Custom ASICs: Google TPU ~90k, Meta ~50k, OpenAI ~10k (2026) |
| AMD | ~9–11% (~105–130k) | ~13–20% (345–530k) | MI355/MI400 + Venice CPUs |
| AWS (via Alchip) | ~50–62k | ~36k | Trainium |
| Marvell | ~55k | ~64–90k | AWS + Microsoft custom chips |
| MediaTek | ~20–40k | ~180k | Much of it Google TPU packaging |
| Everyone else (second-tier AI, dedicated ASIC startups) | **<15%** | shrinking slice | "Scheduling postponed to 2026 or later" |

Total demand: ~1.0–1.4M wafers in 2026 against capacity ramping past 130k wpm (Goldman Sachs: 1.275M in 2026 → 2.73M in 2027, +114% YoY → 3.48M in 2028); 2027 demand estimate ~2.0–2.7M wafers — capacity and demand race each other. The top three (NVIDIA + Broadcom + AMD) hold **>85%**; ASIC share of total demand rises to ~33–37% in 2027. CoWoS-L (the large-interposer variant for flagship accelerators) is the tightest sub-segment.

**Prices are moving with it:** reported 10–20% CoWoS price increases (Commercial Times, October 2026; some coverage says NVIDIA approved them — TSMC unconfirmed), finalized wafer-out increases of 3–6% from January 2027 with the steepest at 2nm/3nm, advanced-node prices reported +5–10% from Q1 2027 with a possible surcharge above committed volumes, equipment lead times stretched to 6–8 months (from 3–6), and Blackwell final test taking ~4× Hopper's time, Rubin ~7× (Nomura). TSMC's utilization sits near 97%.

## Scenarios: what happens in each

**Scenario 1 — Base case: tight through 2028 (most likely).** Capacity grows ~114% in 2027 but demand grows with it; allocation stays concentrated, CoWoS and wafer prices rise as above, HBM rises ~121% (below). The marginal volume goes to whoever pre-committed: NVIDIA is "the buyer least likely to be rationed," and the second-tier's sub-15% share hardens scarcity from a technical bottleneck into a **market-entry barrier** — startups and dedicated ASIC firms cannot underwrite prepayments of the scale NVIDIA deploys ($390B), so they are effectively priced out of leading-edge packaging before price alone excludes them.

**Scenario 2 — Demand cooling: soft commitments unwind first.** NVIDIA notes some agreements may be cancelled, rescheduled or adjusted before firm orders — the $390B is softer than its headline. A demand pullback opens spot CoWoS capacity within a quarter or two and reverses the marginal price increase. But the adjustment lands unevenly: HBM contracts (SK hynix LTAs covering >50% of 2027–2028 with 14 customers; Micron sold out calendar 2027 with volumes finalized) and the chain-wide prepayments (substrate, test, interposer capacity paid years ahead) are firmer than the GPU commitments, so **memory and suppliers absorb the correction before NVIDIA's book does**. New capacity arriving 2027–2029 (Goldman's 3.48M wafers by 2028; SPIL lines mid-2029) could then overshoot into a soft-price window — which is exactly when Rapidus's FY2029 cash-flow target and other high-fixed-cost entrants are most exposed.

**Scenario 3 — Shock (geopolitical or natural): no10-year substitute.** More than 90% of advanced logic (<5nm) and the complex packaging stack are in Taiwan; TSMC consumes ~9% of Taiwan's electricity today, heading to ~12% by 2030. The overseas fabs are a "fractional backup": Arizona's first fab is at 4nm, leadership capacity and the most advanced nodes stay in Taiwan through this decade (N2 in the US only by 2028), and TSMC's Taiwan ecosystem represents an estimated $400 billion of cumulative spend over 20 years — "no amount of money changes that equation for the next 10 years." A shock stops the leading edge regardless of Phoenix; HBM (Korean + Micron-Idaho) survives materially better than CoWoS-class packaging, and second sources at Samsung/Intel need 2–3 years of design-porting and qualification — a second supplier is not a second source.

**Scenario 4 — Capacity overshoot (2028–29).** If the +114%/year packaging ramp plus OSAT and panel-level capacity (+80% industry advanced packaging in 2026) outruns demand, the allocation regime flips from scarcity pricing to price competition. Exposed: TSMC's pricing power at the margin, the newest entrants with sunk costs (Rapidus targets positive cash flow only in FY2029), and customers locked into take-or-pay prepayments at yesterday's high prices.

## Who gets priced out

- **Second-tier AI chips and ASIC startups** — the direct answer: <15% of CoWoS, scheduling pushed out, no public terms; prepayment scale ($390B-class) is the barrier, not just the per-wafer price.
- **Automotive and industrial buyers** — a different squeeze: HBM's rising DRAM-wafer claim (from ~20% of global DRAM capacity now toward ~30% next year, per Samsung's memory EVP) plus strong conventional DRAM demand tightens the mature-node-adjacent memory pool; Micron serves these markets but ">75% of fiscal 2027 shipments already under allocation or contract," so the uncommitted share is small.
- **Price-sensitive leading-edge customers** — the 3–6% wafer hikes and CoWoS increases hit hardest where margins are thin; Qualcomm's 2nm negotiations with Samsung reportedly stalled over pricing, a live example of a tier-one designer blinking at the number.
- **Chinese vendors** — already out of the leading edge by export controls (ch. 30), so they are rationed by policy rather than price.
- **What does NOT get priced out:** the hyperscaler first-party programs (they bid with their own balance sheets and multi-year roadmaps), Apple, and NVIDIA — the allocation table above is effectively a ranking of balance-sheet credibility.

## HBM supply: sold out, repriced, and now tied to TSMC logic wafers

**All three makers are sold out.** Samsung said its 2027 HBM supply "is already sold out" (Q3 2026 call); SK hynix has LTAs with 14 customers covering >50% of 2027 and 2028 capacity and expects demand to exceed supply through 2030; Micron is sold out for calendar 2027 with pricing and volumes final and raised 2027 pricing "significantly." **Prices: TrendForce projects HBM ASPs +121–122% in 2027** (to ~$3.70/Gb); a 12-high 36 GB HBM4 stack is expected to roughly double, from ~$600 to ~$1,300. Spot and short-notice supply is shrinking at all three makers; Samsung targets LTAs at 60–70% of capacity by 2030.

**The share flip:** Counterpoint puts Samsung at 40% of 2027 HBM shipments (from 31%), SK hynix at 37% (from 46%), Micron at 23%; TrendForce's revenue view: Samsung 40% / SK hynix 32% / Micron 23% for 2027 (vs 34/45/21 in 2026). HBM4 becomes 51% of 2027 shipments (+ HBM4E 7%), HBM3E falling from 69% to 40%.

**The twist that ties HBM to TSMC: HBM4's logic base die.** From HBM4 the base die is a foundry logic chip, not a memory-process afterthought:
- **Samsung** makes its own on 4nm SF4 (mass production February 2026) — but reports say **more than half of Samsung's 4nm capacity is assigned to HBM4 base dies** (~15k wpm now → ~30k wpm in 2027 against total 4nm capacity just over 30k wpm), with4nm and base-die prices already raised, and Samsung weighing 2nm lines for HBM5 base dies. Its own HBM4 eats its own foundry.
- **SK hynix and Micron have no logic fab**: SK hynix's HBM4 base die is on a TSMC process (12nm), Micron's is third-party — and **in November 2026 HBM makers began paying capacity reservation fees to TSMC** to lock 12nm/5nm base-die lines. Memory makers now bid against GPUs and ASICs for the same TSMC wafers, the fee becomes part of every stack's cost floor (base die >20% of HBM4 cost per teardown estimates; foundry-made base dies cost 3–4× in-house DRAM-process dies), and HBM's independence from TSMC *decreased* with HBM4.

**Scenario read for HBM:** in the base case, contract prices rise ~121% and supply stays allocated (buyers "maximize compute silicon shipments they can make with available memory" — Micron); in a demand cooling, LTAs and prepayments make HBM the *sticky* half (SK hynix's "adjust flexibly" wording is the escape valve); in a shock, HBM is the most geographically resilient layer (Korea + Idaho + Singapore) but its base dies still route through TSMC — the package remains the choke point.

## The concentration risk, in three layers

1. **Leading-edge logic:** TSMC ~74–75% of pure-play foundry revenue (record 74% in Q3 2026, $46.7B of $62.3B; the Q4 2025 TSMC–Samsung gap was 63.2 points, the largest on record) and **>90% of advanced chips (<5nm) produced in Taiwan** — with TSMC "effectively setting process standards and prices." By foundry *location* Taiwan is ~21% of global capacity (falling to ~19% by 2031), but Taiwanese firms hold ~70% of the *open* foundry market — the concentration is in who designs the leading edge, not just where wafers run.
2. **Advanced packaging:** CoWoS-class leadership is effectively100% TSMC until Intel's EMIB-T volume in 2027; the substrate/test/interposer chain is Japanese-Taiwanese (IBIDEN, Shinko-class, SPIL, ASE, KYEC) with NVIDIA now financing it directly. Industry advanced-packaging capacity expands ~80% in 2026, but from a base where one company defines it.
3. **HBM:** three makers (Korea ×2 + Micron), and the HBM4 base-die layer converging on TSMC for two of them — plus Samsung's internal base-die claim on its own 4nm lines.

The Arizona/Kumamoto/Dresden builds (TSMC's $265B US commitment; fifth US fab groundbreaking December 2026) are real but are an *insurance policy with a high premium* — ecosystem distance, water, labor, supplier relocation — and diversifying *TSMC's* footprint is not the same as diversifying *away from* TSMC. "A TSMC factory in America is not the same thing as an American alternative to TSMC."

## What Samsung, Intel, GlobalFoundries and others can actually address

**Samsung — the only full-stack second source, with an internal contradiction.**
- *Can address:* HBM (2027 sold out; share flip leader), HBM4 base dies in-house on SF4 (turnkey memory+foundry+packaging, no TSMC queue), leading-edge logic at a ~⅓-cheaper wafer (~$20k vs ~$30k for TSMC N2), overflow logic orders (US CSP AI chips won two quarters running, commercial shipment 2028; reported talks for Google TPU Icefish; Amazon Graviton6 and Google Axion3 as reported 2nm second-source candidates with volume from 2028), Taylor Texas (Fab 1 production target 2027, Fab 2 reportedly pre-sold) inside a raised $133B Texas plan that explicitly includes sub-2nm logic, HBM base dies and advanced packaging; the confirmed anchor is Tesla's $16.5B AI6 contract to 2033.
- *Cannot yet:* close the yield gap (SF2 ~50–60% reported, still short of comfortable margins), hold external 4nm customers (base dies take more than half the line), or win price-sensitive flags (the Qualcomm 2nm talks stalled on price). Samsung's 2027 fork: yields up → overflow orders become contracts; yields stall → the spillover disappears into TSMC's expansion.

**Intel — packaging first, wafers second.**
- *Can address:* **the CoWoS alternative, fastest** — EMIB-T volume production in 2027 with the first customer tape-out complete, ~90% EMIB yields, and a lower-cost interposer-free path (EMIB-M scales 6× reticle today toward 8–12× vs CoWoS-S 3.3×/CoWoS-L 3.5×): Google reportedly ordered 3M+ TPUs through 2028 with Intel (≈half of projected 2028 output), TPU v8e/v9 and Meta MTIA are reported EMIB adopters, MediaTek is packaging TSMC 2nm/3nm dies on EMIB-T (recruiting EMIB engineers), Microsoft became the first public EMIB customer (November 2026), and NVIDIA is evaluating 18A for a four-die Feynman-class GPU package with MPW test runs. External foundry revenue grew $32M → $411M YoY (Q3) — the fastest ramp in the market, from a tiny base.
- *Cannot yet:* replace TSMC wafers at scale — 18A-P's first external customer is signed but unnamed and unscaled; 14A wins likely land 2028+; Intel's packaging lead is the on-ramp ("turn packaging lead into AI accelerator revenue before leading-edge nodes are fully proven" — Counterpoint), not a wafer substitution.

**GlobalFoundries — deliberately not in the leading-edge fight.**
- *Can address:* the **packaging supply chain** (the $2B TSMC-ecosystem silicon-interposer deal, H1 2028), silicon photonics (~$500M 2026 guidance — CPO/networking optics), SiGe/datacenter networking (multi-year Marvell expansion), automotive/industrial mature nodes (relief where contention is different from AI), and US-Japan initiative funding (up to $21B, two Malta NY fabs), with ~$4B 2027 capex (⅓ customer-prepaid).
- *Cannot:* leading-edge AI logic at all — GF never developed it, and its role is precisely to widen the non-leading-edge and interposer base around others' silicon.

**Others:**
- **Rapidus** — $18.6B public+32-company backing, but2nm splits into automotive/robotics logic (H2 FY2027) with **AI-chip mass production pushed to FY2028+** and positive cash flow only FY2029; panel-level packaging prototype (600×600mm panel, 121 packages of 2 logic + 8 HBM stacks each) is the credible near-term differentiator. A real option, not a near-term relief valve.
- **UMC/Vanguard** — mature/specialty plus Intel's 12nm FinFET co-platform (PDK end-2027, tape-outs 2027): capacity relief for the non-AI tier.
- **SMIC** — +34% YoY but sanctions-capped; serves China's domestic pull, not the leading-edge question.
- **OSATs and substrates** — ASE/SPIL, Amkor, KYEC, IBIDEN, Unimicron, Kinsus, AT&S (AMD/Marvell): the genuinely expanding layer, now customer-financed; this is where "addressable by others" is already happening fastest, and where TSMC itself is deliberately offloading back-end work.

**Bottom line:** the stack is concentrating at the top (leading-edge logic + CoWoS + HBM base dies) while the periphery (substrates, test, interposers, mature nodes, photonics) is actively pluralizing — with Intel's EMIB-T and Samsung's SF2/HBM the only credible 2027–2028 challenges to the core, and neither yet at parity.

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| NVIDIA supply/capacity commitments | $390B (Oct 2026) vs $50.3B a year earlier | NVIDIA 10-Q via BitDepth |
| TSMC customer prepayments | NT$234.23B (~$7.3B) end-Q2 2026 | TSMC balance sheet via vlsi.kr |
| 2026 CoWoS concentration | NVIDIA ~53–60%; top-3 >85%; all others <15% | Morgan Stanley/36kr/analyst compilations |
| 2027 CoWoS | demand ~2.0–2.7M wafers; NVIDIA share →45–49%; ASICs →33–37% | DIGITIMES/analyst compilations |
| Capacity ramp | 1.275M (2026) → 2.73M (2027, +114%) → 3.48M (2028) wafers | Goldman Sachs via TrendForce |
| Price moves | CoWoS +10–20%; wafers +3–6% from Jan 2027 (2/3nm steepest); equipment lead times6–8 mo | Commercial Times/Liberty Times (Oct 2026) |
| Test-time growth | Blackwell ~4× Hopper; Rubin ~7× | Nomura via Seoul Economic Daily |
| HBM pricing | ASP +121–122% in 2027;12h36GB HBM4 stack ~$600 → ~$1,300 | TrendForce/industry estimates |
| HBM sold-out status | Samsung 2027 sold out; SK hynix LTAs >50% of 2027–28 (14 customers); Micron sold out CY2027 | Q3 2026 company calls |
| HBM share flip 2027 | Samsung 31→40% shipments; SK hynix 46→37% | Counterpoint (Dec 2026) |
| DRAM-wafer shift for HBM | ~20% of global DRAM capacity now → ~30% next year | Samsung memory EVP (via SEDaily) |
| HBM4 base die | >20% of stack cost; foundry-made3–4× in-house cost; Samsung4nm >½ assigned to base dies (15→30k wpm) | TechInsights teardown/vlsi.kr/Digitimes |
| TSMC foundry share | 74–75% pure-play revenue; >90% advanced logic in Taiwan; TSMC–Samsung gap63.2pp (Q4 2025 record) | TrendForce via Techstrong/ChosunBiz |
| Intel foundry external revenue | $32M (Q3 2025) → $411M (Q3 2026) | Counterpoint via EE Times Asia |
| Google TPU at Intel | reported3M+ TPUs through 2028; EMIB-T volume 2027, ~90% EMIB yield | The Information/TrendForce/Wccftech |
| N2 wafer price | ~$30k (TSMC) vs ~$20k (Samsung SF2, reported) | TrendForce/Tom's Hardware via ChipDecoder |
| US/overseas diversification | TSMC US commitment $265B; ~10% capacity shift target (from ~3%); Arizona N2 only by 2028 | Yole/EE Times/East Asia Forum |

## Cross-links to sibling subprojects

- [disruptive ch. 19](#deepdive-19-trusted-foundry-secure-packaging) — trusted foundry and secure packaging: the security layer of the same physical stack.
- [disruptive ch. 30](#deepdive-30-bis-remote-access-rule-china) — BIS export controls: who is rationed by policy rather than price.
- [disruptive ch. 27](#deepdive-27-broadcom-marvell-custom-silicon) — Broadcom/Marvell custom silicon: the ASIC allocations inside the CoWoS table.
- [disruptive ch. 32](#deepdive-32-nvidia-training-moat) — NVIDIA training moat: packaging layer (CPO, off-die controllers) as the moat's physical substrate.
- [aihw](../aihw/index.html) — packaging/HBM integration hardware.
- [evolution](../evolution/index.html) — capacity and memory-cost evolution context.

## Guardrails + co-evolution lens (topics 12/10)

Allocation and price figures are analyst and trade estimates (Morgan Stanley, DIGITIMES, TrendForce, Goldman Sachs, Commercial Times) — TSMC discloses no customer allocations, and the "bidding" framing is inference from buyer-side filings plus Taiwan supply-chain reporting, not TSMC's own language (it says planning). Company-stated facts (sold-out status, prepayment totals, LTA coverage, revenue) are separated from press-reported wafer counts throughout. The honest asymmetry: scarcity is documented in filings and earnings calls; the exact pecking order is reconstructed from leaks with a ±10-point spread across sources.

## Honest gap list

- **No official allocation data**: TSMC customer splits are estimates with wide variance; individual non-NVIDIA wafer counts are contested across sources.
- **Prepayment terms are one-sided**: only NVIDIA itemizes commitments; smaller buyers' prepayment/scale terms are not public, so the "priced out" mechanism is inferred.
- **HBM base-die wafer figures** (15k/30k wpm) are reported estimates, unconfirmed by Samsung; reservation fees at TSMC are reported, not disclosed.
- **Second-source conversion rates**: Google-Intel TPU volumes, Samsung Graviton6/Axion3 talks, and NVIDIA-18A evaluation are all reports or evaluations — none is a confirmed wafer contract except Tesla14A and the unnamed18A-P customer.
- **Scenario probabilities are not modeled**: the four scenarios are structured narratives from current commitments, not a forecast with odds.

## Takeaways

1. Allocation is planning on TSMC's side and prepayment on the buyer's side: $390B of NVIDIA commitments, NT$234B of TSMC prepayments, and chain-wide advances (substrates, test, interposers) are the real currency; the top-3 hold >85% of CoWoS and everyone else gets <15% — scarcity is now a market-entry barrier.
2. In every scenario the adjustment order is: soft GPU commitments unwind first, HBM contracts and supplier prepayments stick, and the marginal price (CoWoS +10–20%, HBM +121%) clears only in the base case.
3. HBM is sold out across all three makers for 2027 with a Samsung share flip in progress — and HBM4's logic base die ties memory back to foundry logic (SK hynix/Micron at TSMC, paying reservation fees; Samsung's own4nm half-claimed), so the package is the choke point for both halves.
4. The concentration risk is three-layered (leading-edge logic, advanced packaging, HBM base dies) and geographically Taiwan-centric; Arizona et al. are insurance with a premium, not a second source — "a second supplier is not necessarily a second source."
5. The credible 2027–2028 challengers are Intel's EMIB-T (packaging first: Google/MediaTek/Microsoft/NVIDIA evaluations) and Samsung's SF2+HBM (cheaper wafers, yield-challenged, internal base-die conflict); GlobalFoundries and the OSAT/substrate layer pluralize the periphery but not the core; Rapidus is a 2028+ option.

<div class="takeaways"><strong>Takeaways — TSMC capacity bidding</strong>- The currency of allocation is balance-sheet credibility: $390B NVIDIA commitments, chain-wide prepayments, and multiyear roadmaps; top-3 hold &gt;85% of CoWoS, all others &lt;15% — scarcity is a market-entry barrier.- Scenarios order the adjustment: soft GPU commitments unwind first, HBM LTAs and supplier prepayments stick; base case keeps prices rising (CoWoS +10–20%, HBM +121% in 2027).- HBM sold out for 2027 with a Samsung share flip — and HBM4's base die re-ties memory to TSMC logic wafers (reservation fees since Nov 2026), making the package the choke point for both halves.- Concentration risk in three layers (leading-edge logic, CoWoS-class packaging, HBM base dies), all Taiwan-centric; overseas fabs are insurance, not substitution — a second supplier is not a second source.- What others can address: Intel EMIB-T (the CoWoS alternative, volume 2027), Samsung SF2 + in-house HBM base dies (cheaper, yield-challenged), GlobalFoundries interposers/photonics and the OSAT/substrate layer (periphery pluralizing, core not).</div>

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | Who Will Divide Up the CoWoS Production Capacity in 2026? (36kr,2025-12-04) — https://eu.36kr.com/en/p/3580962946874242 | trade press |2026 allocation table (NVIDIA60%, Broadcom15%, AMD11%); <15% for the rest |
| 2 | TSMC CoWoS Capacity Allocations and Price Hikes:2026-2027 (useluminix,2026-12-18) — https://www.useluminix.com/reports/industry-analysis/cowos-advanced-packaging-shortage/source/1 | analysis |2026/2027 split; price-hike sourcing; scenario basis |
| 3 | TSMC Reportedly Eyes20% CoWoS Price Hike (TrendForce,2026-10-27) — https://www.trendforce.com/news/2026/10/27/news-tsmc-reportedly-eyes-20-cowos-price-hike-skips-equipment-price-renegotiations-amid-ai-demand-surge/ | trade press | +10–20% CoWoS; test times4×/7×; equipment lead times6–8mo; capacity130k→200k wpm |
| 4 | How AI chip buyers secure CoWoS capacity (BitDepth,2026-05-09, upd.2026-12-31) — https://bitdepth.co/article/ai-training-packaging-negotiation-tsmc-cowos | analysis (AI-written, rebuilt from filings) | Planning-not-bidding; NVIDIA$390B commitments; prepaying the chain; gaps in public record |
| 5 | TSMC Ramps AI Chip Packaging While Nvidia Controls Most2026 Capacity (TipRanks,2026-01-20) — https://www.tipranks.com/news/tsmc-expands-ai-chip-packaging-as-supply-limits-shift | aggregation | Morgan Stanley60%/$700k-wafer NVIDIA figure |
| 6 | CoWoS capacity at TSMC, ASE and Amkor (AI Infra Investor,2026-12-07) — https://aiinfrainvestor.com/en/research/cowos-capacity-tsmc-ase-amkor | analysis | Amkor$1.5B Arizona +$1.3B Korea advances; OSAT share |
| 7 | Is TSMC CoWoS Sold Out in2026? (SiliconAnalysts,2026-06-16) — https://siliconanalysts.com/analysis/foundry-allocation-status-q1-2026 | analysis | top-3 >85%; contested non-NVIDIA counts caution |
| 8 | HBM4 capacity expansion at SK hynix, Samsung, Micron (Manufacturing Mag,2026-11-24) — https://www.manufacturingmag.com/article/where-sk-hynix-samsung-and-micron-are-adding-hbm4-capacity | trade press | company-stated vs press-reported supply table; Micron >75% FY27 allocated |
| 9 | HBM Manufacturers Begin Paying Capacity Reservation Fees to TSMC (36kr,2026-11-30) — https://eu.36kr.com/en/p/4091677867530118 | trade press | base die >20% of HBM4 cost; TSMC-made base die3–4× cost |
| 10 | HBM Base Dies Are Eating4nm Logic Capacity (vlsi.kr,2026-12-01) — https://www.vlsi.kr/en/hbm-base-die-4nm-capacity-en/ | analysis | Samsung4nm half-claimed by base dies (15→30k wpm); reservation-fee economics |
| 11 | Memory makers prepay TSMC to lock12nm and5nm logic lines for HBM4 (EastAsiaBrief,2026-11-30) — https://eastasiabrief.com/semiconductors/memory-makers-prepay-tsmc-lock-12nm-5nm-logic-lines-1907 | trade press | Nov30 reservation fees; NT$234.23B prepayments |
| 12 | HBM Prices to More Than Double Next Year (Seoul Economic Daily,2026-10-01) — https://en.sedaily.com/business/2026/10/01/hbm-prices-to-more-than-double-next-year-as-shortage | trade press | +121% ASP; stack ~$600→~$1,300; DRAM wafers20%→30% |
| 13 | Counterpoint's2027 HBM Forecast Moves9 Points From SK Hynix to Samsung (TIKR,2026-12-28) — https://www.tikr.com/blog/counterpoints-2027-hbm-forecast-moves-9-points-from-sk-hynix-to-samsung-microns-slice-comes-through-untouched | aggregation | shipment share flip Samsung40/SK37/Micron23 |
| 14 | The2027 HBM4 Share Flip / HBM4 Supply Chain (SeoulResearch,2026-12-26) — https://seoulresearch.com/hbm4-supply-chain-1c-1b-tsv-lta-china-test/ | analysis | TrendForce revenue split; HBM451% of2027 shipments; TSV capacity +56%/+30% |
| 15 | HBM Demand Beyond NVIDIA:2027 Mix, Pricing Power (vlsi.kr,2026-11-28) — https://www.vlsi.kr/en/hbm-demand-diversification-2027-en/ | analysis | Samsung LTAs10 customers; ASP +122% to $3.70/Gb |
| 16 | Intel Foundry Gains Momentum: Google Orders3M TPUs, NVIDIA Evaluates18A (TrendForce,2026-06-09) — https://www.trendforce.com/news/2026/06/09/news-intel-foundry-gains-momentum-as-google-reportedly-orders-3m-tpus-nvidia-evaluates-18a-for-multi-die-gpu-design/ | trade press | Google-Intel TPU order; NVIDIA18A MPW; Tesla14A; EMIB ~90% yield |
| 17 | Foundry2.0 Revenue Reaches$109B in3Q2026 (EE Times Asia,2026-12-28) — https://www.eetasia.com/foundry-2-0-revenue-reaches-109b-in-3q-2026/ | trade press | TSMC74% pure-play share; Intel external $32M→$411M; EMIB-T as CoWoS second source |
| 18 | Amazon, Google Seek Samsung2nm Server Chip Supply (ChipDispatch,2026-12-06) — https://chipdispatch.com/articles/amazon-and-google-weigh-samsung-2nm-server-chips-as-tsmc-runs-full | trade press |600k unserved3nm wafers; Rapidus staging; Samsung second-source talks |
| 19 | TSMC N2 vs Samsung SF2 vs Intel18A: the2nm race compared (ChipDecoder,2026-11-29) — https://chipdecoder.com/analysis/articles/tsmc-n2-vs-samsung-sf2-vs-intel-18a | analysis | wafer prices $30k/$20k; SF2 yields50–60%; N2 customers list |
| 20 | Intel Signs First18A-P Customer (vlsi.kr,2026-11-21) — https://www.vlsi.kr/en/intel-18ap-first-customer-samsung-7-facts-en/ | analysis | Microsoft EMIB first customer;18A-P signing (unnamed); deal-scope discipline |
| 21 | Panel-Level Packaging May Accelerate in2027 (TrendForce,2026-12-28) — https://www.trendforce.com/news/2026/12/28/news-panel-level-packaging-may-accelerate-in-2027-as-tsmc-eyes-copos-tools-samsung-intel-advance-plans/ | trade press | EMIB-T first tape-out; Rapidus600×600mm panel; CoPoS outlook |
| 22 | Intel Gains Momentum:18A Eyes Apple, EMIB Tapped for Google-MediaTek TPUs (TrendForce,2025-12-01) — https://www.trendforce.com/news/2025/12/01/news-intel-gains-momentum-18a-eyes-apple-emib-reportedly-tapped-for-google-mediatek-tpus/ | trade press | EMIB reticle scaling vs CoWoS; TPU v9/Meta MTIA/MediaTek EMIB-T |
| 23 | TSMC: The World's Biggest Indispensability Trap? (Techstrong Semi,2026-12-14) — https://techstrongsemi.com/article/tsmc-the-worlds-biggest-indispensability-trap | analysis | "TSMC factory in America ≠ American alternative"; second supplier ≠ second source |
| 24 | Capacity, geography, and the rise of advanced nodes (Yole,2026-03-30) — https://www.yolegroup.com/strategy-insights/opinion-capacity-geography-and-the-rise-of-advanced-nodes-in-the-semiconductor-industry | analysis | only three advanced-node competitors remain; <10nm in Taiwan/Korea |
| 25 | TSMC to Lead Rivals at2nm Node, Analysts Say (EE Times,2026-01-07) — https://www.eetimes.com/tsmc-to-lead-rivals-at-2-nm-node-analysts-say/ | trade press | "one high-volume source" warning; N215+ customers; $800M design vs $20–30B wafers |
| 26 | TSMC's Arizona insurance policy comes with a high premium (East Asia Forum,2026-12-31) — https://eastasiaforum.org/2026/12/31/tsmcs-arizona-insurance-policy-comes-with-a-high-premium/ | analysis | $265B US commitment; silicon-shield debate; ecosystem premium |
| 27 | AI Chip Fabs Look to Lessen Taiwan's Hegemony (CACM,2026-03-04) — https://cacm.acm.org/news/ai-chip-fabs-look-to-lessen-taiwans-hegemony/ | trade press | "fractional backup"; $400B Taiwan cumulative spend; packaging still in Taiwan |
| 28 | Taiwan chip concentration stokes global risk as TSMC widens lead (ChosunBiz,2026-03-16) — https://biz.chosun.com/en/en-it/2026/03/16/5RDWPO24JJFEXDB6YU7XJ5RKM4/ | trade press |63.2pp share gap record; >90% advanced in Taiwan; TSMC ~9% Taiwan electricity |
| 29 | US-TW chip deal built on leverage, not self-sufficiency (Yole,2026-01-28) — https://www.yolegroup.com/strategy-insights/us-tw-chip-deal-built-on-leverage-not-self-sufficiency/ | analysis | Taiwan ~21% of located capacity but ~70% of open foundry share; gradual10% shift |
| 30 | Samsung Foundry overflow orders: what is confirmed (vlsi.kr,2026-11-18) — https://www.vlsi.kr/ko/samsung-foundry-overflow-ko/ (Korean) | analysis | Tesla$16.5B/2033; CSP orders2 quarters; Icefish/Graviton6/Axion3 report grades; Taylor status |
