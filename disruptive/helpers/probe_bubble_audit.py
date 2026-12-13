#!/usr/bin/env python3
"""Repo-wide bubble/scatter overlap audit. For each generated report page with a
Chart.js bubble/scatter dataset (or SVG circle data-plot), count overlapping pairs
of data points using the rendered geometry. Run from repo root."""
import json
from playwright.sync_api import sync_playwright

PAGES = [
    "agentic-ecosystem/index.html",
    "llm/index.html",
    "aihw/index.html",
    "hwaccel/docs/findings.html",
    "tensorverify/index.html",
    "isa-sage/index.html",
    "applications/index.html",
    "index.html",
]

JS = """() => {
  const out = [];
  // Chart.js canvas charts: read meta element pixel positions + radius
  if (window.Chart && Chart.instances) {
    // Chart.js v3/v4: Chart.instances may be undefined; use registry
  }
  // Fallback: iterate canvases, find associated Chart via Chart.getChart
  document.querySelectorAll('canvas').forEach(cv => {
    let ch = null;
    try { ch = (window.Chart && Chart.getChart) ? Chart.getChart(cv) : null; } catch(e) {}
    if (!ch) return;
    ch.data.datasets.forEach((ds, di) => {
      const t = (ds.type || ch.config.type || '').toLowerCase();
      if (t !== 'bubble' && t !== 'scatter') return;
      const meta = ch.getDatasetMeta(di);
      const els = (meta.data || []).map(el => {
        const x = el.x, y = el.y;
        const r = (el.options && el.options.radius != null) ? el.options.radius :
                  (el.width ? el.width/2 : 4);
        return {x, y, r: r || 4};
      });
      let overlap = 0;
      for (let i=0;i<els.length;i++) for (let j=i+1;j<els.length;j++){
        const dx=els[i].x-els[j].x, dy=els[i].y-els[j].y;
        if (Math.sqrt(dx*dx+dy*dy) < els[i].r + els[j].r - 0.5) overlap++;
      }
      out.push({canvas: cv.id || cv.className || 'canvas', type: t, n: els.length, overlap});
    });
  });
  // SVG circle data-plots (non-decorative): group by plot svg
  document.querySelectorAll('svg').forEach(svg => {
    const dots = Array.from(svg.querySelectorAll('circle'));
    if (dots.length < 3) return;
    const boxes = dots.map(c => { const b=c.getBoundingClientRect();
      return {x:b.x+b.width/2, y:b.y+b.height/2, r:b.width/2}; });
    let overlap=0;
    for (let i=0;i<boxes.length;i++) for (let j=i+1;j<boxes.length;j++){
      const dx=boxes[i].x-boxes[j].x, dy=boxes[i].y-boxes[j].y;
      if (Math.sqrt(dx*dx+dy*dy) < boxes[i].r+boxes[j].r-0.5) overlap++;
    }
    out.push({canvas: 'svg:'+(svg.id||svg.className.baseVal||''), type:'svg-circle', n:dots.length, overlap});
  });
  return out;
}"""

with sync_playwright() as pw:
    browser = pw.chromium.launch()
    for rel in PAGES:
        page = browser.new_page(viewport={"width": 1400, "height": 900})
        try:
            page.goto("file:///content/" + rel)
            page.wait_for_timeout(600)
            res = page.evaluate(JS)
            print(f"=== {rel} ===")
            if not res:
                print("  (no bubble/scatter/svg-circle data plots found)")
            for r in res:
                print(f"  {r}")
        except Exception as e:
            print(f"=== {rel} === ERROR {e}")
        page.close()
    browser.close()
