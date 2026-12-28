# Ch 10 — First principles: what limits an agentic datacenter

<style id="ra-stickhead">.ra-twrap>table>thead th{position:sticky;top:0;z-index:2}.tablewrap.scrollmax>table>thead th{position:sticky;top:0;z-index:2}.ra-twrap.scrollmax{overflow-x:auto}.ra-twrap>table{min-width:max-content}</style><style id="ra-twrap-css">.tablewrap.scrollmax{overflow-x:auto;max-width:100%;-webkit-overflow-scrolling:touch}.tablewrap.scrollmax>table{margin:0}</style>[← Back to main report](#main)

<a id="ch10-power"></a>
## Power delivery: the 10× in four years
An agentic datacenter starts as an electrical problem. Rack IT power has grown roughly tenfold in four years: Hopper-era HGX H100 racks drew <span class="tag tag-reported">reported</span> ~30–40 kW for 8 GPUs; GB200 NVL72 racks <span class="tag tag-reported">reported</span> ~120–130 kW; GB300 NVL72 racks <span class="tag tag-reported">reported</span> 132–140 kW nominal with electrical-design-power (EDRp) peaks quoted up to 142–155 kW; Vera Rubin NVL72 ships in 156 / 187 / 227 kW profiles (MaxLPS / Max-Q / Max-P); Rubin Ultra "Kyber" is quoted at ~600 kW (a 2025 figure that may be revised); and Feynman-era platforms are discussed at the ~1 MW class. Per-GPU power follows the same curve: Blackwell ~1,000–1,400 W per GPU, Rubin guidance ~1,800 W (Max-Q) to ~2,300 W (Max-P), with NVIDIA datasheets assuming 1,800 W/GPU in NVL4 benchmarks. <span class="tag tag-reported">reported</span>

Every generation invalidated the previous electrical design, which is why buyers should treat rack power as a moving target rather than a spec sheet line. GB300 needs 8×33 kW power shelves on a 50 V DC busbar; Rubin needs 4×110 kW shelves and 2×100 A whips per shelf; Kyber is designed around 800 VDC facility-to-rack distribution because 54 V busbars would consume up to 64U of rack space and ~200 kg of copper per 1 MW rack. HPE suggests provisioning busways for 192 kW EDP per GB300 rack — i.e., design headroom above nameplate. <span class="tag tag-reported">reported</span>

For planning, the practical range a buyer must underwrite in 2027 is 120–230 kW per AI rack for current-generation deployments, with 600 kW-class Kyber racks a 2027–2028 facility decision. Any figure outside these bands should be treated as <span class="tag tag-unverified">unverified</span> until a vendor datasheet confirms it.

<span class="figure-label">Ch 10 / Power delivery table</span>
| Rack generation | Approx IT power | Cooling | Status (as of 2026-12-08) |
|---|---|---|---|
| Hopper HGX H100-era (8 GPU) | ~30–40 kW reported | Air or air-assisted; some liquid retrofits | Installed base; still the reference for air-cooled rooms |
| GB200 NVL72 | ~120–130 kW reported | Mostly liquid (direct-to-chip) | Shipping 2024–2026 |
| GB300 NVL72 | 132–140 kW nominal; EDP up to 142–155 kW; HPE suggests 192 kW busway provisioning reported | ~90% liquid / ~10% air heat capture reported | Shipping; 8×33 kW shelves on 50 V DC busbar |
| Vera Rubin NVL72 | 156 / 187 / 227 kW (MaxLPS / Max-Q / Max-P profiles) reported | Described as 100% liquid-cooled, 45 °C warm-water inlet reported | Volume production H2 2026 per NVIDIA roadmap; draw profiles vendor-stated |
| Rubin Ultra "Kyber" | ~600 kW quoted (2025 figure, possibly revised) reported | 800 VDC facility-to-rack distribution planned; liquid | unverified — specs "in flux"; slip reports to 2028 contested by NVIDIA ("roadmap intact") |
| Feynman-era | ~1 MW class discussed reported | Not finalized | Roadmap horizon; treat as unverified |
<span class="figure-label">Ch 10 / Rack power chart</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch10-rack-power" role="img" aria-label="Bar chart of rack IT power by generation, showing approximate ranges from 30-40 kW Hopper era to ~600 kW Kyber and ~1 MW Feynman class"></canvas></div>
Bars show approximate ranges (floating bars: low→high) compiled from the reported figures above; midpoint placement within a range is <span class="tag tag-estimate">estimate</span>. Kyber and Feynman are point/roadmap figures, not measured.

<a id="ch10-heat"></a>
## Heat rejection: liquid is now the default
The heat split has moved decisively. GB300 NVL72 captures ~90% of heat in liquid and ~10% in air; Vera Rubin NVL72 is described as 100% liquid-cooled with a 45 °C warm-water inlet. CDU capacities quoted by vendors: in-rack up to 250 kW, in-row up to 1.8 MW (serving 8 racks), and liquid-to-air sidecars up to 200 kW with no facility water. In-row CDUs currently top out around 2 MW, while Rubin needs roughly 2× the heat per rack versus GB300 — so a single in-row CDU row is already at its practical limit at Rubin densities. <span class="tag tag-reported">reported</span>

Air-only remains viable only at Hopper-class densities (~30–40 kW/rack) or via sidecar liquid-to-air units in the 200 kW class. Anything at GB300/Rubin density requires facility water, rear-door heat exchangers, or direct-to-chip loops; buyers retrofitting old rooms should price CDUs, CDU-to-row mapping, and water chemistry as first-order costs, not afterthoughts. <span class="tag tag-estimate">estimate</span> (read-across from the reported cooling splits)

Heat reuse and warm-water operation (45 °C inlet) change facility PUE and mechanical plant design; the 10% air fraction on GB300 means even "liquid" racks still need some air handling for memory/NIC/PSU losses. <span class="tag tag-reported">reported</span> split; PUE impact depends on site — <span class="tag tag-unverified">unverified</span> without a site model.

<a id="ch10-grid"></a>
## Grid interconnection: the queue is the constraint
The grid, not the chip, is now the pacing item in several markets. ERCOT's large-load queue reached ~420.5 GW of requests across 530 pending requests (June 18, 2026 ERCOT filing), versus only ~37.1 GW approved (80 requests) and ~8.9 GW energized (40 requests), with data centers ~90% of queued load; ERCOT's generation queue stood at ~466 GW in November 2026. PJM showed a 373 GW active generation queue (Dec 2026) and ~39.5 GW of deduplicated DC/AI large-load requests with ~11.2 GW expected built; average time-to-power is ~32.5 months in PJM and ~26 months in ERCOT. US-wide, the 7-ISO queue is ~1.43 TW across 7,293 projects (Kardashev Labs, Nov 2026). <span class="tag tag-reported">reported</span>

Most queued load is speculative: the AIxEnergy ELL-2.2.0 model estimates that of 142.7 GW of AI/DC load queued US-wide, only ~36.8 GW is expected built — ~74.2% phantom/speculative/blocked. Modo Energy estimates only ~7% of ERCOT's requested DC load reaches its 2030 forecast, versus ~49% in PJM; the ERCOT queue equals 542% of its 91 GW record peak. Buyers should therefore underwrite realization ratios by market (ERCOT ~7% vs PJM ~49% per Modo), not queue headlines. <span class="tag tag-reported">reported</span> (model estimates cited as reported figures of those models)

Capacity pricing confirms scarcity where it binds: PJM capacity prices hit their $325–333/MW-day caps in 2026, which converts to roughly $118–121/kW-month at the cap (<span class="tag tag-estimate">estimate</span>: 325–333 × 365 / 1000 / 12 ≈ 118–121, planning arithmetic). The marginal cost of a kW in constrained markets is now a line item in TCO models (Appendix E), not an overhead assumption.

<a id="ch10-memory"></a>
## Memory supply: HBM and DDR5 both tighten
Memory is a hard physical constraint on rack build-out. HBM consumes 3–4× the wafer area of commodity DRAM per bit-equivalent; TSV capacity share of DRAM wafers rises from 23% to 29% (2026→2027); DRAM wafer capacity goes 2.22M→2.54M wpm. TrendForce forecasts HBM bits growing +40–55% in 2027 with demand outstripping supply, blended HBM ASP up +121–122% YoY to $3.70/Gb in 2027, HBM4 becoming mainstream in 2027 (51% of HBM shipments) with HBM4E at 7%, and HBM3E falling from 69% to 40% share. <span class="tag tag-reported">reported</span>

Commodity memory is not a safe harbor: the 16Gb DDR5 chip contract price went from $8.70 (Oct 2025) to $48 (Sep 2026), +451%; the DDR4 8Gb part hit a record $27.50 (Oct 2026), meaning DDR4 per-Gb now costs more than DDR5. Q3 2026 DRAM industry revenue was ~$192.6B (+24.5% QoQ; +369% YoY per Counterpoint) while bit shipments grew only ~4%. Samsung's reported HBM4 asking price for 2027 annual contracts is $4.5–4.9/Gb versus an HBM3E long-term-agreement reference near $1.50/Gb. TrendForce expects 2027 price gains to narrow quarter by quarter and go flat in 2H27. <span class="tag tag-reported">reported</span>

Buyers are responding by trimming specs — 8-Hi HBM instead of 12-Hi, capacity downgrades such as MI450X at 288 GB versus MI455X at 432 GB, and KV-cache offload to cheaper tiers. This is supply-driven, not demand-driven, and it directly shapes the memory-tier architecture in Ch 12. <span class="tag tag-reported">reported</span>

<a id="ch10-capital"></a>
## Interconnect and capital limits
Capital is abundant but concentrated: AI capex is forecast at $1.52T in 2027 (+60% YoY per TrendForce), NVIDIA claims ~$1T in orders through 2027 (Huang, GTC 2026), expects supply bottlenecks at least through fiscal 2028, and describes memory as being in "extreme pricing conditions." Meanwhile TrendForce reports server CPUs — especially from agentic AI and inference demand — in short supply through 2026, with Intel's next-gen server launch slipping to 2027 and Arm-based server CPUs taking a "much larger share." <span class="tag tag-reported">reported</span>

The interconnect limit is therefore two-sided: optical/co-packaged optics are arriving (Ch 11) to keep scale-out fabrics from eating the rack, and capital concentration means a small number of buyers set the marginal price for HBM, CoWoS, and MW. For first-principles purposes: power sets the rack count, grid queues set the timeline, memory sets the spec you can actually buy, and capital sets who gets allocation first. <span class="tag tag-estimate">estimate</span> (synthesis of the reported figures above)

<span class="figure-label">Ch 10 / Takeaways</span>
<div style="border:2px solid var(--accent);border-radius:10px;padding:12px 16px;margin:1em 0">
<strong>Ch 10 takeaways</strong>

- Rack IT power grew ~10× in four years (30–40 kW → 120–142+ kW → 156–227 kW → ~600 kW Kyber quoted); every generation forced a new electrical design (50 V busbar → 4×110 kW shelves → 800 VDC planned). <span class="tag tag-reported">reported</span>
- The grid is the pacing item: ERCOT ~420.5 GW requested vs ~8.9 GW energized; ~74% of US queued AI load is modeled as phantom; time-to-power ~26 months (ERCOT) vs ~32.5 months (PJM). Underwrite realization ratios per market, not queue headlines. <span class="tag tag-reported">reported</span>
- Memory supply drives spec downgrades (8-Hi HBM, 288 GB vs 432 GB SKUs) and pushes KV-cache offload to cheaper tiers — a supply-side fact that shapes Ch 12's memory-tier design. <span class="tag tag-reported">reported</span>

</div>

Sources for this chapter (accessed 2026-12-08 unless noted): research notes file analysis-qwen4-35b-a3b-part3-4.html (snapshot 2026-12-06) citing Supermicro GB300 datasheet (2025-09), HPE QuickSpecs a50009244enw, NVIDIA nvl72-ai-factory docs (2026-03), Lightyard Vera Rubin note (2026-10-22), Tom's Hardware Vera Rubin deep dive (2025-11-17), Lenovo LP2357 (2026-08-30), AIxEnergy weekly benchmarks (2026-12-02/03), dchub.cloud interconnection queue (Dec 2026), Kardashev Labs queue tracker (2026-11-04), Modo Energy (2026-11-03), TrendForce HBM bulletin (2026-11-19) and press (2026-09-29, 2026-12-01), TechRadar (2026-11-11), vlsi.kr (2026-11-14), Counterpoint via vlsi.kr.

<div class="takeaways"><strong>Takeaways — Ch 10</strong>

- An agentic data centre starts as an electrical problem, and each hardware generation can invalidate the previous electrical design.
- Liquid cooling has become the default expectation at high rack density, while grid interconnection queues now pace how quickly capacity can be energised.
- Memory supply tightens alongside power, so HBM and host memory availability must be underwritten together rather than treated as separate shopping lists.
- Interconnect demands and capital concentration add further limits, meaning rack design has to balance power, heat, memory, network, and funding as coupled constraints.
</div>

