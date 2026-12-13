#!/usr/bin/env python3
"""Compact summary probe: table-scroll rule, figure-1 overlap, mouseover payload, bar hit-test.
Run from repo root."""
import json
from playwright.sync_api import sync_playwright

URL = "file:///content/disruptive/index.html"
summary = {}

with sync_playwright() as pw:
    browser = pw.chromium.launch()
    for w in (375, 1600):
        page = browser.new_page(viewport={"width": w, "height": 900})
        page.goto(URL)
        page.wait_for_timeout(400)
        r = {}
        # 1. table scroll rule across ALL .tablewrap
        r["tables"] = page.evaluate("""() => {
          let vscroll=0, hscroll=0, sticky=0, n=0;
          document.querySelectorAll('.tablewrap').forEach(tw => {
            n++;
            const cs = getComputedStyle(tw);
            if (tw.scrollHeight > tw.clientHeight + 1) vscroll++;
            if (tw.scrollWidth > tw.clientWidth + 1) hscroll++;
            const th = tw.querySelector('thead th');
            if (th && getComputedStyle(th).position === 'sticky') sticky++;
          });
          return {n, vscroll, hscroll, sticky};
        }""")
        # 2. horizon (Figure 1) overlap pairs
        r["horizon"] = page.evaluate("""() => {
          const svg = document.getElementById('horizon-svg');
          if (!svg) return {err:'no horizon-svg'};
          const dots = Array.from(svg.querySelectorAll('circle.ig-dot'));
          const boxes = dots.map(c => { const b = c.getBoundingClientRect();
            return {x: b.x + b.width/2, y: b.y + b.height/2, r: b.width/2}; });
          let overlap = 0;
          for (let i = 0; i < boxes.length; i++)
            for (let j = i+1; j < boxes.length; j++) {
              const dx = boxes[i].x-boxes[j].x, dy = boxes[i].y-boxes[j].y;
              if (Math.sqrt(dx*dx+dy*dy) < boxes[i].r + boxes[j].r - 0.5) overlap++;
            }
          return {dots: dots.length, overlapPairs: overlap};
        }""")
        # 3. hover payload (real mouse move)
        page.evaluate("() => { const b=document.getElementById('ig-detail-bar'); if(b) b.hidden=true; }")
        dot = page.query_selector("#horizon-svg circle.ig-dot")
        if dot:
            dot.hover()
            page.wait_for_timeout(250)
            r["hover"] = page.evaluate("""() => {
              const bar = document.getElementById('ig-detail-bar');
              if (!bar || bar.hidden) return {visible: false};
              const txt = bar.textContent || '';
              return {visible: true,
                      hasRationale: txt.includes('Impact ('),
                      hasChange: txt.includes('What would change'),
                      hasEvidence: txt.includes('Evidence'),
                      ps: bar.querySelectorAll('p').length};
            }""")
        # 3b. hover f08 (Rohan-edition links)
        page.evaluate("() => { const b=document.getElementById('ig-detail-bar'); if(b) b.hidden=true; }")
        dot8 = page.evaluate_handle("""() => Array.from(document.querySelectorAll('#horizon-svg circle.ig-dot'))
            .find(c => (c.getAttribute('aria-label')||'').startsWith('Finding 8:'))""")
        if dot8 and dot8.as_element():
            dot8.as_element().hover()
            page.wait_for_timeout(250)
            r["hover_rohan"] = page.evaluate("""() => {
              const bar = document.getElementById('ig-detail-bar');
              if (!bar || bar.hidden) return {visible: false};
              const links = Array.from(bar.querySelectorAll('a')).map(a => a.href);
              return {visible: true, rohanLinks: links.filter(h => h.includes('rohan-paul.com')).length,
                      hasChange: (bar.textContent||'').includes('What would change')};
            }""")
        # 4. bar hit-test
        r["hittest"] = page.evaluate("""() => {
          const bar = document.getElementById('ig-detail-bar');
          if (!bar) return {err:'no bar'};
          bar.hidden = false;
          const b = bar.getBoundingClientRect();
          const pts = [[b.x+10, b.y+b.height/2], [b.x+b.width/2, b.y+10], [b.right-10, b.y+b.height/2]];
          const hits = pts.map(([x,y]) => { const el = document.elementFromPoint(x,y);
            return el ? (el.id || el.className || el.tagName) : null; });
          return {x: Math.round(b.x), w: Math.round(b.width), hits};
        }""")
        page.screenshot(path=f"/tmp/opencode/summary-{w}.png", full_page=False)
        summary[w] = r
        page.close()
    browser.close()

for w, r in summary.items():
    print(f"=== {w}px ===")
    print(" tables:", r["tables"])
    print(" horizon:", r["horizon"])
    print(" hover:", r.get("hover"))
    print(" hover_rohan:", r.get("hover_rohan"))
    print(" hittest:", r["hittest"])
