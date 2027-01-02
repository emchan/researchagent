# Tracked follow: Nidhi Chappell

User directive 2026-12-14: follow Nidhi Chappell and her posts.

- Who: CVP, Azure AI Infrastructure (Microsoft, through ~2025); now Global President
  of AI Infrastructure at neocloud Nscale. Formerly Intel (12 yrs, AI product
  strategy, HPC/AI converged workflow). US patent on branch prediction.
- Relevance to this repo: AI infrastructure at cluster scale (GB200/GB300 NVL72,
  InfiniBand Quantum-X800, NVLink/NVSwitch, SHARP in-network collectives),
  HPC+AI strategy, confidential computing, SAP/HPC cloud — primary-source vendor
  perspective for `hwaccel`, `appendix` (ch.2 networking/collectives),
  `disruptive`, `isagent`.
- Author page (feed of record):
  https://azure.microsoft.com/en-us/blog/author/nidhi-chappell/
- Other outlets carrying her posts/interviews: SDxCentral tag page
  (https://www.sdxcentral.com/tags/nidhi-chappell/), HPCwire Person-to-Watch Q&A
  (2023-04-15), Strategy.business interview (2026-04).

## Post log (append-only; rescan monthly via automation job)

- 2017-05-09 — "Making Chips Smarter" (Linux.com / ACM): ML systems performance
  (pre-Azure; Intel director era).
- 2023-03-14 — "Microsoft to showcase purpose-built AI infrastructure at NVIDIA
  GTC" (Azure Blog; co-mentioned).
- 2023-04-15 — HPCwire Q&A, Person to Watch 2023 (interview; ChatGPT training
  system co-designed/deployed/managed by her team).
- 2023-07-13 — "Generative AI & the future of data centers: Part VII - The
  Data Centers" (SDxCentral / DCD, Chappell quoted): data centers must become
  high-performance AI engines; compute "should not become the deterrent for AI
  progress" but an accelerant (roadmap quote).
- 2023-08-07 — "Scale generative AI with new Azure AI infrastructure
  advancements and availability" (Azure Blog; ND H100 v5 GA, Quantum-2 IB).
- 2024-03-19 — "Nvidia debuts X800 series switches for generative AI"
  (SDxCentral; Chappell quoted as VP AI Infrastructure, Microsoft Azure; GTC
  2024 week): Quantum-X800 InfiniBand + Spectrum-X800 Ethernet — the 800Gb/s
  class — with her framing of AI engines' networking demands.
- 2025-10-09 — "Microsoft Azure delivers the first large scale cluster with
  NVIDIA GB300 NVL72 for OpenAI workloads" (Azure Blog; >4,600 GB300 NVL72,
  Quantum-X800, SHARP in-switch collectives).
- 2025-12-04 — Nscale appoints Chappell President of AI Infrastructure
  (LinkedIn announcement; covered by DataCenterDynamics and IDC Nova): leaves
  Microsoft (12 yrs Intel + CVP Azure AI/HPC) to lead the neocloud's AI
  infrastructure engineering and global operations.
- 2026-04-15 — Strategy.business: "How neocloud Nscale is navigating the AI
  infrastructure boom" (interview; Nscale Global President AI Infrastructure).
- 2026-10-01 — "Execution At Scale: Doubling Our Deployments" (Nscale press
  release): her account of growing Microsoft's Azure AI capacity "from a few
  thousand GPUs to the world's largest fleet" — deployment-scale trajectory
  on the record.
- 2026-11-19 — "Nscale Activates Its First Vera Rubin NVL72 Racks for Global
  AI Cloud" (Unite.AI, her quote): first Vera Rubin NVL72 racks live, run "as
  one production environment under the same fleet automation and
  observability as the rest of the fleet" — next-generation rack generation
  in production.
- 2026-12-17 — LinkedIn: Chappell announces Nscale's first Chief Engineering
  Officer for AI infrastructure (Misha Smelyanskiy) joining her team —
  leadership build-out for the integrated-AI-platform push.

## Rescan procedure

1. Fetch the author page (and SDxCentral tag page); list post titles+dates.
2. Diff against the post log above; append new entries (date — title — one-line
   takeaway) here.
3. If a new post changes a repo claim (e.g., cluster scale, interconnect
   bandwidth, collective semantics), open/extend the matching subproject source
   chapter and re-run the usual generators + gates.

## Pending content impact

- **2024-03-19 X800 switches → interconnect bandwidth:** the Quantum-X800 /
  Spectrum-X800 800Gb/s-class launch with Chappell's vendor quote is a dated
  primary source for interconnect-bandwidth claims — add to **appendix ch. 2
  (Networking and collectives)** references and the **hwaccel** interconnect
  material. (Also: this log's bio pointer "academy Ch. 8 networking/collectives"
  is stale — networking moved to appendix ch. 2 in the 2026-12-31 chapter moves.)
- **2026-10-01 Execution At Scale → cluster scale:** "few thousand GPUs → world's
  largest fleet" is a dated magnitude for fleet/cluster-scale concentration
  claims — source update in **disruptive** (supply-concentration / market
  chapters).
- **2026-11-19 Vera Rubin NVL72 activation → cluster scale:** first production
  Vera Rubin NVL72 racks (single fleet-automation environment) — dated
  deployment fact for **disruptive** rack-generation/supply chapters.
  Cross-check: agentic-ecosystem carries Vera Rubin NVL144 roadmap cards; keep
  NVL144 roadmap claims distinct from the NVL72 production activation.
