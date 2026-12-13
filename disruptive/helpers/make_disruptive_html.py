#!/usr/bin/env python3
"""Regenerate the disruptive report (index.html + dated copy) from the template.

Build (documented per host directive 2026-12-12):
  input template : disruptive/helpers/report-template.html  (pristine pre-depth report;
                   keep in sync when the source report changes — it IS the build input)
  prose data     : disruptive/helpers/findings_prose.py (28 findings x 2-3 paragraphs +
                   section intros, academic-survey register, grounded in table rows + sources)
  output         : disruptive/index.html and disruptive/disruptive-research-disruptive-trends-2026.html
                   (dated copy = index + one back-link paragraph, established convention)

Transformations applied to the template (all idempotent w.r.t. the template):
  1. Executive summary prose replaced with academic-survey register (EXEC_SUMMARY).
  2. Required impact-vs-timeframe chart section MOVED to immediately after the executive
     summary (top-of-report interactive infographic requirement).
  3. Source watchlist: intro paragraph + new rows (Hazy Research, Rohan Paul, topic watch)
     synced with disruptive/README.md Source watchlist; source-map infographic added.
  4. Findings by timeframe: per-finding 2-3 paragraph prose (all 28 rows) + horizon-plot
     infographic; findings table untouched (scores/citations preserved).
  5. Winners/losers + scenarios: intro prose rewritten (academic register) + flow /
     signal-graph infographics.
  6. References: new rows for MOAT, arXiv:2508.21038v2, Plato's Key, Medium [secondary].
  7. All 6 sortable tables: isa-sage-convention colgroup per-column min-widths (no column
     squeezed to char-per-line wrapping); wide tables (>=8 cols or min-width sum >1000px —
     the 11-column findings table) additionally get .scrollmax .freeze-first (max-height
     scroll container, floating sticky thead, frozen first column).
  8. Shared accessible detail bar + runtime JS injected before </body>.
No external assets; all CSS/JS/data inline (self-contained requirement).
"""
import json, os, re, sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))   # disruptive/
HELPERS = os.path.join(BASE, "helpers")
sys.path.insert(0, HELPERS)
from findings_prose import PROSE, EXEC_SUMMARY, WINNERS_LOSERS_INTRO, SCENARIOS_INTRO, WATCHLIST_INTRO

TEMPLATE = os.path.join(HELPERS, "report-template.html")
OUT_INDEX = os.path.join(BASE, "index.html")
OUT_DATED = os.path.join(BASE, "disruptive-research-qwen4-35b-a3b-2026-12-08.html")

h = open(TEMPLATE).read()

# ---------------------------------------------------------------- findings table parse
sec = h[h.index('<section id="findings-table">'):h.index('<section id="impact-chart">')]
rows = re.findall(r'<tr id="f(\d+)">(.*?)</tr>', sec, re.S)
assert len(rows) == 28, f"expected 28 findings rows, got {len(rows)}"

def cells(body):
    return [re.sub(r'<[^>]+>', '', c).strip() for c in re.findall(r'<td[^>]*>(.*?)</td>', body, re.S)]

F = {}   # fid -> dict (keys 'f01'..'f28')
for fid, body in rows:
    fid = f"f{fid}"
    c = cells(body)
    F[fid] = dict(zip(['id','finding','timeframe','impact','disruption','confidence',
                       'evidence','affected','signals','actions','project'], c))

TF_ORDER = ["Already implemented", "Currently unfolding", "6 months in advance",
            "1–2 years", "3 years", "5+ years", "15+ years"]

def num(s):
    m = re.match(r'\s*(\d+)', s or '')
    return int(m.group(1)) if m else None

def conf_class(conf):
    c = (conf or '').lower()
    if c.startswith('verified'): return 'cv'
    if c.startswith('reported'): return 'cr'
    if c.startswith('mixed'): return 'cm'
    if c.startswith('guess'): return 'cg'
    return 'cu'

# ---------------------------------------------------------------- shared runtime (detail bar + infographics)
def esc(s):
    return (s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')
             .replace('"', '&quot;'))

