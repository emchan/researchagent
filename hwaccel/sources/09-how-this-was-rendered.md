# How this was rendered [#](#how-this-was-rendered)
The lineage tree is rendered with Graphviz (`dot`) from the same node/edge list as the Mermaid source above, and the two panels are composited into `docs/infographic.png` at 2420×2390:

<code><span class="tok-com"># 1) dependency tree (Graphviz), 2) heatmap (headless Chromium), 3) composite</span>
dot -Tsvg docs/.infographic/tree.dot -o docs/infographic.svg
python3 docs/.infographic/make_panel_b.py
chromium --headless<span class="tok-op">=</span>new --window-size<span class="tok-op">=</span><span class="tok-num">2420</span>,<span class="tok-num">1800</span> \
     --screenshot<span class="tok-op">=</span>docs/.infographic/hm.png file://<span class="tok-bi">$PWD</span>/docs/.infographic/panel_b.html
convert docs/.infographic/hm.png -trim +repage docs/.infographic/hm_trim.png
chromium --headless<span class="tok-op">=</span>new --window-size<span class="tok-op">=</span><span class="tok-num">2427</span>,<span class="tok-num">2700</span> \
     --screenshot<span class="tok-op">=</span>docs/.infographic/final.png file://<span class="tok-bi">$PWD</span>/docs/.infographic/compose.html
convert docs/.infographic/final.png -trim +repage docs/infographic.png</code></pre>
<p>The Mermaid source and the Panel-B table generator are kept in `docs/.infographic/` so the image can be regenerated from `findings.db` without redoing the analysis.
</div></div>
  <div class="takeaways"><strong>Takeaways — Infographics</strong>- Coverage counts summarize catalogued kernels, not production usage or performance.- Lineage shows inheritance between projects; shared code is not independent evidence.- Use the infographics tab views to inspect the PNG, SVG, and table forms of the same data.</div>
</section>
<section class="panel" id="kernels"><div class="doc"><h1 id="kernel-catalog-by-backend">Kernel Catalog by Backend <a class=perma href="#kernel-catalog-by-backend" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
Kernels found in the cloned repositories, **sorted by hardware backend**, followed by cross-backend comparisons of equivalent kernels. Every path below was enumerated from the working trees under `git-repos/` (`ls`/`find`), and file counts are actual counts at HEAD. Commit references (`hash`) resolve in `findings.db` / [`findings.md`](docs/findings.html), and the declared dependency that pulls each kernel library in is in [`dependencies.md`](docs/dependencies.html).
