# Executive Summary
      
      <div class="takeaways">
        ### Key Takeaways
        
          - **2026 hardware wave:** NVIDIA Vera Rubin NVL144 (144 GPUs, HBM4), AMD MI400/Helios (72x MI455X, 31 TB HBM4), Google TPU Ironwood (192 GiB HBM, 9,216-chip pods), AWS Trainium3 (144 GB HBM3e) — all shipping or ramping H2 2026. <span class="tag tag-reported">reported</span>
          - **HBM4 transition:** Samsung commercial HBM4 shipments Feb 2026 at 11.7 Gbps (3.3 TB/s per stack); SK Hynix 50% market share Q2 2026; Micron 36 GB 12-high HBM4 >2.8 TB/s per stack. <span class="tag tag-reported">reported</span>
          - **CXL deployment status:** Meta Vistara production CXL memory tier (DDR4 Type-3 expander); Alibaba PolarDB CXL 2.0 switch; Marvell Structera S 20256 in production; Montage CXL 3.2 trial production July 2026. <span class="tag tag-reported">reported</span>
          - **China procurement:** Nine domestic AI chips added to "secure and reliable" list (Hygon, Iluvatar, MetaX, Moore Threads); Huawei ~75% of China AI chip production; Cambricon and Baidu Kunlunxin NOT on list per Tom's Hardware. <span class="tag tag-reported">reported</span>
          - **Hyperscaler capex 2026:** Combined guidance ~$700–828B (Amazon ~$220B, Alphabet up to $205B, Microsoft ~$170B, Meta up to $145B). <span class="tag tag-reported">reported</span>
        
      </div>

      ## Major Design Archetypes Infographic
      <div class="infographic" id="archetype-map">
        <svg viewBox="0 0 900 600" role="img" aria-label="Major design archetypes infographic" style="width: 100%; height: auto; max-height: 600px;">
          <!-- CPU node -->
          <g class="node" onclick="showArchetypeDetail('cpu')">
            <circle cx="150" cy="150" r="60" fill="#3498db" opacity="0.8"/>
            <text x="150" y="155" text-anchor="middle" fill="#fff" font-size="16" font-weight="bold">CPU</text>
          </g>
          
          <!-- GPU node -->
          <g class="node" onclick="showArchetypeDetail('gpu')">
            <circle cx="450" cy="100" r="70" fill="#e74c3c" opacity="0.8"/>
            <text x="450" y="105" text-anchor="middle" fill="#fff" font-size="16" font-weight="bold">GPU</text>
          </g>
          
          <!-- Dataflow node -->
          <g class="node" onclick="showArchetypeDetail('dataflow')">
            <circle cx="750" cy="150" r="65" fill="#9b59b6" opacity="0.8"/>
            <text x="750" y="155" text-anchor="middle" fill="#fff" font-size="14" font-weight="bold">Dataflow</text>
          </g>
          
          <!-- In-memory node -->
          <g class="node" onclick="showArchetypeDetail('inmemory')">
            <circle cx="150" cy="400" r="60" fill="#16a085" opacity="0.8"/>
            <text x="150" y="395" text-anchor="middle" fill="#fff" font-size="14" font-weight="bold">In-memory</text>
            <text x="150" y="415" text-anchor="middle" fill="#fff" font-size="12">(PIM)</text>
          </g>
          
          <!-- Near-memory node -->
          <g class="node" onclick="showArchetypeDetail('nearmemory')">
            <circle cx="350" cy="500" r="55" fill="#f39c12" opacity="0.8"/>
            <text x="350" y="495" text-anchor="middle" fill="#fff" font-size="13" font-weight="bold">Near-memory</text>
            <text x="350" y="515" text-anchor="middle" fill="#fff" font-size="11">compute</text>
          </g>
          
          <!-- Co-packaged node -->
          <g class="node" onclick="showArchetypeDetail('copackaged')">
            <circle cx="550" cy="450" r="58" fill="#e67e22" opacity="0.8"/>
            <text x="550" y="445" text-anchor="middle" fill="#fff" font-size="13" font-weight="bold">Co-packaged</text>
            <text x="550" y="465" text-anchor="middle" fill="#fff" font-size="11">memory</text>
          </g>
          
          <!-- Optical node -->
          <g class="node" onclick="showArchetypeDetail('optical')">
            <circle cx="750" cy="400" r="55" fill="#1abc9c" opacity="0.8"/>
            <text x="750" y="405" text-anchor="middle" fill="#fff" font-size="14" font-weight="bold">Optical</text>
          </g>
          
          <!-- Memory pool node -->
          <g class="node" onclick="showArchetypeDetail('memorypool')">
            <circle cx="450" cy="300" r="62" fill="#34495e" opacity="0.8"/>
            <text x="450" y="295" text-anchor="middle" fill="#fff" font-size="14" font-weight="bold">Memory</text>
            <text x="450" y="315" text-anchor="middle" fill="#fff" font-size="14" font-weight="bold">Pool</text>
          </g>
          
          <!-- Others node -->
          <g class="node" onclick="showArchetypeDetail('others')">
            <circle cx="650" cy="300" r="50" fill="#95a5a6" opacity="0.8"/>
            <text x="650" y="305" text-anchor="middle" fill="#fff" font-size="14" font-weight="bold">Others</text>
          </g>
          
          <!-- Connection lines -->
          <line x1="150" y1="150" x2="450" y2="100" stroke="#bdc3c7" stroke-width="2" opacity="0.3"/>
          <line x1="450" y1="100" x2="750" y2="150" stroke="#bdc3c7" stroke-width="2" opacity="0.3"/>
          <line x1="150" y1="150" x2="150" y2="400" stroke="#bdc3c7" stroke-width="2" opacity="0.3"/>
          <line x1="450" y1="300" x2="150" y2="400" stroke="#bdc3c7" stroke-width="2" opacity="0.3"/>
          <line x1="450" y1="300" x2="350" y2="500" stroke="#bdc3c7" stroke-width="2" opacity="0.3"/>
          <line x1="450" y1="300" x2="550" y2="450" stroke="#bdc3c7" stroke-width="2" opacity="0.3"/>
          <line x1="450" y1="300" x2="750" y2="400" stroke="#bdc3c7" stroke-width="2" opacity="0.3"/>
          <line x1="450" y1="300" x2="650" y2="300" stroke="#bdc3c7" stroke-width="2" opacity="0.3"/>
        </svg>
        Figure ES.1: Interactive design archetype map. Click nodes to reveal details on definition, representative hardware, bottlenecks, and software implications.

      </div>

      ## 2026 Hardware Snapshot
      <div class="tablewrap scrollmax freeze-first">
      | Vendor | Product | Key Specs | Status | Evidence |