RUNTIME = r'''
<script>
(function(){
"use strict";
var bar = document.getElementById('ig-detail-bar');
var barTitle = document.getElementById('ig-detail-bar-title');
var barBody = document.getElementById('ig-detail-bar-body');
var barClose = document.getElementById('ig-detail-bar-close');
function showDetail(title, html){
  barTitle.textContent = title;
  barBody.innerHTML = html;
  bar.hidden = false;
  bar.classList.add('open');
}
function hideDetail(){ bar.hidden = true; bar.classList.remove('open'); }
barClose.addEventListener('click', hideDetail);
document.addEventListener('keydown', function(e){ if(e.key === 'Escape') hideDetail(); });

function bind(el, title, html){
  function act(){ showDetail(title, html); }
  el.addEventListener('click', act);
  el.addEventListener('keydown', function(e){ if(e.key==='Enter'||e.key===' '){ e.preventDefault(); act(); } });
  el.addEventListener('mouseenter', function(){ el.classList.add('hl'); });
  el.addEventListener('mouseleave', function(){ el.classList.remove('hl'); });
  el.addEventListener('focus', function(){ el.classList.add('hl'); });
  el.addEventListener('blur', function(){ el.classList.remove('hl'); });
}

/* ---- data (embedded; no external assets) ---- */
var FINDINGS = __FINDINGS_JSON__;
var SOURCES = __SOURCES_JSON__;
var FLOWS = __FLOWS_JSON__;
var SIGNALS = __SIGNALS_JSON__;

/* ---- generic tooltip-on-hover via detail bar (mouseenter shows, click pins) ---- */
document.querySelectorAll('[data-detail-title]').forEach(function(el){
  bind(el, el.getAttribute('data-detail-title'), el.getAttribute('data-detail-html'));
});

/* ---- horizon plot (findings by timeframe section) ---- */
(function(){
  var svg = document.getElementById('horizon-svg');
  if(!svg) return;
  var W = 960, H = 460, L = 46, R = 16, T = 18, B = 118;
  var tfs = __TF_ORDER_JSON__;
  var confs = Array.from(new Set(FINDINGS.map(function(f){return f.conf;})));
  var confFilter = new Set(confs);
  var W0 = W - L - R, H0 = H - T - B;
  function parseInt0(s){ var v = parseInt(s, 10); return isNaN(v) ? null : v; }
  function xFor(tf){ return L + (tfs.indexOf(tf) + 0.5) * (W0 / tfs.length); }
  function yFor(v){ return v === null ? T + H0 + 20 : T + H0 - ((v - 0.5) / 5.5) * H0; }
  function render(){
    var ns = 'http://www.w3.org/2000/svg';
    while(svg.firstChild) svg.removeChild(svg.firstChild);
    // gridlines + y labels (impact 1..5)
    for(var v=1; v<=5; v++){
      var gl = document.createElementNS(ns,'line');
      gl.setAttribute('x1', L); gl.setAttribute('x2', W-R);
      gl.setAttribute('y1', yFor(v)); gl.setAttribute('y2', yFor(v));
      gl.setAttribute('class','ig-grid'); svg.appendChild(gl);
      var yl = document.createElementNS(ns,'text');
      yl.setAttribute('x', L-8); yl.setAttribute('y', yFor(v)+4);
      yl.setAttribute('class','ig-axis'); yl.setAttribute('text-anchor','end');
      yl.textContent = v; svg.appendChild(yl);
    }
    // timeframe labels (wrapped)
    tfs.forEach(function(tf, i){
      var x = L + (i+0.5)*(W0/tfs.length);
      var t = document.createElementNS(ns,'text');
      t.setAttribute('x', x); t.setAttribute('y', H-B+22);
      t.setAttribute('class','ig-axis'); t.setAttribute('text-anchor','middle');
      var words = tf.split(' ');
      words.forEach(function(w, j){
        var ts = document.createElementNS(ns,'tspan');
        ts.setAttribute('x', x); ts.setAttribute('dy', j===0?0:13);
        ts.textContent = w; t.appendChild(ts);
      });
      svg.appendChild(t);
      var sep = document.createElementNS(ns,'line');
      sep.setAttribute('x1', L + i*(W0/tfs.length)); sep.setAttribute('x2', L + i*(W0/tfs.length));
      sep.setAttribute('y1', T); sep.setAttribute('y2', T+H0); sep.setAttribute('class','ig-grid');
      svg.appendChild(sep);
    });
    var shown = 0;
    FINDINGS.forEach(function(f){
      if(!confFilter.has(f.conf)) return;
      shown++;
      var imp = parseInt0(f.impact), dis = parseInt0(f.disruption);
      var cx = xFor(f.tf), cy = yFor(imp);
      var r = 4 + (dis === null ? 0 : dis) * 1.9;
      var c = document.createElementNS(ns,'circle');
      c.setAttribute('cx', cx); c.setAttribute('cy', cy); c.setAttribute('r', r);
      c.setAttribute('class','ig-dot ig-'+f.cc+' ig-focus');
      c.setAttribute('tabindex','0'); c.setAttribute('role','button');
      c.setAttribute('aria-label', 'Finding '+f.id+': '+f.finding+' — impact '+imp+', disruption '+dis+', confidence '+f.conf);
      bind(c, 'Finding '+f.id+' — '+f.finding.split('—')[0].trim(),
           '<p><strong>Timeframe:</strong> '+f.tf+' &middot; <strong>Impact:</strong> '+f.impact+
           ' &middot; <strong>Disruption:</strong> '+f.disruption+' &middot; <strong>Confidence:</strong> '+f.conf+'</p>'+
           '<p>'+f.finding+'</p><p><strong>Evidence:</strong> '+f.evidence+'</p>');
      svg.appendChild(c);
    });
    // unknown-impact lane label
    if(FINDINGS.some(function(f){ return parseInt0(f.impact) === null; })){
      var ul = document.createElementNS(ns,'text');
      ul.setAttribute('x', L-8); ul.setAttribute('y', T+H0+24);
      ul.setAttribute('class','ig-axis'); ul.setAttribute('text-anchor','end');
      ul.textContent = 'n/a'; svg.appendChild(ul);
    }
    var na = document.getElementById('horizon-na');
    if(na) na.hidden = shown > 0;
    var cnt = document.getElementById('horizon-count');
    if(cnt) cnt.textContent = shown + ' of ' + FINDINGS.length + ' findings shown';
  }
  // build confidence filter chips dynamically from the data
  var chipHost = document.getElementById('horizon-chips');
  if(chipHost){
    confs.forEach(function(c){
      var b = document.createElement('button');
      b.type = 'button'; b.className = 'ig-conf-filter'; b.setAttribute('data-conf', c);
      b.textContent = c;
      chipHost.appendChild(b);
    });
  }
  document.querySelectorAll('.ig-conf-filter').forEach(function(btn){
    btn.addEventListener('click', function(){
      var k = btn.getAttribute('data-conf');
      if(confFilter.has(k)) confFilter.delete(k); else confFilter.add(k);
      btn.classList.toggle('off', !confFilter.has(k));
      render();
    });
  });
  render();
})();

/* ---- source map (source watchlist section) ---- */
(function(){
  var wrap = document.getElementById('sourcemap');
  if(!wrap) return;
  var catFilter = new Set(SOURCES.map(function(s){return s.cat;}));
  var cats = Array.from(new Set(SOURCES.map(function(s){return s.cat;})));
  function render(){
    wrap.innerHTML = '';
    var shown = 0;
    SOURCES.forEach(function(s){
      if(!catFilter.has(s.cat)) return;
      shown++;
      var d = document.createElement('div');
      d.className = 'ig-tile ig-cat-' + s.cat.replace(/\W+/g,'-');
      d.setAttribute('tabindex','0'); d.setAttribute('role','button');
      d.setAttribute('aria-label', s.name + ' — ' + s.cat + ' — supports ' + s.findings + ' finding(s)');
      var size = 1 + Math.min(s.findings, 8);
      d.style.setProperty('--tile-flex', size);
      d.innerHTML = '<span class="ig-tile-name">'+s.name+'</span><span class="ig-tile-meta">'+s.findings+' finding'+(s.findings===1?'':'s')+'</span>';
      bind(d, s.name, '<p><strong>Category:</strong> '+s.cat+' &middot; <strong>Findings supported:</strong> '+s.findings+'</p>'+
           '<p><strong>Primary pointers:</strong> '+s.pointers+'</p><p><strong>Check status:</strong> '+s.status+'</p>'+
           (s.url ? "<p><a href='" + s.url + "'>" + s.url + "</a></p>" : ''));
      wrap.appendChild(d);
    });
    var na = document.getElementById('sourcemap-na');
    if(na) na.hidden = shown > 0;
    var cnt = document.getElementById('sourcemap-count');
    if(cnt) cnt.textContent = shown + ' of ' + SOURCES.length + ' sources shown';
  }
  document.querySelectorAll('.ig-cat-filter').forEach(function(btn){
    btn.addEventListener('click', function(){
      var k = btn.getAttribute('data-cat');
      if(catFilter.has(k)) catFilter.delete(k); else catFilter.add(k);
      btn.classList.toggle('off', !catFilter.has(k));
      render();
    });
  });
  render();
})();

/* ---- winners/losers flow diagram ---- */
(function(){
  var svg = document.getElementById('flow-svg');
  if(!svg) return;
  var ns = 'http://www.w3.org/2000/svg';
  var W = 1100, H = 560, themes = FLOWS.themes, cols = FLOWS.columns;
  var colX = [330, 590, 850];
  var themeY = {}, colY = {};
  themes.forEach(function(t,i){ themeY[t] = 30 + i*((H-60)/themes.length); });
  cols.forEach(function(c,j){
    c.items.forEach(function(it,i){ colY[c.name+'|'+it] = 30 + i*((H-60)/c.items.length); });
  });
  function node(x, y, label, cls, title, html){
    var g = document.createElementNS(ns,'g');
    g.setAttribute('class','ig-focus'); g.setAttribute('tabindex','0'); g.setAttribute('role','button');
    g.setAttribute('aria-label', title);
    var rect = document.createElementNS(ns,'rect');
    var w = Math.max(90, Math.min(240, label.length*7+24));
    rect.setAttribute('x', x); rect.setAttribute('y', y-13);
    rect.setAttribute('width', w); rect.setAttribute('height', 26); rect.setAttribute('rx', 6);
    rect.setAttribute('class', cls);
    var txt = document.createElementNS(ns,'text');
    txt.setAttribute('x', x+8); txt.setAttribute('y', y+4);
    txt.setAttribute('class','ig-nodelabel');
    txt.textContent = label.length > 34 ? label.slice(0,33)+'…' : label;
    g.appendChild(rect); g.appendChild(txt);
    bind(g, title, html);
    svg.appendChild(g);
    return {x:x, y:y, w:w};
  }
  // edges first (under nodes)
  FLOWS.edges.forEach(function(e){
    var t = themeY[e.theme];
    var c = colY[e.col+'|'+e.item];
    if(t===undefined || c===undefined) return;
    var x1 = 8 + Math.max(90, Math.min(240, e.theme.length*7+24));
    var path = document.createElementNS(ns,'path');
    var x2 = colX[e.colIdx] ;
    path.setAttribute('d', 'M '+x1+' '+t+' C '+(x1+80)+' '+t+', '+(x2-80)+' '+c+', '+x2+' '+c);
    path.setAttribute('class','ig-edge ig-edge-'+e.col.replace(/\W+/g,'-'));
    svg.appendChild(path);
  });
  themes.forEach(function(t){ node(8, themeY[t], t, 'ig-node-theme', t,
    '<p>Theme row of the winners/losers table (finding ids: '+(FLOWS.themeIds[t]||'—')+').</p>'); });
  cols.forEach(function(c, j){
    var head = document.createElementNS(ns,'text');
    head.setAttribute('x', colX[j]); head.setAttribute('y', 16);
    head.setAttribute('class','ig-colhead'); head.textContent = c.name;
    svg.appendChild(head);
    c.items.forEach(function(it){ node(colX[j], colY[c.name+'|'+it], it, 'ig-node-'+c.name.replace(/\W+/g,'-'),
      c.name+': '+it, '<p><strong>Column:</strong> '+c.name+'</p><p>See the winners/losers table row for the finding ids and rationale.</p>'); });
  });
})();

/* ---- monitoring signal graph ---- */
(function(){
  var svg = document.getElementById('signals-svg');
  if(!svg) return;
  var ns = 'http://www.w3.org/2000/svg';
  var W = 960, H = 420;
  var mode = 'confirm';
  function render(){
    while(svg.firstChild) svg.removeChild(svg.firstChild);
    var sigs = SIGNALS.signals, fids = SIGNALS.findings;
    var sx = 90, fx = W - 200;
    var sy = {}, fy = {};
    sigs.forEach(function(s,i){ sy[s] = 40 + i*((H-80)/Math.max(1,sigs.length-1||1)); });
    fids.forEach(function(f,i){ fy[f] = 40 + i*((H-80)/Math.max(1,fids.length-1||1)); });
    SIGNALS.edges.filter(function(e){ return e.type === mode; }).forEach(function(e){
      var y1 = sy[e.sig], y2 = fy[e.finding];
      if(y1===undefined || y2===undefined) return;
      var path = document.createElementNS(ns,'path');
      path.setAttribute('d','M '+(sx+110)+' '+y1+' C '+(sx+220)+' '+y1+', '+(fx-110)+' '+y2+', '+fx+' '+y2);
      path.setAttribute('class','ig-edge ig-edge-'+e.type);
      svg.appendChild(path);
    });
    sigs.forEach(function(s){
      var g = document.createElementNS(ns,'g');
      g.setAttribute('class','ig-focus'); g.setAttribute('tabindex','0'); g.setAttribute('role','button');
      g.setAttribute('aria-label','Monitoring signal: '+s);
      var r = document.createElementNS(ns,'rect');
      r.setAttribute('x', sx-14); r.setAttribute('y', sy[s]-13); r.setAttribute('width', 124); r.setAttribute('height', 26); r.setAttribute('rx', 6);
      r.setAttribute('class','ig-node-sig');
      var t = document.createElementNS(ns,'text');
      t.setAttribute('x', sx-6); t.setAttribute('y', sy[s]+4); t.setAttribute('class','ig-nodelabel');
      t.textContent = s.length>17 ? s.slice(0,16)+'…' : s;
      g.appendChild(r); g.appendChild(t);
      bind(g, 'Signal: '+s, '<p><strong>Watch:</strong> '+SIGNALS.signalDetail[s].watch+'</p><p><strong>Would confirm/falsify:</strong> '+SIGNALS.signalDetail[s].effect+'</p>');
      svg.appendChild(g);
    });
    fids.forEach(function(f){
      var g = document.createElementNS(ns,'g');
      g.setAttribute('class','ig-focus'); g.setAttribute('tabindex','0'); g.setAttribute('role','button');
      g.setAttribute('aria-label','Finding '+f);
      var r = document.createElementNS(ns,'rect');
      r.setAttribute('x', fx-14); r.setAttribute('y', fy[f]-13); r.setAttribute('width', 150); r.setAttribute('height', 26); r.setAttribute('rx', 6);
      r.setAttribute('class','ig-node-find');
      var t = document.createElementNS(ns,'text');
      t.setAttribute('x', fx-6); t.setAttribute('y', fy[f]+4); t.setAttribute('class','ig-nodelabel');
      t.textContent = 'f'+f;
      g.appendChild(r); g.appendChild(t);
      bind(g, 'Finding f'+f, '<p>See the findings table row for f'+f+' (finding text, scores, evidence).</p>');
      svg.appendChild(g);
    });
    var na = document.getElementById('signals-na');
    if(na) na.hidden = SIGNALS.edges.some(function(e){return e.type===mode;});
    var cnt = document.getElementById('signals-count');
    if(cnt) cnt.textContent = SIGNALS.edges.filter(function(e){return e.type===mode;}).length + ' '+mode+' edges shown';
  }
  document.querySelectorAll('.ig-mode-filter').forEach(function(btn){
    btn.addEventListener('click', function(){
      mode = btn.getAttribute('data-mode');
      document.querySelectorAll('.ig-mode-filter').forEach(function(b){ b.classList.toggle('off', b.getAttribute('data-mode')!==mode); });
      render();
    });
  });
  render();
})();
})();
</script>
'''

