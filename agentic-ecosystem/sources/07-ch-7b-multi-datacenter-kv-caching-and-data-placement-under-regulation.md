# Ch 7b — Multi-datacenter KV caching and data placement under regulation

[← Back to main report](#main)

## What the KV cache holds, and why regulation cares
Prefix KV blocks are the fastest reuse mechanism in the agentic stack: a hit skips prefill for a shared prompt prefix. But a cache block is not neutral storage. It is prompt text — and depending on the workload, PII, PHI, or trade secrets — persisted outside the request path, replicated to whichever datacenters the cache pool spans, and evicted on a schedule the serving system chooses, not the data subject. Regulation treats that persistence as processing: cross-jurisdiction replication is a transfer, retention is storage limitation, and erasure rights reach cache blocks like any other copy. Data placement inherits the same logic one level down: where vectors, audit logs, and long-term stores live is a compliance decision first and a performance decision second; the KV cache obeys whichever placement rule its store obeys.

## Placement rules that bind cache topology
<span class="figure-label">Ch 7b / Regulation → cache &amp; placement consequences</span>
| Binding rule | Effect on KV caching | Effect on data placement | Rack / infra consequence |
|---|---|---|---|
| GDPR Ch. V transfer restrictions (SCCs / adequacy) | Cross-border prefix sharing is a transfer; in practice pools stay jurisdiction-scoped | Vectors and stores pinned per jurisdiction; border egress gated | Per-jurisdiction cache pools; hit-rate loss at borders; egress gate sized for compliance, not just cost | reported |
| PIPL / DSL localization | Cache of defined-category prompts must not leave the jurisdiction | Domestic-only cache and store stacks | Duplicated pools and compute; sovereign-stack duplication multiplier | reported |
| HIPAA / BAA duties | PHI-bearing blocks only in BAA-covered cache; keys and metadata in scope | BAA-covered DCs only; deletion propagation to every copy | BAA inventory includes the cache tier; eviction/deletion logs are audit artifacts | reported |
| PCI-DSS segmentation | CHD never enters shared pools; scrub/tokenize before prefixing | Segmented environments for regulated prefixes | Exclusion lists; lower hit rate on regulated prefixes priced into TCO | reported |
| Sovereign cloud / air-gapped profiles | No cross-profile sharing at all; cold-start prefill cost | Fully isolated pools per profile | Duplicated capacity; no cross-border dedup; placement router becomes per-profile | estimate |
| Erasure rights (e.g. GDPR Art. 17) | Eviction is not erasure; deletion must reach every cached copy | Crypto-erasure (per-block keys) or deletion certificates | Eviction logging doubles as deletion-certificate evidence | estimate |
| Retention / TTL policy interaction | Cache TTL must not outlive the source copy | TTL alignment enforced across cache and store | Retention policy becomes a serving-system input, not a storage-only setting | estimate |
## Design consequences that recur

- **Jurisdiction-scoped cache pools.** No cross-border prefix sharing; hit rate drops at borders and TTFT/cost premiums follow. The [TCO calculator (App E)](../agentomics/tco-calculator.html#tco-calc) models ownership-vs-rental duplication but not cache hit-rate decay; treat the two multipliers together.
- **Placement-aware routing.** Route to the jurisdiction that holds the data (and its cache), not to the nearest DC; the routing table becomes a compliance artifact reviewed like a DPIA.
- **Content-light cache keys.** Salted content hashes or token-range identifiers limit PII at rest in the cache; cache keys and their timing become metadata needing their own retention policy.
- **Erasure propagation.** "It will expire" is not erasure: crypto-erasure via per-block keys or deletion certificates per evicted block, with eviction logs as the evidence trail (the same evidence pipeline the [applications compliance section](../applications/index.html#compliance-regulation-design) describes).
- **TTL alignment.** A cache that outlives its source copy inverts the deletion guarantee; TTLs are enforced across cache and store together.

<span class="figure-label">Ch 7b / Jurisdiction-scoped cache pools (routing + erasure path)</span>
<pre class="mermaid">
flowchart LR
  U[Agent request] --> R{Placement-aware router}
  R -->|in-jurisdiction hit| EU[(EU cache pool + store)]
  R -->|in-jurisdiction hit| CN[(Domestic cache pool + store)]
  EU --> EV{Eviction / erasure}
  CN --> EV
  EV -->|crypto-erasure certificate| AUD[(Audit store)]
  R -->|miss: prefill cost| P[Prefill compute]
</pre>
## Open questions

- Whether regulators treat cross-border KV cache replication as a transfer requiring transfer mechanisms, or as incidental processing. <span class="tag tag-unverified">unverified</span>
- Whether crypto-erasure of cache blocks will be accepted as erasure for data-subject-rights purposes. <span class="tag tag-unverified">unverified</span>
- How jurisdiction-scoped hit-rate decay prices into agentic TCO at scale (the App E calculator does not model it yet). <span class="tag tag-unverified">unverified</span>

<div class="takeaways">**Takeaways — Ch 7b**

- A KV cache block is user data at rest: regulation treats it as processing, transfer, and storage, so cache topology is a compliance surface before it is a performance surface.
- Jurisdiction-scoped pools, placement-aware routing, content-light keys, erasure propagation, and TTL alignment are the recurring design responses.
- The compliance cost shows up as hit-rate decay and duplicated capacity; model it with the App E TCO calculator, which does not yet include cache hit-rate decay.
</div>
<p>The hardware and software deltas these placement rules force across the whole stack are collected in [Ch 7c](#ch7c).

