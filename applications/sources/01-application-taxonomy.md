# Application taxonomy + realistic workflows
Applications are classified on two axes: **deployment status** (shipped product / pilot / research prototype / proposed) and **decision stakes** (whether an incorrect action is reversible, whether a human is in the approval loop, and whether the domain is regulated). The taxonomy below keeps the seven domains this project owns distinct from the infrastructure layer owned by [agentic-ecosystem](../agentic-ecosystem/index.html).

Application taxonomy / Table 2 — status × stakes

<div class="tablewrap scrollmax freeze-first">
| Domain | Shipped | Pilot | Research prototype | Proposed | Irreversible-action risk | Human gate typical |
|---|---|---|---|---|---|---|
| Financial risk | yes (banks, payments) | yes | yes | yes | high (payments, credit) | mandatory for irreversible steps |
| Customer support | yes | yes | yes | yes | medium (refunds, account changes) | confirmation before sensitive actions |
| Medical | yes (documentation/admin) | yes | yes (CDS, imaging) | yes | high (patient safety) | clinician signs everything |
| Deep research | yes | yes | yes | yes | low–medium (cited output) | review of citations/claims |
| Hardware design (RTL) | limited | yes | yes | yes | high (tapeout cost) | expert review + formal checks |
| Coding agents | yes | yes | yes | yes | medium (merged code) | PR review; CI gates |
| Security-bug finding | vendor tooling | yes | yes | yes | high (disclosure) | maintainer validation; responsible disclosure |
</div>
A realistic workflow in every domain follows the same spine — *gather evidence → analyze → challenge assumptions → test sensitivity → produce supported conclusions → route exceptions and irreversible decisions to accountable humans* — with the domain-specific correctness checks inserted at each step. The two worked flow diagrams below (financial risk, security bugs) show the pattern; the per-domain sections give the checks.

Application taxonomy / Figure 1 — financial-risk workflow (human gates marked)

<div class="chart-wrap">
<svg viewBox="0 0 860 210" class="svg-chart" role="img" aria-label="Financial risk agent workflow: gather evidence, analyze, challenge assumptions, test sensitivity, conclude, human escalation">
<defs><marker id="arr1" markerWidth="8" markerHeight="8" refX="7" refY="3" orient="auto"><path d="M0,0 L7,3 L0,6 z" fill="currentColor"/></marker></defs>
<g font-size="11" fill="currentColor">
<rect x="8" y="60" width="118" height="54" rx="8" fill="var(--panel2)" stroke="var(--line)"/><text x="67" y="82" text-anchor="middle">Gather evidence</text><text x="67" y="98" text-anchor="middle" font-size="9" fill="var(--muted)">txns, policies, lineage</text>
<rect x="150" y="60" width="118" height="54" rx="8" fill="var(--panel2)" stroke="var(--line)"/><text x="209" y="82" text-anchor="middle">Analyze</text><text x="209" y="98" text-anchor="middle" font-size="9" fill="var(--muted)">model selection</text>
<rect x="292" y="60" width="118" height="54" rx="8" fill="var(--panel2)" stroke="var(--line)"/><text x="351" y="82" text-anchor="middle">Challenge</text><text x="351" y="98" text-anchor="middle" font-size="9" fill="var(--muted)">assumptions</text>
<rect x="434" y="60" width="118" height="54" rx="8" fill="var(--panel2)" stroke="var(--line)"/><text x="493" y="82" text-anchor="middle">Test sensitivity</text><text x="493" y="98" text-anchor="middle" font-size="9" fill="var(--muted)">scenarios</text>
<rect x="576" y="60" width="118" height="54" rx="8" fill="var(--panel2)" stroke="var(--line)"/><text x="635" y="82" text-anchor="middle">Conclude</text><text x="635" y="98" text-anchor="middle" font-size="9" fill="var(--muted)">supported memo</text>
<rect x="718" y="52" width="130" height="70" rx="8" fill="color-mix(in srgb,var(--bad) 12%,var(--panel2))" stroke="var(--bad)"/><text x="783" y="78" text-anchor="middle" font-weight="700">HUMAN GATE</text><text x="783" y="94" text-anchor="middle" font-size="9">irreversible / regulated</text><text x="783" y="108" text-anchor="middle" font-size="9" fill="var(--muted)">accountable human</text>
<path d="M126,87 L150,87" stroke="currentColor" marker-end="url(#arr1)"/>
<path d="M268,87 L292,87" stroke="currentColor" marker-end="url(#arr1)"/>
<path d="M410,87 L434,87" stroke="currentColor" marker-end="url(#arr1)"/>
<path d="M552,87 L576,87" stroke="currentColor" marker-end="url(#arr1)"/>
<path d="M694,87 L718,87" stroke="var(--bad)" stroke-width="2" marker-end="url(#arr1)"/>
<path d="M783,122 L783,160 L67,160 L67,114" stroke="var(--muted)" stroke-dasharray="4 3" fill="none" marker-end="url(#arr1)"/>
<text x="420" y="176" text-anchor="middle" font-size="9" fill="var(--muted)">exceptions routed back; audit log every hop</text>
</g></svg>
</div>
Application taxonomy / Figure 2 — security-bug find→disclose pipeline

