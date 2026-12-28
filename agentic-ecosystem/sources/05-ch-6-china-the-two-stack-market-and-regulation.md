# Ch 6 — China: the two-stack market and regulation

[← Back to main report](#main)

## The two-stack market
China in late 2026 runs two compute stacks, and the split is now institutionalized. Stack one — the domestic stack — is being curated by the state: the first-ever inclusion of AI chips in a "secure and reliable" procurement list added nine domestic options including Hygon, Iluvatar CoreX, MetaX, and Moore Threads <span class="tag tag-reported">reported</span> (tomshardware.com; scmp.com, accessed 2026-12-08). Stack two — the foreign-accessible stack — is what remains purchasable under export controls, and it shrinks with every regulatory revision. The two stacks use different silicon, different software ecosystems, and increasingly different buyers; treating China as one market is the most common sizing error Western analyses make.

Within the domestic stack, Huawei is the center of mass: it controls ~75% of China AI chip production, and the Ascend 910C is reported at ~60% of H100 inference performance <span class="tag tag-unverified">unverified</span> (secondary reporting via facebook.com/asiaonecom — this figure is reported-secondary, not benchmark-verified, and should be treated as directional). The nine new list entries matter because procurement lists in this market are demand guarantees: inclusion moves silicon from "available" to "procured at scale," regardless of raw performance.

The curation is political, not purely technical: Cambricon and Baidu Kunlunxin — two of the most visible domestic AI chip efforts — were left off the list <span class="tag tag-reported">reported</span>. Buyers inside China should read list membership as a funding and distribution signal; buyers outside should read it as evidence that China's domestic stack is being consolidated around a curated winner set, which affects competitive dynamics for every vendor selling into the region eventually.

## Regulation
Three regulatory instruments dominate the China compute story in 2026, and they interact. China's "secure and reliable" procurement list is a demand-side instrument (it decides what may be purchased for secure/relevant procurement). US export controls are a supply-side instrument — and CRS report R48642 (congress.gov) notes that US guidance says *any* use of Huawei Ascend AI chips violates export controls <span class="tag tag-reported">reported</span>, a compliance trap for multinationals with China operations that accidentally import Ascend capacity. The EU AI Act (Ch 7) is a third regime that shapes the foreign-accessible stack's software layer rather than its silicon.

The regulatory effect is best captured by one quote: "export controls restructured China's chip ambitions rather than slowing them" <span class="tag tag-reported">reported</span> (siliconanalysts.com). Restructured means: domestic design starts (Hygon, Iluvatar, MetaX, Moore Threads), state-curated procurement, and a domestic stack that no longer needs to match H100-class performance to be sufficient for the domestic market — the Ascend 910C's reported ~60%-of-H100 inference position <span class="tag tag-unverified">unverified</span> is "good enough" when the alternative is unavailable.

For rack designers selling into or alongside China, the practical rule is separation: do not let stack-one and stack-two components share a supply chain, a compliance posture, or a management plane. The regulation table below summarizes the instruments and their rack relevance.

<span class="figure-label">Ch 6 / Regulation table</span>
| Instrument | Status | Relevance to racks / chips |
|---|---|---|
| China "secure and reliable" procurement list — AI chips | First-ever inclusion of AI chips; nine domestic options added incl. Hygon, Iluvatar CoreX, MetaX, Moore Threads; Cambricon and Baidu Kunlunxin NOT on list reported (tomshardware.com; scmp.com) | Demand guarantee for listed silicon; shapes domestic rack designs and fleet composition; exclusion of two high-profile vendors is itself a market signal |
| US export controls — Huawei Ascend | CRS R48642 (congress.gov): US guidance says any use of Huawei Ascend AI chips violates export controls reported | Compliance trap for multinationals; forces stack separation in corporate fleets; constrains foreign-accessible stack in China |
| US export controls — advanced compute overall | Restructured (not slowed) China chip ambitions reported (siliconanalysts.com); Huawei ~75% of domestic production unverified (secondary) | Global HBM/advanced-packaging demand rises as China scales domestic supply; price effects land everywhere else |
| EU AI Act (cross-reference) | GPAI obligations + enforcement from 2026-08-02; fines to €15M / 3% worldwide turnover (Ch 7) | Shapes the software/compliance layer of the foreign-accessible stack; not a silicon instrument, but determines which models may be served where |

## Procurement implications
For Chinese buyers, procurement is now a curation game: list membership determines scale, and the absence of Cambricon/Kunlunxin shows the state is willing to bypass celebrated names. The rational domestic procurement strategy is to standardize on listed silicon (Huawei Ascend at the center, with the nine listed alternatives as negotiation leverage) while keeping the software portability layer open, because the domestic stack's performance ceiling (reported ~60% of H100 inference <span class="tag tag-unverified">unverified</span>) makes software efficiency the differentiator.

For non-Chinese buyers with China exposure, the CRS finding is the operative fact: any Ascend use may violate US export controls <span class="tag tag-reported">reported</span>. That means fleet separation is not a preference but a legal requirement — separate procurement, separate management planes, separate compliance documentation. The two-stack comparison cards below make the constraints side by side.

For vendors, the two-stack market is a product-splitting opportunity and a risk: domestic-listed silicon gets demand certainty; foreign-accessible silicon gets performance certainty but regulatory fragility. Ch 23's SWOT and Ch 27's scenarios both treat stack divergence as a structural (not cyclical) feature.

<span class="figure-label">Ch 6 / Two-stack infographic (interactive comparison: domestic vs foreign-accessible stack)</span>
<div class="cards">
  <div class="card" data-detail="Domestic stack — silicon: Huawei Ascend (~75% of China production, unverified-secondary); 9 listed alternatives incl. Hygon, Iluvatar CoreX, MetaX, Moore Threads. Cambricon/Kunlunxin excluded.">### Domestic stack — silicon <span class="tag tag-reported">reported</span> / <span class="tag tag-unverified">unverified</span><div class="small">Ascend-centered; curated list = demand guarantee. Ascend 910C ~60% of H100 inference (reported-secondary).</div></div>
  <div class="card" data-detail="Domestic stack — demand mechanism: 'secure and reliable' procurement list; first-ever AI chip inclusion. Political curation visible in exclusions.">### Domestic stack — demand <span class="tag tag-reported">reported</span><div class="small">List membership is the procurement signal; exclusions are news.</div></div>
  <div class="card" data-detail="Foreign-accessible stack — constraint: US export controls; CRS R48642 says ANY use of Huawei Ascend violates export controls per US guidance.">### Foreign-accessible — constraint <span class="tag tag-reported">reported</span><div class="small">Compliance trap: accidental Ascend import can violate controls.</div></div>
  <div class="card" data-detail="Foreign-accessible stack — software layer: EU AI Act GPAI obligations from 2026-08-02 shape which models/serving stacks operate (Ch 7).">### Foreign-accessible — software regime <span class="tag tag-reported">reported</span><div class="small">AI Act governs the model/serving layer, not the silicon.</div></div>
  <div class="card" data-detail="Structural view: 'export controls restructured China's chip ambitions rather than slowing them' (siliconanalysts). Two stacks will coexist; global supply tightens as domestic capacity scales.">### Net effect — restructuring, not slowing <span class="tag tag-reported">reported</span><div class="small">Global HBM/packaging demand rises; separation is the operating rule.</div></div>
  <div class="card" data-detail="Buyer rule: never share supply chain, compliance posture, or management plane between stacks. Treat list membership as a funding signal; keep software portability open.">### Buyer rule — separate the stacks <span class="tag tag-estimate">estimate</span><div class="small">Judgment synthesis; grounded in the reported instruments above.</div></div>
</div>

<div style="border:2px solid var(--accent);border-radius:10px;padding:10px 14px;margin:1.2em 0" data-detail="Three takeaways from Ch 6">
<span class="figure-label">Ch 6 / Key takeaways</span>

- **China is now two markets with two stacks.** The curated domestic list (9 vendors; Cambricon/Kunlunxin excluded <span class="tag tag-reported">reported</span>) institutionalizes the split; sizing China as one market overstates foreign-vendor access.
- **The Ascend compliance trap is real.** CRS R48642: US guidance says any use of Huawei Ascend violates export controls <span class="tag tag-reported">reported</span> — multinationals need fleet separation, not just vendor preference.
- **Controls restructured, not slowed.** Domestic capacity at scale raises global HBM/packaging demand; the ~75% Huawei production share and ~60%-of-H100 inference figures remain <span class="tag tag-unverified">unverified</span> and should be re-benchmarked before any purchase decision.

</div>
<div class="takeaways"><strong>Takeaways — Ch 6</strong>

- The market is now structurally split between a curated domestic stack and foreign-accessible alternatives, rather than being a single unified market.
- Inclusion on a domestic procurement list reads as a funding and distribution signal, while exclusion shapes which vendors buyers inside the market can realistically choose.
- Domestic-listed silicon brings demand certainty, whereas foreign-accessible silicon brings performance certainty alongside regulatory fragility.
- Multinational buyers therefore need fleet separation and compliance planning, not merely a preference for one vendor over another.
</div>