# ---- horizon plot data
fnd_json = json.dumps([
    dict(id=f['id'], tf=f['timeframe'], impact=f['impact'], disruption=f['disruption'],
         conf=f['confidence'].split('—')[0].strip().split('(')[0].strip().lower(),
         finding=f['finding'], evidence=f['evidence'])
    for f in F.values()], separators=(',', ':'))

# ---- source map data (synced with disruptive/README.md Source watchlist, 2026-12-12)
sources_json = json.dumps([
    dict(name='OpenAI', cat='Frontier lab', findings=6, pointers='github.com/openai; openai.com/news/; openai.com/index/browsecomp', status='reported via aggregators; model-lineup claims not primary-verified this pass', url='https://openai.com/news/'),
    dict(name='Anthropic', cat='Frontier lab', findings=5, pointers='github.com/anthropics; anthropic.com/news', status='reported; "Fable" family attribution conflicts across aggregators — unverified', url='https://www.anthropic.com/news'),
    dict(name='DeepSeek', cat='Frontier lab', findings=4, pointers='github.com/deepseek-ai; deepseek.com', status='reported; pricing claims secondary; no classic blog (api-docs news 404s)', url='https://www.deepseek.com/'),
    dict(name='Hazy Research (Stanford)', cat='Frontier lab', findings=2, pointers='hazyresearch.stanford.edu/ + /blog/', status='primary source (Plato\'s Key 2026-11-25); first tracked entry in watchlist', url='https://hazyresearch.stanford.edu/blog/2026-11-25-platos-key'),
    dict(name='Rohan Paul', cat='Aggregator feed', findings=0, pointers='x.com/rohanpaul_ai; rohan-paul.com ("Rohan\'s Bytes")', status='secondary/aggregator — horizon-scan signal only; claims re-verified against primary sources before use', url='https://www.rohan-paul.com/'),
    dict(name='Qwen / Alibaba', cat='Vendor', findings=3, pointers='github.com/QwenLM', status='reported; board tops verified via cekura aggregator', url='https://github.com/QwenLM'),
    dict(name='Google / DeepMind', cat='Vendor', findings=2, pointers='github.com/google-deepmind; TPU Ironwood docs', status='IEEE Micro paper arXiv 2606.15870 checked', url='https://github.com/google-deepmind'),
    dict(name='Meta', cat='Vendor', findings=2, pointers='github.com/facebookresearch; meta-llama; MTIA', status='reported; MTIA production detail unchecked', url='https://github.com/facebookresearch'),
    dict(name='Microsoft / xAI / Mistral / others', cat='Vendor', findings=4, pointers='github.com/microsoft; vendor releases', status='reported', url='https://github.com/microsoft'),
    dict(name='AMD', cat='Vendor', findings=2, pointers='github.com/AMD-Ecosystem/moat; rocm.blogs.amd.com', status='MOAT blog fetched 2026-12-12; port counts vendor-reported', url='https://rocm.blogs.amd.com/software-tools-optimization/moat-agent-ports/README.html'),
    dict(name='arXiv / venues', cat='Research venues', findings=8, pointers='arxiv.org cs.AI/cs.CL/cs.LG/cs.AR; ICLR/NeurIPS/ICML proceedings', status='abstracts primary-checked where noted per row', url='https://arxiv.org/'),
    dict(name='Embedding-retrieval limits (topic watch)', cat='Topic watch', findings=1, pointers='arXiv:2508.21038v2 (Weller et al., ICLR\'26)', status='canonical home llm/; theoretical ceiling on single-vector retrieval', url='https://arxiv.org/abs/2508.21038v2'),
    dict(name='SSD-streamed MoE (topic watch)', cat='Topic watch', findings=1, pointers='serving-system repos/papers; vendor announcements', status='reported until primary check; homes llm/ + hwaccel/ + agentic-ecosystem/', url=''),
    dict(name='Odyssey world models', cat='Company news', findings=1, pointers='odyssey.systems; AWS ML blog 2026-12-08', status='reported until primary check', url='https://odyssey.systems/'),
], separators=(',', ':'))

