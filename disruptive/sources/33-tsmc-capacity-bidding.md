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

## Where the largest customers sit: the priority ladder and what each does with its wafers

**The 2026 revenue pie (estimated — TSMC discloses only "Customer A/B").** JPMorgan's AI Tracker (September 2026) puts **NVIDIA at ~22% of 2026 revenue (≈$33B), overtaking Apple at ~16% (≈$27B)**, with **AMD ~11%** and **Broadcom, Qualcomm, Intel, MediaTek ~7% each** — top seven = 77% of revenue, six US companies = 70%, top three (NVIDIA + Apple + AMD) ≈ 49%, and the three AI-chip suppliers (NVIDIA + AMD + Broadcom) ≈ 40%. The audited baseline is TSMC's 2025 Form 20-F: Customer A (NVIDIA, per Huang's confirmation) at **19%** (NT$727B, doubled from 12% in 2024) and Customer B (Apple) at **17%** (NT$645B, down from 22%); TSMC's 522-customer book has its top 10 at 76–78%. The structural backdrop: HPC went from 36% of TSMC revenue in 2020 to 58% in 2025 while phones fell 46% → 29% — the pie chart itself was redrawn by AI.

**Priority ladder — revenue rank is not queue rank.**

- **Apple: the node-first anchor.** Still described as TSMC's most important and most-priority customer on N3/N2: the **first N2 customer** (MacBook silicon first, then the iPhone 18's A20), holding **>50% of initial N2 allocation** (48–55% of 2026–27 N2 wafers), spread across 12+ fabs, with a production schedule set 12–18 months ahead and inelastic to AI demand signals. Apple buys leading-edge logic + InFO and is the predictable baseline that justifies each new fab's fixed cost — its volume is the structural floor every AI program competes against: the effective 2nm AI pool is "TSMC minus Apple minus NVIDIA," not "TSMC minus NVIDIA."
- **NVIDIA: the revenue king, but node-behind and packaging-first.** Largest revenue account and the deepest prepayments ($390B chain commitments) — yet its silicon runs a node or two behind: Blackwell on N4P, Rubin on N3P (giant reticle-stitched dies make N2's per-die cost unattractive), with N2 booked through 2028 and Feynman slotted for 2028 on that node. NVIDIA's real priority purchase is CoWoS (53–60%): it buys packaging the way Apple buys nodes. SemiAnalysis models NVIDIA passing Apple on N3 wafers by 4Q27 — two anchor tenants, different commodities.
- **AMD: the balanced third.** ~11% of revenue; second-largest N2 holder (~12–15%, for Zen 6 / EPYC Venice in H2 2026 — the most prominent CPU-side N2 customer, where smaller dies and high unit volumes make the economics work); accelerators stay on N3P (MI450's Meta gigawatt deployment, H2 2026); CoWoS share rising to 13–20% in 2027.
- **Broadcom: the fastest climber.** 7th → 4th position, ~7% (≈$12B, +132% YoY, ahead of Qualcomm and Intel) — the TPU engine — and the second-largest CoWoS consumer (15–22%): its volume converts through packaging for Google, Meta and OpenAI.
- **Qualcomm / Intel / MediaTek: the ~7% tier with diverging leverage.** Qualcomm places ~70% of its advanced chips at TSMC but lacks a datacenter anchor product and mobile is pressured, so its voice is weaker than a decade ago (N2 slice 6–8%; its Samsung 2nm second-source talks reportedly stalled on price). Intel sits at ~7% — it was briefly a top-5 customer "thanks to fully using TSMC for most products" (Arc/Gaudi-class dies) — with only a limited 3–5% N2 slice, while simultaneously building the rival foundry (18A/14A). MediaTek holds ~7% and an N2 slice of 6–8%, plus a second growth curve packaging AI ASICs (TPU volumes on EMIB-T from 2027).
- **Hyperscaler custom silicon (Google, Amazon, Microsoft, Meta, OpenAI): the indirect tier.** Their wafers mostly arrive through ASIC partners: Google TPU (v6 Trillium on N5, v7 Ironwood on N3, **8t/8i → TSMC 2nm in late 2027** via Broadcom/MediaTek), AWS Trainium3 on 3nm with **Trainium4 → TSMC 2nm, low volume at end-2027** (via Alchip, supply-chain checks), Microsoft Maia 2 and Meta MTIA 2 on N5 today. On N2 they share the "FPGA, networking, custom silicon" pool of ~8–12%. Google is the first mover to dual-track packaging (EMIB-T from 2027 alongside CoWoS).

**The mechanism that ranks them.** Customers notify wafer needs quarterly; TSMC plans allocation; customers then pay to lock it — decisions land ~12 months before delivery (6-month booking + 4–6 months fab and packaging), with hot lots available at large premiums but never guaranteed. SVP Kevin Zhang is the human gatekeeper — "probably the most popular person on the planet," taking at least 10 calls a day about wafer capacity (CNBC, October 2026). Mizuho's framing: "It's a game of who can get the most leverage and supply." N2 lead times are now **78–104 weeks** across Fab 20, Fab 22 and Fab 21 Phase 3 (booked through 2028, no precedent in prior node cycles), and TSMC stays deliberately "selective" with newcomers — having backed NVIDIA and Broadcom when they were small, "they want to see a repeat of that."

**Where volume can actually be used (node × product map, 2026–28).**

| Customer | Node placement | What the volume becomes | The real constraint |
|---|---|---|---|
| Apple | N2 (>50% initial) + N3/N3E | A20 (iPhone 18), M6 Mac | none — it sets the queue |
| NVIDIA | N4P → N3P → N2 (Feynman, reserved to 2028) | Blackwell, Rubin, networking silicon | CoWoS + HBM, not wafers |
| AMD | N3P accelerators + N2 CPUs (Zen 6/EPYC Venice) | MI450, Epyc Venice | dual-node demand |
| Broadcom / Google TPU | N5 (v6) → N3 (v7 Ironwood) → 2nm (8t/8i, late 2027) | TPUs for Google/Meta/OpenAI | packaging (CoWoS + EMIB-T) |
| AWS Trainium | 3nm (Trainium3) → 2nm (Trainium4, end-2027 low volume) | Trainium via Alchip | qualification timing |
| Qualcomm / MediaTek | N2 at 6–8% each | Snapdragon, Dimensity | price (Qualcomm's Samsung talks stalled) |
| Intel | limited 3–5% | Arc/Gaudi-class dies | its own 18A/14A fabs ramping |
| Microsoft / Meta | N5 | Maia 2, MTIA 2 | second-source options (EMIB, Samsung) |

The N2 split (2026–27 estimates): Apple 50–55%, AMD 12–15%, Qualcomm 6–8%, MediaTek 6–8%, NVIDIA 5–7% (post-Rubin refresh; Feynman reserved separately to 2028), Intel 3–5%, other 8–12%. The headline pattern: **AI accelerators mostly run on N3P/N5 for cost reasons, N2's anchor is Apple's consumer schedule, and every AI program fights over the slice Apple leaves behind** — while NVIDIA's constraint is not wafers at all but the package.

## The long tail: TSMC's other ~524 customers and the other foundries' rosters

**Yes — there is a long tail, and it is large in dollars even when small in share.** TSMC's 2025 annual report records **534 customers, 12,682 distinct products and 305 distinct technologies**; with the top 10 at ~78% of revenue, the remaining ~524 customers share roughly **22%** — on ~$120B of annual revenue that is on the order of **$26B a year**, larger than most standalone chip companies. TSMC has publicly named only five customers (March 2025): Apple, NVIDIA, AMD, Broadcom, Qualcomm.

**What sits in the tail, by segment** (tracked-customer datasets plus customer filings — 63 of 81 reviewed annual reports name TSMC as a supplier):

- **AI accelerator startups (small leading-edge lots):** Cerebras ("we depend on one third-party foundry, TSMC" — S-1), Groq, Tenstorrent, Etched, Hailo, Axelera AI, d-Matrix, Rebellions, FuriosaAI, Mythic, SiMa.ai, Kneron, Blaize, Esperanto, Ventana, SiPearl, Semidynamics, SambaNova, Graphcore, Ampere. This is the only tail segment fighting for N2/N3 — at MPW and small-batch volumes where TSMC stays "selective" (it backed NVIDIA and Broadcom when young and wants a repeat).
- **Connectivity / PCIe / CXL:** Astera Labs, Credo ("all of our IC manufacturing to TSMC"), Marvell, MaxLinear (TSMC + UMC), Valens (wafers designed for TSMC; next A-PHY generation moving to Samsung), Parade, Airoha.
- **FPGA:** Lattice (TSMC 16nm for Avant/Nexus 2 plus 350/130/55/40nm mature, alongside Samsung/UMC/Seiko Epson per its 10-K), Altera, Achronix, Efinix, QuickLogic, Flex Logix.
- **Taiwan/Korea display-touch-analog bulk (the mature-node volume):** Novatek, Himax, Raydium, Fitipower, Ilitek, Sitronix, Nuvoton, Holtek, Elan (TSMC = 9.72% of its net purchases), ASMedia, Silicon Motion, MegaChips, LX Semicon, Telechips, ASPEED.
- **Crypto-mining ASICs:** Bitmain (Antminer S19 on TSMC 7nm; ~60% of chip supply sourced from TSMC in 2017–18), Canaan, Bitdeer (SEALMINER line publicly confirmed at TSMC).
- **Design houses (the quiet middlemen):** Alchip (Trainium back-end), Global Unichip (**TSMC owns 34.84%**; TSMC-NA + TSMC = 91% of its purchases), Faraday, Socionext, MetaX.
- **IDMs outsourcing part of their wafers:** Broadcom (~95% of contract-manufactured wafers at TSMC in FY25, "the vast majority" in FY26), ADI (over half from third-party foundries incl. TSMC), Cirrus Logic (primarily GF + TSMC), plus ST, NXP, Renesas and Microchip using TSMC as one of several foundries.
- **Filing-level notables:** Fortinet (contract ASICs on TSMC- or Renesas-operated fabs), Raspberry Pi (TSMC the only foundry it names), Butterfly Network (single supplier), GSI Technology, Mobileye, Navitas (**TSMC's sole GaN-wafer source — TSMC exits GaN wafer production in July 2027**), SmartSens, Jiangsu Yitong (TSMC 13.23% of purchases), Bluetrum (SMIC first at 70.33%, TSMC fifth at 2.95%).

**Tail dynamics.** The bulk of the tail runs on mature and specialty nodes, where contention is far milder than at N2 — this is where UMC, VIS, PSMC, SMIC and Tower compete, and where TSMC's 305-technology breadth is a monetization asset rather than a queue problem. The AI-startup subset is the only tail segment contending for the leading edge, and it does so through small lots that are cheap for TSMC and existential for the startups. The tail also carries deliberate exits (Navitas' GaN) and quiet dual-sourcing (Valens).

**The other foundries' rosters — who takes their capacity:**

- **Samsung Foundry — 121 customers at end-2025, more than triple the 35 of 2017** (Samsung's own plan: mass-production customers 1× in 2017 → 2.9× in 2026 → 3.9× in 2029; mix shifting Mobile 39% → 10% and HPC 28% → 66%). The anchor is **Tesla** — the $16.544B contract (July 2025 – December 2033) disclosed in Samsung's 1Q26 report, spanning HW3 (14nm) → HW4 (7nm) → HW5 at SF4/SF2, with AI6 reported exclusive to Samsung and A16/A15 orders added in February 2026. Around it: Qualcomm (modem and mid-tier volume; flagship return odds rising as SF2 yields reach ~60%), Google (Pixel Tensor G1–G4 at SF4LPP/SF3, older TPU generations supplemental), Tenstorrent (Wormhole/Blackhole on SF4X), Ambarella CV3-AD at 5nm, IBM, Baidu, Rebellions, FuriosaAI, plus Cisco/Infineon/Waymo at MPW stage and reported 2nm second-source talks with Amazon (Graviton6) and Google (Axion3). Captive System LSI/Exynos is the floor. NVIDIA, Apple and AMD are historical, not current.
- **GlobalFoundries — more than 250 customers, ~64% of wafer volume on single-sourced design wins** (end-2024): AMD (nodes above 7nm, per AMD's 10-K), Qualcomm, MediaTek, NXP, Infineon, Cirrus Logic, Samsung, Qorvo, Skyworks, Sony, Monolithic Power (Singapore), Marvell (SiGe expansion) — plus the $2B TSMC-ecosystem interposer deal and $955M CHIPS awards (NY/VT). Q3 2026 revenue $1.899B with communications-infrastructure and data-center revenue +80.6% to $316M.
- **UMC — Q3 2026 $2.32B (+25.6%), utilization 85% → 92%:** Himax, MediaTek, Intel (the 12nm Arizona platform), MaxLinear, and the display-driver/radar/networking base; 22/28nm = 35% of wafer revenue.
- **SMIC — Q3 2026 $3.19B (from $2.38B), gross margin 22% → 29.9%, 3.03M wafers:** HiSilicon/Huawei, Himax, Bluetrum (SMIC = 70.33% of its purchases), Iluvatar, Montage — a domestic-China book, sanctions-capped at the leading edge.
- **Specialty tail foundries:** VIS (NXP, Himax — analog/power/display drivers), Tower (Allegro), WIN Semiconductors/Sanan/AWSC (RF), Seiko Epson (Lattice), Nexchip, Silterra, Polar, DB HiTek — and Rapidus's 32-company investor group staging 2nm from FY2027.

**Synthesis.** The tail is real money — roughly $26B a year at TSMC alone — but it lives almost entirely on mature and specialty nodes; the leading edge has only two kinds of customers, the ladder above and startups buying small lots. Every other foundry's roster is a different mix: Samsung's is a challenger book (Tesla plus yield-risk-takers plus captive Exynos), GF's is a connectivity/automotive/analog book with a new TSMC-interposer side business, UMC's is display and networking, SMIC's is sanctioned domestic China. The tail-side corollary to the concentration risk: the base of the industry is diversified across nodes and regions — the head, and the AI economy attached to it, is not.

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

## Could an NVIDIA contender get enough supply?

**How much competition is there for the lead node?** More than at any prior node — and it sorts into three tiers:

- **The anchor (inelastic):** Apple takes >50% of initial N2; its consumer schedule is set 12–18 months out and does not move for AI demand signals. The effective AI pool is "TSMC minus Apple minus NVIDIA."
- **The AI-compute tier (fierce, prepayment-fueled):** N2 is booked through 2028 at 78–104-week lead times; the rest of the queue is AMD (~12–15%), Qualcomm and MediaTek (6–8% each), NVIDIA (~5–7%, with Feynman separately reserved), Intel (3–5%), and an 8–12% "everything else" custom-silicon pool. N3 has run at 100% utilization for six consecutive quarters, TSMC suspended new 3nm kick-offs to steer customers onto 2nm, and CoWoS demand still runs roughly 2× supply even after doubling. By unit count the contender field outgrows NVIDIA: ToAlpha's supply-chain base case puts **~13.1M custom ASIC units in 2027 (Google TPU ~7.2M, Trainium ~3.1M, Meta/Microsoft/OpenAI ~2.9M) against ~9.5M NVIDIA GPUs** — ASICs were level with GPUs in 2025 and reach ~1.4× in 2027. Mizuho's framing of the regime: "It's a game of who can get the most leverage and supply," with TSMC's capacity gatekeeper taking at least 10 calls a day.
- **The tail:** everyone else buys MPW runs and residual capacity at 78–104-week quotes, or waits.

**Could a contender get enough supply? It depends entirely on the class:**

- **Hyperscaler ASIC programs (Google, Amazon, Microsoft, Meta, OpenAI): yes — and they largely have.** They compete as balance-sheet buyers working through design partners instead of head-to-head for GPU allocations. Broadcom told shareholders it has **"secured supply" for ~$115B of AI semiconductor revenue in 2027 (2× 2026) and a $230B line of sight for 2028** — explicitly against "leading-edge wafers, substrates, and HBM memory" — with Google on a multi-tens-of-billions annual LTA through 2031, Anthropic routing 3.5GW of TPU capacity from 2027 (plus 5GW of TPU 8i in 2027 and 10GW line-of-sight for 2028), OpenAI's Jalapeno at 1.3GW in 2027, and three MTIA generations for Meta (3GW through 2028). On memory their share already rivals NVIDIA's: HBM demand estimates put NVIDIA at ~55% of 2026 falling to **~42–43% in 2027** (market tracker; Omdia: 71% → 57% → 43% across 2025–27), Google at ~22% → 31%, with Morgan Stanley's 2027 split at NVIDIA 37.3% / Google 36% / AMD ~12% — the three ≈ 85% of the year's supply. And chips designed on HBM3E (TPU 8t/8i, MTIA 400, Trainium3) sidestep the HBM4 squeeze altogether.
- **AMD: yes, but capped and hard-fought.** Purchase commitments of $29–30B, capacity planned 3–5 years ahead, GW-scale contracts signed (OpenAI up to 6GW, Meta up to 6GW, Anthropic 2GW, Oracle 50k MI450), first Helios racks online at Anthropic/Meta/Microsoft/OpenAI/Oracle, and Samsung designated preferred HBM4 supplier for MI455X (MOU, March 2026). But AMD's own management calls supply "very tight… not only wafers, advanced process node, HBM, tight packaging, substrate," says 2027 demand is "above our original expectation," and analysts note its 2027 volume "depends entirely on how many packaging slots it can wrestle away from competitors" — against NVIDIA's $390B of chain commitments, AMD's $29–30B is roughly a **13× gap in prepayment firepower**.
- **A GPU challenger at NVIDIA scale (startup or incumbent): no — not in 2026–28.** Such a contender needs four scarce layers simultaneously: leading-edge wafers (78–104-week quotes; newcomers get MPW or the 8–12% pool), CoWoS (NVIDIA holds 53–60% *and has pre-funded the substrate, test and interposer chain ahead of everyone* — IBIDEN/Unimicron/Kinsus, KYEC, Amkor, SPIL), HBM (all three makers sold out for 2027; NVIDIA + Google + AMD ≈ 85% of 2027 demand; Micron's 29 take-or-pay SCAs run through 2030 with ~$100B of minimum-price obligations), and substrate/test (Blackwell's final test already takes ~4× Hopper's time). Matching NVIDIA's 2026 packaging alone (~595k CoWoS wafers) would mean securing roughly **4× the entire "everyone else" bucket**. The realistic paths for challengers are the ones already visible: run **node-behind** where capacity is looser (N3P/N5 — exactly NVIDIA's own Blackwell/Rubin placement), take **alternative packaging** (Intel EMIB-T from 2027 — Google is already dual-tracking), **bypass HBM** (Cerebras wafer-scale and Groq SRAM designs never buy it), **second-source Samsung** (yield risk, 2–3-year qualification), or wait for the **2028+ window** when packaging capacity approaches 3.48M wafers/year and memory tightness eases — the point at which the tail and the startups can bid again.

**The verdict.** The lead node is not rationed by loyalty; it is rationed by balance-sheet credibility and multiyear roadmaps — a list that gets shorter every quarter. Hyperscalers have bought their way in through ASIC partners, AMD has bought a credible #2 position at a ~13× discount to NVIDIA's commitments, and a pure GPU challenger cannot assemble all four layers at NVIDIA scale before 2028.

## SC26 scorecard: the alt-accelerators grade their niches

The Register's SC26 wrap (2027-01-01) grades four long-running challengers on one question — can they build a durable niche by the end of 2027, or remain science projects? The framing matters: none of them claims to replace the general-purpose accelerator. The pitches are narrower (certain scientific codes, certain inference patterns, certain efficiency targets), while NVIDIA and AMD "will sell every unit they can produce over the next year (probably two)."

| Company (founded) | SC26 story | Grade |
|---|---|---|
| **Cerebras** (2016) | Wafer-scale + extreme memory bandwidth, hard to copy; revenue +70% YoY with a healthy balance sheet; new **disaggregated inference** pitch — conventional GPUs prefill, Cerebras decodes for throughput per megawatt; big show presence + cloud partnerships | **A-** — clearest path to a durable niche |
| **NextSilicon** (2017) | Reconfigurable accelerator adapting hardware to the application; Maverick-2 at Los Alamos, earlier at Sandia; a respectable-but-unpublished HPCG run; AI secondary | **C+/B-** — lab-to-commercial path still long |
| **SambaNova** (2017) | Reconfigurable dataflow units paired with conventional GPUs for disaggregated inference; SC26 air-cooled setup with Intel D-series cards doing prefill and SN50 doing decode — the brownfield pitch (no liquid-cooling retrofit); academic + paying enterprise users | **C** — coherent story for constrained sites, early on volume |
| **Inspire Semiconductor** (2020) | Dense RISC-V array for HPC with native FP64 and an open software path; Thunderbird taped out and in validation, fuller version expected May 2027 | **Incomplete** — silicon timeline puts volume after the window |

**Structural supports for the niches:** AI-assisted coding tools are lowering — not erasing — the CUDA porting barrier; national labs are willing to try new architectures; inference splitting (prefill/decode) lets a specialist be good at exactly one part; and air-cooled/open-software pitches land at sites that refuse another liquid-cooled rack.

**Read against ch33's contender analysis:** the scorecard confirms the supply-side verdict from the conference floor — nobody at SC26 is bidding for NVIDIA-scale CoWoS or HBM. The viable challengers sidestep the four scarce layers instead: Cerebras and SambaNova split the workload (decode or prefill only), SambaNova piggybacks on Intel's air-cooled cards, NextSilicon and Inspire target national-lab/HPC niches where a single-node or FP64-open story suffices. Verdict: no large share of the accelerator market in the next twelve months — but "everything runs on the same GPU" is being tested at the edges, some workloads now have a second or third option worth measuring, and a few of the long-runners may hold a durable foothold going into 2028.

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
| TSMC2026 revenue split (est.) | NVIDIA ~22% ($33B) > Apple ~16% ($27B); AMD ~11%; Broadcom/QCOM/INTC/MTK ~7% each; top-7 =77% | JPMorgan AI Tracker (Sep2026); Creative Strategies |
| TSMC2025 audited split | Customer A (NVIDIA)19% (from12%), Customer B (Apple)17% (from22%); top-10 =76–78% | TSMC Form20-F (SEC,2026-04-16) |
| N2 lead times / allocation |78–104 weeks, booked through2028; Apple >50% initial N2; AMD ~12–15%; NVIDIA ~5–7% | Culpium/Paradox/SpecForge (Feb–Sep2026) |
| TSMC tail |534 customers (2025);12,682 products;305 technologies; top-10 =78% → tail ~22% ≈$26B/yr | TSMC2025 annual report ch5; Scrutica |
| Samsung foundry customers |121 (end-2025) vs35 (2017); MP-customer plan2.9× (2026) →3.9× (2029); HPC mix28%→66% | FN News; Samsung IR |
| Tesla-Samsung contract |$16.544B,2025-07-26 →2033-12-31 (AI6 exclusive; A16+A15 orders) | Samsung1Q26 interim report; SEDaily |
| GlobalFoundries tail | >250 customers; ~64% single-sourced design wins; comms/DC +80.6% to$316M (Q3'26) | TelecomLead/Counterpoint |
|2027 unit race | custom ASICs ~13.1M units (Google TPU ~7.2M) vs NVIDIA ~9.5M GPUs (~1.4×) | ToAlpha (2026-11-16) |
| Broadcom secured supply | AI revenue $115B in2027 (2×), $230B line-of-sight2028; Anthropic3.5GW TPU +5GW TPU8i; OpenAI Jalapeno1.3GW | Broadcom Q3'26 call; Tom's Hardware |
| HBM demand2027 | NVIDIA ~37–43%, Google ~31–36%, AMD ~12–13% — top3 ≈85% of supply | Morgan Stanley/Omdia/market tracker (Nov–Dec2026) |
| Prepayment firepower | NVIDIA $390B chain commitments vs AMD $29–30B purchase commitments (~13×) | NVIDIA10-Q; AMD Citi TMT transcript |
| SC26 alt-accelerator grades | Cerebras A-, NextSilicon C+/B-, SambaNova C, Inspire Semiconductor Incomplete (durable niche by end-2027) | The Register,2027-01-01 |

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
| 31 | JPMorgan AI Tracker: NVIDIA to overtake Apple as TSMC's largest customer (HTX/marsbit,2026-12-25) — https://www.htx.com/news/70-of-tsmcs-revenue-comes-from-these-6-us-companies-feB5T26C/ | aggregation |2026 split: NVDA22%/Apple16%/AMD11%; top-7 =77% |
| 32 | Nvidia will set to supplant Apple as TSMC's largest customer (CNBC,2026-01-26) — https://www.cnbc.com/2026/01/26/nvidia-set-to-supplant-apple-as-tsmcs-largest-customer.html | press | Bajarin $33B/22% vs $27B/18%; Huang confirmation |
| 33 | TSMC Form20-F FY2025, major customers (SEC,2026-04-16) — https://www.sec.gov/Archives/edgar/data/1046179/000162828026025362/R44.htm | filing | Customer A19% / Customer B17% (audited) |
| 34 | Nvidia overtakes Apple to become TSMC's largest client (Taiwan News,2026-02-27) — https://www.taiwannews.com.tw/news/6310676 | press | Client A NT$726.9B ($23.3B),12%→19% |
| 35 | TSMC's N2 node is almost booked out for the next two years (Culpium,2026-02-26) — https://www.culpium.com/p/tsmcs-n2-node-is-almost-booked-out | analysis | quarterly-need → plan → pay-to-lock mechanism; Apple first N2 customer; NVIDIA FY26 $216B visibility |
| 36 | TSMC2nm three-layer constraint (Paradox Intelligence,2026-03-23) — https://www.paradoxintelligence.com/news/tsmc-2nm-three-layer-constraint-2026 | analysis |78–104wk lead times; Apple48–50% structural floor; "TSMC minus Apple minus Nvidia" |
| 37 | TSMC N2 ramp2026: capacity, allocation, customer adoption map (SpecForge,2026-09-20) — https://www.sourcebyspec.com/news/tsmc-n2-2nm-ramp-2026-capacity-allocation-and-customer-adoption-map.html | analysis | N2 split table; Rubin on N3P; TPU/Trainium node placement |
| 38 | TSMC's Advanced Chip Capacity Is Booked Out Through2028 (Dataconomy,2026-03-31) — https://dataconomy.com/2026/03/31/tsmcs-advanced-chip-capacity-is-booked-out-through-2028/ | press | booked through2028; Apple >50% early N2; Broadcom "nearing production limits";3nm kick-offs suspended |
| 39 | Will Apple struggle to secure chip production lines vs NVIDIA? (GIGAZINE,2026-01-16) — https://gigazine.net/gsc_news/en/20260116-apple-nvidia-tsmc-capacity/ | press | Apple in12+ fabs; HPC +48% vs phone +11%; Apple as investment driver |
| 40 | Nvidia, Apple, Broadcom in 'fierce' battle to make chips at TSMC (CNBC,2026-10-15) — https://www.cnbc.com/2026/10/15/nvidia-apple-broadcom-in-fierce-battle-to-make-chips-at-tsmc.html | press | Kevin Zhang gatekeeper;10 calls/day;534 customers, top-10 =78%; newcomer support |
| 41 | TSMC40周年權力桌次 (BusinessToday,2026-12-29) — https://www.businesstoday.com.tw/article/category/183015/post/202612290008/ | press (Chinese) | Apple = most-priority on N3/N2; AMD third seat; Qualcomm influence decline |
| 42 | TSMC — The AI Foundry Monopoly (Jeff Research,2026-06-30) — https://jeff.upamanyuacharya.com/reports/tsmc-deep-dive/ | analysis | NVDA23%/AAPL18%/AMD7%; top-2 =41%; nowhere-else-to-go inversion |
| 43 | Google splits its next TPU in two (THENEXTWEB,2026-04-22) — https://thenextweb.com/news/google-ironwood-tpu-inference-cloud-next | press | TPU8t (Broadcom) /8i (MediaTek) both TSMC2nm, late2027 |
| 44 | AI Chip Roadmaps (ToAlpha Industry Research,2026-11-16) — https://toalpha.tw/reports/toalpha-ai-chip-roadmaps-20261116-en.pdf | industry research | Trainium42nm end-2027; Feynman2028; TPU/Trainium/MTIA wafer + packaging map |
| 45 | TSMC2025 Annual Report ch5: Operational Highlights (TSMC IR) — https://investor.tsmc.com/static/annualReports/2025/english/pdf/2025_tsmc_ar_e_ch5.pdf | filing |534 customers;12,682 products;305 technologies |
| 46 | Taiwan Strait customer review (Scrutica,2026-12-18) — https://scrutica.com/scenarios/taiwan-strait | analysis |101-customer graph;63/81 filings name TSMC; five customers named Mar2025; filing-level quotes |
| 47 | TSMC tracked customers (wafergraph, verified2026-06-12) — https://wafergraph.com/company/tsmc | dataset |98-customer roster by segment (startups, display tail, design houses, IDMs) |
| 48 | Customer Analysis — TSMC (Mohammed Sumon,2026-05-03) — https://mohammed-sumon.com/research/semiconductor-cohort/docs/TSM/customer.html | analysis | routine top-10 occupants incl. Marvell, Sony, hyperscaler designs |
| 49 | Samsung Foundry spreads its wings:121 customers, Tesla/Broadcom/Intel/Waymo MPW (FN News,2026-03-11) — https://en.fnnews.com/news/202603111813328056 | press | customer base35→121 since2017; MPW roster |
| 50 | Samsung Electronics2026 Interim Business Report (1Q26) — https://images.samsung.com/is/content/samsung/assets/global/ir/docs/2026_1Q_Interim_Report.pdf | filing | Tesla contract KRW165.44B (Jul2025–Dec2033); major-customer disclosure |
| 51 | Samsung Investor Presentation: Foundry2026 — https://images.samsung.com/is/content/samsung/assets/global/ir/docs/Samsung_Investor_Presentation_Foundry_2026_V3.pdf | IR deck | MP customers1×→2.9×→3.9×; Mobile39%→10%, HPC28%→66% |
| 52 | Samsung Foundry Customer List2026 (KoreaInvestInsights,2026-05-03) — https://koreainvestinsights.com/post/samsung-foundry-customer-list-tesla-tenstorrent-2026-05-03/ | analysis | Tesla/Tenstorrent/Qualcomm/Google/Ambarella roster; ex-customer set |
| 53 | Top Semiconductor Foundries in2027 (TelecomLead,2026-12-03) — https://telecomlead.com/semiconductor/top-semiconductor-foundries-in-2027-customers-ai-chip-manufacturing-revenue-and-fab-investments-128963 | aggregation | per-foundry rosters; Q3'26 revenues; GF >250 customers |
| 54 | Samsung eyes profit as Tesla, Qualcomm, AMD orders grow (ChosunBiz,2026-01-26) — https://biz.chosun.com/en/en-it/2026/01/26/6EC7HDODFZC2BCALFD4ASCXZNM/ | press | AI6 exclusive; Qualcomm return odds; AMD dual-sourcing push |
| 55 | Samsung ships first HBM4 to NVIDIA, secures IBM/Qualcomm (SEDaily,2026-02-24) — https://en.sedaily.com/business/2026/02/24/samsung-ships-worlds-first-hbm4-to-nvidia-secures-ibm-20260224 | press | HBM4 customers; A16/A15 orders; SF2 yields60% |
| 56 | TSMC profile: crypto-mining ASIC supply chain (RigorRank) — https://rigorrank.com/profiles/TSMC | analysis | Bitmain/Canaan/Bitdeer at TSMC (S197nm; SEALMINER) |
| 57 | AMD transcript: Citi's2026 Global TMT Conference (stockanalysis,2026-09-08) — https://stockanalysis.com/stocks/amd/transcripts/736068-citi-s-2026-global-tmt-conference/ | transcript | "supply very tight" across wafers/HBM/packaging/substrate; $29–30B commitments;3–5yr planning |
| 58 | AMD to ramp CPU, GPU supply in2027 (Network World,2026-10-07) — https://www.networkworld.com/article/4231781/amd-to-ramp-cpu-gpu-supply-in-2027-as-ai-demand-surges.html | press | AMD ramp depends on TSMC/SK hynix/Samsung; CoWoS slots "wrestled" from competitors |
| 59 | Broadcom Q32026 earnings call transcript (Motley Fool,2026-09-09) — https://www.fool.com/earnings/call-transcripts/2026/09/09/broadcom-avgo-q3-2026-earnings-call-transcript/ | transcript | "secured supply" $115B2027/$230B2028; Google LTA; Anthropic/OpenAI/Meta GW commitments |
| 60 | Broadcom to supply Anthropic with3.5GW of TPU capacity from2027 (Tom's Hardware,2026-04-07) — https://www.tomshardware.com/tech-industry/broadcom-expands-anthropic-deal-to-3-5gw-of-google-tpu-capacity-from-2027 | press | three-way Google/Broadcom/Anthropic supply agreement through2031 |
| 61 | SK hynix wins two-thirds of NVIDIA's HBM4 orders (Yonhap,2026-01-28) — https://en.yna.co.kr/view/AEN20260128002800320 | press | NVIDIA ~70% of HBM4 demand to SK hynix; Counterpoint HBM4 split54/28/18 |
| 62 | NVIDIA's HBM share to fall below50% (MK Business,2026-12-27, Omdia) — https://www.mk.co.kr/en/business/12243709 | aggregation | Omdia: NVIDIA71%(2025)→57%(2026)→43%(2027); ASIC demand growth |
| 63 | The Memory Wall: HBM and the AI Buildout (Stack & State,2026-09-23, upd.2026-12-23) — https://www.stackandstate.com/articles/memory-wall-hbm-ai-buildout/ | analysis | Micron29 SCAs take-or-pay through2030 (~$100B min-price RPO); Morgan Stanley2027 split37/36/12 |
| 64 | NVIDIA's weakening dominance to benefit Samsung (Korea Times,2026-11-16) — https://www.koreatimes.co.kr/business/tech-science/20261116/nvidias-weakening-ai-chip-dominance-to-benefit-samsung-analysts | press | KB/Macquarie/JPMorgan HBM mixes; Samsung-AMD preferred-HBM4 MOU |
| 65 | The rise of the alt AI accelerators (SC26 wrap; The Register,2027-01-01) — https://www.theregister.com/hpc/2027/01/01/the-rise-of-the-alt-ai-accelerators/5313280 | press | four-company grade card (Cerebras A- …); disaggregated-inference niches; CUDA-barrier easing |

### Paywalled

*Full text requires a subscription or payment; kept here for provenance (moved 2027-01-01).*

| # | Reference | Type | What it supports |
|---|---|---|---|
| 66 | Apple-TSMC: The Partnership That Built Modern Semiconductors (SemiAnalysis,2026-01-08) — https://newsletter.semianalysis.com/p/apple-tsmc-the-partnership-that-built | analysis (subscription) | two anchor tenants; NVIDIA N2 share →48%; node-behind economics |
| 67 | The Reordering To AI/HPC: TSMC's2026 Outlook (The Diligence Stack,2026-01-20) — https://www.thediligencestack.com/p/the-reordering-to-aihpc-tsmcs-2026 | analysis (subscription) | Bajarin model: NVDA $33B/22%, Apple $27B/18%; Broadcom →4th |
| 68 | The Great AI Silicon Shortage (SemiAnalysis,2026-03-12) — https://newsletter.semianalysis.com/p/the-great-ai-silicon-shortage | analysis (subscription) | AMD on N3/MI400 XCD on N2; tightness worsens into2027 |
