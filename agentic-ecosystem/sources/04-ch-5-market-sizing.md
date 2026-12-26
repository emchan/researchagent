[← Back to main report](#main)

## Forecast vintages and scope
Every market-size number in this chapter carries a vintage and a scope. The 2026 figures below were compiled 2026-12-08 from operator guidance and press compilations; they are guidance figures (what operators *said* they would spend), not realized spend, except where noted (io-fund.com's H1 2026 actuals of $301B across the big four <span class="tag tag-reported">reported</span>). Guidance figures move during the year — Microsoft's ~$170B was already cut from a prior outlook because of third-party data-center delays <span class="tag tag-reported">reported</span> — so a single "the market size" number would be dishonest.

Scope differences explain most of the spread. Fortune's 2026-10-31 compilation references $828B combined and includes SpaceX (up to $88B), a non-hyperscaler cloud name; GPU Smith and datacentres.com report ~$700–750B / $720–745B on presumably narrower definitions; walnutinvest.com's tracker shows full-year guidance ~$730B, almost double the prior year <span class="tag tag-reported">reported</span>. The chapter therefore presents the source band ($700–828B) rather than a point estimate, and charts each source's scope separately below.

What is *not* included in any of these figures: neocloud capex (CoreWeave-class debt-funded buildout), enterprise on-prem, sovereign/AI-factorial projects, and China's domestic stack (Ch 6) — which is why the serviceable-market table below labels its bases explicitly rather than pretending to a total-address-number consensus.

## Hyperscaler capex
The per-operator guidance from Fortune's compilation: Amazon ~$220B, Alphabet up to $205B, Microsoft ~$170B, Meta up to $145B, SpaceX up to $88B <span class="tag tag-reported">reported</span> (fortune.com/2026/10/31/big-tech-ai-capital-spending-spree, accessed 2026-12-08). The walnutinvest tracker's Q2 realized figures — Amazon $77.3B, Alphabet $51.4B, Microsoft $39.4B, Meta $33.9B <span class="tag tag-reported">reported</span> — show the run-rate behind the guidance; the H1 actuals of $301B (io-fund.com <span class="tag tag-reported">reported</span>) sit between the two framings depending on which operators and definitions are counted.

Two charts follow: one compares source totals (scope caveat per bar), one compares per-operator guidance. Both use the same underlying verified figures; the difference is purely which cut of the data each chart shows.

<span class="figure-label">Ch 5 / Market/capex estimates chart (source scope comparison)</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch5-capex-sources" aria-label="Bar chart comparing 2026 AI capex estimate sources"></canvas></div>
Bars show each source's stated figure or midpoint; scope differs per source (SpaceX included in Fortune's $828B headline; io-fund counts H1 actuals only). All figures <span class="tag tag-reported">reported</span> as of 2026-12-08; comparisons across bars are scope-mismatched by design — read the captions, not just the bars.

<span class="figure-label">Ch 5 / Capex guidance chart (2026 operator guidance, Fortune compilation)</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch5-capex-guidance" aria-label="Bar chart of 2026 capex guidance by operator"></canvas></div>

## Serviceable market
The serviceable-market table below decomposes the guidance band into segments using only figures verified in this research pass. Where no verified figure exists for a segment (notably neoclouds and China's domestic stack), the cell says so rather than importing an outside forecast. This is deliberately conservative: a sizing chapter that fabricates a TAM is worse than one that shows its work.

The basis column is the important column. "Computed from Fortune guidance" means the number is arithmetic on a reported figure (tagged <span class="tag tag-estimate">estimate</span>); "guidance (reported)" means an operator said it (tagged <span class="tag tag-reported">reported</span>); "not verified this pass" means this chapter declines to guess.

<span class="figure-label">Ch 5 / Serviceable market table</span>
| Segment | 2026 estimate | 2028 estimate | Basis |
|---|---|---|---|
| US hyperscaler AI capex (big four) | ~$600–675B guidance (Amazon+Alphabet+Microsoft+Meta, Fortune figures); H1 actuals $301B | unverified — declines to forecast | reported guidance; 2028 cell intentionally blank pending Ch 27 scenarios |
| Frontier-lab capacity commitments (AMD-anchored) | OpenAI 6GW + Meta 6GW + Anthropic ≤2GW announced | unverified | reported announcements; GW→USD conversion omitted because power/venue costs are not public |
| Custom-silicon inference (TPU/Trainium/Ascend/specialists) | Ironwood $12/chip-hr on-demand list price; Trainium3 shipping | unverified | reported price points; no verified volume figures |
| Neocloud buildout | unverified this pass | unverified | Debt-funded; see Ch 23 bust-exposure table for the financing view |
| China domestic stack | 9 domestic AI chips on "secure and reliable" list; Huawei ~75% of domestic production unverified (secondary) | unverified | reported list membership (tomshardware/scmp); share figure secondary-sourced |
| Enterprise self-hosted / sovereign | unverified this pass | unverified | JPMorgan's ~$18B tech budget is the anchor data point but is not AI-only capex |

## Segment spend
The segment-spend table converts the verified guidance figures into a planning view: shares of the ~$828B Fortune-headline total are computed arithmetic (<span class="tag tag-estimate">estimate</span>), while the underlying operator figures are <span class="tag tag-reported">reported</span>. The pie chart below renders the same numbers with visible slice labels and percentages, per the book's chart standards; the assumptions live in the detail bar and in this paragraph.

Assumptions: (1) total denominator = $828B (Fortune headline) — using the lower $700B bound would raise every share; (2) SpaceX is shown separately because it is not a hyperscaler cloud and its inclusion is a feature of the Fortune compilation; (3) "everything else" (neoclouds, enterprise, China domestic, sovereign) is shown as a residual band rather than a number, because this pass verified no aggregate for it. If you have a better denominator, recompute — that is the point of publishing the arithmetic.

<span class="figure-label">Ch 5 / Segment spend table</span>
| Segment | Estimate ($B) | Range ($B) | Assumption |
|---|---|---|---|
| Amazon | 220 | ~200–240 | Fortune "~$220B" guidance; Q2 run-rate $77.3B (walnutinvest) implies H2 acceleration |
| Alphabet | 205 | ≤205 | "Up to $205B" is a ceiling, not a floor; Q2 run-rate $51.4B |
| Microsoft | 170 | ≤170 | Cut from prior outlook on third-party DC delays reported; Q2 run-rate $39.4B |
| Meta | 145 | ≤145 | "Up to $145B"; dual-source AMD/NVIDIA posture spreads the spend |
| SpaceX | 88 | ≤88 | Per Fortune compilation; treated as separate from hyperscaler clouds |
| Rest of market (neoclouds, enterprise, China, sovereign) | Residual — not quantified | unverified | No aggregate verified this pass; deliberately left open (see serviceable-market table) |
<span class="figure-label">Ch 5 / Segment spend pie chart (interactive; assumptions in tooltip/detail)</span>
<div class="chart-wrap" style="height:320px"><canvas id="ch5-segpie" aria-label="Pie chart of 2026 capex guidance shares by operator"></canvas></div>
Shares computed against the $828B Fortune headline (<span class="tag tag-estimate">estimate</span>): Amazon 26.6%, Alphabet 24.8%, Microsoft 20.5%, Meta 17.5%, SpaceX 10.6%. Hover any slice for the assumption detail; the underlying operator figures are <span class="tag tag-reported">reported</span> (Fortune, 2026-10-31).

<div style="border:2px solid var(--accent);border-radius:10px;padding:10px 14px;margin:1.2em 0" data-detail="Three takeaways from Ch 5">
<span class="figure-label">Ch 5 / Key takeaways</span>

- **The honest 2026 number is a band, not a point:** $700–828B of guidance <span class="tag tag-reported">reported</span>, with $301B of H1 actuals <span class="tag tag-reported">reported</span> as the realized-spend anchor. Guidance-minus-actuals is the financing variable to watch.
- **Scope discipline beats magnitude.** The spread between sources is definitional (SpaceX in/out, guidance vs actuals), not evidential; this chapter shows each source's scope instead of averaging them into mush.
- **Unquantified segments stay unquantified.** Neoclouds, China domestic, and enterprise self-hosted have no verified aggregates in this pass — the tables say so, and Ch 23/Ch 27 carry the financing and scenario views instead.

</div>

<div class="takeaways"><strong>Takeaways — Ch 5</strong>

- Market-size figures form a band rather than a precise point, mainly because sources differ in scope and definitions rather than because the evidence is arbitrary.
- Guidance figures describe what operators said they planned to spend, while realised spending is the anchor that shows how plans are actually landing.
- Scope discipline matters: including or excluding particular operators and regions changes totals, so bases must be labelled instead of averaged away.
- Shares of the total likewise depend on the chosen denominator and supplier scope, and should be read as conditional on those definitions.
</div>
;</section>
<section class="chapter" id="ch6">