# ---- winners/losers flow data (from Analysis / Table 3 rows)
flows_json = json.dumps(dict(
    themes=['Capex concentration (f08)', 'HBM4 + memory supply (f02, f23)', 'Inference-price collapse (f10)',
            'Open-weight parity + license tiering (f14, f25)', 'Security agents at scale (f07)',
            'Agent standards (f13)', 'Physical AI / robotics (f16)'],
    themeIds={'Capex concentration (f08)': 'f08', 'HBM4 + memory supply (f02, f23)': 'f02, f23',
              'Inference-price collapse (f10)': 'f10', 'Open-weight parity + license tiering (f14, f25)': 'f14, f25',
              'Security agents at scale (f07)': 'f07', 'Agent standards (f13)': 'f13', 'Physical AI / robotics (f16)': 'f16'},
    columns=[
        dict(name='Benefits', items=['suppliers, neoclouds w/ queue position', 'HBM suppliers (SK/Samsung/Micron)',
                                     'application-layer builders; end users', 'on-prem deployers; fine-tuning ecosystems',
                                     'defenders w/ authorized-scope pipelines', 'protocol-adjacent tooling', 'simulation/fleet data ops']),
        dict(name='Loses / pressured', items=['debt-limited challengers', 'memory-light architectures; uncontracted buyers',
                                              'API resellers; margin intermediaries', 'closed-API margin structure',
                                              'vulnerability sellers', 'proprietary lock-in plays', 'pilot-only vendors']),
        dict(name='New bottlenecks', items=['grid interconnection; capital discipline', 'KGD test/yield; qualification cycles',
                                            'orchestration quality; verification', 'license compliance tooling',
                                            'maintainer burden; disclosure process', 'registry/trust layers', 'sim-to-real transfer evidence']),
    ],
    edges=[dict(theme='Capex concentration (f08)', col='Benefits', colIdx=0, item='suppliers, neoclouds w/ queue position'),
           dict(theme='Capex concentration (f08)', col='Loses / pressured', colIdx=1, item='debt-limited challengers'),
           dict(theme='Capex concentration (f08)', col='New bottlenecks', colIdx=2, item='grid interconnection; capital discipline'),
           dict(theme='HBM4 + memory supply (f02, f23)', col='Benefits', colIdx=0, item='HBM suppliers (SK/Samsung/Micron)'),
           dict(theme='HBM4 + memory supply (f02, f23)', col='Loses / pressured', colIdx=1, item='memory-light architectures; uncontracted buyers'),
           dict(theme='HBM4 + memory supply (f02, f23)', col='New bottlenecks', colIdx=2, item='KGD test/yield; qualification cycles'),
           dict(theme='Inference-price collapse (f10)', col='Benefits', colIdx=0, item='application-layer builders; end users'),
           dict(theme='Inference-price collapse (f10)', col='Loses / pressured', colIdx=1, item='API resellers; margin intermediaries'),
           dict(theme='Inference-price collapse (f10)', col='New bottlenecks', colIdx=2, item='orchestration quality; verification'),
           dict(theme='Open-weight parity + license tiering (f14, f25)', col='Benefits', colIdx=0, item='on-prem deployers; fine-tuning ecosystems'),
           dict(theme='Open-weight parity + license tiering (f14, f25)', col='Loses / pressured', colIdx=1, item='closed-API margin structure'),
           dict(theme='Open-weight parity + license tiering (f14, f25)', col='New bottlenecks', colIdx=2, item='license compliance tooling'),
           dict(theme='Security agents at scale (f07)', col='Benefits', colIdx=0, item='defenders w/ authorized-scope pipelines'),
           dict(theme='Security agents at scale (f07)', col='Loses / pressured', colIdx=1, item='vulnerability sellers'),
           dict(theme='Security agents at scale (f07)', col='New bottlenecks', colIdx=2, item='maintainer burden; disclosure process'),
           dict(theme='Agent standards (f13)', col='Benefits', colIdx=0, item='protocol-adjacent tooling'),
           dict(theme='Agent standards (f13)', col='Loses / pressured', colIdx=1, item='proprietary lock-in plays'),
           dict(theme='Agent standards (f13)', col='New bottlenecks', colIdx=2, item='registry/trust layers'),
           dict(theme='Physical AI / robotics (f16)', col='Benefits', colIdx=0, item='simulation/fleet data ops'),
           dict(theme='Physical AI / robotics (f16)', col='Loses / pressured', colIdx=1, item='pilot-only vendors'),
           dict(theme='Physical AI / robotics (f16)', col='New bottlenecks', colIdx=2, item='sim-to-real transfer evidence')],
), separators=(',', ':'))

