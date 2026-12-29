# Tokenomics: the cross-provider price landscape

Tokenomics asks one question per provider: **what does a token cost, here and now?** This chapter
lays the answered question out side by side — OpenAI, Anthropic, Google, and this repo's own
measured self-hosted baseline — with a fetch date on every row. Prices decay fast, so every figure
below carries its source and date; `[not-checked]` marks anything a vendor does not publish.

Label conventions (per `../REPORTING.md` discipline): *claimed* = vendor list price fetched live
from the provider's own pricing page; *measured* = counted from this repo's session database;
*reported* = third-party measurement cited to its source chapter.

## 4.1 The matrix: per 1M tokens, standard tier

| Provider & tier | Input $/M | Output $/M | Cache read $/M | Source & fetch date |
|---|---|---|---|---|
| OpenAI gpt-6-luna (short, ≤272K) | 0.10 | 0.50 | 0.01 | agentomics/sources/05-prices-openai.md, fetched 2026-12-22 |
| OpenAI gpt-6.2-sol (short) | 2.00 | 10.00 | 0.10 | agentomics/sources/05-prices-openai.md, fetched 2026-12-22 |
| OpenAI gpt-4o | 2.50 | 10.00 | 1.25 | agentomics/sources/05-prices-openai.md, fetched 2026-12-22 |
| OpenAI gpt-6.3-astra (short) | 8.00 | 40.00 | 0.40 | agentomics/sources/05-prices-openai.md, fetched 2026-12-22 |
| Anthropic Claude Haiku 5.5 (prompts ≤100K) | 0.10 | 0.50 | 0.01 | platform.claude.com/docs/en/about-claude/pricing, fetched 2026-12-29 |
| Anthropic Claude Sonnet 5.5/5.6 | 2.00 | 10.00 | 0.10 | platform.claude.com/docs/en/about-claude/pricing, fetched 2026-12-29 |
| Anthropic Claude Opus 5.5/5.6 | 4.00 | 20.00 | 0.20 | platform.claude.com/docs/en/about-claude/pricing, fetched 2026-12-29 |
| Anthropic Claude Fable/Mythos 5.2 | 8.00 | 40.00 | 0.20 | platform.claude.com/docs/en/about-claude/pricing, fetched 2026-12-29 |
| Google Gemini 3.8 Flash (through 2026-12-31) | 0.75 | 3.75 | 0.075 | ai.google.dev/gemini-api/docs/pricing, fetched 2026-12-29 |
| Google Gemini 4 Neon | 3.00 | 15.00 | 0.15 | ai.google.dev/gemini-api/docs/pricing, fetched 2026-12-29 |
| Google Gemini 4 Carbon | 4.00 | 20.00 | 0.20 | ai.google.dev/gemini-api/docs/pricing, fetched 2026-12-29 |
| Self-hosted on rental silicon (this repo) | measured | measured | measured | `../token_ledger.json` (update_token_ledger.py): actual cost is electricity only; see the root index token-ledger section |

Notes on the rows above, all from the dated fetches:

- **Gemini 3.8 Flash repricing:** $0.75/$3.75 applies through 2026-12-31; from 2027-01-01 the
  same tier lists $1.50/$7.50 (cache $0.15) — a confirmed 2× step, announced by Google on the
  pricing page (fetched 2026-12-29).
- **Anthropic Sonnet pricing history:** the $2/$10 Sonnet rate was announced as introductory
  pricing through 2026-08-31 and is now the *standard* price; the previously scheduled increase
  to $3/$15 on 2026-09-01 will not occur (Anthropic pricing page footnote, fetched 2026-12-29).
- **OpenAI short/long boundary:** "short" = requests up to 272,000 input tokens; above that the
  long rates apply to all tokens in the request (OpenAI pricing page semantics, fetched 2026-12-22).
- **Google cache semantics:** Gemini caching is implicit-only on these tiers; Google has announced
  that from 2027-01-12 cache writes on Gemini 4 models cost 1.25× base input with a minimum 5-minute
  TTL and a 95% read discount (0.05×) — opt-out available (fetched 2026-12-29).
- **Managed-endpoint spread:** the agentic-ecosystem buyer survey (Ch 10, list prices Nov 2026,
  *reported*) puts frontier managed endpoints at ~$2–8/M in and $12–40/M out, consistent with the
  Sol/Sonnet through Astra/Fable bands in the table.

## 4.2 Structural patterns (read across the matrix)

These are observations about the fetched rows, not new measurements:

1. **Output ≈ 5× input, everywhere.** Every standard tier in the table prices output at five times
   input (0.10→0.50, 0.75→3.75, 2→10, 3→15, 4→20, 8→40). Budgeting rule of thumb: an agent's
   output-heavy phases (code generation, long-decode reasoning) cost 5× their input-heavy phases
   per token — output discipline is the first-order lever, ahead of any provider choice.
