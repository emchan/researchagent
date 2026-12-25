# 10. Network topology: fat tree, dragonfly, torus — and what they mean for collectives, training, MoE

**Gist (basics).** Topology is the shape of the network between accelerators; it decides which
collectives are cheap and where training scales. Fat tree: layered switches, any-to-any bandwidth,
scales by adding layers; cost grows with bisection bandwidth. Dragonfly: groups fully connected,
groups linked sparsely; fewer cables, adaptive routing, but collective behavior depends on routing
choices. Torus/mesh: nearest-neighbor links, cheap per hop, diameter grows with node count; good for
structured parallelism, awkward for all-to-all (MoE dispatch/combine).

**Rule of thumb.** Structured collectives (all-reduce, TP) like regular topologies; MoE all-to-all
likes high bisection bandwidth; scale-up domains (NVLink-class) hide topology, scale-out domains
expose it.

**Where the detail lives.** Full topology tables, collective-by-topology cost models and MoE
dispatch/combine analysis: [appendix — network topologies](../appendix/index.html#10-network-topology-fat-tree-dragonfly-torus--and-what-they-mean-for-collectives-training-moe).
Adjacent homes: `evolution` ch4 (interconnect), `hwaccel` (scale-up domains).