# ---- monitoring signals graph (from Analysis / Table 4)
signals_json = json.dumps(dict(
    signals=['Capex guidance cuts', 'HBM4 spot pricing', 'Board convergence', 'Open-weight board tops',
             'Queue reform / 800 VDC'],
    signalDetail={
        'Capex guidance cuts': dict(watch='quarterly hyperscaler outlooks', effect='confirms bust-exposure scenarios; falsifies "guidance is floor" reading'),
        'HBM4 spot pricing': dict(watch='supplier contracts; trendforce-derived coverage', effect='sold-out claim falsified if spot pricing appears below contract'),
        'Board convergence': dict(watch='SWE/TB/tau2 boards adopting pass^k + rolling sets', effect='confirms measurement industrialization; falsified if boards fragment further'),
        'Open-weight board tops': dict(watch='tau2/SWE top-10 composition', effect='confirms f25 parity trajectory; falsified if closed re-accelerates'),
        'Queue reform / 800 VDC': dict(watch='RTO/ISO dockets; facility vendor roadmaps', effect='confirms f27; falsified if queues stall without reform')},
    findings=['8', '2', '5', '25', '27'],
    edges=[dict(sig='Capex guidance cuts', finding='8', type='confirm'),
           dict(sig='Capex guidance cuts', finding='8', type='falsify'),
           dict(sig='HBM4 spot pricing', finding='2', type='confirm'),
           dict(sig='HBM4 spot pricing', finding='2', type='falsify'),
           dict(sig='Board convergence', finding='5', type='confirm'),
           dict(sig='Board convergence', finding='5', type='falsify'),
           dict(sig='Open-weight board tops', finding='25', type='confirm'),
           dict(sig='Open-weight board tops', finding='25', type='falsify'),
           dict(sig='Queue reform / 800 VDC', finding='27', type='confirm'),
           dict(sig='Queue reform / 800 VDC', finding='27', type='falsify')],
), separators=(',', ':'))

runtime = (RUNTIME
           .replace('__FINDINGS_JSON__', fnd_json)
           .replace('__SOURCES_JSON__', sources_json)
           .replace('__FLOWS_JSON__', flows_json)
           .replace('__SIGNALS_JSON__', signals_json)
           .replace('__TF_ORDER_JSON__', json.dumps(TF_ORDER)))

