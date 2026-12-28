# Ch 24 — Strategic priorities: AMD, Nvidia and Arm (current snapshot)

[← Back to main report](#main)

This chapter is a snapshot as of 2026-12-08 of what AMD, Nvidia, and Arm/AWS are optimizing for, what evidence supports that reading, and what would falsify it. A strategic priority is only real if it shows up in commitments — purchase agreements, foundry bookings, hiring, and product cadence. Where the evidence is a vendor claim, it is tagged <span class="tag tag-reported">reported</span>; where the reading is the writer's inference, it is tagged <span class="tag tag-estimate">estimate</span>.

The three companies are pursuing three different endgames. Nvidia is defending a full-stack monopoly (chip + interconnect + software + acquisition of decode silicon via Groq). AMD is buying share with anchor-customer deals and price/performance. Arm/AWS is vertically integrating the cloud itself so that the silicon choice stops mattering to the customer. Each endgame has a different failure mode, and the "what to test" column below is how a buyer can tell early which endgame is winning.

## Strategic priorities table

Ch 24 / Strategic priorities table

| Company | Top priority | Evidence so far | Main risk | What to test |
|---|---|---|---|---|
| NVIDIA | estimate (writer reading) Defend the full stack: keep Rubin on schedule through the HBM4/CoWoS bottleneck, absorb decode-latency competition via Groq, and keep the CUDA moat the pricing engine. Huang's claim of ~$1T in orders through 2027 (GTC 2026) frames supply as the binding constraint, not demand. reported | reported Vera Rubin NVL144 volume production H2 2026 (3.6 EF FP4/rack, 13 TB HBM4, 260 TB/s NVLink6); Groq acquisition ~$20B (announced ~Dec 2025–Jan 2026) adding SRAM-based decode racks; NVLink Fusion opening NVLink to third parties; CX9 NICs 28.8 TB/s; Rubin production reportedly began Aug 2026; CoreWeave early access Sept 30, 2026. DOJ antitrust probe reported Sept 10, 2026. | estimate Slip risk on Kyber/NVL576 (SemiAnalysis projection of 2028 slip reported July 2026; NVIDIA says roadmap intact); antitrust outcome could force structural remedies; memory price inflation ("extreme pricing conditions" per NVIDIA) compressing customer budgets and pushing them to AMD/custom silicon. | Did Rubin volume production actually begin Aug 2026 (single-source claim)? Does NVL576/Kyber appear on an official 2027 roadmap with specs? How does the DOJ probe resolve, and does NVIDIA's China Groq line survive export controls? |
| AMD | estimate (writer reading) Convert anchor-customer deals (OpenAI 6 GW, Meta 6 GW, Anthropic up to 2 GW) into shipped Helios volume and a credible ROCm story, using warrants and lifetime-revenue commitments to lock customers in. The MI500 (2027) / MI600 (2028) cadence is the retention hook. reported | reported MI400/Helios launched July 23, 2026 (72x MI455X, 31 TB HBM4, up to 2.9 EF FP4); Q1 2026 data-center revenue $5.8B (+57% YoY); MI400 revenue ~$7.2B forecast 2026; OpenAI deal Oct 6, 2025 with warrants up to 160M shares and ~$90–100B potential lifetime revenue; systems from Bull, HPE, Lenovo, Supermicro; OpenAI expects Helios online from Q4 2026. | estimate ROCm/vLLM software maturity is the adoption bottleneck; MI455X bandwidth spec discrepancy (23.3 vs 19.6 TB/s) erodes trust if unmatched in independent tests; TSMC CoWoS + HBM4 allocation limits volume; anchor customers (OpenAI, Meta) also fund competing stacks (NVIDIA, custom silicon), so deals may hedge rather than commit. | Do independent (not AMD-funded) benchmarks match the 2.9 EF FP4 and bandwidth claims? Is Helios actually online at OpenAI in Q4 2026 as OpenAI expects? Does MI500 stay on the 2027 cadence after Rubin ships? |
| Arm / AWS | estimate (writer reading) Make the silicon choice invisible: Graviton5 for hosts and sandboxes, Trainium3/3SR/4 for accelerators, Nitro v7 for the network — so AWS sells outcomes, not chips. External Trainium sales from 2027 would turn the internal cost advantage into a product. reported | reported Graviton5 GA June 10, 2026 (192 Neoverse V3 cores, TSMC 3nm, PCIe Gen6); 13 EC2 families by re:Invent 2026; Trainium3 GA Dec 2, 2026; Trainium3SR SRAM decode preview (2,200 tok/s/user on 1.1T model, 5x vs Trainium3); Trainium4 concept 10x FP4 vs T3 targeted H2 2027; Nitro v7 1.6 Tbps/card with formally verified Nitro Isolation Engine; AWS chip business run-rate >$25B; AWS plans NVLink Fusion support; external Trainium3 chip sales from 2027 (Jassy). | estimate Vendor-adjacent efficiency claims (60 TB/s "memory bandwidth", "2.3x vs x86") if unmet in customer workloads; ARM software gaps (no SME on Graviton5) limiting on-CPU inference; external Trainium sales competing with NVIDIA would invite supply/ecosystem retaliation; Microsoft's capex guidance cuts show demand-side scrutiny reaching AWS-adjacent spending. | Does Trainium3 GA deliver published price/performance vs H100/H200 instances? Does the announced external Trainium3 sale actually ship to non-AWS customers in 2027? Do customer benchmarks confirm the 5x Trainium3SR decode claim at production scale? |

## How the three priorities interact

The three strategies are not independent. Nvidia's Groq acquisition directly targets the decode-latency niche that AWS's Trainium3SR SRAM chip also targets (2,200 tok/s/user on a 1.1T model). AMD's anchor deals with OpenAI and Meta simultaneously weaken Nvidia's pricing power and give AWS a reason to push external Trainium sales. If Nvidia's Rubin ships on time at 120–130 kW racks, the bottleneck moves to grid interconnection — which favors hyperscalers with queued power (Microsoft, Meta, AWS) over neoclouds with balance-sheet strain.

A buyer's read of "who is winning" should not be based on announcements but on three observable quantities: shipped volume (Helios online at OpenAI Q4 2026?), independent benchmark parity (MI455X vs Rubin at matched precision), and price behavior (does NVIDIA hold pricing as AMD and Trainium enter?). Each is testable within two to four quarters.

For the bust-exposure view of these same companies (debt, commitments, and where the systemic risk concentrates), see Ch 23 / Bust exposure table. For the claim-audit view (headline vs conservative reading of vendor numbers), see Ch 25.

<div style="border:2px solid var(--line, #2a3550);border-radius:10px;padding:12px 16px;margin:1em 0;">
<strong>Takeaways — Ch 24</strong>

- <span class="tag tag-estimate">estimate</span> Nvidia's priority is schedule defense through the HBM4/CoWoS bottleneck plus decode-niche absorption via Groq; the testable falsifier is whether Rubin volume production and the Kyber roadmap materialize on the announced cadence.
- <span class="tag tag-reported">reported</span> AMD's priority is converting 6 GW anchor deals (OpenAI, Meta) and warrant-locked lifetime revenue into shipped Helios volume; the testable falsifier is independent benchmark parity and Q4 2026 OpenAI Helios go-live.
- <span class="tag tag-estimate">estimate</span> Arm/AWS's priority is making silicon choice invisible (Graviton5 + Trainium3 + Nitro v7) and monetizing it externally from 2027; the testable falsifier is whether external Trainium sales actually ship and whether vendor-adjacent efficiency claims survive customer workloads.

</div>
<div class="takeaways"><strong>Takeaways — Ch 24</strong>

- A strategic priority only counts as real when it shows up in commitments such as purchase agreements, bookings, hiring, and product cadence.
- The leading vendors are pursuing different endgames, from defending an integrated full stack to buying share through anchor-customer deals and vertical integration.
- Each stated priority carries a falsifier, which makes the analysis testable rather than a story that can absorb any outcome.
- The three priorities interact through shared bottlenecks in memory, packaging, and power, and efficiency claims still have to survive real customer workloads.
</div>
