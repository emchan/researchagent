#!/usr/bin/env python3
"""Verification probe (host directives 2026-12-13): table scroll rule, figure-1
de-overlap overlap-pair counts, mouseover payload, bar hit-tests. Run from repo root."""
import sys, json
from playwright.sync_api import sync_playwright

URL = "file:///content/disruptive/index.html"
results = {}

with sync_playwright() as pw:
    browser = pw.chromium.launch()
    for w in (375, 1600):
        page = browser.new_page(viewport={"width": w, "height": 900})
        page.goto(URL)
        page.wait_for_timeout(400)
        r = {}
        # --- 1. table scroll rule: horizontal-only, no vertical scroll region
        r["tables"] = page.evaluate("""() => {
          const out = [];
          document.querySelectorAll('.tablewrap').forEach((tw, i) => {
            const cs = getComputedStyle(tw);
            const tbl = tw.querySelector('table');
            const thead = tbl ? tbl.querySelector('thead th') : null;
            out.push({
              i, overflowX: cs.overflowX, overflowY: cs.overflowY,
              vScroll: tw.scrollHeight > tw.clientHeight + 1,
              hScroll: tw.scrollWidth > tw.clientWidth + 1,
              theadPos: thead ? getComputedStyle(thead).position : null,
              theadBg: thead ? getComputedStyle(thead).backgroundColor : null,
              tall: false
            });
          });
          return out;
        }""")
        # --- 2. horizon plot overlap pairs + hover
        r["horizon"] = page.evaluate("""() => {
          const svg = document.getElementById('horizon-svg');
          if (!svg) return {err: 'no horizon-svg'};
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
        # --- 3. hover shows detail bar with enriched payload (real mouse move)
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
                      hasDesc: /Impact \\(\\d/.test(txt) || bar.querySelectorAll('p').length > 1,
                      hasRationale: txt.includes('Impact ('),
                      hasChange: txt.includes('What would change'),
                      hasEvidence: txt.includes('Evidence'),
                      ps: bar.querySelectorAll('p').length,
                      len: txt.length};
            }""")
        # --- 3b. hover a finding WITH Rohan-edition links (f08 capex) -> Rohan links present
        page.evaluate("() => { const b=document.getElementById('ig-detail-bar'); if(b) b.hidden=true; }")
        dot8 = page.evaluate_handle("""() => Array.from(document.querySelectorAll('#horizon-svg circle.ig-dot'))
            .find(c => (c.getAttribute('aria-label')||'').startsWith('Finding 8:'))""")
        if dot8:
            dot8.as_element().hover()
            page.wait_for_timeout(250)
            r["hover_rohan"] = page.evaluate("""() => {
              const bar = document.getElementById('ig-detail-bar');
              if (!bar || bar.hidden) return {visible: false};
              const links = Array.from(bar.querySelectorAll('a')).map(a => a.href);
              const rohan = links.filter(h => h.includes('rohan-paul.com'));
              return {visible: true, rohanLinks: rohan.length, sample: rohan[0] || null,
                      hasChange: (bar.textContent||'').includes('What would change')};
            }""")
        # --- 4. bar hit-test: ig-detail-bar not occluded by sidebar at >=1240
        r["hittest"] = page.evaluate("""() => {
          const bar = document.getElementById('ig-detail-bar');
          if (!bar) return {err:'no bar'};
          bar.hidden = false;
          const b = bar.getBoundingClientRect();
          const pts = [[b.x+10, b.y+b.height/2], [b.x+b.width/2, b.y+10], [b.right-10, b.y+b.height/2]];
          const hits = pts.map(([x,y]) => { const el = document.elementFromPoint(x,y);
            return el ? (el.id || el.className || el.tagName) : null; });
          return {rect: {x: b.x, y: b.y, w: b.width, h: b.height}, hits};
        }""")
        page.screenshot(path=f"/tmp/opencode/probe-{w}.png", full_page=False)
        results[w] = r
        page.close()
    browser.close()

print(json.dumps(results, indent=1)[:4000])