# ---------------------------------------------------------------- CSS + detail bar + figures
EXTRA_CSS = r'''
<style id="depth-infographic-css">
/* shared detail bar (infographics only; the report's own top #detail-bar is untouched) */
#ig-detail-bar { position: fixed; left: 0; right: 0; bottom: 0; z-index: 60; background: var(--panel, #fff);
  border-top: 2px solid var(--accent, #2563eb); box-shadow: 0 -4px 16px rgba(0,0,0,.18);
  max-height: 38vh; overflow: auto; padding: .6rem .9rem; font-size: .92rem; }
#ig-detail-bar[hidden] { display: none; }
#ig-detail-bar h3 { margin: 0 1.6rem 0 0; font-size: 1rem; display: inline; }
#ig-detail-bar-close { position: absolute; top: .35rem; right: .5rem; }
#ig-detail-bar-body p { margin: .3rem 0; }
/* infographics */
figure.infographic { margin: 1rem 0; padding: .6rem; border: 1px solid var(--line, #d0d7de);
  border-radius: 8px; background: var(--panel, #fff); }
figure.infographic svg { display: block; width: 100%; height: auto; max-width: 100%; }
figure.infographic figcaption { font-size: .85rem; color: var(--muted, #57606a); margin-top: .4rem; }
.ig-grid { stroke: var(--line, #d0d7de); stroke-width: 1; }
.ig-axis { fill: var(--muted, #57606a); font-size: 12px; }
.ig-dot { stroke: rgba(0,0,0,.35); stroke-width: 1; cursor: pointer; }
.ig-cv { fill: #1a7f37; } .ig-cr { fill: #0969da; } .ig-cm { fill: #9a6700; }
.ig-cg { fill: #cf222e; } .ig-cu { fill: #6e7781; }
.ig-focus:focus { outline: 2px solid var(--accent, #2563eb); outline-offset: 2px; }
.ig-focus.hl rect, .ig-dot.hl { stroke-width: 2.5; }
.ig-nodelabel { font-size: 11px; fill: var(--ink, #1f2328); }
.ig-colhead { font-size: 13px; font-weight: 700; fill: var(--ink, #1f2328); }
rect.ig-node-theme { fill: #ddf4ff; stroke: #0969da; }
rect.ig-node-Benefits { fill: #dafbe1; stroke: #1a7f37; }
rect.ig-node-Loses-pressured { fill: #ffebe9; stroke: #cf222e; }
rect.ig-node-New-bottlenecks { fill: #fff8c5; stroke: #9a6700; }
rect.ig-node-sig { fill: #fff1f7; stroke: #bf3989; }
rect.ig-node-find { fill: #f6f8fa; stroke: #57606a; }
.ig-edge { fill: none; stroke-width: 1.4; opacity: .55; }
.ig-edge-Benefits { stroke: #1a7f37; } .ig-edge-Loses-pressured { stroke: #cf222e; }
.ig-edge-New-bottlenecks { stroke: #9a6700; } .ig-edge-confirm { stroke: #1a7f37; }
.ig-edge-falsify { stroke: #cf222e; stroke-dasharray: 5 3; }
.ig-filters { margin: .4rem 0; }
.ig-filters button { margin: .15rem .25rem .15rem 0; padding: .15rem .55rem; border-radius: 999px;
  border: 1px solid var(--line, #d0d7de); background: var(--panel, #fff); cursor: pointer; font-size: .8rem; }
.ig-filters button.off { opacity: .45; text-decoration: line-through; }
.ig-na { padding: .6rem; border: 1px dashed var(--line, #d0d7de); border-radius: 6px;
  color: var(--muted, #57606a); font-size: .85rem; }
/* source map tiles */
#sourcemap { display: flex; flex-wrap: wrap; gap: .4rem; align-items: stretch; }
.ig-tile { display: flex; flex-direction: column; justify-content: space-between; cursor: pointer;
  border-radius: 8px; padding: .45rem .55rem; min-width: 108px; min-height: 64px;
  border: 1px solid var(--line, #d0d7de); background: var(--panel, #fff); }
.ig-tile:hover, .ig-tile.hl { border-color: var(--accent, #2563eb); }
.ig-tile-name { font-weight: 600; font-size: .82rem; }
.ig-tile-meta { font-size: .75rem; color: var(--muted, #57606a); }
.ig-cat-Frontier-lab { background: #ddf4ff; } .ig-cat-Vendor { background: #fff8c5; }
.ig-cat-Research-venues { background: #dafbe1; } .ig-cat-Aggregator-feed { background: #ffebe9; }
.ig-cat-Topic-watch { background: #f6f8fa; } .ig-cat-Company-news { background: #fbefff; }
/* finding prose blocks */
.finding-prose { border-left: 3px solid var(--accent, #2563eb); padding: .2rem 0 .2rem .8rem; margin: .9rem 0; }
.finding-prose h4 { margin: .2rem 0 .3rem; font-size: .98rem; }
.finding-prose p { margin: .3rem 0; font-size: .93rem; }
.finding-prose .fp-meta { font-size: .8rem; color: var(--muted, #57606a); }
/* wide-table treatment (isa-sage convention, host directive 2026-12-12): the
   generator injects per-column <colgroup> min-widths so no column is squeezed
   into char-per-line wrapping; wide tables additionally get .scrollmax
   (max-height scroll container so the sticky thead actually floats) and
   .freeze-first (column 1 pinned sticky-left with solid backgrounds). */
.tablewrap.scrollmax{max-height:72vh;overflow:auto}
.tablewrap.freeze-first tbody td:first-child{position:sticky;left:0;background:var(--panel,#fff);z-index:1}
.tablewrap.freeze-first tbody tr:nth-child(even) td:first-child{background:color-mix(in srgb,var(--panel2,#f6f8fa) 45%,var(--panel,#fff))}
.tablewrap.freeze-first tbody tr:hover td:first-child{background:color-mix(in srgb,var(--panel2,#f6f8fa) 70%,var(--panel,#fff))}
.tablewrap.freeze-first thead th:first-child{position:sticky;top:0;left:0;z-index:3}
.tablewrap.freeze-first thead th{box-shadow:0 1px 0 var(--line,#d0d7de)}
.tablewrap.freeze-first tbody td:first-child{box-shadow:inset -1px 0 0 var(--line,#d0d7de)}
@media (prefers-color-scheme: dark) {
  rect.ig-node-theme { fill: #1c3d5a; } rect.ig-node-Benefits { fill: #1a3626; }
  rect.ig-node-Loses-pressured { fill: #4a1e1e; } rect.ig-node-New-bottlenecks { fill: #3d3417; }
  rect.ig-node-sig { fill: #3d1e30; } rect.ig-node-find { fill: #2a2f36; }
  .ig-cat-Frontier-lab { background: #12293d; } .ig-cat-Vendor { background: #33301a; }
  .ig-cat-Research-venues { background: #16301f; } .ig-cat-Aggregator-feed { background: #3a1d1d; }
  .ig-cat-Topic-watch { background: #262b31; } .ig-cat-Company-news { background: #331a33; }
  .ig-nodelabel { fill: #e6edf3; } .ig-colhead { fill: #e6edf3; }
}
</style>
'''

DETAIL_BAR = '''<div id="ig-detail-bar" role="region" aria-label="Infographic detail bar" aria-live="polite" hidden>
<h3 id="ig-detail-bar-title"></h3><button id="ig-detail-bar-close" type="button" aria-label="Close detail bar">✕</button>
<div id="ig-detail-bar-body"></div>
</div>
'''

def figure(caption, controls, body, na_id, count_id):
    return (f'<figure class="infographic">{controls}'
            f'<div class="ig-svgwrap">{body}</div>'
            f'<p class="ig-na" id="{na_id}" hidden>N/A — no items match the current filter combination '
            f'(adjust filters to show data).</p>'
            f'<p id="{count_id}" class="ig-count" aria-live="polite"></p>'
            f'<figcaption>{caption}</figcaption></figure>')

# ---- horizon plot figure (timeframes section)
horizon_svg = ('<svg id="horizon-svg" viewBox="0 0 960 460" preserveAspectRatio="xMidYMid meet" '
               'role="img" aria-label="Horizon plot: 28 findings by timeframe, impact on the vertical axis, '
               'bubble size = industry disruption, colour = confidence tag"></svg>')
horizon_controls = ('<div class="ig-filters" role="group" aria-label="Confidence filter" id="horizon-chips">'
                    '<span>Confidence:</span></div>')
horizon_fig = figure('Findings by timeframe / Figure 1 — horizon plot: x = the seven mandated timeframe '
                     'categories relative to the 2026-12-08 snapshot (categorical horizons, not dates); '
                     'y = likely impact 1–5; bubble size = industry disruption 1–5; colour = confidence tag '
                     '(green verified, blue reported, amber mixed, red guess, grey unknown). Hover, click or '
                     'focus any bubble for the shared detail bar; Escape closes it. Filter chips hide/show '
                     'confidence classes; an empty combination shows an explicit N/A notice.',
                     horizon_controls, horizon_svg, 'horizon-na', 'horizon-count')

