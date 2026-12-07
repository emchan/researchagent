# researchagent

Experiments in autonomous deep research: a set of projects that test how well AI agents
can investigate complex technical topics and turn their findings into self-contained,
interactive reports.

## Projects

| Project | Focus |
| :--- | :--- |
| **[agentic-ecosystem](https://emchan.github.io/researchagent/agentic-ecosystem/)** | Deep dive into agentic AI — market forces, datacenter physics, compliance, vendor strategy, SWOT analysis, scenarios, and strategic red-teaming. |
| **[aihw](https://emchan.github.io/researchagent/aihw/)** | Research on AI hardware itself — systolic arrays, tensor cores, memory controllers, NICs, NUMA, chiplets, multi-die designs, interconnects, packaging, and vendor hardware manuals. |
| **[hwaccel](https://emchan.github.io/researchagent/hwaccel/)** | Analysis of real AI repositories to understand non-CUDA hardware optimization: kernel catalogs, per-project findings, dependency resolution, call graphs, and an interactive HTML report. |
| **[llm](https://emchan.github.io/researchagent/llm/)** | Survey of popular LLM architectures and trends, with timelines, benchmark charts, evolution diagrams, and an interactive HTML report. |
| **[tensorverify](https://emchan.github.io/researchagent/tensorverify/)** | Survey of formal verification for tensor kernels (PTX/SASS) and how those methods translate to AMD, Intel, Arm, TPU, and systolic-array hardware. |

## Purpose

The goal is to probe the current limits of agentic deep research: can an AI agent gather
sources, read code and papers, synthesize findings, and present them in a polished,
navigable report — reliably and at depth?

## How it works

Each subproject contains its own `README.md` that defines the research task and expected
deliverables. Running that prompt produces a self-contained output, typically a single
interactive HTML file with embedded assets.

## About the prompts

- Prompts live in the `README.md` of each project.
- They are human-written and AI-edited.

> [!WARNING]
> All generated pages are AI-generated and may contain mistakes. Verify important claims
> against the cited sources before relying on them.
