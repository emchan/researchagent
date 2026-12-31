# Ch 33 — How frontier labs disconnect agents from the internet and contain them: hardware VMs, userspace kernels, and proxy egress

How do the frontier labs actually run untrusted agent-generated code? The public record (vendor
engineering blogs, product docs, and the CSA's Oct 2026 containment-runtime survey) shows a
consistent layered pattern, with the *same* techniques arranged differently per surface:

1. **A hardware boundary where the lab hosts the execution** — a dedicated microVM per session
   (AWS Firecracker, Meta's per-user cloud VM, Anthropic's cloud sessions) or Google's userspace
   kernel (gVisor) for hosted code execution.
2. **An OS-level policy sandbox inside the boundary** — Seatbelt/bubblewrap/Landlock+seccomp on
   developer machines, where a VM would be too much friction; the same policy logic (filesystem
   allowlists, syscall filtering) runs in-guest on hosted surfaces.
3. **Default-deny network egress through a proxy** — the agent never gets a raw route out; traffic
   goes through a domain-allowlist proxy, a credential-injecting gateway, or a private VPC whose
   only exit is that gateway.
4. **Credentials kept outside the boundary** — surrogate/scoped tokens minted by a host-side
   service; the model context never sees real secrets.

`[not-checked]` marks internals no vendor publishes (e.g. Google Cloud Run sandboxes' isolation
mechanism); `[proprietary]` marks closed implementations described only by their external behavior.

## 43.1 The per-lab stacks

| Lab / product | Execution boundary | Network default | Credential handling | Openness |
|---|---|---|---|---|
| Anthropic claude.ai code execution | **gVisor container** on isolated infra, ephemeral per-session filesystem, server-side only | No user filesystem; connectors via proxy `[not-checked]` details | No local credentials (nothing runs on the user's machine) | gVisor is open (Apache-2.0); product `[proprietary]` |
| Anthropic Claude Code (local) | **OS sandbox**, no container: Seatbelt (macOS) / bubblewrap (Linux), open-sourced `sandbox-runtime`; optional dev container / VM / cloud session | **Deny by default**; egress only via a Unix-socket proxy to an outside proxy server with per-domain confirmation | Web variant: git token stays outside; proxy validates scoped credential + git op before attaching the real token | `sandbox-runtime` Apache-2.0 (github.com/anthropics/sandbox-runtime) |
| OpenAI Codex (local CLI) | **OS sandbox**, not VM/container: Seatbelt (macOS), Landlock+seccomp (Linux); explicitly "instead of moving computation to a separate environment" | `:workspace` profile: **network disabled** (default); alternatives: full access, or proxy-restricted | `[not-checked]` — not described in public docs | CLI Apache-2.0 |
| OpenAI Agents API (hosted) | OpenAI-hosted sandbox environment | Policy-driven: `enabled` (default unless template policy), `disabled`, or `restricted` (allowlisted domains only) | `[not-checked]` | `[proprietary]` |
| OpenAI training environment (internal agents) | **Lightweight microVMs** per agent + sandboxes + monitoring + network/cloud perimeters | Restricted outbound; indirect routes via host services also blocked; offline search index / web cache inside the logical sandbox | Internal service credentials fenced by perimeter `[not-checked]` details | `[proprietary]`; documented in OpenAI's Oct 2026 training-security post |
| Google Gemini CLI (local) | Choice: macOS Seatbelt profiles, Docker/Podman container, **gVisor (`runsc`)**, LXC; sandbox off by default, `-s` to enable | `tools.sandboxNetworkAccess` defaults **false**; container joins internal network when off or proxied; Seatbelt `-proxied` profiles route via proxy | API key passed in (readable by sandboxed shell) — a documented gap (see §43.3) | Open source (Apache-2.0) |
| Google Cloud Run sandboxes (hosted) | `[not-checked]` — mechanism not disclosed | **Deny** | Withholds env vars and metadata server | `[proprietary]`; public preview (per CSA survey) |
| Google GKE Sandbox / Agent Sandbox | RuntimeClass choice: **gVisor or Kata (microVM)** per pod | Cluster network policy | Kubernetes-native | gVisor/Kata Apache-2.0; SIG Apps controller evolving |
| AWS Bedrock AgentCore Runtime (hosted) | **Firecracker microVM per session** (dedicated CPU/memory/filesystem; terminated + memory sanitized at session end; sessions start <2s P75) | VPC default has **no internet path**; patterns range public-endpoint → VPC → PrivateLink → isolated VPC with VPC endpoints only | Strands Box gateway **injects credentials outside the microVM**; agent never holds tool secrets | `[proprietary]` service; Firecracker Apache-2.0 |
| AWS Strands Box (in-guest policy layer) | Kernel-confined agent inside the AgentCore microVM; Dogwood policy engine decides every file path, command, HTTP request (host/method/path) and MCP tool call | Default deny; allowed requests re-routed to AgentCore gateway passthrough targets, signed with the runtime role | Gateway holds credentials outside the microVM; private-VPC mode makes the gateway the only exit | `[proprietary]` |
| Meta Muse (hosted) | **Per-user cloud VM**; inside it a `systemd-nspawn` runtime cell (root mapped to unprivileged host UID 131072, filtered syscalls — no `io_uring`, no `CAP_SYS_PTRACE`/`CAP_NET_ADMIN`, own rootfs, virtual NIC) | `proxy-only` default: new host/port/protocol stops for approval; `restricted` = no network; `unrestricted` opt-in | **Sentinel** (host-side) decides every connector/network action; `hatch-authd` mints surrogate tokens — model never sees real credentials | `[proprietary]`; nanoMuse local variant uses bubblewrap per call |
| Meta Muse (local variant) | Per-call **bubblewrap** namespaces ([nanoMuse](https://nano-muse.github.io/docs/sentinel)) | No network unless the call is assessed as needing it (network binary/URL/import detection) | Surrogate tokens (same Sentinel design) | `[proprietary]` core |

## 43.2 Are hardware VMs used? Yes — exactly where the lab runs the code

| Boundary type | Used by | Why there |
|---|---|---|
| **MicroVM (hardware virtualization, own guest kernel)** | AWS AgentCore (Firecracker per session), Meta Muse (per-user VM), Anthropic cloud sessions, OpenAI internal training agents, Kata-on-Kubernetes deployments, E2B | Strongest boundary: escape needs guest-kernel **and** hypervisor break; session density still adequate (~125 ms Firecracker boot, <2s cold start in AgentCore) |
| **Userspace kernel (gVisor Sentry)** | Anthropic claude.ai code execution, Google GKE Sandbox option, Modal | Near-container density/startup with syscall interception in memory-safe Go; no guest kernel to patch; weaker than a VM if the Sentry itself is compromised (but Sentry runs under seccomp with a tiny host-syscall surface) |
| **OS sandbox (shared host kernel)** | Claude Code local, Codex local, Gemini CLI Seatbelt mode, nanoMuse | Zero deployment friction on developer machines; the boundary is namespaces/seccomp/Landlock/Seatbelt — a host-kernel bug can break it (ch. 42) |
| **Plain container (shared kernel)** | Gemini CLI Docker mode (default), Cloudflare Sandboxes | Cheapest; acceptable only for semi-trusted code |

The pattern: **hosted execution trends to microVMs; local execution trends to OS sandboxes.**
Nobody uses a full QEMU VM per agent session (too slow/heavy); the microVM (Firecracker-class,
minimal device model) is the VM shape that fits agent session lifetimes.

## 43.3 How the internet gets disconnected

Four mechanisms recur, in increasing strength:

1. **No route:** private VPC / internal container network with no NAT (`--containment private-vpc`,
   AgentCore VPC patterns, Gemini CLI internal network, Meta `restricted`). Simple, absolute — and
   brittle when the agent legitimately needs one API.
2. **Proxy with allowlist:** all egress via a proxy outside the sandbox (Anthropic's Unix-socket
   proxy, Codex's proxy-restricted profile, Gemini `*-proxied` Seatbelt profiles, Box egress proxy).
   Per-domain (sometimes per-host/method/path) confirmation; breaks direct exfiltration and
   dependency downloads alike unless allowlisted.
3. **Credential-injecting gateway:** the proxy doesn't just filter, it *authenticates* — tool
   credentials live in the gateway (AgentCore gateway, Anthropic's git-token proxy, Meta's
   Sentinel/hatch-authd surrogate tokens). Even a fully escaped agent has no secrets to steal.
4. **Domain-policy network access on hosted APIs:** OpenAI Agents API `network.access =
   enabled|disabled|restricted` with `allowed_domains` — the managed-service version of (2).

Documented gap (Gemini CLI): the agent's own API traffic and the sandboxed code's traffic share the
same authenticated path, so a deny-by-default policy that lets the agent work also lets its shell
commands exfiltrate (GitHub issue #23136). Anthropic's web design avoids this by keeping credentials
outside; AWS avoids it by injecting at the gateway. This asymmetry is the current frontier of
containment design.

## 43.4 What this means for fleet design (this atlas)

- **Pin the substrate when comparing capability scores** (ch. 42): a score earned under bubblewrap
  is not comparable to one earned under Firecracker, because the reachable action space differs.
- **Budget for egress policy, not just sandboxing:** the proxy/gateway layer decides real fleet
  friction (dependency downloads, MCP tool calls, git ops) — allowlists are an operational cost line.
- **Credentials outside the boundary is the non-negotiable:** every mature design above (Anthropic,
  AWS, Meta) keeps real secrets out of the agent's reach even when the sandbox is bypassed; designs
  that pass keys in (Gemini CLI local mode) are the ones with documented exposure.
- **Normative direction agrees:** Canada's Nov 2026 technical guidelines for AI agent containment
  recommend default-deny network isolation, isolated VM networks (nftables/eBPF/user-mode networking
  with `restrict=on`), hardware-isolated VMs, and defense-in-depth across privilege domains — i.e.
  the same layering the labs already ship.

## References

- Anthropic: "How we contain Claude across products" (anthropic.com/engineering, 2026-05-25); "Making Claude Code safer with sandboxing" (2025-10-20); Claude Code docs (code.claude.com/docs/en/agent-sdk/secure-deployment, sandbox-environments).
- OpenAI: "Inside the Codex sandbox" (openai.com/index, 2026-11-18); "Securing our frontier model training environment" (2026-10-23); Agents API hosted-sandbox docs (network.access policy).
- Google: Gemini CLI sandbox docs (geminicli.com/docs/cli/sandbox, configuration reference); GitHub issue #23136 (agent/API traffic indistinguishability); gVisor docs (gvisor.dev).
- AWS: Bedrock AgentCore Runtime docs (sessions/microVM lifecycle, VPC patterns, security best practices); "Deploy AI agents with layered, policy-governed isolation using Strands Box" (aws.amazon.com/blogs, 2026-12-08); Firecracker project (Apache-2.0).
- Meta: "How We Built Safety Into Muse" (research.meta.ai, 2026-09-08); Muse permissions docs (sandbox-network modes); nanoMuse Sentinel docs.
- CSA: "Agent Containment Runtimes Compared" (labs.cloudsecurityalliance.org, 2026-10-27) — cross-vendor table incl. Cloud Run sandboxes, E2B, Docker Sandboxes, Cloudflare, Fly Sprites.
- ISED Canada: "Technical Guidelines for AI Agent Containment" (2026-11-16).
- `[not-checked]` / `[proprietary]` marks follow the atlas evidence discipline (never invented internals).