# ---- source map figure (source watchlist section)
sourcemap_fig = figure('Source watchlist / Figure 1 — source map: each tile is a watched source; tile size '
                       'scales with the number of findings-table rows it supports; colour = category. Hover, '
                       'click or focus a tile for pointers + check status in the shared detail bar; category '
                       'chips filter the map; an empty combination shows an explicit N/A notice. Mirrors the '
                       'Source watchlist section of disruptive/README.md (2026-12-12).',
                       '<div class="ig-filters" role="group" aria-label="Category filter">'
                       '<span>Category:</span>'
                       + ''.join(f'<button type="button" class="ig-cat-filter" data-cat="{esc(c)}">{esc(c)}</button>'
                                 for c in ['Frontier lab', 'Vendor', 'Research venues', 'Aggregator feed',
                                           'Topic watch', 'Company news'])
                       + '</div>',
                       '<div id="sourcemap"></div>', 'sourcemap-na', 'sourcemap-count')

# ---- flow diagram figure (winners-losers section)
flow_svg = ('<svg id="flow-svg" viewBox="0 0 1100 560" preserveAspectRatio="xMidYMid meet" role="img" '
            'aria-label="Flow diagram: findings themes on the left connect to benefits, loses/pressured and '
            'new-bottleneck columns on the right"></svg>')
flow_fig = figure('Winners, losers / Figure 1 — winners/losers/bottlenecks flow: left column = finding themes (ids in the '
                  'winners/losers table); right columns = Benefits / Loses–pressured / New bottlenecks; edges '
                  'colour-matched per column. Hover, click or focus any node for the shared detail bar.',
                  '', flow_svg, 'flow-na', 'flow-count')

# ---- signals figure (scenarios section)
signals_svg = ('<svg id="signals-svg" viewBox="0 0 960 420" preserveAspectRatio="xMidYMid meet" role="img" '
               'aria-label="Signal graph: monitoring signals on the left connect to the findings they would '
               'confirm or falsify on the right"></svg>')
signals_fig = figure('Scenarios, monitoring / Figure 1 — monitoring-signal graph: left = monitoring signals (Analysis / Table 4), '
                     'right = the findings they act on; solid edges = would confirm, dashed = would falsify. '
                     'Hover, click or focus a node for the shared detail bar; toggle edges with the mode chips.',
                     '<div class="ig-filters" role="group" aria-label="Edge mode filter">'
                     '<button type="button" class="ig-mode-filter" data-mode="confirm">confirm edges</button>'
                     '<button type="button" class="ig-mode-filter off" data-mode="falsify">falsify edges</button>'
                     '</div>',
                     signals_svg, 'signals-na', 'signals-count')

# ---------------------------------------------------------------- transformations
# 1. executive summary prose
m = re.search(r'(<section id="executive-summary">\s*<h2>Executive summary</h2>\s*)(.*?)(<p class="figure-label">Executive summary / Table 1)', h, re.S)
assert m, "exec summary anchor not found"
h = h[:m.start(2)] + '\n'.join(f'<p>{p}</p>' for p in EXEC_SUMMARY) + '\n' + h[m.start(3):]

# 2. move impact-chart section to immediately after executive-summary section
cm = re.search(r'\s*<section id="impact-chart">[\s\S]*?</section>', h)
assert cm, "impact-chart section not found"
chart_section = cm.group(0)
h = h[:cm.start()] + h[cm.end():]
em = re.search(r'</section>\s*(?=<section id="snapshot-scope-method">)', h)
assert em, "exec-summary end anchor not found"
h = h[:em.end()] + chart_section + h[em.end():]

# 3. source watchlist: intro + new rows + source-map figure
wm = re.search(r'(<section id="source-watchlist">\s*<h2>Source watchlist</h2>\s*)(<p class="figure-label">Source watchlist / Table 2)', h)
assert wm, "watchlist anchor not found"
h = h[:wm.end(1)] + f'<p>{WATCHLIST_INTRO[0]}</p>\n{sourcemap_fig}\n' + h[wm.end(1):]
new_watch_rows = '''<tr><td>Hazy Research (Stanford) <em>(follow added 2026-12-12)</em></td><td>hazyresearch.stanford.edu/ + /blog/</td><td>primary source followed at source</td><td>representation-alignment primary research (Plato's Key 2026-11-25); first tracked entry</td></tr>
<tr><td>Rohan Paul <em>(secondary/aggregator feed; added 2026-12-12)</em></td><td>x.com/rohanpaul_ai; rohan-paul.com ("Rohan's Bytes")</td><td>reported at best</td><td>horizon-scan signal only; claims re-verified against primary sources before use; never sole evidence</td></tr>
<tr><td>Embedding-retrieval limits <em>(topic watch; added 2026-12-12)</em></td><td>arXiv:2508.21038v2 (Weller et al., ICLR'26)</td><td>reported (primary PDF linked in llm/)</td><td>theoretical ceiling on single-vector retrieval; canonical home llm/</td></tr>'''
tm = re.search(r'(<section id="source-watchlist">[\s\S]*?<tbody>)([\s\S]*?)(</tbody>)', h)
assert tm, "watchlist tbody not found"
h = h[:tm.end(2)] + '\n' + new_watch_rows + h[tm.end(2):]

# 4. timeframes: horizon figure after intro + per-finding prose at section end
fm = re.search(r'(<section id="timeframes">\s*<h2>Findings by timeframe</h2>\s*<p>.*?</p>\s*)', h, re.S)
assert fm, "timeframes intro anchor not found"
h = h[:fm.end(1)] + horizon_fig + '\n<h3>Finding-by-finding descriptions</h3>\n' + h[fm.end(1):]

prose_blocks = []
current_tf = None
for fid in sorted(F.keys(), key=lambda x: int(x[1:])):
    f = F[fid]
    if f['timeframe'] != current_tf:
        current_tf = f['timeframe']
        prose_blocks.append(f'<h4 class="fp-tf">{esc(current_tf)}</h4>')
    paras = PROSE[fid]
    body = '\n'.join(f'<p>{p}</p>' for p in paras)
    prose_blocks.append(
        f'<div class="finding-prose" id="prose-{fid}">'
        f'<h4>f{fid} — {esc(f["finding"].split("—")[0].strip())}</h4>'
        f'<p class="fp-meta">Timeframe: {esc(f["timeframe"])} · Impact: {esc(f["impact"])} · '
        f'Disruption: {esc(f["disruption"])} · Confidence: {esc(f["confidence"])}</p>'
        f'{body}</div>')
prose_html = '\n'.join(prose_blocks)
em2 = h.index('<section id="verified-vs-guess">')
sec_end = h.rindex('</section>', 0, em2)
h = h[:sec_end] + prose_html + '\n' + h[sec_end:]