2. **Cache reads are 0.025×–0.1× input.** Anthropic prices cache hits at 0.025×–0.1× base input
   depending on family; OpenAI cached input is 5% of standard input on GPT-6.x text models (and
   50% on the older gpt-4o row); Gemini's implicit cache read discount is announced at 95% (0.05×)
   for Gemini 4 from 2027-01-12. Agentic loops with a stable prefix (system prompt + repo context)
   convert most of the input bill into cache reads — the single largest structural discount available.
3. **Async work is 0.5× at all three providers.** OpenAI Batch API = 0.5× standard for GPT-6.x text
   models; Anthropic Batch API = 50% off input and output; Google Batch API = 50% cost reduction.
   The discount is a property of *latency tolerance*, not of the vendor: anything that can wait
   should be shaped into the batch/background tier (OpenAI additionally sells 2-hour = 0.7× and
   8-hour = 0.6× background windows, fetched 2026-12-22).
4. **Priority is ~2× at all three.** OpenAI fast mode = 2× standard; Anthropic fast mode = 2× base
   (Fable 5.2 $16/$80); Google's Priority tier lists Gemini 4 Carbon at 1.8× standard ($7.20/$36).
   Latency SLAs are a priced product everywhere; buy them deliberately.
5. **The tiers converge.** The same three price bands — ~$0.10/$0.50 (Haiku 5.5 / gpt-6-luna),
   ~$2/$10 (Sonnet 5.5 / gpt-6.2-sol), ~$8/$40 (Fable/Mythos 5.2 / gpt-6.3-astra) — exist at both
   closed-API leaders. Provider choice is therefore about *mechanisms* (cache multipliers, context
   boundaries, batch semantics, fast-mode rules), not about headline token price; see ch. 6 below.
6. **Long context re-tiers the bill.** OpenAI's >272K boundary doubles input (and raises output 1.5×);
   Anthropic Haiku 5.5 charges 5× above 100K-token prompts; Anthropic 4.6+ and Gemini 4 include the
   full 1M context at standard rates. An agent loop that stuffs ever-larger contexts silently walks
   into surcharge territory on some providers and not others.

## 4.3 Use-case lens

Mapping the fetch-era matrix onto the use cases in the agentomics directive (qualitative; the
numbers live in 4.1 and ch. 6):

| Use case | Dominant cost term | Cheapest structural lever (from the dated rows) |
|---|---|---|
| RAG (long input, short output) | input tokens | cache reads (0.025×–0.1×) + batch 0.5× for offline indexing |
| Coding agent (long input+output, tool loop) | output tokens + retries | output discipline; stable-prefix cache; batch/background for non-interactive phases |
| Chat (short/short) | per-request overhead | smallest tier that passes the quality bar (Haiku 5.5 / Luna class at $0.10/$0.50) |
| Evaluation sweeps (SWE-bench-class) | attempts × tokens | batch 0.5× + spot fleet (ch. 7) + replay/recovery instead of recompute (ch. 3) |
| Interactive agent SLA | tail latency | priority/fast tiers (~2×) bought only where the SLA demands it |

## 4.4 Interactive — the price ladder

