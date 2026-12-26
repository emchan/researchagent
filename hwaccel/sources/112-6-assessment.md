# 6. Assessment [#](#6-assessment)
- Strengths: lowest CUDA migration friction of the domestic accelerators (HIP/DTK);
coherent CPU+DCU pairing over HSL; opened HSL spec lowers third-party xPU coupling cost; full-precision + low-precision coverage; chiplet scaling path around process limits.

- Weaknesses/risks: single-die perf gap (42–70% of B300/GB300 claims) closed only by
scaling out (3000 W TDP, 6.49x perf/W deficit in FP4); public docs do not consistently map board names to silicon generations; HSL openness ≠ standards conformance; export/ process constraints shape the roadmap.

- Repo relevance: contrasts with the NVIDIA CPU+DPU isolation path
([network-isolation.md](docs/network-isolation.html), [container-agent-path.md](docs/container-agent-path.html)): Hygon couples xPU to CPU coherently for compute scaling, whereas NVIDIA's DPU path *decouples* trust (host restricted). Both are "CPU + accelerator interconnect" stories with opposite trust directions.
