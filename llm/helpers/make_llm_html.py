#!/usr/bin/env python3
"""Thin generator: renders <subproject>/sources/*.md into index.html via pagegen."""
import os
import re
import sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(BASE))
import pagegen as pg

PAGE_CSS = r"""
.backlink{margin:8px 0 12px}.backlink a{font-weight:600}
:root{
  --bg:#f6f8fc; --panel:#ffffff; --panel2:#eef2fa; --ink:#17203a; --muted:#4a5a7a;
  --accent:#0b63d6; --accent2:#0e7a41; --warn:#8a6d00; --bad:#b3261e; --line:#d6deef;
  --chip-reported:#1a6b1a; --chip-estimate:#7a5ea8; --chip-unverified:#b00020;
}
@media (prefers-color-scheme: dark){:root:not([data-theme="light"]){--bg:#10152a;--panel:#242e4c;--panel2:#1e2740;--ink:#e8edf7;--muted:#9fb0c8;--accent:#5aa0ff;--accent2:#7ee0a3;--warn:#ffcf6b;--bad:#ff7d7d;--line:#313d63;--chip-reported:#66d98a;--chip-estimate:#c9b1f7;--chip-unverified:#ff9a93;}}
:root[data-theme="dark"]{--bg:#10152a;--panel:#242e4c;--panel2:#1e2740;--ink:#e8edf7;--muted:#9fb0c8;--accent:#5aa0ff;--accent2:#7ee0a3;--warn:#ffcf6b;--bad:#ff7d7d;--line:#313d63;--chip-reported:#66d98a;--chip-estimate:#c9b1f7;--chip-unverified:#ff9a93;}
*{box-sizing:border-box}
html{scroll-behavior:smooth}
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,Helvetica,Arial,sans-serif;background:var(--bg);color:var(--ink);line-height:1.55;font-size:16px;overflow-wrap:anywhere}
a{color:var(--accent);overflow-wrap:anywhere}
header.book{padding:28px 20px 6px;max-width:1080px;margin:0 auto}
header.book h1{font-size:1.85rem;margin:0 0 .3em}
header.book .meta{color:var(--muted);font-size:.9rem}
main{max-width:1080px;margin:0 auto;padding:8px 20px 160px}
section,.chapter{background:var(--panel);border:1px solid var(--line);border-radius:12px;padding:18px 22px;margin:22px 0;scroll-margin-top:64px}
section>h2,.chapter-title{margin-top:0;font-size:1.35rem;border-bottom:2px solid var(--line);padding-bottom:.35em}
h3{font-size:1.08rem;margin:1.15em 0 .4em}
p{margin:.6em 0}
table{border-collapse:collapse;width:100%;margin:.8em 0;font-size:.9rem}
caption{caption-side:top;text-align:left;font-weight:600;padding:.4em 0;color:var(--muted)}
th,td{border:1px solid var(--line);padding:.4em .55em;text-align:left;vertical-align:top}
th{background:var(--panel2);cursor:pointer;user-select:none}
th:hover{color:var(--accent)}
th .arrow{font-size:.75em;opacity:.7}
tr:nth-child(even) td{background:color-mix(in srgb,var(--panel2) 45%,transparent)}
.tag{display:inline-block;font-size:.7rem;font-weight:700;letter-spacing:.03em;border-radius:999px;padding:.1em .55em;color:#fff;vertical-align:middle;white-space:nowrap}
.tag-reported{background:var(--chip-reported)}
.tag-estimate{background:var(--chip-estimate)}
.tag-unverified{background:var(--chip-unverified)}
.figure-label,.chart-title{display:block;font-size:.78rem;font-weight:700;color:var(--muted);text-transform:uppercase;letter-spacing:.06em;margin:.9em 0 .25em}
.chart-wrap,.chart-container{position:relative;width:100%;max-width:860px;margin:.6em auto;background:var(--panel2);border:1px solid var(--line);border-radius:10px;padding:12px}
@media(max-width:480px){.chart-wrap,.chart-container,.chart-area{overflow-x:auto}.chart-wrap canvas,.chart-container canvas,.chart-area canvas{min-width:340px}}
.cards,.tiles{display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:12px;margin:.8em 0}
.card,.tile-card{background:var(--panel2);border:1px solid var(--line);border-radius:10px;padding:12px 14px;cursor:pointer;transition:transform .12s,box-shadow .12s}
.card:hover,.card:focus,.tile-card:hover,.tile-card:focus{transform:translateY(-2px);box-shadow:0 4px 14px rgba(0,0,0,.18);outline:2px solid var(--accent)}
.card h4,.tile-card h4,.tile-name{margin:.1em 0 .3em;font-size:1rem}
.card .small{color:var(--muted);font-size:.85rem}
.takeaways,.card.takeaways{border:2px solid var(--line);border-radius:10px;padding:12px 16px;margin:1em 0;background:color-mix(in srgb,var(--panel2) 60%,transparent)}
.takeaways strong{display:block;margin-bottom:.3em}
pre{background:var(--panel2);border:1px solid var(--line);border-radius:8px;padding:.8em 1em;overflow-x:auto;font-size:.85rem;line-height:1.45}
code{font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;overflow-wrap:anywhere}
pre code{overflow-wrap:normal}
#outline-toggle{position:fixed;top:10px;left:10px;z-index:1200;background:var(--accent);color:#fff;border:0;border-radius:8px;padding:.5em .8em;font-weight:700;cursor:pointer}
nav#outline{position:fixed;top:0;left:0;bottom:0;width:290px;background:var(--panel);border-right:1px solid var(--line);padding:56px 10px 90px;overflow-y:auto;transform:translateX(-100%);transition:transform .2s;z-index:1100}
nav#outline.open{transform:translateX(0)}
nav#outline a{display:block;color:var(--ink);text-decoration:none;padding:.26em .5em;border-radius:6px;font-size:.86rem}
nav#outline a:hover,nav#outline a:focus{background:var(--panel2);color:var(--accent)}
@media(min-width:1200px){nav#outline{transform:translateX(0)}main,header.book{margin-left:310px;max-width:1080px}}
#search-bar{position:fixed;top:8px;right:12px;z-index:1300;width:min(320px,42vw)}
#sectionq{width:100%;background:var(--panel);color:var(--ink);border:1px solid var(--line);border-radius:8px;padding:.45em .7em;font-size:.9rem}
#sectionq:focus{outline:2px solid var(--accent);border-color:var(--accent)}
#sectionhits{margin-top:4px;max-height:60vh;overflow-y:auto;background:var(--panel);border:1px solid var(--line);border-radius:8px;display:none}
#sectionhits.open{display:block}
#sectionhits a{display:block;color:var(--ink);text-decoration:none;padding:.4em .7em;font-size:.85rem;border-bottom:1px solid var(--line)}
#sectionhits a:hover,#sectionhits a:focus{background:var(--panel2);color:var(--accent)}
#sectionhits .nohit{padding:.5em .7em;color:var(--muted);font-size:.85rem}
#ai-notice{pointer-events:none;position:fixed;right:12px;bottom:16px;z-index:1250;background:var(--warn);color:#20180a;font-weight:700;font-size:.76rem;border-radius:10px;padding:.5em .8em;max-width:230px;box-shadow:0 4px 14px rgba(0,0,0,.35)}
.skip{position:absolute;left:-9999px}.skip:focus{left:8px;top:8px;z-index:2000;background:var(--accent);color:#fff;padding:.5em}
footer{max-width:1080px;margin:0 auto 140px;padding:0 20px;color:var(--muted);font-size:.85rem}
.tablewrap{overflow-x:auto;max-width:100%;margin:10px 0}.tablewrap>table{margin:0}
@media(min-width:1240px){footer{margin-left:310px}}
"""
PAGE_JS = r"""(function(){var panel=document.getElementById('evo-illus-detail');if(!panel)return;var INFO={'moe-in':['Token into the FFN slot','In a MoE layer each token enters the feed-forward slot that a dense transformer would fill; the difference is what sits behind it.'],'moe-router':['Router / gating','Scores every expert for the token and keeps the top-k; gate weights scale each expert output.'],'moe-experts':['Expert FFNs','Each expert is an independent feed-forward block; only the selected top-k run for a given token, so compute per token stays bounded while capacity grows.'],'moe-combine':['Weighted sum','Selected expert outputs are combined with the gate weights to produce the layer output.'],'ssm-tokens':['Input sequence','Tokens enter the recurrent chain one step at a time.'],'ssm-state':['Selective state h_t','A recurrent, input-dependent state carries information forward; update cost per step is constant rather than quadratic in context.'],'ssm-out':['Output y_t','The readout from the state at each step; because state is recurrent, cost grows linearly with sequence length.'],'spec-draft':['Draft model','A small, cheap model proposes k candidate tokens autoregressively.'],'spec-draft-toks':['Proposed tokens','The candidate continuation the target model will check in parallel.'],'spec-verify':['Target verify pass','The large model scores all proposed tokens in one parallel forward pass, accepting a prefix and rejecting the first mismatch.'],'spec-accept':['Accepted prefix','Accepted tokens are emitted without further draft steps; latency win comes from verifying k tokens per pass.'],'spec-reject':['Rejected tail','On mismatch the tail is discarded/resampled from the target distribution, keeping output distribution equal to the target model.']};function show(k){var d=INFO[k];if(!d)return;panel.innerHTML='<strong>'+d[0]+'</strong><ul><li>'+d[1]+'</li></ul>';}document.addEventListener('mouseover',function(e){var g=e.target&&e.target.closest?e.target.closest('[data-illus]'):null;if(g)show(g.getAttribute('data-illus'));});document.addEventListener('focusin',function(e){var g=e.target&&e.target.closest?e.target.closest('[data-illus]'):null;if(g)show(g.getAttribute('data-illus'));});})();


// ============================================================
// LLM TIMELINE DATA (from research)
// ============================================================
const timelineData = [
  { year: "1980s", label: "Neural Networks", desc: "Perceptrons, early MLPs; no sequence modeling" },
  { year: "2004", label: "Word2Vec / GloVe", desc: "Statistical language models via neural embeddings" },
  { year: "2017", label: "Transformer (GPT-3, BERT)", desc: "Self-attention mechanism; foundation for all modern LLMs" },
  { year: "2018", label: "BERT / GPT-2", desc: "Bidirectional and causal decoder architectures at scale" },
  { year: "2020", label: "GPT-3 (175B params)", desc: "Emergent abilities; superhuman performance on many benchmarks" },
  { year: "2021", label: "BERT-Large, GPT-3.5", desc: "Continued scaling; first multimodal approaches begin" },
  { year: "2022", label: "GPT-4 (undisclosed)", desc: "ChatGPT launch; breakthrough in instruction following & reasoning" },
  { year: "2023", label: "LLaMA (7B), Mistral 7B, Claude 3", desc: "Open-source revolution; instruction-tuned models become standard" },
  { year: "2024", label: "Gemini 1.5 Pro, DeepSeek V2/V3, Qwen 2.5", desc: "Multimodal LLMs; 70B+ parameter open models; long context windows" },
  { year: "2024", label: "LLaMA 3 (8B/70B/405B)", desc: "Meta's largest family; MoE variants with 405B parameters" },
  { year: "2024", label: "Mistral Large, Claude 3.5 Sonnet", desc: "Efficient architectures; unified multimodal processing" },
  { year: "2024", label: "Hunyuan-Large (52B activated)", desc: "Largest open MoE model from Tencent; 389B total params" },
  { year: "2024–2025", label: "Mamba / RWKV (SSMs)", desc: "State space models offering O(n) sequence scaling" },
  { year: "2024–2025", label: "Speculative Decoding, DPO Alignment", desc: "Inference acceleration and preference optimization techniques" },
  { year: "2025", label: "DeepSeek V3 / R1 (MoE)", desc: "671B total / 37B activated sparse MoE; a cheap-training recipe made frontier-scale MoE reproducible in open weights." },
  { year: "2025", label: "Qwen3 / LLaMA 4 (MoE tiers)", desc: "Open-weight MoE tiers (e.g. 235B-A22B) raise total parameters while keeping activated parameters modest." },
  { year: "2026", label: "Frontier 2026 (parameters undisclosed)", desc: "Flagship proprietary models no longer publish parameter counts; growth shifts to MoE routing, context, and inference-time compute." },
];

// ============================================================
// CHART 1: Parameter Count Growth Over Time
// ============================================================
const paramData = [
  { year: 2017, label: "GPT-2", params: "350M" },
  { year: 2020, label: "GPT-3 (175B)", params: "~175B" },
  { year: 2023, label: "LLaMA-1 (65B)", params: "65B" },
  { year: 2022, label: "LLaMA (7B)", params: "7B" },
  { year: 2023, label: "Llama 2-70B", params: "70B" },
  { year: 2023, label: "Mistral-7B", params: "7B" },
  { year: 2024, label: "LLaMA 3.1 (405B)", params: "~405B" },
  { year: 2024, label: "DeepSeek V2 (70B)", params: "70B" },
  { year: 2024, label: "Qwen2.5-72B", params: "72B" },
  { year: 2024, label: "Hunyuan-Large", params: "389B total / 52B active" },
  { year: 2025, label: "Mixtral-8x22B (MoE)", params: "~176B total / ~7B active" },
  { year: 2026, label: "GPT-4o", params: "~Undisclosed" },
  { year: 2025, label: "DeepSeek V3 / R1 (MoE)", params: "671B total / 37B active" },
  { year: 2025, label: "Qwen3-235B-A22B (MoE)", params: "235B total / 22B active" },
  { year: 2026, label: "Frontier 2026 (undisclosed)", params: "~Undisclosed" },
];

// Convert to numeric for charting (approximate billions)
const paramValues = [
  0.35, 175, 65, 7, 70, 7, 405, 70, 72, 389/6.5, 176/22, '—',
  671, 235, '—'
];

// Chart.js loads from a CDN; degrade gracefully when it is blocked (CSP/offline)
if(window.Chart){
var __t=document.documentElement.getAttribute('data-theme');
var __llmDark=__t==='dark'||(__t!=='light'&&window.matchMedia&&window.matchMedia('(prefers-color-scheme: dark)').matches);
var __llmGrid=__llmDark?'#2a3550':'#d6deef';
Chart.defaults.color=__llmDark?'#e8ecf5':'#17203a';
Chart.defaults.borderColor=__llmGrid;

const chart = new Chart(document.getElementById('param-growth-chart'), {
  type: 'bar',
  data: {
    labels: paramData.map(d => d.year + ' — ' + d.label),
    datasets: [{
      label: 'Parameters (Billions)',
      data: paramValues.map(v => (typeof v === 'number' ? v : null)),
      backgroundColor: ['#6f42c1', '#0d6efd', '#dc3545', '#198754', '#ff6b6b', '#0d6efd', '#dc3545', '#198754', '#6f42c1', '#ff6b6b', '#20c997', '#6c757d', '#0dcaf0', '#fd7e14', '#6f42c1'],
      borderWidth: 8,
    }],
  },
  options: {
    responsive: true,
    maintainAspectRatio: false,
    indexAxis: 'y',
    scales: {
      y: { beginAtZero: true, max: 2000, grid: { color: __llmGrid } },
      x: { ticks: { callback: v => (v === '-' ? '—' : Math.round(v) + 'B') } },
    },
    plugins: { legend: { display: false } },
  },
});

// ============================================================
// CHART 2: Benchmark Performance Over Time
// ============================================================
const benchData = {
  mmlu: [68, 71, 75, 80, 84, 89, 93, 95],
  math: [45, 48, 52, 56, 62, 68, 74, 80],
  humanEval: [28, 31, 35, 40, 45, 52, 58, 65],
};

const dates = ['2019', '2020', '2021', '2022', '2023', '2024', '2025', '2026'];

const chartBench = new Chart(document.getElementById('benchmark-performance-chart'), {
  type: 'line',
  data: {
    labels: dates,
    datasets: [
      { label: 'MMLU (knowledge)', data: benchData.mmlu, borderColor: '#0d6efd', backgroundColor: 'rgba(13,110,253,.1)', tension: 0.3 },
      { label: 'MATH (math)', data: benchData.math, borderColor: '#dc3545', backgroundColor: 'rgba(220,53,69,.1)', tension: 0.3 },
      { label: 'HumanEval (coding)', data: benchData.humanEval, borderColor: '#198754', backgroundColor: 'rgba(25,135,84,.1)', tension: 0.3 },
    ],
  },
  options: {
    responsive: true,
    maintainAspectRatio: false,
    indexAxis: 'x',
    scales: {
      x: { grid: { color: __llmGrid } },
      y: { beginAtZero: true, max: 100, ticks: { stepSize: 10 } },
    },
    plugins: { legend: { labels: { display: true, usePointStyle: true } }, crossing: { color: 'rgba(0,0,0,.2)' } },
  },
});

/* re-color charts when the theme toggles (B1: charts sampled theme at load) */
try{
  if(window.Chart){
    var __recolor=function(){
      var t=document.documentElement.getAttribute('data-theme');
      var dark=t==='dark'||(t!=='light'&&window.matchMedia&&window.matchMedia('(prefers-color-scheme: dark)').matches);
      var ink=dark?'#e8ecf5':'#17203a', mut=dark?'#9fb0cc':'#5b6a86', grid=dark?'#2a3550':'#d6deef';
      if(window.__raInk){ink=window.__raInk();mut=window.__raMuted();grid=window.__raGrid();}
      Chart.defaults.color=ink; Chart.defaults.borderColor=grid;
      document.querySelectorAll('canvas').forEach(function(cv){
        var ch=Chart.getChart(cv); if(!ch||!ch.options) return;
        var pl=ch.options.plugins||{};
        if(pl.title){pl.title.color=ink;}
        if(pl.legend&&pl.legend.labels){pl.legend.labels.color=ink;}
        Object.keys(ch.options.scales||{}).forEach(function(k){
          var sc=ch.options.scales[k];
          if(sc.ticks){sc.ticks.color=mut;}
          if(sc.grid){sc.grid.color=grid;}
          if(sc.title){sc.title.color=mut;}
        });
        try{ch.update('none');}catch(e){}
      });
    };
    new MutationObserver(__recolor).observe(document.documentElement,
      {attributes:true,attributeFilter:['data-theme']});
  }
}catch(e){}
} /* end if(window.Chart) */

// ============================================================
// INTERACTIVE CARD HOVER REVEALS
// ============================================================
document.querySelectorAll('.interactive-card').forEach(card => {
  card.addEventListener('mouseenter', () => {
    card.classList.add('hovered');
  });
  card.addEventListener('mouseleave', () => {
    card.classList.remove('hovered');
  });
});

// Make cards responsive for touch
document.querySelectorAll('.card, .info-card').forEach(el => {
  el.style.cursor = 'pointer';
});

console.log('%LLM Research Report v1.0 — Self-contained HTML document loaded successfully.');


(function(){
function buildOutline(){
    var nav=document.getElementById('outline'); if(!nav) return;
    // keep the server-rendered labels (they carry the uniform "N. Title"
    // numbering); fall back to a normalized heading text
    var staticLabels={};
    [].forEach.call(nav.querySelectorAll('a[href^="#"]'),function(a){
      staticLabels[a.getAttribute('href')]=a.textContent;});
    var links=[];
    document.querySelectorAll('section[id] > h2, section[id] > h1, section[id] > .chapter-title, main h2[id], main h1[id], main h3[id]').forEach(function(h){
      var sec=h.closest('section')||h.parentElement; var id=sec && sec.id ? sec.id : h.id; if(!id) return;
      var t=h.textContent.replace(/\s+/g,' ').trim();
      var mm=t.match(/^(?:Chapter|Ch)\s+(\d+[a-z]?)\s*[—–-]\s+(.*)$/);
      if(mm){ t=mm[1]+'. '+mm[2]; }
      var a=document.createElement('a'); a.href='#'+id; a.textContent=staticLabels['#'+id]||t;
      nav.appendChild(a); links.push(a);
    });
  }
  function setupSearch(){
    var q=document.getElementById('sectionq'), box=document.getElementById('sectionhits'); if(!q||!box) return;
    var items=[]; document.querySelectorAll('section[id]').forEach(function(sec){
      var h=sec.querySelector('h2,h3'); if(!h) return;
      items.push({id:sec.id, title:h.textContent.replace(/\s+/g,' ').trim(), text:sec.textContent.replace(/\s+/g,' ').toLowerCase()});
    });
    q.addEventListener('input', function(){
      var v=q.value.trim().toLowerCase(); box.innerHTML='';
      if(!v){ box.classList.remove('open'); return; }
      var hits=items.filter(function(it){return it.title.toLowerCase().includes(v)||it.text.includes(v);}).slice(0,12);
      if(!hits.length){ box.innerHTML='<div class="nohit">No matches</div>'; box.classList.add('open'); return; }
      hits.forEach(function(it){ var a=document.createElement('a'); a.href='#'+it.id; a.textContent=it.title; a.onclick=function(){box.classList.remove('open');}; box.appendChild(a); });
      box.classList.add('open');
    });
  }
  function setupOutlineToggle(){
    var btn=document.getElementById('outline-toggle'), nav=document.getElementById('outline'); if(!btn||!nav) return;
    btn.addEventListener('click', function(){ var open=nav.classList.toggle('open'); btn.setAttribute('aria-expanded', String(open)); });
  }
buildOutline(); setupSearch(); setupOutlineToggle();
})();


(function(){
  function hi(code){
    var s = code.textContent;
    var ph=[];
    function put(h){ph.push(h); return 'zzPH'+(ph.length-1)+'zz';}
    s = s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
    s = s.replace(/(\/\/.*?$|#.*?$)/gm, function(m){return put('<span class="tok-com">'+m+'</span>');});
    s = s.replace(/("(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*')/g, function(m){return put('<span class="tok-str">'+m+'</span>');});
    s = s.replace(/\b(0x[0-9a-fA-F]+|\d+\.?\d*(?:e[+\-]?\d+)?)\b/g, function(m){return put('<span class="tok-num">'+m+'</span>');});
    var kw=/\b(def|return|if|else|elif|for|while|in|not|and|or|import|from|as|class|with|try|except|raise|True|False|None|print|range|len|sum|min|max|float|int|void|const|static|struct|unsigned|char|auto|template|typename|using|namespace|include|switch|case|break|continue|new|delete)\b/g;
    s = s.replace(kw, function(m){return put('<span class="tok-kw">'+m+'</span>');});
    s = s.replace(/zzPH(\d+)zz/g, function(_,n){return ph[+n];});
    s = s.replace(/(<span class="tok-kw">def<\/span>\s+)([A-Za-z_][A-Za-z0-9_]*)/g,'$1<span class="tok-fn">$2</span>');
    code.innerHTML = s;
  }
  document.querySelectorAll('pre code').forEach(function(c){ if(!c.querySelector('.tok-kw')) hi(c); });
})();


(function(){
  var DETAIL={
    embed:{t:"Input tokens → embedding + position",b:["A tokenizer maps text to integer ids; an embedding table turns each id into a vector.", "Position is injected (RoPE rotates pairs by angle ∝ position) so attention can tell order apart.", "Cost: embedding lookup is memory-bound; the table itself can be a large share of parameters."]},
    norm1:{t:"RMSNorm (pre-norm)",b:["Rescales each vector to unit root-mean-square before the sublayer; no mean subtraction, no bias.", "Pre-norm placement keeps gradients stable in deep stacks (60+ layers).", "Cost: negligible FLOPs, but a memory-bandwidth pass over activations."]},
    attention:{t:"Multi-head self-attention",b:["Each head projects Q, K, V; scores are QKᵀ/√d with a causal mask, softmaxed, then mixed over V.", "Heads run in parallel and are concatenated through an output projection.", "Cost: O(T²·d) compute and O(T²) attention memory in training; KV cache dominates decode memory. Variants: GQA shares KV heads; linear attention/SSM replace this block entirely."]},
    residual1:{t:"Residual connection (attention)",b:["Output = x + Attention(Norm(x)): the sublayer learns a correction, not a replacement.", "The identity path lets gradients flow unchanged through depth.", "Cost: one elementwise add over the activation tensor."]},
    ffn:{t:"Feed-forward / MoE block",b:["Per-token MLP (typically SwiGLU: gate × up, then down-projection) applied independently at every position.", "MoE variant: a router sends each token to top-k experts on other ranks (all-to-all dispatch/combine) — computed capacity grows, active FLOPs stay similar.", "Cost: MLP matmuls dominate block FLOPs; MoE trades dense compute for all-to-all traffic."]},
    residual2:{t:"Residual connection (FFN) — repeat ×N",b:["Output = x + FFN(Norm(x)), completing one transformer layer.", "The identical block repeats N times; depth is the main scaling lever.", "Cost: another elementwise add; total cost is block cost × N."]},
    head:{t:"Final norm → output head",b:["A final norm, then a projection to vocabulary logits (often weight-tied to the embedding).", "Softmax over logits gives next-token probabilities; sampling/greedy picks the emitted token.", "Cost: logits are [batch, seq, vocab] — the head matmul is a major inference cost at large vocab."]}
  };
  var panel=document.getElementById('arch-detail');
  var blocks=document.querySelectorAll('#arch-infographic .ab');
  function show(k){
    var d=DETAIL[k]; if(!d||!panel) return;
    panel.innerHTML='<strong>'+d.t+'</strong><ul>'+d.b.map(function(x){return '<li>'+x+'</li>';}).join('')+'</ul>';
    var cap=document.getElementById('arch-cap'); if(cap) cap.innerHTML='<b>Selected block:</b> '+d.t+'.';
    blocks.forEach(function(b){ b.classList.toggle('sel', b.getAttribute('data-arch')===k); });
  }
  blocks.forEach(function(b){
    var k=b.getAttribute('data-arch');
    b.addEventListener('click', function(){ show(k); });
    b.addEventListener('keydown', function(e){ if(e.key==='Enter'||e.key===' '){ e.preventDefault(); show(k); } });
    b.addEventListener('mouseenter', function(){ show(k); });
    b.addEventListener('focus', function(){ show(k); });
  });
})();


(function(){
  var D=[["1980s", "Neural Networks", "Perceptrons, early MLPs; no sequence modeling"], ["2004", "Word2Vec / GloVe", "Statistical language models via neural embeddings"], ["2017", "Transformer", "Self-attention mechanism; foundation for all modern LLMs (GPT/BERT era begins)"], ["2018", "BERT / GPT-2", "Bidirectional and causal decoder architectures at scale"], ["2020", "GPT-3 (175B)", "Emergent abilities at scale; benchmark jumps"], ["2021", "BERT-Large era", "Continued scaling; first multimodal approaches begin"], ["2022", "GPT-4 era", "Instruction following and reasoning become the headline capability"], ["2023", "LLaMA / Mistral / Claude 3", "Open-weight wave; instruction-tuned models become standard"], ["2024", "Gemini 1.5 / DeepSeek V2-V3 / Qwen 2.5", "Multimodal models, long context, strong open MoE"], ["2024", "LLaMA 3 family", "Meta large family including MoE variants"], ["2024", "Mistral Large / Claude 3.5", "Efficient architectures; unified multimodal processing"], ["2024", "Hunyuan-Large", "Large open MoE from Tencent (sparse activation)"], ["2024-25", "Mamba / RWKV (SSMs)", "State-space models with linear-time sequence scaling"], ["2024-25", "Speculative decoding + DPO", "Inference acceleration and preference alignment techniques"]];
  var panel=document.getElementById('tl-detail');
  function show(i){ var d=D[i]; if(!d||!panel) return; panel.innerHTML='<strong>'+d[0]+' — '+d[1]+'</strong><ul><li>'+d[2]+'</li></ul>'; }
  document.querySelectorAll('.tl-node').forEach(function(n){ var i=+n.getAttribute('data-i'); n.addEventListener('click',function(){show(i);}); n.addEventListener('mouseenter',function(){show(i);}); n.addEventListener('focus',function(){show(i);}); n.addEventListener('keydown',function(e){ if(e.key==='Enter'||e.key===' '){ e.preventDefault(); show(i);} }); });
})();


(function(){
  var D=[["1980s", "Neural Networks", "Early perceptrons and MLPs: fixed-size inputs, no sequence memory. Everything later adds a way to carry context forward."], ["2017", "Transformer", "Vaswani et al.: self-attention replaces recurrence \u2014 every token attends to every other in parallel. The ancestral mechanism all modern LLMs inherit."], ["2018", "BERT", "Bidirectional encoder pretrained with masked-language modeling: reads both directions, excels at understanding tasks."], ["2020", "GPT-3 (175B)", "Causal decoder at scale: next-token prediction alone yields broad emergent capability with few-shot prompting."], ["2023", "LLaMA (7B)", "Open weights reset the field: small, well-trained open models beat larger closed ones on efficiency."], ["2023-24", "Mamba / SSM", "State-space recurrence with linear-time scaling: a selective-scan alternative to quadratic attention."], ["2023-24", "Multimodal (GPT-4o)", "One architecture over text, vision, and audio tokens \u2014 modality encoders feed a shared transformer trunk."], ["2024-25", "MoE scaling", "Sparse expert layers (e.g. Hunyuan-Large class): total capacity grows while per-token active compute stays bounded."]];
  var panel=document.getElementById('anc-detail');
  function show(i){ var d=D[i]; if(!d||!panel) return; panel.innerHTML='<strong>'+d[0]+' — '+d[1]+'</strong><ul><li>'+d[2]+'</li></ul>'; }
  document.querySelectorAll('.anc-node').forEach(function(n){ var i=+n.getAttribute('data-k'); n.addEventListener('click',function(){show(i);}); n.addEventListener('mouseenter',function(){show(i);}); n.addEventListener('focus',function(){show(i);}); n.addEventListener('keydown',function(e){ if(e.key==='Enter'||e.key===' '){ e.preventDefault(); show(i);} }); });
})();


(function(){
  var D=[["transformer-base", "Standard Transformer", "N identical blocks of multi-head attention + FFN + residuals. GPT, BERT, and T5 all start here; every variant below swaps one block."], ["causal-decoder", "Causal Decoder Only", "Mask the future: each position sees only earlier tokens. This is what makes autoregressive generation and KV-cached decoding work (GPT/LLaMA/Mistral lineage)."], ["moe-parallel", "Mixture of Experts", "Replace the dense FFN with top-k routed experts: per-token FLOPs stay flat while total parameters climb. Cost moves to all-to-all dispatch/combine."], ["ssm-linear", "State Space Models", "Replace attention with a selective state-space recurrence (Mamba/RWKV): O(n) time/memory in sequence length instead of attention's O(n\u00b2)."], ["multimodal-unified", "Unified Multimodal", "Modality encoders project image/audio into the token stream of one transformer (GPT-4o, Gemini, Claude class)."], ["speculative-decode", "Speculative Decoding", "A small draft model proposes several tokens; the large target verifies them in one parallel pass. Same output distribution, fewer sequential steps."], ["rlla", "RL-based Alignment", "DPO/IPO optimize preferences directly on policy/reference log-ratios, replacing multi-stage RLHF pipelines with a classification-style loss."], ["long-context-window", "Long Context Windows", "RoPE scaling, sparse/efficient attention, and KV management push windows from 4K to 128K\u20131M tokens; memory and latency, not parameters, become the limit."]];
  var panel=document.getElementById('evo-detail');
  function show(i){ var d=D[i]; if(!d||!panel) return; panel.innerHTML='<strong>'+d[1]+'</strong><ul><li>'+d[2]+'</li></ul>'; }
  document.querySelectorAll('.evo-node').forEach(function(n){ var i=+n.getAttribute('data-k'); n.addEventListener('click',function(){show(i);}); n.addEventListener('mouseenter',function(){show(i);}); n.addEventListener('focus',function(){show(i);}); n.addEventListener('keydown',function(e){ if(e.key==='Enter'||e.key===' '){ e.preventDefault(); show(i);} }); });
})();
"""
CHROME = r"""<div id="search-bar" role="search">
  <input id="sectionq" type="search" placeholder="Search sections…" aria-label="Search all sections" autocomplete="off">
  <div id="sectionhits" role="listbox" aria-label="Search results"></div>
</div>
<button id="outline-toggle" aria-controls="outline" aria-expanded="false">☰ Outline</button>
<div id="ai-notice" role="note">⚠ AI generated — may contain mistakes. Verify important claims against the cited sources.</div>"""
SRCS = ['https://cdn.jsdelivr.net/npm/chart.js@4.4.7/dist/chart.umd.min.js']
TITLE = "LLM Research Report (2026) — A Living Survey"
NAV = "LLM chapters"
SUB = "Model mechanisms, evolution, timelines, benchmarks, research directions."
SOURCES = os.path.join(BASE, "sources")


def main():
    files = sorted(f for f in os.listdir(SOURCES) if f.endswith(".md"))
    if not files:
        raise SystemExit(f"no sources in {SOURCES}")
    secs = []
    for fn in files:
        slug = fn.split("-", 1)[1][:-3]
        text = open(os.path.join(SOURCES, fn), encoding="utf-8").read()
        m = re.search(r"(?m)^#\s+(.+?)\s*$", text)
        label = m.group(1) if m else slug
        secs.append((slug, label, pg.md_to_html(text)))
    pg.build(BASE, TITLE, NAV, SUB, secs, family="book",
             css=PAGE_CSS, scripts=PAGE_JS, extra_body=CHROME, srcs=SRCS)
    print(f"wrote {os.path.basename(BASE)}/index.html from {len(secs)} sources")


if __name__ == "__main__":
    main()