<div class="infographic" id="ago-priceladder">
<h3>Interactive — cross-provider price ladder (per 1M tokens, log scale)</h3>
<p>Bars are log-scaled so the 0.01→40 range is readable; toggle the view to compare standard input,
standard output, cache reads, or the derived batch view (0.5× standard input, the batch discount all
three providers publish). Every bar traces to the dated fetch in the 4.1 table above — no unsourced
values. Data embedded in the inline script mirrors that table; the table remains the source of truth.</p>
<div role="group" aria-label="Price view" style="display:flex;gap:8px;flex-wrap:wrap;margin:10px 0">
<button type="button" data-view="in" aria-pressed="true" style="font:inherit;font-size:.82rem;border:1px solid var(--line);border-radius:8px;padding:.35em .8em;cursor:pointer;background:var(--panel);color:var(--ink)">Standard input</button>
<button type="button" data-view="out" aria-pressed="false" style="font:inherit;font-size:.82rem;border:1px solid var(--line);border-radius:8px;padding:.35em .8em;cursor:pointer;background:var(--panel);color:var(--ink)">Standard output</button>
<button type="button" data-view="cache" aria-pressed="false" style="font:inherit;font-size:.82rem;border:1px solid var(--line);border-radius:8px;padding:.35em .8em;cursor:pointer;background:var(--panel);color:var(--ink)">Cache read</button>
<button type="button" data-view="batch" aria-pressed="false" style="font:inherit;font-size:.82rem;border:1px solid var(--line);border-radius:8px;padding:.35em .8em;cursor:pointer;background:var(--panel);color:var(--ink)">Batch (0.5× derived)</button>
</div>
<div class="chart-wrap" style="height:360px"><canvas id="ago-pl-canvas" role="img" aria-label="Log-scale bar chart of per-1M-token prices across OpenAI, Anthropic and Google tiers" style="width:100%;height:360px"></canvas></div>
<p class="muted" style="font-size:.8rem;color:var(--muted)">Sources: OpenAI platform.openai.com/docs/pricing (fetched 2026-12-22, agentomics/sources/05-prices-openai.md); Anthropic platform.claude.com/docs/en/about-claude/pricing (fetched 2026-12-29); Google ai.google.dev/gemini-api/docs/pricing (fetched 2026-12-29). Batch view = 0.5× the standard input price of each row (provider batch discounts: OpenAI 0.5×, Anthropic 50%, Google 50%).</p>
</div>
<script>
(function(){
  var ROWS=[
    {p:"OpenAI gpt-6-luna",v:{in:0.10,out:0.50,cache:0.01}},
    {p:"Anthropic Haiku 5.5",v:{in:0.10,out:0.50,cache:0.01}},
    {p:"Google Gemini 3.8 Flash",v:{in:0.75,out:3.75,cache:0.075}},
    {p:"OpenAI gpt-6.2-sol",v:{in:2.00,out:10.00,cache:0.10}},
    {p:"Anthropic Sonnet 5.5/5.6",v:{in:2.00,out:10.00,cache:0.10}},
    {p:"Google Gemini 4 Neon",v:{in:3.00,out:15.00,cache:0.15}},
    {p:"OpenAI gpt-4o",v:{in:2.50,out:10.00,cache:1.25}},
    {p:"Anthropic Opus 5.5/5.6",v:{in:4.00,out:20.00,cache:0.20}},
    {p:"Google Gemini 4 Carbon",v:{in:4.00,out:20.00,cache:0.20}},
    {p:"OpenAI gpt-6.3-astra",v:{in:8.00,out:40.00,cache:0.40}},
    {p:"Anthropic Fable/Mythos 5.2",v:{in:8.00,out:40.00,cache:0.20}}
  ];
  var view="in";
  var cv=document.getElementById('ago-pl-canvas'); if(!cv||!cv.getContext) return;
  function val(r){ var v=(view==="batch")?r.v["in"]*0.5:r.v[view]; return v; }
  function draw(){
    var dpr=window.devicePixelRatio||1;
    var w=cv.clientWidth||600, h=cv.clientHeight||360;
    cv.width=w*dpr; cv.height=h*dpr;
    var g=cv.getContext('2d'); g.scale(dpr,dpr); g.clearRect(0,0,w,h);
    var lo=Math.log(0.01)/Math.LN10, hi=Math.log(60)/Math.LN10;
    var padL=Math.min(210,Math.max(120,w*0.34)), padR=64, padT=8;
    var rowH=(h-padT-8)/ROWS.length;
    var bw=w-padL-padR;
    function x(v){ var t=(Math.log(Math.max(v,0.001))/Math.LN10-lo)/(hi-lo); return padL+Math.max(2,t*bw); }
    g.font='11.5px system-ui';
    [0.01,0.1,1,10].forEach(function(tk){
      var xx=x(tk);
      g.strokeStyle='rgba(100,116,139,.35)'; g.beginPath();
      g.moveTo(xx,padT); g.lineTo(xx,h-16); g.stroke();
      g.fillStyle='#94a3b8'; g.fillText(tk<1?tk.toFixed(2):String(tk), xx-8, h-4);
    });
    ROWS.forEach(function(r,i){
      var y=padT+i*rowH, v=val(r);
      g.fillStyle='#64748b'; g.fillText(r.p, 4, y+rowH/2+4);
      var grd=g.createLinearGradient(padL,0,w-padR,0);
      grd.addColorStop(0,'#0b63d6'); grd.addColorStop(1,'#7aa7e6');
      g.fillStyle=grd;
      var x1=x(v);
      g.fillRect(padL, y+rowH*0.18, Math.max(2,x1-padL), rowH*0.64);
      g.fillStyle='#17203a';
      g.fillText('$'+(v<0.1?v.toFixed(3):v.toFixed(2)), x1+6, y+rowH/2+4);
    });
  }
  var btns=Array.prototype.slice.call(document.querySelectorAll('#ago-priceladder button[data-view]'));
  btns.forEach(function(b){
    b.addEventListener('click',function(){
      view=b.getAttribute('data-view');
      btns.forEach(function(o){ o.setAttribute('aria-pressed', String(o===b));
        o.style.background=(o===b)?'var(--accent)':'var(--panel)';
        o.style.color=(o===b)?'var(--bg)':'var(--ink)'; });
      draw();
    });
  });
  window.addEventListener('resize',draw); draw();
})();
</script>

## 4.5 What this chapter does not claim

- No price here is a contract price: these are list prices at the fetch dates shown; negotiated
  enterprise/volume discounts are `[proprietary]` (case-by-case per Anthropic's pricing page;
  OpenAI/Google similar).
- Tokenizer differences change effective cost per unit of text (Anthropic notes its 4.7+ tokenizer
  produces ~30% more tokens for the same text — fetched 2026-12-29); per-token comparisons across
  providers are therefore approximate at the text level.
- The self-hosted baseline row points at `../token_ledger.json`, which is *measured* from this
  repo's session database and refreshed by `update_token_ledger.py`; its hypothetical API-equivalent
  rows carry their own dated price sources (root index, token-ledger section).