<div class="chart-wrap">
<svg viewBox="0 0 860 190" class="svg-chart" role="img" aria-label="Security bug pipeline: find, verify independently, triage, patch, regression-test, disclose, remediate">
<defs><marker id="arr2" markerWidth="8" markerHeight="8" refX="7" refY="3" orient="auto"><path d="M0,0 L7,3 L0,6 z" fill="currentColor"/></marker></defs>
<g font-size="11" fill="currentColor">
<rect x="8" y="56" width="108" height="52" rx="8" fill="var(--panel2)" stroke="var(--line)"/><text x="62" y="78" text-anchor="middle">Find</text><text x="62" y="94" text-anchor="middle" font-size="9" fill="var(--muted)">sandboxed, authorized</text>
<rect x="140" y="56" width="108" height="52" rx="8" fill="var(--panel2)" stroke="var(--line)"/><text x="194" y="78" text-anchor="middle">Verify</text><text x="194" y="94" text-anchor="middle" font-size="9" fill="var(--muted)">independent PoC</text>
<rect x="272" y="56" width="108" height="52" rx="8" fill="var(--panel2)" stroke="var(--line)"/><text x="326" y="78" text-anchor="middle">Triage</text><text x="326" y="94" text-anchor="middle" font-size="9" fill="var(--muted)">severity, reachability</text>
<rect x="404" y="56" width="108" height="52" rx="8" fill="var(--panel2)" stroke="var(--line)"/><text x="458" y="78" text-anchor="middle">Patch</text><text x="458" y="94" text-anchor="middle" font-size="9" fill="var(--muted)">minimal diff</text>
<rect x="536" y="56" width="108" height="52" rx="8" fill="var(--panel2)" stroke="var(--line)"/><text x="590" y="78" text-anchor="middle">Regression</text><text x="590" y="94" text-anchor="middle" font-size="9" fill="var(--muted)">tests + reattack</text>
<rect x="668" y="48" width="180" height="68" rx="8" fill="color-mix(in srgb,var(--bad) 12%,var(--panel2))" stroke="var(--bad)"/><text x="758" y="72" text-anchor="middle" font-weight="700">Disclose + remediate</text><text x="758" y="88" text-anchor="middle" font-size="9">responsible; maintainer owns</text><text x="758" y="102" text-anchor="middle" font-size="9" fill="var(--muted)">human review mandatory</text>
<path d="M116,82 L140,82" stroke="currentColor" marker-end="url(#arr2)"/>
<path d="M248,82 L272,82" stroke="currentColor" marker-end="url(#arr2)"/>
<path d="M380,82 L404,82" stroke="currentColor" marker-end="url(#arr2)"/>
<path d="M512,82 L536,82" stroke="currentColor" marker-end="url(#arr2)"/>
<path d="M644,82 L668,82" stroke="var(--bad)" stroke-width="2" marker-end="url(#arr2)"/>
<text x="430" y="150" text-anchor="middle" font-size="9" fill="var(--muted)">detection scales; verification, triage, patching, and final remediation remain the bottleneck (anthropics defending-code guide)</text>
</g></svg>
</div>
<div class="takeaways"><strong>Takeaways — taxonomy</strong>

- Status labels (shipped/pilot/research/proposed) matter more than domain labels: the same domain spans all four statuses simultaneously.
- Every domain's workflow ends at a human gate for irreversible actions; the gate's design (confirmation, audit, rollback) is the deployment risk.
- The find→verify→triage→patch→disclose pipeline shows the general pattern: detection scales, verification does not.
</div>
