# Ch 14 — Cooling, power, and facility checklist

[← Back to main report](#main)

<a id="ch14-checklist"></a>
## Facility checklist
The facility checklist below converts the physics of Ch 10–11 into pass/fail tests a buyer can run before signing a colocation or build lease. Every "target/evidence" cell cites the reported figures from this book's research base; every test is written so a non-expert can run it and get a yes/no. The single most common failure mode in 2026 is not chips — it is a facility that can cool 40 kW per rack meeting a sales team that promised 227 kW. <span class="tag tag-estimate">estimate</span> (framing), with the underlying numbers <span class="tag tag-reported">reported</span>.

Use the checklist in order: power envelope first (everything else follows), then heat rejection, then grid/timeline, then redundancy and operations. A facility that fails the rack-power test cannot be fixed with software; a facility that fails the queue-position test can sometimes be fixed by re-siting. <span class="tag tag-estimate">estimate</span> (process judgment).

<span class="figure-label">Ch 14 / Facility checklist table</span>
| Item | Why it matters | Target / evidence | Pass/fail test |
|---|---|---|---|
| Rack power envelope | Determines busway, UPS, and CDU sizing; every generation raised it ~2× | GB300: 132–140 kW nominal, EDP up to 142–155 kW; HPE suggests provisioning 192 kW busway per rack; Rubin NVL72: 156/187/227 kW profiles reported | Facility doc states per-rack IT kW ≥ your target generation's EDP, with written headroom (≥192 kW/rack for GB300-class) |
| Heat rejection split | Air cannot remove 90%+ of a liquid-generation rack's heat | GB300 ~90% liquid / ~10% air; Rubin described 100% liquid, 45 °C warm-water inlet reported | Vendor confirms liquid capacity per rack ≥ 90% of IT load, or sidecar plan documented |
| CDU capacity mapping | In-row CDUs top out ~2 MW; Rubin needs ~2× GB300 heat per rack | In-rack CDU up to 250 kW; in-row up to 1.8 MW (8 racks); liquid-to-air sidecar up to 200 kW without facility water reported | Row-level heat load ÷ CDU count ≤ CDU rating; fail if a row exceeds ~2 MW |
| Facility water / temperature | Warm-water operation (45 °C inlet) changes chiller plant and PUE | Rubin 45 °C warm-water inlet reported | Water loop can hold 45 °C inlet at design ambient; written water chemistry + flow spec |
| Distribution voltage | 54 V busbars eat rack space and copper at MW class | Kyber designed around 800 VDC facility-to-rack; 54 V would consume up to 64U + ~200 kg copper per 1 MW rack reported | For 600 kW-class racks: confirm 800 VDC path or explicit copper/space budget |
| Grid interconnection position | Queue position, not desire, sets go-live date | ERCOT ~420.5 GW requested vs 8.9 GW energized (Jun 2026); time-to-power ~26 mo ERCOT / ~32.5 mo PJM; ~74% of queued AI load modeled phantom reported | Facility has an energized or contractually advanced interconnection, not a queued request |
| Capacity pricing exposure | Constrained markets price kW at scarcity | PJM capacity prices hit $325–333/MW-day caps in 2026 ≈ $118–121/kW-month reported prices; conversion estimate | TCO model includes capacity/marginal-kW cost at the cap, not at history |
| Redundancy & containment | Liquid racks fail as rows, not islands | Standard N+1/2N practice; containment required for 90%+ liquid capture estimate | Loss of one CDU/tray degrades but does not outage the row; written failover test |
| Network import bandwidth | Agent egress to tools/APIs is north-bound by design | Sandbox racks are message-rate bound (Ch 11); Nitro v7-class 1.6 Tbps/card shows the direction reported | Facility provides diverse carrier access sized to your egress model, with latency to model regions measured |
| Memory supply contract | HBM/DDR5 scarcity drives spec downgrades and lead times | 16Gb DDR5 $8.70→$48 (+451%) Oct 2025→Sep 2026; HBM ASP +121–122% forecast into 2027 reported | Server BOM locked with memory pricing clause; 8-Hi vs 12-Hi HBM decision documented |
| Compliance topology | Residency rules constrain where data may be processed | GDPR/AI Act, HIPAA/GLBA/FedRAMP, PIPL/APPI/PDPA (Ch 7, Ch 13) | Region map matches the residency flow diagram; audit log is region-scoped |
| Operations staffing | Liquid + 800 VDC + microVM fleets are three skill sets | Vendor/OEM reference designs (Dell/HPE/Lenovo/Supermicro for Helios; Intel rack reference 128 CPU/100 kW) reported | OEM or integrator underwrites ops runbook; escalation paths tested |

<a id="ch14-liquid"></a>
## Liquid cooling: from option to default
Liquid cooling crossed the mainstream threshold in the GB300/Rubin generation: ~90% liquid capture on GB300 and a described 100% liquid Rubin NVL72 with 45 °C warm-water inlet. The vendor CDU menu — in-rack up to 250 kW, in-row up to 1.8 MW for 8 racks, liquid-to-air sidecars up to 200 kW with no facility water — gives buyers three deployment shapes: per-rack loops, row-level plant, and sidecar retrofits for existing air rooms. <span class="tag tag-reported">reported</span>

The sidecar option is the underrated one: it lets an enterprise run Rubin-class compute in an air-cooled room by rejecting heat to air locally, at the cost of floor space and fan power. It is also the bridge for Design D (Ch 15) — regulated, air-cooled enterprise deployments that cannot have facility water. <span class="tag tag-estimate">estimate</span> (read-across).

What liquid does not remove: the ~10% air fraction on GB300 (memory, NICs, PSUs, and some trays still need air handling), and the fact that a failed CDU row takes compute with it. Containment, leak detection, and water quality are now facility-critical, not mechanical-critical. <span class="tag tag-reported">reported</span> split; the operational emphasis is judgment.

<a id="ch14-power"></a>
## Power, feed, and redundancy
The electrical chain for a 2026–2027 AI rack runs: utility interconnection → medium-voltage distribution → UPS/rectification → busway (50 V DC for GB300-class; 800 VDC planned for Kyber-class) → power shelves (8×33 kW for GB300; 4×110 kW for Rubin) → rack. Each link has a 2026 failure story: busbar copper mass at 54 V (up to ~200 kg per MW rack), EDP peaks above nameplate (142–155 kW vs 132–140 nominal), and queue positions measured in years. <span class="tag tag-reported">reported</span>

Redundancy design should follow the heat, not the marketing: because liquid rows couple thermally, N+1 at the CDU level protects compute better than N+1 at the PSU level alone. And because grid realization varies 5–10× by market (ERCOT ~7% vs PJM ~49% per Modo), the feed assumption — not the server assumption — is usually the binding constraint on time-to-service. <span class="tag tag-reported">reported</span> realization figures; the redundancy read-across is <span class="tag tag-estimate">estimate</span>.

Power quality also affects the memory supply chain indirectly: when electricity and capacity are scarce, vendors allocate HBM and CoWoS to the largest commitments, which is why capacity reservations and prepayments (OpenAI–AMD 6 GW, Meta 6 GW custom MI450) are becoming the currency of allocation. <span class="tag tag-reported">reported</span> deals; the allocation mechanism is judgment.

<a id="ch14-readiness"></a>
## Deployment readiness
Readiness is a sequence, not a checkbox: (1) secure interconnection or contracted capacity; (2) lock the rack power envelope and heat rejection shape; (3) lock memory supply (HBM tier, DDR5 population) before specs drift; (4) stand up the control plane and audit path (Ch 11/13) before the first tenant workload; (5) rehearse the failover (CDU row loss, queue position loss, memory price shock). Buyers who do (1)–(3) in that order avoid the 2026 pattern of signed leases for rooms that cannot energize. <span class="tag tag-estimate">estimate</span> (process).

The checklist table above is the artifact to hand to a facility team; the pass/fail tests are deliberately binary so that ambiguity gets resolved in negotiation, not in production. <span class="tag tag-estimate">estimate</span> (process).

<span class="figure-label">Ch 14 / Takeaways</span>
<div style="border:2px solid var(--accent);border-radius:10px;padding:12px 16px;margin:1em 0">
<strong>Ch 14 takeaways</strong>

- Run the facility checklist in order — power envelope, heat rejection, grid position — because a rack-power failure is unfixable in software and a queue failure is sometimes fixable by re-siting. <span class="tag tag-estimate">estimate</span> process.
- Liquid is the default at GB300/Rubin density (~90% / 100% liquid capture); sidecar liquid-to-air (up to 200 kW, no facility water) is the bridge for air-cooled enterprise rooms. <span class="tag tag-reported">reported</span> capacities.
- Underwrite grid realization per market (ERCOT ~7% vs PJM ~49%) and capacity pricing at the cap ($325–333/MW-day ≈ $118–121/kW-month), not at historical averages. <span class="tag tag-reported">reported</span> figures; conversion is arithmetic.

</div>
Sources for this chapter: research notes analysis-qwen4-35b-a3b-part3-4.html (snapshot 2026-12-06) citing Supermicro/HPE/Lenovo datasheets, AIxEnergy benchmarks (2026-12-02/03), dchub.cloud (Dec 2026), Modo Energy (2026-11-03), TrendForce (2026-11-19/12-01), TechRadar (2026-11-11), vlsi.kr (2026-11-14); accessed 2026-12-08.

<div class="takeaways"><strong>Takeaways — Ch 14</strong>

- Facility readiness should be tested in sequence, starting with the power envelope and only then moving through heat rejection, grid position, and operational redundancy.
- Liquid cooling is now the default at the highest densities, with liquid-to-air sidecars bridging facilities that cannot yet accept direct liquid infrastructure.
- A failed rack-power test cannot be repaired in software, whereas a weak grid position can sometimes be improved by choosing a different site.
- Clear pass-or-fail checks force ambiguity to be resolved during negotiation rather than discovered during production deployment.
</div>
