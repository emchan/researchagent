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
:root{--bg:#f6f8fc;--panel:#ffffff;--panel2:#eef2fa;--ink:#17203a;--muted:#4a5a7a;--accent:#0b63d6;--accent2:#0e7a41;--warn:#8a6d00;--bad:#b3261e;--line:#d6deef;}
@media (prefers-color-scheme: dark){:root:not([data-theme="light"]){--bg:#10152a;--panel:#242e4c;--panel2:#1e2740;--ink:#e8edf7;--muted:#9fb0c8;--accent:#5aa0ff;--accent2:#7ee0a3;--warn:#ffcf6b;--bad:#ff7d7d;--line:#313d63;}}
:root[data-theme="dark"]{--bg:#10152a;--panel:#242e4c;--panel2:#1e2740;--ink:#e8edf7;--muted:#9fb0c8;--accent:#5aa0ff;--accent2:#7ee0a3;--warn:#ffcf6b;--bad:#ff7d7d;--line:#313d63;}
*{box-sizing:border-box}html{scroll-behavior:smooth}
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,Helvetica,Arial,sans-serif;background:var(--bg);color:var(--ink);line-height:1.55;font-size:16px;overflow-wrap:anywhere}
a{color:var(--accent);overflow-wrap:anywhere}
header.book{padding:28px 20px 6px;max-width:1180px;margin:0 auto}
header.book h1{font-size:1.85rem;margin:0 0 .3em}
header.book .meta{color:var(--muted);font-size:.9rem}
main{max-width:1180px;margin:0 auto;padding:8px 20px 160px}
section{background:var(--panel);border:1px solid var(--line);border-radius:12px;padding:18px 22px;margin:22px 0;scroll-margin-top:64px}
section>h2{margin-top:0;font-size:1.35rem;border-bottom:2px solid var(--line);padding-bottom:.35em}
h3{font-size:1.08rem;margin:1.15em 0 .4em} p{margin:.6em 0}
table{border-collapse:collapse;width:100%;margin:.8em 0;font-size:.9rem}
th,td{border:1px solid var(--line);padding:.4em .55em;text-align:left;vertical-align:top}
th{background:var(--panel2)}
pre{background:var(--panel2);border:1px solid var(--line);border-radius:8px;padding:.8em 1em;overflow-x:auto;font-size:.85rem;line-height:1.45}
code{font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;overflow-wrap:anywhere}
pre code{overflow-wrap:normal}
#outline-toggle{position:fixed;top:10px;left:10px;z-index:1200;background:var(--accent);color:#fff;border:0;border-radius:8px;padding:.5em .8em;font-weight:700;cursor:pointer}
nav#outline{position:fixed;top:0;left:0;bottom:0;width:290px;background:var(--panel);border-right:1px solid var(--line);padding:56px 10px 90px;overflow-y:auto;transform:translateX(-100%);transition:transform .2s;z-index:1100}
nav#outline.open{transform:translateX(0)}
nav#outline a{display:block;color:var(--ink);text-decoration:none;padding:.26em .5em;border-radius:6px;font-size:.85rem}
nav#outline a:hover,nav#outline a:focus{background:var(--panel2);color:var(--accent)}
@media(min-width:1200px){nav#outline{transform:translateX(0)}main,header.book{margin-left:310px;max-width:1180px}}
#search-bar{position:fixed;top:8px;right:12px;z-index:1300;width:min(320px,42vw)}
#sectionq{width:100%;background:var(--panel);color:var(--ink);border:1px solid var(--line);border-radius:8px;padding:.45em .7em;font-size:.9rem}
#sectionhits{margin-top:4px;max-height:60vh;overflow-y:auto;background:var(--panel);border:1px solid var(--line);border-radius:8px;display:none}
#sectionhits.open{display:block}
#sectionhits a{display:block;color:var(--ink);text-decoration:none;padding:.4em .7em;font-size:.85rem;border-bottom:1px solid var(--line)}
#sectionhits .nohit{padding:.5em .7em;color:var(--muted);font-size:.85rem}
#ai-notice{pointer-events:none;position:fixed;right:12px;bottom:16px;z-index:1250;background:var(--warn);color:#20180a;font-weight:700;font-size:.76rem;border-radius:10px;padding:.5em .8em;max-width:230px;box-shadow:0 4px 14px rgba(0,0,0,.35)}
.skip{position:absolute;left:-9999px}.skip:focus{left:8px;top:8px;z-index:2000;background:var(--accent);color:#fff;padding:.5em}
footer{max-width:1180px;margin:0 auto 140px;padding:0 20px;color:var(--muted);font-size:.85rem}
.tablewrap{overflow-x:auto;max-width:100%;margin:10px 0}.tablewrap>table{margin:0}
.tok-kw{color:#7c3aed;font-weight:600}.tok-str{color:#0e7a41}.tok-num{color:#b45309}.tok-fn{color:#0b63d6}.tok-com{color:#6b7280;font-style:italic}.tok-bi{color:#6b7280}
html[data-theme="dark"] .tok-kw{color:#c4b5fd}html[data-theme="dark"] .tok-str{color:#7ee0a3}html[data-theme="dark"] .tok-num{color:#f0c36b}html[data-theme="dark"] .tok-fn{color:#7ab5ff}html[data-theme="dark"] .tok-com{color:#9fb0cc}
@media (prefers-color-scheme:dark){html[data-theme="auto"] .tok-kw{color:#c4b5fd}html[data-theme="auto"] .tok-str{color:#7ee0a3}html[data-theme="auto"] .tok-num{color:#f0c36b}html[data-theme="auto"] .tok-fn{color:#7ab5ff}html[data-theme="auto"] .tok-com{color:#9fb0cc}}
@media(min-width:1240px){footer{margin-left:310px}}
/* article attribution block (extra_body): sits after </main> at body level —
   give it the content offset at desktop so the fixed sidebar cannot occlude
   it, and order it after the footer in the narrow flex column */
#attribution{border-top:1px solid var(--line);margin-top:28px;padding-top:14px}
@media(min-width:1240px){#attribution{margin-left:310px;max-width:1180px}}
@media(max-width:1239px){body>#attribution{order:5}}
"""
PAGE_JS = r"""
    // ---------- Live document-wide search ----------
    function filterSections() {
      var q = document.getElementById('search-box').value.trim().toLowerCase();
      var sections = document.querySelectorAll('#main-content > section');
      sections.forEach(function (sec) {
        var text = sec.textContent.toLowerCase();
        var hit = q === '' || text.indexOf(q) !== -1;
        sec.style.display = hit ? '' : 'none';
      });
      // Filter outline nav too
      var links = document.querySelectorAll('#outline-nav a');
      links.forEach(function (a) {
        var li = a.parentElement;
        var target = document.querySelector(a.getAttribute('href'));
        var hit = q === '' || (target && target.style.display !== 'none');
        li.style.display = hit ? '' : 'none';
      });
    }

    // ---------- Permalink behavior: jump + hash + focus ----------
    document.querySelectorAll('section h2 .permalink').forEach(function (a) {
      a.addEventListener('click', function (e) {
        e.preventDefault();
        var id = this.getAttribute('href').slice(1);
        var target = document.getElementById(id);
        if (target) {
          target.scrollIntoView({ behavior: 'smooth', block: 'start' });
          if (history.pushState) history.pushState(null, '', '#' + id);
          else location.hash = id;
          target.setAttribute('tabindex', '-1');
          target.focus({ preventScroll: true });
        }
      });
    });
    // Deep link on load
    window.addEventListener('load', function () {
      if (location.hash) {
        var t = document.getElementById(location.hash.slice(1));
        if (t) t.scrollIntoView({ block: 'start' });
      }
    });

    // ---------- Outline nav active state ----------
    var navLinks = document.querySelectorAll('#outline-nav a');
    navLinks.forEach(function (a) {
      a.addEventListener('click', function () {
        navLinks.forEach(function (l) { l.classList.remove('active'); });
        this.classList.add('active');
      });
    });
    if ('IntersectionObserver' in window) {
      var obs = new IntersectionObserver(function (entries) {
        entries.forEach(function (en) {
          if (en.isIntersecting) {
            var id = en.target.id;
            navLinks.forEach(function (l) {
              l.classList.toggle('active', l.getAttribute('href') === '#' + id);
            });
          }
        });
      }, { rootMargin: '-10% 0px -80% 0px' });
      document.querySelectorAll('#main-content > section').forEach(function (s) { obs.observe(s); });
    }

    // ---------- Archetype infographic data + interaction ----------
    var ARCHETYPES = {
      cpu: {
        title: 'CPU — scalar + SIMD + matrix engines',
        body: '<p><strong>Definition:</strong> general-purpose cores with cache hierarchy, memory controllers, NUMA, and AI extensions (Intel AMX tiles/TMUL, Arm SME/SVE2 outer products, AVX/VNNI).</p>' +
          '<p><strong>Representative:</strong> Intel Xeon 6+/Diamond Rapids (up to 256 P-cores/socket, 1.6 TB/s bandwidth target, 1.28 GB cache — <span class="tag tag-reported">reported</span>); Arm Lumex-class SME2 CPUs; AMD EPYC (Venice, in Helios racks).</p>' +
          '<p><strong>Workload:</strong> orchestration, checkpointing, KV/retrieval, MoE inference on matrix engines (HiNa-MoE, arXiv 2610.05123), classical HPC, preprocessing.</p>' +
          '<p><strong>Bottleneck:</strong> memory bandwidth per core; cache coherence traffic across chiplets/XCDs; AMX/SME tile capacity (8 tiles/core) limits GEMM blocking.</p>' +
          '<p><strong>Software:</strong> intrinsics or auto-vectorization; streaming mode (Arm); tile config (Intel); NUMA binding (numactl, first-touch). Cross-vendor convergence trend: CUTEv2 (arXiv 2604.11615) unifies AMX/SME/IBM MMA/RISC-V proposals.</p>' +
          '<p><strong>Deployment:</strong> datacenter + on-prem + edge; CPU+accelerator heterogeneous servers; CPU memory pooling via CXL.</p>'
      },
      gpu: {
        title: 'GPU — SIMT + tensor cores + HBM',
        body: '<p><strong>Definition:</strong> massively parallel SIMT processors with tensor-core MMA units, HBM stacks, large L2/Infinity Cache, NVLink/NVSwitch scale-up.</p>' +
          '<p><strong>Representative:</strong> NVIDIA Vera Rubin NVL144 (144 GPUs, HBM4, 3.6 EF FP4 inference — <span class="tag tag-reported">reported</span>); AMD MI455X/Helios (72/rack, 31 TB HBM4); CDNA5 ISA published Jul 2026 (823 pp, gfx1250 — <span class="tag tag-reported">resolved</span>).</p>' +
          '<p><strong>Workload:</strong> training + inference, FP8/FP4/MX formats, MoE grouped GEMM, attention.</p>' +
          '<p><strong>Bottleneck:</strong> HBM bandwidth vs compute (roofline); KV-cache capacity; scale-up domain size; PCIe/host transfer for CPU offload.</p>' +
          '<p><strong>Software:</strong> CUDA/ROCm/SYCL/Metal ecosystems; warp-level MMA mapping; tile shapes differ per generation (see Table SY.1).</p>' +
          '<p><strong>Deployment:</strong> datacenter racks (NVL72/NVL144/Helios), cloud, on-prem HGX-style.</p>'
      },
      dataflow: {
        title: 'Dataflow — spatial / systolic architectures',
        body: '<p><strong>Definition:</strong> spatial dataflow execution: systolic arrays, weight-/output-/input-stationary variants, reconfigurable pipelines, explicit DMA and scratchpads; compile-time scheduling.</p>' +
          '<p><strong>Representative:</strong> Google TPU MXU (Ironwood: four 256x256 BF16 arrays per TensorCore pair — <span class="tag tag-reported">reported</span>); Groq LPU (SRAM-only, deterministic — acquired by NVIDIA, Groq 3 LPX 256 LPUs/rack — <span class="tag tag-reported">reported</span>); SambaNova SN40L RDU (520 MiB PMU SRAM + 64 GiB HBM + 1.5 TiB DDR); Cerebras wafer-scale; Tenstorrent Tensix.</p>' +
          '<p><strong>Workload:</strong> fixed-shape GEMM/attention pipelines; batch inference; deterministic latency SLAs.</p>' +
          '<p><strong>Bottleneck:</strong> shape/accuracy constraints (compile-time scheduling); scratchpad capacity; inter-chip links when models exceed one device.</p>' +
          '<p><strong>Software:</strong> compiler-driven placement; explicit data movement; no cache coherence — software owns ordering (see §coherence).</p>' +
          '<p><strong>Deployment:</strong> inference-focused clouds, on-prem appliances.</p>'
      },
      inmemory: {
        title: 'In-memory compute (PIM/CIM)',
        body: '<p><strong>Definition:</strong> compute inside memory arrays/banks — analog (currentsense/charge-domain) or digital (bitwise, matrix); SRAM/DRAM/ReRAM/PCM/FeFET cells; PIM and processing-near-memory variants.</p>' +
          '<p><strong>Representative:</strong> d-Matrix Corsair (digital in-memory compute, SRAM+LPDDR5X, full production since June 2026 — <span class="tag tag-reported">reported</span>); BitAcc PIM BitNet decode accelerator (arXiv 2612.09494 — <span class="tag tag-estimate">research</span>); ReRAM CIM research (SK Hynix, AiM — <span class="tag tag-unverified">unverified</span> shipping status).</p>' +
          '<p><strong>Workload:</strong> matvec-dominant decode (batch 1), analog inference research.</p>' +
          '<p><strong>Bottleneck:</strong> noise/accuracy/calibration; write endurance (ReRAM/PCM); sense-amp bandwidth; software model immaturity.</p>' +
          '<p><strong>Software:</strong> numerical accuracy depends on device physics; calibration and error compensation required; not yet a mainstream programming target.</p>' +
          '<p><strong>Deployment:</strong> edge/research; no hyperscaler production deployment verified in fact base.</p>'
      },
      nearmemory: {
        title: 'Near-memory compute',
        body: '<p><strong>Definition:</strong> logic next to memory rather than inside cells: base-die logic in HBM stacks, memory-side acceleration, per-bank/per-die compute, NIC-side offload.</p>' +
          '<p><strong>Representative:</strong> HBM base-die logic (JEDEC/ vendor designs — <span class="tag tag-estimate">estimate</span> for specifics); CXL memory-side controllers (Meta Vistara reuses retired DDR4 — <span class="tag tag-reported">reported</span>); SmartNIC/DPU offload (Pensando in Helios — <span class="tag tag-reported">reported</span>).</p>' +
          '<p><strong>Workload:</strong> bandwidth-bound kernels, KV movement, aggregation/reduction offload.</p>' +
          '<p><strong>Bottleneck:</strong> data movement still dominates when capacity exceeds locality; coherence boundaries between host and memory-side compute.</p>' +
          '<p><strong>Software:</strong> scheduling and locality become explicit; reduces bus energy per bit.</p>' +
          '<p><strong>Deployment:</strong> datacenter; complements HBM/DDR hierarchies.</p>'
      },
      copackaged: {
        title: 'Co-packaged — memory, optics, chiplets',
        body: '<p><strong>Definition:</strong> package-level integration: HBM on interposer, DRAM-under-logic, SRAM beside compute, NIC/optical chiplets, UCIe die-to-die, CoWoS/EMIB/Foveros/NV-HBI/Infinity Fabric.</p>' +
          '<p><strong>Representative:</strong> Blackwell dual-die NV-HBI; Ironwood dual-chiplet; MI300X/MI455X XCD+IOD chiplets; Z-Angle Memory (vertical stacked DRAM, Intel+SAIMEMORY — prototype FY2027, commercialization FY2029 — <span class="tag tag-reported">reported</span>, specs <span class="tag tag-unverified">unverified</span>).</p>' +
          '<p><strong>Workload:</strong> all of the above — packaging is the substrate layer.</p>' +
          '<p><strong>Bottleneck:</strong> thermal density, KGD test/repair, yield, package cost; reticle limit (~858 mm² field) motivates chiplets.</p>' +
          '<p><strong>Software:</strong> NUMA appears <em>inside</em> the package (XCD/AID, NPS/SNC); cross-die latency is visible to kernels.</p>' +
          '<p><strong>Deployment:</strong> datacenter first; edge later.</p>'
      },
      optical: {
        title: 'Optical interconnects',
        body: '<p><strong>Definition:</strong> optical I/O, co-packaged optics (CPO), silicon photonics, optical circuit switching (OCS), WDM; protocol-transparent links between racks/chips.</p>' +
          '<p><strong>Representative:</strong> NVLink6 rack aggregate 260 TB/s (NVL144 — <span class="tag tag-reported">reported</span>; optical/CPO details not publicly documented — <span class="tag tag-unverified">unverified</span>); Marvell/industry CPO announcements; OCS in hyperscaler fabrics.</p>' +
          '<p><strong>Workload:</strong> scale-out collectives, disaggregated memory pools, long-reach RDMA.</p>' +
          '<p><strong>Bottleneck:</strong> laser/modulator reliability, serviceability, FEC/BER budgets; not all optical links imply optical compute.</p>' +
          '<p><strong>Software:</strong> congestion control (PFC/ECN/DCQCN), telemetry; optical layer is usually transparent to kernels.</p>' +
          '<p><strong>Deployment:</strong> datacenter scale-out/scale-up; check vendor claims of "optical compute" carefully.</p>'
      },
      memorypool: {
        title: 'Memory pool — CXL and disaggregation',
        body: '<p><strong>Definition:</strong> CXL.mem/CXL.cache, Type-3 expanders, pooled/disaggregated memory, KV-cache pools; transport layer, not a cell type (underlying DRAM/Flash limits still apply).</p>' +
          '<p><strong>Representative:</strong> Meta Vistara (production CXL tier on retired DDR4, CXL 2.0/1.1 behind PCIe Gen5 x16 wired x8, two 72-bit DDR4 channels ≤3200 MT/s — <span class="tag tag-reported">reported</span>); Alibaba PolarDB on CXL 2.0 switch; Marvell Structera S 20256 (production) / S 30260 (sampling Q3 2026); Montage CXL 3.2 MXC trial production (2026-07-31).</p>' +
          '<p><strong>Workload:</strong> KV-cache overflow, checkpoint staging, memory-tier expansion, multi-host sharing.</p>' +
          '<p><strong>Bottleneck:</strong> added latency (~100–300 ns extra, <span class="tag tag-estimate">estimate</span>), bandwidth ceiling at PCIe Gen5 x16 (~64 GB/s/direction, computed), coherence/back-invalidation overhead, NUMA policy.</p>' +
          '<p><strong>Software:</strong> numactl/hwloc/mbind/madvise/DAX/ndctl/cxl tooling; placement policy decides whether pooling helps.</p>' +
          '<p><strong>Deployment:</strong> hyperscaler-allocated through 2026; open market limited to evaluation.</p>'
      },
      others: {
        title: 'Others — NPU, DPU, FPGA, analog, neuromorphic, quantum',
        body: '<p><strong>Definition:</strong> residual classes: edge NPUs (Arm Ethos-U class), SmartNIC/DPU/IPU, in-network computing, FPGA/CGRA, DSP, analog AI, neuromorphic, photonic AI, quantum (<span class="tag tag-unverified">unverified</span> for production relevance), wafer-scale, 1-bit/ternary (BitNet b1.58), FP4/MX formats.</p>' +
          '<p><strong>Representative:</strong> Trainium3SR (SRAM decode system — <span class="tag tag-reported">reported</span>, aws.amazon.com); Microsoft BitNet (ternary-weight CPU inference; NPU/GPU "coming" — <span class="tag tag-reported">reported</span>); China domestic NPUs (Hygon, Iluvatar, MetaX, Moore Threads on procurement list — <span class="tag tag-reported">reported</span>, membership discrepancy noted).</p>' +
          '<p><strong>Workload:</strong> edge inference, offload, specialized numerics.</p>' +
          '<p><strong>Bottleneck:</strong> ecosystem maturity; verification burden; vendor opacity.</p>' +
          '<p><strong>Software:</strong> quantization/format support decides usefulness (MX/FP4/ternary).</p>' +
          '<p><strong>Deployment:</strong> edge + embedded + datacenter offload.</p>'
      }
    };

    function showArchetypeDetail(key) {
      var data = ARCHETYPES[key];
      if (!data) return;
      var panel = document.getElementById('archetype-panel');
      document.getElementById('archetype-title').textContent = data.title;
      document.getElementById('archetype-body').innerHTML = data.body;
      panel.style.display = 'block';
    }
    document.getElementById('archetype-close').addEventListener('click', function () {
      document.getElementById('archetype-panel').style.display = 'none';
    });
    // Keyboard access for SVG nodes
    document.querySelectorAll('#archetype-map .node').forEach(function (g) {
      g.setAttribute('tabindex', '0');
      g.setAttribute('role', 'button');
      g.addEventListener('keydown', function (e) {
        if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); this.dispatchEvent(new Event('click')); }
      });
      g.addEventListener('click', function () {
        var onclick = this.getAttribute('onclick') || '';
        var m = onclick.match(/showArchetypeDetail\('([^']+)'\)/);
        if (m) showArchetypeDetail(m[1]);
      });
    });
    // Escape closes panel
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape') document.getElementById('archetype-panel').style.display = 'none';
    });
    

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
  function syncTheme(){ document.querySelectorAll('[data-ra-theme]').forEach(function(b){b.setAttribute('aria-pressed', String(b.getAttribute('data-ra-theme')===(document.documentElement.getAttribute('data-theme')||'auto')));}); }
  function syncLayout(){ var l=document.documentElement.getAttribute('data-layout')||''; document.querySelectorAll('[data-ra-layout]').forEach(function(b){b.setAttribute('aria-pressed', String(b.getAttribute('data-ra-layout')===l));}); }
  function buildOutline(){ var nav=document.getElementById('outline'); if(!nav) return; nav.innerHTML=''; document.querySelectorAll('main h2[id], main section[id]>h2, main h3[id]').forEach(function(h){ var sec=h.closest('section'); var id=(h.id)|| (sec&&sec.id); if(!id) return; var a=document.createElement('a'); a.href='#'+id; a.textContent=h.textContent.replace(/\s+/g,' ').trim(); if(h.tagName==='H3'){a.style.paddingLeft='1.2em';a.style.fontSize='.8rem';} nav.appendChild(a); }); }
  function setupSearch(){ var q=document.getElementById('sectionq'), box=document.getElementById('sectionhits'); if(!q||!box) return; var items=[]; document.querySelectorAll('main section[id]').forEach(function(sec){ var h=sec.querySelector('h2,h3'); if(!h) return; items.push({id:sec.id,title:h.textContent.replace(/\s+/g,' ').trim(),text:sec.textContent.replace(/\s+/g,' ').toLowerCase()}); }); q.addEventListener('input', function(){ var v=q.value.trim().toLowerCase(); box.innerHTML=''; if(!v){ box.classList.remove('open'); return; } var hits=items.filter(function(it){return it.title.toLowerCase().includes(v)||it.text.includes(v);}).slice(0,12); if(!hits.length){ box.innerHTML='<div class="nohit">No matches</div>'; box.classList.add('open'); return; } hits.forEach(function(it){ var a=document.createElement('a'); a.href='#'+it.id; a.textContent=it.title; a.onclick=function(){box.classList.remove('open');}; box.appendChild(a); }); box.classList.add('open'); }); }
  function setupOutlineToggle(){ var btn=document.getElementById('outline-toggle'), nav=document.getElementById('outline'); if(!btn||!nav) return; btn.addEventListener('click', function(){ var open=nav.classList.toggle('open'); btn.setAttribute('aria-expanded', String(open)); }); }
  document.addEventListener('click', function(e){ var t=e.target && e.target.closest ? e.target.closest('[data-ra-theme],[data-ra-layout]') : null; if(!t) return; if(t.hasAttribute('data-ra-theme')){ var v=t.getAttribute('data-ra-theme'); try{localStorage.setItem('ra-theme',v);}catch(err){} document.documentElement.setAttribute('data-theme',v); syncTheme(); } if(t.hasAttribute('data-ra-layout')){ var v2=t.getAttribute('data-ra-layout'); try{localStorage.setItem('ra-layout',v2);}catch(err){} document.documentElement.setAttribute('data-layout',v2); syncLayout(); } });
  window.addEventListener('storage', function(e){ if(e.key==='ra-theme'){document.documentElement.setAttribute('data-theme',e.newValue||'auto'); syncTheme();} if(e.key==='ra-layout'){document.documentElement.setAttribute('data-layout',e.newValue||'sidebar'); syncLayout();}});
  buildOutline(); setupSearch(); setupOutlineToggle(); syncTheme(); syncLayout();
})();
"""
CHROME = r"""<div id="search-bar" role="search"><input id="sectionq" type="search" placeholder="Search sections…" aria-label="Search all sections" autocomplete="off"><div id="sectionhits" role="listbox" aria-label="Search results"></div></div>
<button id="outline-toggle" aria-controls="outline" aria-expanded="false">☰ Outline</button>
<div id="ai-notice" role="note">⚠ AI generated — may contain mistakes. Verify important claims against the cited sources.</div>
<div id="attribution">
      <p><strong>AI Hardware: Mechanisms, Memory, and Deployment</strong></p>
      <p><strong>Generated by:</strong> Qwen4 35B A3B · <strong>Date:</strong> __GEN_DATE__ · <strong>Snapshot:</strong> 2026-12-08</p>
      <p>Self-contained interactive research article. All CSS/JS inline. External source hyperlinks only.</p>
    </div>
<div id="archetype-panel" role="region" aria-live="polite" aria-label="Design archetype detail" style="position:fixed;bottom:90px;right:20px;width:380px;max-height:60vh;overflow-y:auto;background:#fff;border:2px solid #3498db;border-radius:10px;box-shadow:0 6px 24px rgba(0,0,0,0.25);padding:18px;display:none;z-index:9997;">
      <button id="archetype-close" aria-label="Close detail panel" style="float:right;border:none;background:#eee;border-radius:4px;cursor:pointer;padding:2px 8px;font-size:16px;">×</button>
      <h3 id="archetype-title" style="margin-bottom:8px;color:#2c3e50;"></h3>
      <div id="archetype-body" style="font-size:13px;"></div>
    </div>"""
SRCS = []
TITLE = "AI Hardware Deep-Dive 2026"
NAV = "AIHW chapters"
SUB = "Systolic arrays, memory hierarchy, coherence, interconnect, foundries, thermal."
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
             css=PAGE_CSS, scripts=PAGE_JS, extra_body=CHROME.replace("__GEN_DATE__", pg.DATE), srcs=SRCS)
    print(f"wrote {os.path.basename(BASE)}/index.html from {len(secs)} sources")


if __name__ == "__main__":
    main()
