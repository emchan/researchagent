# Cache, batch, and context: the multipliers behind the token bill

Chapter 4 prices tokens; this chapter prices the **modifiers** — the multipliers a vendor applies
on top of the base rate depending on how you shape the request. They are where two fleets with the
same headline token price can have very different bills. Every multiplier below is quoted from a
dated fetch; none is inferred from vendor marketing.

## 6.1 Cache multipliers

| Provider | Cache read (hit) | Cache write | Notes | Source & fetch date |
|---|---|---|---|---|
| OpenAI (GPT-6.x text) | 0.05× standard input | 30-min write 1.25×; 12-h write 2.5× | cached input = 5% of standard input | agentomics/sources/05-prices-openai.md, fetched 2026-12-22 |
| OpenAI (gpt-4o, legacy row) | 1.25 $/M (0.5× its 2.50 $/M input) | — | older-family cache semantics differ from GPT-6.x | agentomics/sources/05-prices-openai.md, fetched 2026-12-22 |
| Anthropic (Sonnet 5.5/5.6, Opus 5.5/5.6) | 0.05× base input | 5-min write 1.25×; 1-h write 2× | "the 5-minute cache saves money after one read, and the 1-hour cache after two" (vendor page) | platform.claude.com/docs/en/about-claude/pricing, fetched 2026-12-29 |
| Anthropic (Fable/Mythos 5.2) | 0.025× base input ($0.20 $/M) | 5-min write 1.25×; 1-h write 2× | deepest cache discount in the fetched matrix | platform.claude.com/docs/en/about-claude/pricing, fetched 2026-12-29 |
| Anthropic (Haiku 5.5) | 0.1× base input ($0.01 $/M ≤100K) | 5-min write 1.25×; 1-h write 2× | long-prompt tier (>100K) prices input 5× | platform.claude.com/docs/en/about-claude/pricing, fetched 2026-12-29 |
| Google Gemini (3.8 Flash / 4 Neon / 4 Carbon) | implicit caching only; announced 0.05× read discount (95%) for Gemini 4 from 2027-01-12 | announced 1.25× base input from 2027-01-12, min 5-min TTL, opt-out available | explicit caching not supported on these tiers | ai.google.dev/gemini-api/docs/pricing, fetched 2026-12-29 |

Structural reading (no new numbers): the cache-read discount is the largest single multiplier any
provider offers (0.025×–0.1× of input). An agent whose system prompt + repo context is stable
across attempts turns that prefix into cache reads on every subsequent call — the Anthropic page
states the 5-minute cache pays for itself after one read. Cache *writes* cost a premium
(1.25×–2.5×), so churn (evicting and re-writing prefixes) is the failure mode to avoid.

## 6.2 Batch and async multipliers

| Provider | Async tier | Multiplier vs standard | Latency traded | Source & fetch date |
|---|---|---|---|---|
| OpenAI | Batch API | 0.5× (GPT-6.x text) | hours | agentomics/sources/05-prices-openai.md, fetched 2026-12-22 |
| OpenAI | Flex processing | same as Batch for GPT-6.x text | hours | agentomics/sources/05-prices-openai.md, fetched 2026-12-22 |
| OpenAI | Background windows | 2-h window 0.7×; 8-h window 0.6× | hours | agentomics/sources/05-prices-openai.md, fetched 2026-12-22 |
| OpenAI | Fast mode ("priority processing") | 2× standard | lower latency | agentomics/sources/05-prices-openai.md, fetched 2026-12-22 |
| OpenAI | Ultrafast | 3× standard (promo through 2027-02-28; 6× from 2026-03-01 for 6.2 astra/sol) | lowest latency | agentomics/sources/05-prices-openai.md, fetched 2026-12-22 |
| Anthropic | Batch API | 0.5× input and output | hours | platform.claude.com/docs/en/about-claude/pricing, fetched 2026-12-29 |
| Anthropic | Fast mode | 2× base (Fable 5.2 $16/$80) | higher tok/s | platform.claude.com/docs/en/about-claude/pricing, fetched 2026-12-29 |
| Google | Batch API | 0.5× | hours | ai.google.dev/gemini-api/docs/pricing, fetched 2026-12-29 |
| Google | Priority tier | ~1.8× (Gemini 4 Carbon $7.20/$36) | priority | ai.google.dev/gemini-api/docs/pricing, fetched 2026-12-29 |
| Google | Contributor tier (invite-only) | 0.5× standard, prompts may be used for product improvement | standard | ai.google.dev/gemini-api/docs/pricing, fetched 2026-12-29 |

The 0.5× async discount is now a cross-provider constant: the lever is **workload shaping**
(what can wait), not vendor selection. Note the asymmetry: batch discounts apply to both input
and output at all three providers, while priority premiums apply mainly to output latency.

## 6.3 Context-length pricing

| Provider | Boundary | Effect above boundary | Source & fetch date |
|---|---|---|---|
| OpenAI | 272,000 input tokens | long rates apply to ALL request tokens: input 2×, output 1.5× (e.g. Astra 8→16 in, 40→60 out) | agentomics/sources/05-prices-openai.md, fetched 2026-12-22 |
| Anthropic | prompt length (Haiku 5.5: >100K) | Haiku input 5× ($0.10→$0.50), output 5× ($0.50→$2.50); per-request pricing | platform.claude.com/docs/en/about-claude/pricing, fetched 2026-12-29 |
| Anthropic (4.6+ except Haiku 5.5) | full 1M context | standard pricing across the whole window | platform.claude.com/docs/en/about-claude/pricing, fetched 2026-12-29 |
| Google Gemini 4 (Neon/Carbon) | 1M unified context | standard pricing; long-decode generation up to 1M tokens | ai.google.dev/gemini-api/docs/pricing, fetched 2026-12-29 |

An agent loop that re-sends a growing context every attempt walks this boundary silently: on
OpenAI the whole request re-tiers above 272K input tokens; on Anthropic Haiku the whole prompt
re-tiers above 100K. Context discipline (summarize, evict, pin a stable prefix) is therefore a
pricing control, not just a quality control — see ch. 2's cost stack and ch. 3's formula.

## 6.4 Tool-call overhead is priced too

- OpenAI web search: $10.00 per 1k calls + search-content tokens at model rates; some mini models
  bill a fixed 8,000-token block per call (agentomics/sources/05-prices-openai.md, fetched 2026-12-22).
- Anthropic web search: $10 per 1,000 searches; web fetch free; tool-use system-prompt overhead is
  ~285–675 input tokens per request depending on model/toolset; bash tool adds 244–325 input tokens;
  text editor tool adds 745–974 (platform.claude.com/docs/en/about-claude/pricing, fetched 2026-12-29).
- Google search grounding: Gemini 3+ models get 5,000 free searches/month, then $14 per 1,000
  requests (ai.google.dev/gemini-api/docs/pricing, fetched 2026-12-29).
- Anthropic Managed Agents bill session runtime at $0.08/session-hour (running status only) —
  a per-agent cost line that token pricing alone does not capture (fetched 2026-12-29).

## References

- agentomics/sources/05-prices-openai.md (fetched 2026-12-22); platform.claude.com/docs/en/about-claude/pricing and ai.google.dev/gemini-api/docs/pricing (both fetched 2026-12-29, live this run — re-fetch before relying on them for purchases).
- ch. 2 (cost stack of one agent run), ch. 3 (cost per solved task formula), ch. 4 (price matrix).
