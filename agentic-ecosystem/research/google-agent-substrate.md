# Google Agent Substrate (note, 2026-12-15)

Status: `[secondary]` (Google docs/blog + upstream repo README; not independently reproduced)

## What it is
- Open-source, Kubernetes-based runtime/control plane for long-running stateful agents (actors/sessions) on Kubernetes; optimized for GKE. Core: `agent-substrate/substrate` (Apache-2.0). GKE deployment tooling: `ai-on-gke/substrate-gke`. Docs: https://ate.dev / https://docs.cloud.google.com/kubernetes-engine/ai-ml/about-agent-substrate
- Positioned above Agent Sandbox: Agent Sandbox provides sandbox/warm-pool/snapshot primitives; Agent Substrate adds a higher-density control/data plane for large fleets of mostly-idle agents.

## Core model
- Decouples agent state from worker Pods: suspended actor snapshots stored, restored on demand onto shared warm Workers.
- Resources: **Actor** (agent instance), **ActorTemplate** (image/env/resources), **Atespace** (tenant boundary, not K8s namespace), **AccessPolicy** (owner/viewer/editor; separate from K8s RBAC), **EgressPolicy** (outbound allowlist + credential injection; default deny), **Worker** (sandbox), **WorkerPool** (pre-started idle workers).
- Lifecycle: route request to actor -> resume suspended actor onto worker with capacity (router waits/forwards after restore) -> execute -> app suspends idle actor (snapshot RAM+files, free worker share).
- Behaviors: worker sharing/multiplexing; request parking (503 on timeout/cap); app-controlled idle suspension (no auto-suspend; open network connections not preserved); revert to last snapshot / Tag saved snapshot copy (volumes not included).

## Security
- Zero-trust: actors treated as untrusted/mutually hostile.
- Sandbox: gVisor (`runsc`) or Cloud Hypervisor microVM (no plain Linux containers).
- Identity: per-actor SPIFFE X.509 cert; optional per-actor JWT minted by egress gateway.
- Secrets not in sandbox: `atenet-egress` injects credentials outside sandbox for approved outbound requests.
- Network: default-deny egress, no inbound except `atenet-router`, no lateral actor/control-plane access; egress gateway pluggable.

## Performance / status (vendor-reported)
- Google/README claims: sub-500ms resume, 500+ suspend/resume activations/sec, 10x higher density than standard container runtimes; 1000+ dormant agents/host (blog claim). Treat as vendor-reported.
- Status: repo README states 1.0 with API/CLI/config compatibility commitment; GKE blog (2026-09-15) states available on GKE for non-prod, GA production support via allowlist.

## Ecosystem / notes
- Related: Google AX (Agent Executor) control plane on top of Substrate; kagent uses Substrate; Nous Research/Hermes cited as design partner (Google blog). Filestore agent volumes provide optional RWX NFS for agent workspaces.
- Limits to note: GKE Standard >=1.37 (not Autopilot), no GKE Sandbox on Substrate node pools, no GPU passthrough into actor containers / gVisor can't snapshot live CUDA contexts, open connections not preserved across suspend, high-density kernel tuning needed.

## Sources
- https://docs.cloud.google.com/kubernetes-engine/ai-ml/about-agent-substrate
- https://cloud.google.com/blog/products/containers-kubernetes/agent-substrate-available-on-gke
- https://cloud.google.com/blog/products/containers-kubernetes/bringing-you-agent-sandbox-on-gke-and-agent-substrate
- https://github.com/agent-substrate/substrate
- https://github.com/ai-on-gke/substrate-gke
