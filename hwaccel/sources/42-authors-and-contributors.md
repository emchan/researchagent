# Authors and Contributors [#](#authors-and-contributors)
Driver analysis compiled from `findings.db` (711 findings, 33 projects, 29 backends, including the Linux Compute Acceleration Framework and AI accelerator drivers). Kernel-to-driver mappings cross-referenced against [`docs/kernels.html`](docs/kernels.html), [`docs/dependencies.html`](docs/dependencies.html), and per-project `docs/software/{PROJECT}.md` files.
<div class="takeaways"><strong>Takeaways — Drivers</strong>- Driver and runtime layers decide which kernels are actually reachable from frameworks.- Backend gaps are usually dispatch and driver gaps before they are kernel gaps.- Verify driver claims against the cloned trees, not vendor pages alone.</div></div></section>
<section class="panel" id="dispatch"><div class="doc">
<div class="dsw" id="dsw">
<style>
.dsw{margin:14px 0;border:1px solid var(--line);border-radius:10px;background:var(--panel);padding:12px;overflow:hidden}
.dsw h2{margin:2px 0 6px;color:var(--blue)}
.dsw-sub{color:var(--mut);font-size:13px;margin:0 0 10px}
.dsw-ctl{display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin:8px 0}
.dsw-ctl .lbl{font-size:11px;color:var(--mut);text-transform:uppercase;letter-spacing:.04em;margin-right:2px}
.dsw-ctl button{font:inherit;font-size:12.5px;padding:4px 11px;border-radius:999px;border:1px solid var(--btnline);background:var(--panel);color:var(--fg);cursor:pointer}
.dsw-ctl button.on{background:var(--blue);border-color:var(--blue);color:var(--onaccent)}
.dsw-scroll{display:flex;overflow-x:auto;border:1px solid var(--line);border-radius:8px;background:var(--zebra)}
/* The swimlane SVG renders at its natural size (legible 11px labels); the scroll box pans
   horizontally and an HTML lane-label column stays pinned to the left edge. */
.dsw svg{display:block;width:auto;height:auto;max-width:none}
.dsw-scroll>svg{flex:0 0 auto}
.dsw-lanes{position:sticky;left:0;z-index:2;flex:0 0 auto;background:var(--panel);border-right:1px solid var(--line)}
.dsw-lane{height:62px;display:flex;align-items:center;font-size:11.5px;font-weight:700;color:var(--blue);padding:0 10px;box-sizing:border-box}
.dsw-legend{display:flex;gap:12px;flex-wrap:wrap;font-size:11.5px;color:var(--mut);margin-top:8px}
.dsw-legend .chip{display:inline-flex;align-items:center;gap:5px}
.dsw-legend .sw{width:11px;height:11px;border-radius:3px;border:2px solid}
.dsw-tip{position:fixed;z-index:99;max-width:460px;background:var(--tipbg);color:var(--tipink);padding:9px 11px;border-radius:7px;font-size:12px;line-height:1.4;box-shadow:0 6px 20px #0004;pointer-events:none;display:none}
.dsw-tip b{color:var(--tipaccent)}
</style>