|---|---|---|---|---|
| NVIDIA | Vera Rubin NVL144 | 144 Rubin GPUs w/ HBM4, 88-core Vera CPUs, ConnectX-9, NVLink6; 3.6 EF FP4 inference, 1.2 EF FP8 training; 13 TB/s HBM4 aggregate, 260 TB/s NVLink6 | Volume production 2026 reported | techpowerup.com/342049, datacenterdynamics |
| AMD | MI400/Helios | 72x MI455X + 18 Venice EPYC CPUs per rack, 31 TB HBM4, ~2.9–3 EF FP4; Pensando networking | Launched July 23, 2026; shipments end Q3 2026 reported | Advancing AI keynote, nowosci.ai, fierce-network |
| Google | TPU Ironwood (7th gen) | 192 GiB HBM ~7.37 TB/s per chip, 2 TensorCores (four 256x256 MXU arrays), 4 SparseCores, 6 ICI links @ 200 GB/s; 2,307 TFLOPS BF16 / 4,614 TFLOPS FP8 per chip | Shipping; pods up to 9,216 chips reported | vlsi.kr, arXiv 2606.15870, mlq.ai |
| AWS | Trainium3 | 144 GB HBM3e, 4.9 TB/s bandwidth, 2.52 PFLOPS MXFP8/MXFP4 per chip | Shipping reported | builder.aws.com, acecloud.ai |
| HBM4 suppliers | Samsung, SK Hynix, Micron | Samsung 11.7 Gbps (scalable to 13), 3.3 TB/s per stack = 2.7x HBM3E; SK Hynix 50% market share Q2 2026; Micron 36 GB 12-high >2.8 TB/s | Samsung commercial Feb 2026; Samsung 2027 HBM sold out reported | news.samsung.com, siliconanalysts, Counterpoint |
</div>
      Table ES.1: 2026 major AI hardware releases and specifications. All data from vendor announcements and trade press 2026-12-08.

      ## Documentation vs. Verification Status
      
        - **Documented facts:** Vendor hardware manuals, Hot Chips presentations, JEDEC standards, government regulatory filings (CRS R48642), academic papers (arXiv preprints).
        - **Reported:** Trade press coverage (Tom's Hardware, SemiAnalysis, Chips and Cheese), vendor press releases, industry analyst reports.
        - **Estimate:** Inferred or numerically approximate values; extrapolated performance from predecessor generations; market share projections.
        - **Unverified:** Social media claims (Instagram, X/Twitter); single-source reports without primary confirmation; vendor marketing claims without independent verification.
