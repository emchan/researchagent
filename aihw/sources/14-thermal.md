# Thermal/Power/Density/Reticle/Yield
      
      <div class="takeaways">
        ### Key Takeaways
        
          - Thermal design power (TDP) and heat flux limit rack density; liquid cooling enables higher density than air cooling.
          - Reticle size limits die size; chiplets and multi-die packages circumvent reticle limits; advanced packaging (CoWoS, EMIB, Foveros) enables heterogeneous integration.
          - Yield affects cost; KGD (known good die) testing reduces packaging cost; wafer-scale engines (Cerebras) maximize die area but require specialized manufacturing.
        
      </div>

      ## Thermal and Power
      
        - **Heat flux:** W/cm²; junction, package, board, ambient temperature gradients; thermal resistance and conductivity; thermal runaway risk.
        - **Cooling:** Air cooling (fans, heat sinks), liquid cooling (cold plates, immersion), phase-change cooling; TIM (thermal interface material); packaging CTE (coefficient of thermal expansion) mismatch; warpage.
        - **Power delivery:** VRM (voltage regulator module), PDN (power distribution network), IR drop, EM (electromigration), noise, ESD (electrostatic discharge), signal integrity, power integrity.
        - **dI/dt and dV/dt:** Rapid current/voltage changes cause ground bounce, simultaneous switching noise; decoupling capacitors, package inductance affect power integrity.
      

      ## Density and Reticle
      
        - **Reticle size:** Maximum reticle field ~26 mm x 33 mm (~858 mm²); EUV (extreme ultraviolet) lithography enables smaller features; OPC (optical proximity correction) improves pattern fidelity.
        - **Die size:** Reticle-limited die; reticle stepping; non-rectangular dies; chiplets and multi-die packages circumvent reticle limits.
        - **Advanced packaging:** CoWoS (Chip-on-Wafer-on-Substrate), EMIB (Embedded Multi-Interconnect Bridge), Foveros / 3D stacking, NV-HBI (NVIDIA hybrid bonding, Blackwell dual-die), Infinity Fabric (AMD XCD linking), UCIe (chip-to-die standard); TSVs + microbumps + hybrid bonding reduce inter-die energy per bit but add thermal, test, KGD, and repair complexity.
        - **Bandwidth density:** package I/O, memory bandwidth density (TB/s per mm of package edge), transistor density (CPP / track height), floorplan, pin and bump arrays, and IO ring area set the real density limit — not transistor count alone.
      

      ## Yield, Defects, and Test
      <div class="infographic">
        <svg viewBox="0 0 900 260" role="img" aria-label="Yield, defects, and test infographic" style="width:100%;height:auto;">
          <defs>
            <linearGradient id="yieldgrad" x1="0" y1="0" x2="1" y2="0">
              <stop offset="0%" stop-color="#e74c3c"/><stop offset="50%" stop-color="#f39c12"/><stop offset="100%" stop-color="#27ae60"/>
            </linearGradient>
          </defs>
          <text x="20" y="30" font-size="15" font-weight="bold" fill="#2c3e50">Yield ramp: wafer sort → KGD test → assembly → burn-in → field RAS</text>
          <rect x="20" y="60" width="860" height="30" fill="url(#yieldgrad)" opacity="0.85" rx="4"/>
          <g font-size="12" fill="#2c3e50">
            <text x="30" y="115">D0 defects/cm²</text>
            <text x="200" y="115">Random + systematic</text>
            <text x="380" y="115">KGD / repair / remap</text>
            <text x="560" y="115">Burn-in / screens</text>
            <text x="720" y="115">Field: SER, SDC, Xid</text>
          </g>
          <g font-size="11" fill="#555">
            <text x="30" y="150">Y ≈ exp(−D0·A) (Poisson) or negative-binomial for clustered defects — A = die area; reticle limit ≈ 858 mm² field</text>
            <text x="30" y="172">Chiplets trade yield risk (smaller dies, higher aggregate yield) for interposer/package cost and cross-die latency</text>
            <text x="30" y="194">Wafer-scale (Cerebras) sidesteps reticle limits entirely; vendor claims of "350x SRAM capacity, 5,400x memory bandwidth" are marketing-flavored — treat as <tspan fill="#856404" font-weight="bold">estimate</tspan></text>
            <text x="30" y="216">Aging: NBTI/PBTI/HCI/TDDB/EM shift timing over years; margins (corners FF/TT/SS) cover PVT variation</text>
          </g>
          <rect x="20" y="230" width="860" height="4" fill="#bdc3c7"/>
        </svg>
        Figure TH.1: Thermal / yield / test chain. Yield formulas are textbook approximations (<span class="tag tag-estimate">estimate</span>); defect densities are not published per product.

      </div>

      ## Performance-per-X Metrics
      
        - **Performance/Watt:** tokens/s/W, FLOPs/W — the dominant datacenter constraint alongside facility power; HBM4 vendors claim ~20–40% power-efficiency gains vs HBM3E (Micron: 20% better efficiency; SK Hynix: 40% at 10 Gbps — vendor-flavored, <span class="tag tag-reported">reported</span>).
        - **Performance/Area:** relevant for embedded/edge where die cost dominates.
        - **Performance/$ and perf/rack:** hyperscaler procurement metrics; Helios (72 GPUs/rack) vs NVL144 (144 GPUs/rack-class) density tradeoffs.
        - **Power roofline:** performance scales sub-linearly with power; at fixed rack power, lowering per-op energy (low precision, dataflow, near-memory) buys more throughput.
