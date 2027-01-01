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
  7. All 6 sortable tables: isagent-convention colgroup per-column min-widths (no column
     squeezed to char-per-line wrapping); wide tables (>=8 cols or min-width sum >1000px —
     the 11-column findings table) additionally get .scrollmax .freeze-first
     (HORIZONTAL-ONLY scroll wrapper per host directive 2026-12-13 — no max-height,
     no in-table vertical scroll; sticky thead with solid bg/z-index; frozen first column).
  8. Shared accessible detail bar + runtime JS injected before </body>.
  9. Reader theme/layout switcher injected (shared reader_controls.py: Light/
     Dark/Auto theme via ra-theme, Sidebar/Tabs layout via ra-layout; sidebar
     default = the committed layout; template's own OS-dark media query kept).
No external assets; all CSS/JS/data inline (self-contained requirement).
"""
import json, os, re, sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))   # disruptive/
HELPERS = os.path.join(BASE, "helpers")
sys.path.insert(0, HELPERS)
from findings_prose import (PROSE, EXEC_SUMMARY, WINNERS_LOSERS_INTRO, SCENARIOS_INTRO,
                           WATCHLIST_INTRO, CONF_MEANINGS, ROHAN_EDITIONS)
from venue_trends import (DEEP_VENUES, TREND_VENUES, FUNDING, TOPIC_CLUSTERS,
                          TOPIC_BIBLIOGRAPHY)

sys.path.insert(0, os.path.dirname(BASE))
import reader_controls as rc  # noqa: E402  (shared reader theme/layout controls)
import pagegen as pg  # noqa: E402  (shared MODELNAME/DATE for the dated copy)

TEMPLATE = os.path.join(HELPERS, "report-template.html")
OUT_INDEX = os.path.join(BASE, "index.html")
OUT_DATED = os.path.join(BASE, f"disruptive-research-{pg.MODELNAME}-{pg.DATE}.html")

h = open(TEMPLATE).read()

# Depth normalization: the template lives two levels deep (disruptive/helpers/),
# so its sibling links are written ../../<sibling> and resolve at the template's
# own location (what check-html verifies). The generated pages (index.html +
# dated copy) are one level deep (disruptive/), so normalize those back to
# ../<sibling> for the output depth. Keep template links at ../../ ; this line
# is what makes the one-level-deep output correct.
h = h.replace('href="../../', 'href="../')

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


# linkify(): shared implementation lives in reader_controls.py (rc.linkify).
linkify = rc.linkify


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
barClose.addEventListener('click', function(){ pinnedEl = null; hideDetail(); });
document.addEventListener('keydown', function(e){ if(e.key === 'Escape'){ pinnedEl = null; hideDetail(); } });

/* hover shows the payload (mouseenter, no click required); click/Enter pins it;
   mouseleave restores the pinned payload or dismisses; Escape/close dismiss (host
   directive 2026-12-13: FIGURE MOUSEOVER ENRICHMENT). Click and keyboard-focus keep
   parity — identical payload via bind(). */
var pinnedEl = null, pinnedTitle = '', pinnedHtml = '';
function bind(el, title, html){
  function act(){ showDetail(title, html); }
  el.addEventListener('mouseenter', function(){ el.classList.add('hl'); act(); });
  el.addEventListener('mouseleave', function(){ el.classList.remove('hl');
    if(pinnedEl){ showDetail(pinnedTitle, pinnedHtml); } else { hideDetail(); } });
  el.addEventListener('click', function(e){ e.stopPropagation(); pinnedEl = el; pinnedTitle = title; pinnedHtml = html; act(); });
  el.addEventListener('keydown', function(e){ if(e.key==='Enter'||e.key===' '){ e.preventDefault(); pinnedEl = el; pinnedTitle = title; pinnedHtml = html; act(); } });
  el.addEventListener('focus', function(){ el.classList.add('hl'); act(); });
  el.addEventListener('blur', function(){ el.classList.remove('hl'); if(!pinnedEl){ hideDetail(); } });
}

/* ---- data (embedded; no external assets) ---- */
var FINDINGS = __FINDINGS_JSON__;
var SOURCES = __SOURCES_JSON__;
var FLOWS = __FLOWS_JSON__;
var SIGNALS = __SIGNALS_JSON__;
var PAYLOADS = __PAYLOADS_JSON__;

/* ---- deterministic seeded de-overlap helpers (host directive 2026-12-13:
   FIGURE 1 BUBBLE DE-OVERLAP). FNV-1a string hash -> mulberry32 PRNG, seeded by
   finding id: stable across regenerations, no random drift. Layout-only jitter. ---- */
function strSeed(s){ var h = 2166136261 >>> 0; s = String(s);
  for(var i = 0; i < s.length; i++){ h = Math.imul(h ^ s.charCodeAt(i), 16777619); }
  return h >>> 0; }
function mulberry32(a){ return function(){ a = a + 0x6D2B79F5 | 0;
  var t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t;
  return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }
/* collision-resolution pass: push overlapping circles apart within their cell box */
function resolveCollisions(items, iters){
  for(var it = 0; it < iters; it++){
    var moved = false;
    for(var i = 0; i < items.length; i++){
      for(var j = i + 1; j < items.length; j++){
        var a = items[i], b = items[j];
        var dx = b.x - a.x, dy = b.y - a.y;
        var d = Math.sqrt(dx * dx + dy * dy), min = a.r + b.r + 1.5;
        if(d >= min) continue;
        moved = true;
        if(d < 1e-6){ dx = (i % 2 === 0 ? 1 : -1) * 0.5; dy = 0.5; d = Math.sqrt(dx * dx + dy * dy); }
        var push = (min - d) / 2 / d;
        a.x -= dx * push; a.y -= dy * push;
        b.x += dx * push; b.y += dy * push;
        a.clamp(); b.clamp();
      }
    }
    if(!moved) break;
  }
}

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
    var dots = [];
    FINDINGS.forEach(function(f){
      if(!confFilter.has(f.conf)) return;
      shown++;
      var imp = parseInt0(f.impact), dis = parseInt0(f.disruption);
      var r = 4 + (dis === null ? 0 : dis) * 1.9;
      // deterministic de-overlap cell box (host directive 2026-12-13: jitter is
      // layout only — x stays within the timeframe band, y within the impact row)
      var bandW = W0 / tfs.length, bi = tfs.indexOf(f.tf);
      var x0 = L + bi * bandW + r + 2, x1 = L + (bi + 1) * bandW - r - 2;
      if(x1 < x0){ var mx = (x0 + x1) / 2; x0 = mx; x1 = mx; }
      var yBase = (imp === null) ? T + H0 + 20 : yFor(imp);
      var rowHalf = (H0 / 5.5) / 2 * 0.5;
      var yMin = (imp === null) ? yBase : Math.max(T + r + 1, yBase - rowHalf);
      var yMax = (imp === null) ? yBase : Math.min(T + H0 - r - 1, yBase + rowHalf);
      var rnd = mulberry32(strSeed(f.id));
      var it = { f: f, imp: imp, dis: dis, r: r };
      it.x = (x0 + x1) / 2 + (rnd() - 0.5) * Math.max(0, x1 - x0);
      it.y = yBase + (imp === null ? 0 : (rnd() - 0.5) * Math.max(0, yMax - yMin));
      it.clamp = function(){
        this.x = Math.min(Math.max(this.x, Math.min(x0, x1)), Math.max(x0, x1));
        this.y = Math.min(Math.max(this.y, yMin), yMax);
      };
      it.clamp();
      dots.push(it);
    });
    // collision-resolution pass within each (timeframe x impact) cell; deterministic
    // (seeded initial offsets + fixed iteration order) so regenerations are stable
    var cells = {};
    dots.forEach(function(it){
      var k = it.f.tf + '|' + (it.imp === null ? 'na' : it.imp);
      (cells[k] = cells[k] || []).push(it);
    });
    Object.keys(cells).forEach(function(k){ resolveCollisions(cells[k], 60); });
    dots.forEach(function(it){
      var f = it.f, imp = it.imp, dis = it.dis, r = it.r;
      var p = PAYLOADS[f.id] || {};
      var confMeaning = p.confMeaning ? ' &mdash; ' + p.confMeaning : '';
      var descP = p.desc ? '<p>' + p.desc + '</p>' : '';
      var rationale = '<p><strong>Impact (' + (p.impact || '?') + '):</strong> ' + (p.impactWhy || '&mdash;') +
        '<br><strong>Disruption (' + (p.disruption || '?') + '):</strong> ' + (p.disruptionWhy || '&mdash;') + '</p>';
      var evLinks = (p.links || []).map(function(u){ return "<a href=\"" + u + "\">" + u + "</a>"; }).join(' &middot; ');
      var evLine = (p.evidence ? '<p><strong>Evidence:</strong> ' + p.evidence + '</p>' : '') +
                   (evLinks ? '<p><strong>Evidence links:</strong> ' + evLinks + '</p>' : '');
      var rohanLinks = (p.rohan || []).map(function(rq){
        return "<a href=\"" + rq.url + "\">Rohan Paul edition " + rq.date + "</a> &mdash; " + rq.topic + " [reported]";
      }).join('<br>');
      var changeP = p.change ? '<p><strong>What would change the assessment:</strong> ' + p.change.replace(/^What would change the assessment:\s*/i,'') + '</p>' : '';
      var c = document.createElementNS(ns,'circle');
      c.setAttribute('cx', it.x); c.setAttribute('cy', it.y); c.setAttribute('r', r);
      c.setAttribute('class','ig-dot ig-'+f.cc+' ig-focus');
      c.setAttribute('tabindex','0'); c.setAttribute('role','button');
      c.setAttribute('aria-label', 'Finding '+f.id+': '+f.finding+' — impact '+imp+', disruption '+dis+', confidence '+f.conf);
      bind(c, 'Finding '+f.id+' — '+f.finding.split('—')[0].trim(),
           '<p><strong>Timeframe:</strong> '+f.tf+' &middot; <strong>Impact:</strong> '+(p.impact||'')+' &middot; <strong>Disruption:</strong> '+(p.disruption||'')+' &middot; <strong>Confidence:</strong> '+f.conf+confMeaning+'</p>'+
           descP+rationale+evLine+
           (rohanLinks?'<p><strong>Rohan Paul editions (secondary/aggregator; reported until primary-checked):</strong><br>'+rohanLinks+'</p>':'')+
           changeP);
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
         cc=conf_class(f['confidence']),
         finding=f['finding'], evidence=f['evidence'])
    for f in F.values()], separators=(',', ':'))

# ---- source map data (synced with disruptive/README.md Source watchlist, 2026-12-12)
sources_json = json.dumps([
    dict(name='OpenAI', cat='Frontier lab', findings=6, pointers='github.com/openai; openai.com/news/; openai.com/index/browsecomp', status='reported via aggregators; model-lineup claims not primary-verified this pass', url='https://openai.com/news/'),
    dict(name='Anthropic', cat='Frontier lab', findings=5, pointers='anthropic.com/news + /research (221 articles) + /engineering (30 articles); github.com/anthropics', status='PRIMARY vendor source; all 3 surfaces enumerated 2026-12-13; IPO closing (2026-11-20, 1.127B shares @ $83.00) primary-verified; "Fable" family attribution conflicts across aggregators — unverified', url='https://www.anthropic.com/news'),
    dict(name='DeepSeek', cat='Frontier lab', findings=4, pointers='github.com/deepseek-ai; deepseek.com', status='reported; pricing claims secondary; no classic blog (api-docs news 404s)', url='https://www.deepseek.com/'),
    dict(name='Hazy Research (Stanford)', cat='Frontier lab', findings=2, pointers='hazyresearch.stanford.edu/ + /blog/', status='primary source (Plato\'s Key 2026-11-25); first tracked entry in watchlist', url='https://hazyresearch.stanford.edu/blog/2026-11-25-platos-key'),
    dict(name='Epoch AI', cat='Analyst/data', findings=0, pointers='epoch.ai data hub (training-compute trends, cost curves, hardware trends)', status='watching per user directive 2026-12-24; no findings attributed yet', url='https://epoch.ai/'),
    dict(name='Sebastian Raschka', cat='Expert secondary', findings=3, pointers='magazine.sebastianraschka.com ("Ahead of AI"); sebastianraschka.com; github.com/rasbt; X @rasbt (timeline login-walled)', status='expert secondary; 21 specific articles/notes enumerated 2026-12-13; claims `reported` until the underlying paper/vendor primary is checked', url='https://magazine.sebastianraschka.com/'),
    dict(name='Qwen / Alibaba', cat='Vendor', findings=3, pointers='github.com/QwenLM', status='reported; board tops verified via cekura aggregator', url='https://github.com/QwenLM'),
    dict(name='Google / DeepMind', cat='Vendor', findings=2, pointers='github.com/google-deepmind; TPU Ironwood docs', status='IEEE Micro paper arXiv 2606.15870 checked', url='https://github.com/google-deepmind'),
    dict(name='Meta', cat='Vendor', findings=2, pointers='github.com/facebookresearch; meta-llama; MTIA', status='reported; MTIA production detail unchecked', url='https://github.com/facebookresearch'),
    dict(name='Microsoft / xAI / Mistral / others', cat='Vendor', findings=4, pointers='github.com/microsoft; vendor releases', status='reported', url='https://github.com/microsoft'),
    dict(name='AMD', cat='Vendor', findings=2, pointers='github.com/AMD-Ecosystem/moat; rocm.blogs.amd.com', status='MOAT blog fetched 2026-12-12; port counts vendor-reported', url='https://rocm.blogs.amd.com/software-tools-optimization/moat-agent-ports/README.html'),
    dict(name='arXiv / venues', cat='Research venues', findings=8, pointers='arxiv.org cs.AI/cs.CL/cs.LG/cs.AR; ICLR/NeurIPS/ICML proceedings', status='abstracts primary-checked where noted per row', url='https://arxiv.org/'),
    dict(name='Embedding-retrieval limits (topic watch)', cat='Topic watch', findings=1, pointers='arXiv:2508.21038v2 (Weller et al., ICLR\'26)', status='canonical home llm/; theoretical ceiling on single-vector retrieval', url='https://arxiv.org/abs/2508.21038v2'),
    dict(name='SSD-streamed MoE (topic watch)', cat='Topic watch', findings=1, pointers='serving-system repos/papers; vendor announcements', status='reported until primary check; homes llm/ + hwaccel/ + agentic-ecosystem/', url=''),
    dict(name='Odyssey world models', cat='Company news', findings=1, pointers='odyssey.systems; AWS ML blog 2026-12-08', status='reported until primary check', url='https://odyssey.systems/'),
    dict(name='Semiconductor Industry Observation via 36kr EU', cat='Analyst/data', findings=0, pointers='eu.36kr.com (EN edition)', status='noted by user 2027-01-01: HBM4E production race + memory price cycle (TrendForce HBM ~2x in 2027; JPMorgan momentum into 2028); routed to evolution ch.3', url='https://eu.36kr.com/en/p/4136948707239430'),
    dict(name='PyTorch (X)', cat='Company news', findings=0, pointers='x.com/PyTorch', status='noted by user 2027-01-01: TLX kernels replace most of SGLang decode path, -19-62% time/output-token on 8x MI350X (reported); routed to hwaccel master table', url='https://x.com/PyTorch/status/2138320024209142140'),
    dict(name='DigiTimes', cat='Analyst/data', findings=0, pointers='digitimes.com (semiconductor trade press)', status='noted by user 2027-01-01: CXMT stake in plasma light-source developer; Huawei DUV multipatterning patent (paywalled beyond lede); routed to disruptive ch.30 ref18', url='https://www.digitimes.com/news/a20261231PD220/cxmt-huawei-duv-technology-advanced-process.html?chid=10'),
    dict(name='vLLM (X)', cat='Company news', findings=0, pointers='x.com/vllm_project', status='noted by user 2027-01-01: vllm-omni-torchtpu on Cloud TPU v7x (Ironwood), zero model-code changes (reported); routed to hwaccel master table', url='https://x.com/vllm_project/status/2138366965593088481'),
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

# ---- per-finding mouseover payload (host directive 2026-12-13: FIGURE MOUSEOVER
#      ENRICHMENT). Keys are bare ids ("1".."28") to match fnd_json's f['id'].
def _split_score(cell):
    m = re.match(r'\s*(\d+)\s*(?:—|-|–)\s*(.*)', cell or '', re.S)
    if m:
        return m.group(1), m.group(2).strip()
    return (cell or '').strip(), ''

def _first_sentences(text, n):
    parts = [p for p in re.split(r'(?<=[.!?])\s+(?=[A-Z0-9])', (text or '').strip()) if p.strip()]
    return ' '.join(parts[:n]).strip()

def _extract_links(*texts):
    urls = []
    for t in texts:
        if not t:
            continue
        for u in re.findall(r'https?://[^\s<>"\')\]]+', t):
            u = u.rstrip('.,;:')
            if u not in urls:
                urls.append(u)
        for m in re.findall(r'arXiv[:\s]+(\d{4}\.\d{4,5})', t):
            u = f'https://arxiv.org/abs/{m}'
            if u not in urls:
                urls.append(u)
    return urls

PAYLOADS = {}
for fid, f in F.items():
    imp_score, imp_why = _split_score(f['impact'])
    dis_score, dis_why = _split_score(f['disruption'])
    conf_raw = (f['confidence'] or '').split('—')[0].split('(')[0].strip().lower()
    conf_meaning = next((v for k, v in CONF_MEANINGS.items() if conf_raw.startswith(k)), '')
    prose = PROSE.get(fid, ['', '', ''])
    desc = _first_sentences(prose[0] if prose else '', 2)
    change = prose[2] if len(prose) > 2 else ''
    links = _extract_links(f['evidence'], *(prose or []))
    rohan = [dict(date=d, url=f'https://www.rohan-paul.com/p/{slug}', topic=t)
             for (d, slug, t) in ROHAN_EDITIONS.get(fid, [])]
    PAYLOADS[str(int(fid[1:]))] = dict(
        id=f['id'], finding=f['finding'], tf=f['timeframe'],
        impact=imp_score, impactWhy=imp_why, disruption=dis_score, disruptionWhy=dis_why,
        confidence=f['confidence'], confMeaning=conf_meaning, desc=desc, change=change,
        evidence=f['evidence'], links=links, rohan=rohan)
payloads_json = json.dumps(PAYLOADS, separators=(',', ':'))

runtime = (RUNTIME
           .replace('__FINDINGS_JSON__', fnd_json)
           .replace('__SOURCES_JSON__', sources_json)
           .replace('__FLOWS_JSON__', flows_json)
           .replace('__SIGNALS_JSON__', signals_json)
           .replace('__PAYLOADS_JSON__', payloads_json)
           .replace('__TF_ORDER_JSON__', json.dumps(TF_ORDER)))

# ---------------------------------------------------------------- CSS + detail bar + figures
EXTRA_CSS = r'''
<style id="depth-infographic-css">
/* shared detail bar (infographics only; the report's own top #detail-bar is untouched) */
#ig-detail-bar { position: fixed; left: 0; right: 0; bottom: 0; z-index: 60; background: var(--panel, #fff);
  border-top: 2px solid var(--accent, #2563eb); box-shadow: 0 -4px 16px rgba(0,0,0,.18);
  max-height: 38vh; overflow: auto; padding: .6rem .9rem; font-size: .92rem; }
#ig-detail-bar[hidden] { display: none; }
@media(min-width:1240px){#ig-detail-bar{left:320px}}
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
.ig-nodelabel { font-size: 11px; fill: var(--ig-node-label,#1f2328); }
.ig-colhead { font-size: 13px; font-weight: 700; fill: var(--ig-node-label,#1f2328); }
rect.ig-node-theme { fill: var(--ig-node-theme,#ddf4ff); stroke: #0969da; }
rect.ig-node-Benefits { fill: var(--ig-node-benefits,#dafbe1); stroke: #1a7f37; }
rect.ig-node-Loses-pressured { fill: var(--ig-node-loses,#ffebe9); stroke: #cf222e; }
rect.ig-node-New-bottlenecks { fill: var(--ig-node-new,#fff8c5); stroke: #9a6700; }
rect.ig-node-sig { fill: var(--ig-node-sig,#fff1f7); stroke: #bf3989; }
rect.ig-node-find { fill: var(--ig-node-find,#f6f8fa); stroke: #57606a; }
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
.ig-cat-Frontier-lab { background: var(--ig-cat-frontier,#ddf4ff); } .ig-cat-Vendor { background: var(--ig-cat-vendor,#fff8c5); }
.ig-cat-Research-venues { background: var(--ig-cat-venues,#dafbe1); } .ig-cat-Aggregator-feed { background: var(--ig-cat-aggregator,#ffebe9); }
.ig-cat-Topic-watch { background: var(--ig-cat-topic,#f6f8fa); } .ig-cat-Company-news { background: var(--ig-cat-company,#fbefff); }
/* finding prose blocks */
.finding-prose { border-left: 3px solid var(--accent, #2563eb); padding: .2rem 0 .2rem .8rem; margin: .9rem 0; }
.finding-prose h4 { margin: .2rem 0 .3rem; font-size: .98rem; }
.finding-prose p { margin: .3rem 0; font-size: .93rem; }
.finding-prose .fp-meta { font-size: .8rem; color: var(--muted, #57606a); }
/* wide-table treatment (host directive 2026-12-13, supersedes 2026-12-12):
   the generator injects per-column <colgroup> min-widths so no column is
   squeezed into char-per-line wrapping; wide tables additionally get .scrollmax
   (HORIZONTAL-ONLY scroll: overflow-x:auto, no max-height, no overflow-y —
   tables never scroll vertically inside the wrapper) and .freeze-first
   (column 1 pinned sticky-left with solid backgrounds). Header rows freeze on
   page scroll via thead th sticky (solid bg + z-index below). Note per CSS
   overflow spec: overflow-x:auto computes overflow-y to auto, making the
   wrapper a scroll container; the sticky thead is therefore tied to the
   wrapper's scrollport (horizontal scroll keeps headers visible while
   reading across; page-scroll freezing is bounded by the wrapper box). */
.tablewrap{overflow-x:auto;max-width:100%}
.tablewrap.scrollmax{overflow-x:auto}
.tablewrap thead th{position:sticky;top:0;background:var(--panel2,#f6f8fa);z-index:2}
.tablewrap.scrollmax thead th{background:var(--panel2,#f6f8fa)}
.tablewrap.freeze-first tbody td:first-child{position:sticky;left:0;background:var(--panel,#fff);z-index:1}
.tablewrap.freeze-first tbody tr:nth-child(even) td:first-child{background:color-mix(in srgb,var(--panel2,#f6f8fa) 45%,var(--panel,#fff))}
.tablewrap.freeze-first tbody tr:hover td:first-child{background:color-mix(in srgb,var(--panel2,#f6f8fa) 70%,var(--panel,#fff))}
.tablewrap.freeze-first thead th:first-child{position:sticky;top:0;left:0;z-index:3}
.tablewrap.freeze-first thead th{box-shadow:0 1px 0 var(--line,#d0d7de)}
.tablewrap.freeze-first tbody td:first-child{box-shadow:inset -1px 0 0 var(--line,#d0d7de)}
/* deep-dive wave (2026-12-18): sources/*.md chapters */
table.deepdive-table{border-collapse:collapse;width:100%;font-size:.92rem}
table.deepdive-table th,table.deepdive-table td{border:1px solid var(--line,#d0d7de);padding:.35em .55em;text-align:left;vertical-align:top}
table.deepdive-table thead th{background:var(--panel2,#f6f8fa);position:sticky;top:0;z-index:2}
table.deepdive-table tbody tr:nth-child(even){background:color-mix(in srgb,var(--panel2,#f6f8fa) 40%,transparent)}
section[id^="deepdive-"] h2{border-top:3px solid var(--accent,#2563eb);padding-top:.6em}
section[id^="deepdive-"] h3{margin-top:1.2em}
section[id^="deepdive-"] .tablewrap{margin:10px 0}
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
                     '(green verified, blue reported, amber mixed, red guess, grey unknown). Bubble positions '
                     'within each (timeframe &times; impact) cell are deterministically de-overlapped (seeded by '
                     'finding id, stable across regenerations); the jitter is layout-only — the x-band (timeframe) '
                     'and y-row (impact) encodings are unchanged. Hover, click or '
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

# 1b. executive-summary Table 1 breakout (host directive 2026-12-13):
#     one row per high-impact finding (Likely impact 4-5), ordered by
#     timeframe then impact; compact timeframe-counts line stays visible
#     above the table. Description reuses findings_prose (no invented facts).
def _sentences(text, n):
    parts = [p for p in re.split(r'(?<=[.!?])\s+(?=[A-Z0-9])', text.strip()) if p.strip()]
    return ' '.join(parts[:n]).strip()

def _score(s):
    mm = re.match(r'\s*(\d+)', s or '')
    return int(mm.group(1)) if mm else None

tf_counts = {tf: 0 for tf in TF_ORDER}
for _f in F.values():
    tf_counts[_f['timeframe']] = tf_counts.get(_f['timeframe'], 0) + 1
_counts_line = ' · '.join(f'{tf} {tf_counts[tf]}' for tf in TF_ORDER)
hi = [(TF_ORDER.index(f['timeframe']), -(_score(f['impact']) or 0), fid)
      for fid, f in F.items() if (_score(f['impact']) or 0) >= 4]
hi.sort()
assert hi, "no high-impact findings found for Table 1 breakout"
_t1_rows = []
for _i, _fid in ((a, c) for a, b, c in hi):
    f = F[_fid]
    _title = f['finding'].split('—')[0].strip()
    _why = _sentences(PROSE[_fid][1].replace('Why it matters: ', '', 1), 1)
    _desc = _sentences(PROSE[_fid][0], 2) + ' ' + _why
    _t1_rows.append(
        f'<tr><td><a href="#{_fid}">{_fid} — {esc(_title)}</a></td>'
        f'<td>{esc(f["timeframe"])}</td><td>{_score(f["impact"])}</td>'
        f'<td>{_score(f["disruption"])}</td><td>{esc(f["confidence"])}</td>'
        f'<td>{_desc}</td></tr>')
_t1 = (f'<p>Findings by timeframe (counts): {_counts_line}. High-impact rows below are '
       f'defined as Likely impact 4–5 ({len(hi)} of {len(F)} findings), ordered by timeframe then impact.</p>\n'
       '<p class="figure-label">Executive summary / Table 1 — high-impact findings (Likely impact 4–5) by timeframe</p>\n'
       '<div class="tablewrap"><table class="sortable"><colgroup>'
       '<col style="min-width:320px"><col style="min-width:150px"><col style="min-width:56px">'
       '<col style="min-width:70px"><col style="min-width:90px"><col style="min-width:460px">'
       '</colgroup>\n<thead><tr><th>Finding</th><th>Timeframe</th><th>Impact</th>'
       '<th>Disruption</th><th>Confidence</th><th>Description</th></tr></thead>\n<tbody>\n'
       + '\n'.join(_t1_rows) + '\n</tbody>\n</table></div>\n')
_t1m = re.search(r'<p class="figure-label">Executive summary / Table 1[^<]*</p>\s*<div class="tablewrap"><table class="sortable">.*?</table></div>', h, re.S)
assert _t1m, "exec Table 1 block not found"
h = h[:_t1m.start()] + _t1 + h[_t1m.end():]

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
<tr><td>Sebastian Raschka <em>(expert secondary; added 2026-12-13)</em></td><td>magazine.sebastianraschka.com ("Ahead of AI"); sebastianraschka.com; github.com/rasbt; X @rasbt (timeline login-walled)</td><td>expert secondary — reported until primary-checked</td><td>21 specific articles/notes enumerated (disruptive/PROGRESS.md); architecture-tour signal (Gemma 4 KV sharing, DeepSeek V4 mHC/CSA-HCA, RoPE lineage) used with underlying papers cited as primaries</td></tr>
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
<tr><td>Cheng, Liu, Yau &amp; Re — Plato's Key (Stanford Hazy Research, 2026-11-25); https://hazyresearch.stanford.edu/blog/2026-11-25-platos-key</td><td>f25 context; representation alignment</td><td>primary source (blog); Medium popularization (ai.plainenglish.io, 2026-12-04) [secondary] verified against primary</td></tr>
 <tr><td>Munyikwa, Lund, Euyang, Peppin &amp; Fadaee — The Agentic Task Ecosystem: A Supply-Side Record of Agentic Automation (arXiv:2612.17438v1 [cs.CY; cs.AI; econ.GN]; submitted 2026-09-24; 32pp, 6 figs); https://arxiv.org/abs/2612.17438</td><td>agentic AI supply side; MCP tool ecosystem; occupational task exposure</td><td>abstract + structure primary-checked 2026-12-14; dataset paper (694,411 tools from 123,069 public MCP server listings; O*NET task mapping)</td></tr>'''
rm = re.search(r'(<section id="references">[\s\S]*?<tbody>)([\s\S]*?)(</tbody>)', h)
assert rm, "references tbody not found"
h = h[:rm.end(2)] + '\n' + new_ref_rows + h[rm.end(2):]

# 6b. table column sizing (isagent convention, host directive 2026-12-12;
#     scroll rule superseded 2026-12-13): every sortable table gets a
#     <colgroup> whose per-column min-width is derived from its own header +
#     cell content, so no column is squeezed into char-per-line wrapping at
#     narrow viewports; wide tables (>= WIDE_COLS columns or min-width sum >
#     WIDE_SUM) additionally get the .scrollmax .freeze-first wrapper
#     (HORIZONTAL-ONLY scroll: overflow-x:auto, no max-height/overflow-y;
#     sticky thead solid bg + z-index; frozen first column).
import html as _htmlmod

COL_CW = 7.8            # px per character at the .85rem (13.6px) table font
COL_PAD = 20            # cell padding + border slack
COL_FLOOR = 56          # narrowest any column is allowed to be
COL_CAP = 340           # widest a single column may demand from min-widths
CELL_TARGET_LINES = 4   # volume sizing: longest cell wraps to ~this many lines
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
    # strip any pre-existing colgroup so repeated passes are idempotent
    inner = re.sub(r'^\s*<colgroup>.*?</colgroup>', '', inner, count=1, flags=re.S)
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

# ---------------------------------------------------------------- venue trends (five-year watch) + per-topic bibliographies
# (host directive 2026-12-13). Data lives in helpers/venue_trends.py; generator-driven so
# the dated copy never diverges from index.html.
ACCESSED = "2026-12-13"

def _esc(s):
    return (str(s).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;"))

def _venue_paper_table(v):
    cols = [("<col style=\"min-width:280px\">"), ("<col style=\"min-width:210px\">"),
            ("<col style=\"min-width:110px\">"), ("<col style=\"min-width:150px\">"),
            ("<col style=\"min-width:330px\">"), ("<col style=\"min-width:150px\">"),
            ("<col style=\"min-width:120px\">"), ("<col style=\"min-width:260px\">")]
    rows = []
    for p in v["papers"]:
        links = " &middot; ".join(f'<a href="{u}">{_esc(lbl)}</a>' for lbl, u in p["links"])
        fund = p.get("note", "")
        rows.append(
            "<tr><td>{t}</td><td>{a}</td><td>{vy}</td><td>{c}</td><td>{l}</td>"
            "<td>{r}</td><td>{hf}</td><td>{n}</td></tr>".format(
                t=_esc(p["title"]), a=_esc(p["authors"]), vy=_esc(p["vy"]),
                c=_esc(p["crit"]), l=links, r=_esc(p["repo"]), hf=_esc(p["hf"]),
                n=_esc(fund)))
    return (
        '<h3>{name} ({years}) — {tier}</h3>\n'
        '<p class="figure-label">Selection criterion: {crit}</p>\n'
        '<p>{syn}</p>\n'
        '<div class="tablewrap"><table class="sortable"><colgroup>'
        + "".join(cols) +
        '</colgroup><thead><tr><th>Paper</th><th>Authors</th><th>Venue+year</th>'
        '<th>Selection criterion</th><th>Proceedings / PDF links</th><th>GitHub / repo</th>'
        '<th>Hugging Face</th><th>Notes / funding</th></tr></thead><tbody>'
        + "".join(rows) + "</tbody></table></div>\n"
    ).format(name=v["name"], years=", ".join(v["years"]), tier=v["tier"],
             crit=_esc(v["criterion"]), syn=_esc(v["synthesis"]))

def _funding_table():
    cols = [("<col style=\"min-width:250px\">"), ("<col style=\"min-width:80px\">"),
            ("<col style=\"min-width:280px\">"), ("<col style=\"min-width:200px\">"),
            ("<col style=\"min-width:280px\">"), ("<col style=\"min-width:90px\">")]
    rows = []
    for f in FUNDING:
        rows.append("<tr><td>{c}</td><td>{f}</td><td>{r}</td><td>{rd}</td>"
                    "<td>{fo}</td><td>{tag}</td></tr>".format(
                        c=_esc(f["company"]), f=_esc(f["founded"]),
                        r=_esc(f["raised"]), rd=_esc(f["rounds"]),
                        fo=_esc(f["founders"]), tag=_esc(f["tag"])))
    return (
        '<h3>Funding &amp; founder tracking (all amounts tag <code>reported</code> until primary filing checked)</h3>\n'
        '<p>Public information only. Undisclosed amounts are recorded as undisclosed; no amounts are '
        'estimated or summed across sources. <code>reported</code> = secondary reporting (venue programs, news, '
        'company announcements as surfaced by search), not yet checked against a primary filing/announcement.</p>\n'
        '<div class="tablewrap"><table class="sortable"><colgroup>' + "".join(cols) +
        '</colgroup><thead><tr><th>Company / origin</th><th>Founded</th>'
        '<th>Total raised (USD, as-of 2026-12-13)</th><th>Rounds</th>'
        '<th>Founders (university/lab origin)</th><th>Status</th></tr></thead><tbody>'
        + "".join(rows) + "</tbody></table></div>\n"
    )

def _topic_bib_table(key, label, desc):
    entries = TOPIC_BIBLIOGRAPHY[key]
    n = len(entries)
    shortfall = "" if n >= 10 else (
        '<p class="gap-note">HONEST SHORTFALL: {n} distinct sources (&lt;10). Search trail in '
        'disruptive/PROGRESS.md.</p>'.format(n=n))
    rows = []
    for lbl, url, supports in entries:
        rows.append("<tr><td>{l}</td><td><a href=\"{u}\">{u}</a></td><td>{s}</td>"
                    "<td>{a}</td></tr>".format(l=_esc(lbl), u=url, s=_esc(supports),
                                               a=ACCESSED))
    return (
        '<h3>{label} — {n} sources</h3>\n<p>{desc}</p>{sf}\n'
        '<div class="tablewrap"><table class="sortable"><colgroup>'
        '<col style="min-width:280px"><col style="min-width:330px">'
        '<col style="min-width:330px"><col style="min-width:100px"></colgroup>'
        '<thead><tr><th>Source</th><th>Link</th><th>What it supports</th><th>Accessed</th></tr></thead>'
        '<tbody>' + "".join(rows) + "</tbody></table></div>\n"
    ).format(label=_esc(label), n=n, desc=_esc(desc), sf=shortfall)

venue_intro = (
    "<p>Five-year venue-trend watch over the last editions available at the 2026-12-13 snapshot. "
    "<strong>Tiers:</strong> DEEP-TRACK (NeurIPS, ICML, ICLR, CVPR, ACL, EMNLP, Hot Chips) target &ge;5 top "
    "papers per venue-year; TREND-SCAN (ECCV, ICCV, NAACL, COLM, MLSys, 3DV, SIGGRAPH / SIGGRAPH Asia) target "
    "&ge;3. <strong>Selection criterion per venue-year:</strong> official best-paper/outstanding awards from the "
    "venue's own announcement; where awards are sparse the shortfall and search trail are recorded in "
    "disruptive/PROGRESS.md rather than padded. Hot Chips has no formal paper award (criterion = landmark "
    "architecture disclosures. Award pages for ACL 2026, EMNLP 2024, 3DV 2026 and SIGGRAPH Asia 2025 were "
    "fetched at the snapshot and their shortfalls closed; where an awards page is missing or sparse "
    "(e.g. NAACL 2024, 3DV 2024, COLM 2024, MLSys 2024, SIGGRAPH Asia 2024) the per-venue criterion "
    "string below records the honest shortfall and search trail. Every tracked paper also counts toward the "
    "per-topic &ge;10-source bibliographies below (venue-trends topic).</p>"
)
venue_html = (
    '<section id="venue-trends">\n<h2>Venue trends (five-year watch)</h2>\n' + venue_intro +
    "<h3>Deep-track venues</h3>\n" +
    "".join(_venue_paper_table(v) for v in DEEP_VENUES) +
    "<h3>Trend-scan venues</h3>\n" +
    "".join(_venue_paper_table(v) for v in TREND_VENUES) +
    _funding_table() +
    '<div class="takeaways"><strong>Takeaways — Venue trends (five-year watch)</strong><ul><li>Venue share shifts track where the field\'s verification problem is moving, not just publication volume.</li><li>Award and highlight patterns are leading indicators; treat them as signals to verify, not conclusions.</li></ul></div>\n'
    "</section>\n"
)

topic_intro = (
    "<p>Per-topic bibliographies for the report's topic clusters, defined by grouping the 28 findings by "
    "theme. Target &ge;10 distinct linked sources per topic (primary preferred: papers with links, repos, "
    "venue proceedings, lab/vendor primaries); reputable secondary used only to fill gaps; the Rohan-Paul "
    "aggregator feed counts once per topic per directive. Each entry records what it supports and the access "
    "date. Shortfalls are recorded honestly rather than padded with trivia.</p>"
)
topic_html = (
    '<section id="topic-bibliographies">\n<h2>Per-topic bibliographies</h2>\n' + topic_intro +
    "".join(_topic_bib_table(k, lbl, desc) for k, lbl, desc in TOPIC_CLUSTERS) +
    '<div class="takeaways"><strong>Takeaways — Per-topic bibliographies</strong><ul><li>Bibliographies are curated starting points; primary sources still decide load-bearing claims.</li><li>Missing or thin topic lists mark open gaps rather than settled areas.</li><li>Shortfalls are recorded honestly rather than padded with trivia.</li></ul></div>\n'
    "</section>\n"
)

# ---------------------------------------------------------------- deep-dive wave (2026-12-18 directive)
# disruptive/sources/NN-slug.md -> one top-level <section> per topic, spliced before the
# references section. deepdive_md.py converts the md subset (headings, lists, pipe tables,
# inline code/links/bold/italic, blockquotes); a heading starting with "Takeaways" becomes
# the report's .takeaways box; the `## References` pipe table is counted (reference-count
# census printed below and recorded in PROGRESS.md). Anchor ids are deterministic
# (dd-NN-slug-N). No raw HTML is accepted from sources (escaped by the converter).
import glob as _glob
from deepdive_md import convert_topic as _convert_topic

_dd_files = sorted(_glob.glob(os.path.join(BASE, "sources", "[0-9][0-9]-*.md")))
_dd_sections, _dd_census = [], []
for _p in _dd_files:
    _base = os.path.basename(_p)[:-3]                      # NN-slug
    _nn, _slug = _base.split("-", 1)
    _body, _title, _refs = _convert_topic(open(_p, encoding="utf-8").read(), _nn, _slug)
    _dd_sections.append('<section id="deepdive-%s-%s">\n<h2>%s</h2>\n%s\n</section>\n'
                        % (_nn, _slug, _esc(_title), _body))
    _dd_census.append((_base, _refs))

_dd_intro_html = ""
if _dd_sections:
    _dd_rows = "".join(
        "<tr><td><a href=\"#deepdive-%s-%s\">%s</a></td><td>%d</td><td>%s</td></tr>"
        % (_b.split("-", 1)[0], _b.split("-", 1)[1], _esc(_b), _n,
           ("PASS (>=10)" if _n >= 10 else "SHORTFALL recorded in %s/PROGRESS.md" % _esc(_b)))
        for _b, _n in _dd_census)
    _dd_intro_html = (
        '<section id="deep-dive-topics">\n<h2>Deep-dive topics</h2>\n'
        '<p>Deep-dive chapters added by the 2026-12-18 directive wave. The full chapter list '
        '(and per-chapter reference counts) is the census table below, generated from '
        '<code>sources/NN-slug.md</code>, not hand-maintained. Each chapter is authored in '
        '<code>helpers/deepdive_md.py</code>; the reference-count census below is printed by '
        'the generator and recorded in PROGRESS.md. Every reference was link-checked at the '
        'access date recorded in each chapter.</p>\n'
        '<div class="tablewrap"><table class="sortable"><colgroup>'
        '<col style="min-width:260px"><col style="min-width:110px"><col style="min-width:220px">'
        '</colgroup><thead><tr><th>Chapter</th><th>Reference rows</th><th>Census (&ge;10 bar)</th>'
        '</tr></thead><tbody>' + _dd_rows + '</tbody></table></div>\n'
        '<div class="takeaways"><strong>Takeaways — Deep-dive topics</strong><ul>'
        '<li>Each chapter is a sourced deep dive: definition, mechanics, 2024-2026 state of the art, players, numbers, gaps.</li>'
        '<li>Reference rows are counted by the generator, not by eye; shortfalls (if any) are recorded, not padded.</li>'
        '<li>Cross-links point at sibling subprojects for canonical depth rather than duplicating them here.</li>'
        '</ul></div>\n'
        '</section>\n')
    print("deep-dive census: " + ", ".join("%s=%d" % c for c in _dd_census))
    _short = [c for c in _dd_census if c[1] < 10]
    if _short:
        print("WARNING: reference-count shortfalls: %r" % (_short,))

# splice the new sections in before the references section
_ref = h.index('<section id="references">')
h = h[:_ref] + venue_html + topic_html + _dd_intro_html + "".join(_dd_sections) + h[_ref:]

# re-run the column-sizing pass over the new sortable tables (count grows accordingly)
h, n_sized2 = re.subn(r'<div class="tablewrap">(<table class="sortable"[^>]*>)(.*?)(</table>\s*</div>)',
                      _size_table, h, flags=re.S)

# ---------------------------------------------------------------- top-of-report summary infographic
# (host directive: an interactive infographic at the very top summarizing the top
#  disruptive trends). Ranked top-N findings by (impact, disruption), server-rendered
#  as clickable bars; timeframe chips filter; a bar opens the shared #ig-detail-bar.
TOP_N = 10

def _score_i(s):
    mm = re.match(r'\s*(\d+)', s or '')
    return int(mm.group(1)) if mm else 0

_rank = sorted(F.items(), key=lambda kv: (-_score_i(kv[1]['impact']),
                                          -_score_i(kv[1]['disruption']), kv[0]))
_top = _rank[:TOP_N]
_tt_rows = []
for _i, (_fid, _f) in enumerate(_top, 1):
    _tt_rows.append(dict(id=_fid,
                         title=_f['finding'].split('—')[0].strip(),
                         tf=_f['timeframe'],
                         impact=_score_i(_f['impact']),
                         disruption=_score_i(_f['disruption']),
                         conf=_f['confidence']))
top_json = json.dumps(_tt_rows, separators=(',', ':'))
tt_pay_json = json.dumps({r['id']: PAYLOADS[str(int(r['id'][1:]))]
                          for r in _tt_rows}, separators=(',', ':'))

_tf_present = [t for t in TF_ORDER if any(r['tf'] == t for r in _tt_rows)]
_tt_chips = '<span>Timeframe:</span>' + ''.join(
    f'<button type="button" class="tt-chip" data-tf="{esc(t)}">{esc(t)}</button>'
    for t in _tf_present)

_tt_bar_rows = []
for _r in _tt_rows:
    _tt_bar_rows.append(
        f'<button type="button" class="tt-row" data-tf="{esc(_r["tf"])}" data-id="{esc(_r["id"])}">'
        f'<span class="tt-rank">{esc(_r["id"])}</span>'
        f'<span class="tt-title">{esc(_r["title"])}</span>'
        f'<span class="tt-tf">{esc(_r["tf"])}</span>'
        f'<span class="tt-bar"><span class="tt-imp" style="width:{_r["impact"] * 20}%"></span></span>'
        f'<span class="tt-score">I{_r["impact"]} &middot; D{_r["disruption"]}</span>'
        f'<span class="tt-conf">{esc(_r["conf"])}</span>'
        f'</button>')

top_trends_section = (
    '<section id="top-trends">\n<h2>Top disruptive trends</h2>\n'
    '<p>Ranked summary of the highest-impact findings in this horizon scan (top '
    f'{len(_tt_rows)} of {len(F)} by likely impact, then industry disruption). Click a '
    'trend for the shared detail bar; filter by timeframe. Scores are the findings-table '
    'scores (impact 1&ndash;5, disruption 1&ndash;5), not new judgements.</p>\n'
    f'<div class="ig-filters" role="group" aria-label="Timeframe filter" id="tt-chips">{_tt_chips}</div>\n'
    '<div id="tt-list">' + ''.join(_tt_bar_rows) + '</div>\n'
    '<p id="tt-count" class="ig-count" aria-live="polite"></p>\n'
    '</section>\n')

_es = h.index('<section id="executive-summary">')
h = h[:_es] + top_trends_section + h[_es:]

TOP_CSS = r'''<style id="top-trends-css">
#top-trends .tt-row{display:flex;align-items:center;flex-wrap:wrap;gap:.55rem;width:100%;text-align:left;
  border:1px solid var(--line,#d0d7de);background:var(--panel,#fff);border-radius:8px;
  padding:.4rem .6rem;margin:.3rem 0;cursor:pointer;font:inherit;color:var(--ink,#1f2328)}
#top-trends .tt-row:hover,#top-trends .tt-row.hl{border-color:var(--accent,#2563eb)}
#top-trends .tt-rank{font-weight:700;min-width:2.2em;color:var(--muted,#57606a);font-size:.8rem}
#top-trends .tt-title{flex:1 1 200px;min-width:0;font-weight:600;font-size:.92rem}
#top-trends .tt-tf{font-size:.74rem;color:var(--muted,#57606a);white-space:nowrap}
#top-trends .tt-bar{flex:0 0 110px;height:8px;background:var(--line,#d0d7de);border-radius:999px;overflow:hidden}
#top-trends .tt-imp{display:block;height:100%;background:var(--accent,#2563eb);border-radius:999px}
#top-trends .tt-score{font-size:.78rem;font-weight:700;white-space:nowrap}
#top-trends .tt-conf{font-size:.72rem;color:var(--muted,#57606a);white-space:nowrap}
@media(max-width:640px){#top-trends .tt-bar{flex-basis:56px}#top-trends .tt-conf{display:none}}
</style>'''

TOP_JS = r'''<script id="top-trends-js">
(function(){
  var TT = __TT_JSON__;
  var PAY = __TTPAY_JSON__;
  var bar = document.getElementById('ig-detail-bar');
  function show(id){
    var p = PAY[id]; if(!p || !bar) return;
    var t = document.getElementById('ig-detail-bar-title');
    var b = document.getElementById('ig-detail-bar-body');
    if(t) t.textContent = p.id + ' — ' + p.finding;
    if(b) b.innerHTML = '<p><strong>Timeframe:</strong> ' + (p.tf||'') +
      ' &middot; <strong>Impact:</strong> ' + (p.impact||'') +
      ' &middot; <strong>Disruption:</strong> ' + (p.disruption||'') +
      ' &middot; <strong>Confidence:</strong> ' + (p.confidence||'') + '</p>' +
      (p.desc ? '<p>' + p.desc + '</p>' : '');
    bar.hidden = false;
  }
  var rows = Array.prototype.slice.call(document.querySelectorAll('#top-trends .tt-row'));
  rows.forEach(function(row){
    row.addEventListener('click', function(){ show(row.getAttribute('data-id')); });
  });
  var chips = Array.prototype.slice.call(document.querySelectorAll('#tt-chips .tt-chip'));
  function applyFilter(){
    var active = {};
    chips.forEach(function(c){ if(!c.classList.contains('off')) active[c.getAttribute('data-tf')] = true; });
    var shown = 0;
    rows.forEach(function(r){
      var ok = active[r.getAttribute('data-tf')] === true;
      r.style.display = ok ? '' : 'none'; if(ok) shown++;
    });
    var cnt = document.getElementById('tt-count');
    if(cnt) cnt.textContent = shown + ' of ' + TT.length + ' top trends shown.';
  }
  chips.forEach(function(c){ c.addEventListener('click', function(){ c.classList.toggle('off'); applyFilter(); }); });
  applyFilter();
})();
</script>'''

TOP_JS = TOP_JS.replace('__TT_JSON__', top_json).replace('__TTPAY_JSON__', tt_pay_json)

# 7. CSS + detail bar + runtime before </body>
h = h.replace('</head>', EXTRA_CSS + TOP_CSS + '</head>', 1)
h = h.replace('</body>', DETAIL_BAR + runtime + TOP_JS + '</body>', 1)

# main page back-link to the repository root index (visible, depth-correct from disruptive/)
h = h.replace('<header class="book">', '<header class="book"><p class="backlink" style="margin-top:24px"><a href="../index.html">← Repository index</a></p>', 1)

# 8. Reader theme/layout switcher (shared reader_controls). The template ships a
# var palette + OS-dark media query (committed behaviour, preserved); light dict
# = its committed :root verbatim, dark dict = DARK_BOOK reference set + chip vars.
# Sidebar-native page: default layout = sidebar (committed); tabs mode collapses
# nav#outline into a horizontal top bar (layout_sidebar_to_tabs).
h = rc.inject(h, "hwstatic", rc.DISRUPTIVE_LIGHT, rc.DISRUPTIVE_DARK,
              default_layout="sidebar",
              layout_css=rc.layout_sidebar_to_tabs(),
              controls_anchor='<header class="book">')
h = linkify(h)  # bare URLs in text nodes -> anchors (user report 2026-12-22)
open(OUT_INDEX, 'w').write(h)

# dated copy = index + back-link paragraph (established convention)
dated = h.replace('<header class="book">', '<header class="book"><p class="backlink" style="margin-top:24px"><a href="index.html">← Back to main report</a></p>', 1)
open(OUT_DATED, 'w').write(dated)

print(f"wrote {OUT_INDEX}: {len(h)} bytes; dated copy {len(dated)} bytes (+{len(dated)-len(h)} back-link)")