# 5. winners/losers + scenarios intros
wm2 = re.search(r'(<section id="winners-losers">\s*<h2>Winners, losers, obsolete work, new bottlenecks</h2>\s*)(<p class="figure-label">Analysis / Table 3)', h)
assert wm2, "winners anchor not found"
h = h[:wm2.end(1)] + f'<p>{WINNERS_LOSERS_INTRO[0]}</p>\n{flow_fig}\n' + h[wm2.end(1):]

wm3 = re.search(r'(<section id="scenarios-recommendations">\s*<h2>Scenarios, recommendations, monitoring</h2>\s*)<p>.*?</p>', h, re.S)
assert wm3, "scenarios anchor not found"
h = h[:wm3.end(1)] + f'<p>{SCENARIOS_INTRO[0]}</p>\n{signals_fig}\n' + h[wm3.end(1):]

# 6. references: new rows
new_ref_rows = '''<tr><td>MOAT — Migration Orchestration via Automated Translation (AMD ROCm blog, Jeff Daily, 2026-12-11); github.com/AMD-Ecosystem/moat</td><td>f06, hwaccel portability</td><td>blog fetched 2026-12-12; port counts vendor-reported</td></tr>
<tr><td>Weller, Boratko, Naim &amp; Lee — On the Theoretical Limitations of Embedding-Based Retrieval (arXiv:2508.21038v2 [cs.IR]; v2 2026-03-12; ICLR'26); PDF https://arxiv.org/pdf/2508.21038v2</td><td>f25 context; llm/ Ch3</td><td>abstract primary-checked; PDF linked per REPORTING</td></tr>
<tr><td>Cheng, Liu, Yau &amp; Re — Plato's Key (Stanford Hazy Research, 2026-11-25); https://hazyresearch.stanford.edu/blog/2026-11-25-platos-key</td><td>f25 context; representation alignment</td><td>primary source (blog); Medium popularization (ai.plainenglish.io, 2026-12-04) [secondary] verified against primary</td></tr>'''
rm = re.search(r'(<section id="references">[\s\S]*?<tbody>)([\s\S]*?)(</tbody>)', h)
assert rm, "references tbody not found"
h = h[:rm.end(2)] + '\n' + new_ref_rows + h[rm.end(2):]

# 6b. table column sizing (isa-sage convention, host directive 2026-12-12):
#     every sortable table gets a <colgroup> whose per-column min-width is derived
#     from its own header + cell content, so no column is squeezed into
#     char-per-line wrapping at narrow viewports; wide tables (>= WIDE_COLS
#     columns or min-width sum > WIDE_SUM) additionally get the
#     .scrollmax .freeze-first wrapper (max-height scroll container, floating
#     sticky thead, frozen first column).
import html as _htmlmod

COL_CW = 7.0            # px per character at the .85rem (13.6px) table font
COL_PAD = 20            # cell padding + border slack
COL_FLOOR = 56          # narrowest any column is allowed to be
COL_CAP = 280           # widest a single column may demand from min-widths
CELL_TARGET_LINES = 6   # volume sizing: longest cell wraps to ~this many lines
WIDE_SUM = 1000         # min-width sum above which a table is treated as "wide"
WIDE_COLS = 8            # column count at/above which a table is treated as "wide"

def _plain_text(frag):
    """Rendered-HTML fragment -> single-spaced plain text."""
    return re.sub(r"\s+", " ", _htmlmod.unescape(re.sub(r"<[^>]+>", " ", frag))).strip()

def column_min_widths(header_cells, body_rows):
    """Per-column min-width px from header + body content (token floor + content volume)."""
    ncols = max([len(header_cells)] + [len(r) for r in body_rows]) if (header_cells or body_rows) else 0
    maxtok = [0] * ncols
    maxtok_hdr = [0] * ncols
    maxchars = [0] * ncols
    for cells in [header_cells] + body_rows:
        for c, frag in enumerate(cells):
            txt = _plain_text(frag)
            for tok in txt.split():
                if len(tok) > maxtok[c]:
                    maxtok[c] = len(tok)
            if cells is header_cells:
                for tok in txt.split():
                    if len(tok) > maxtok_hdr[c]:
                        maxtok_hdr[c] = len(tok)
            if len(txt) > maxchars[c]:
                maxchars[c] = len(txt)
    widths = []
    for c, (t, th, n) in enumerate(zip(maxtok, maxtok_hdr, maxchars)):
        token_px = max(t, int(th * 1.18)) * COL_CW + COL_PAD
        volume_px = (n / CELL_TARGET_LINES) * COL_CW + COL_PAD
        widths.append(max(COL_FLOOR, min(COL_CAP, int(max(token_px, volume_px)))))
    return widths

def _size_table(m):
    open_tag, inner, close = m.group(1), m.group(2), m.group(3)
    thead_m = re.search(r'<thead><tr>(.*?)</tr></thead>', inner, re.S)
    assert thead_m, "table without thead row"
    head_cells = re.findall(r'<th[^>]*>(.*?)</th>', thead_m.group(1), re.S)
    tbody_m = re.search(r'<tbody>(.*?)</tbody>', inner, re.S)
    tbody = tbody_m.group(1) if tbody_m else inner
    body_rows = re.findall(r'<tr[^>]*>(.*?)</tr>', tbody, re.S)
    rows_cells = [re.findall(r'<td[^>]*>(.*?)</td>', r, re.S) for r in body_rows]
    minw = column_min_widths(head_cells, rows_cells)
    colgroup = "<colgroup>" + "".join(f'<col style="min-width:{w}px">' for w in minw) + "</colgroup>"
    wide = sum(minw) > WIDE_SUM or len(head_cells) >= WIDE_COLS
    cls = "tablewrap scrollmax freeze-first" if wide else "tablewrap"
    return f'<div class="{cls}">{open_tag}{colgroup}{inner}{close}'

h, n_sized = re.subn(r'<div class="tablewrap">(<table class="sortable"[^>]*>)(.*?)(</table>\s*</div>)',
                      _size_table, h, flags=re.S)
assert n_sized == 6, f"expected 6 sortable tables to size, got {n_sized}"

# 7. CSS + detail bar + runtime before </body>
h = h.replace('</head>', EXTRA_CSS + '</head>', 1)
h = h.replace('</body>', DETAIL_BAR + runtime + '</body>', 1)

open(OUT_INDEX, 'w').write(h)

# dated copy = index + back-link paragraph (established convention)
dated = h.replace('<body>', '<body><p class="backlink"><a href="index.html">← Back to main report</a></p>', 1)
open(OUT_DATED, 'w').write(dated)

print(f"wrote {OUT_INDEX}: {len(h)} bytes; dated copy {len(dated)} bytes (+{len(dated)-len(h)} back-link)")
