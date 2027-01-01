# Medical use cases
This research does not constitute medical advice. Medical agents support qualified clinicians, researchers, administrators, and patients — they do not autonomously replace professional judgment. The shipped category in 2026 is **ambient clinical documentation**: scribes that draft notes from encounters, with clinician review and signing as the authorization boundary. Scaling barriers and clinician-interaction effects are studied in Nature npj Digital Medicine (s41746-026-02554-0, cited 25) <span class="tag tag-reported">reported</span>; a PMC review (PMC13052704) documents the documentation-process focus.

The dominant error class is now characterized: **omission** — information the encounter established that the note fails to record — and LLM judges systematically miss it because "judges verify presence, not absence" <span class="tag tag-reported">reported</span> (arXiv 2608.31016). That finding invalidates naive judge-based evaluation of scribes and is the strongest argument for clinician-in-the-loop audit in this domain.

Medical / Table 5 — benchmark landscape

<div class="tablewrap scrollmax freeze-first">
| Benchmark / resource | What it measures | Scale | Status | Source |
|---|---|---|---|---|
| PhysicianBench | physician tasks grounded in real EHR environments | not captured here | research (arXiv 2605.02240) | arXiv |
| TeleMedBench | multi-turn tool-use in telemedicine | 996 cases (579 public split; NEJM/BMJ case reports + MedEdPORTAL) | research (arXiv 2611.38796) | arXiv HTML |
| MedScribe | clinical SOAP note quality by section | leaderboard | vendor leaderboard (Vals AI) | vals.ai |
| MedConv / ACI-BENCH | multilingual clinical note generation | 300 encounters EN/DA/DE | research (arXiv 2610.08161) | arXiv |
| Omission-blindness study | judge reliability for omitted information | audit of published scribe audits | research (arXiv 2608.31016) | arXiv HTML |
</div>
Category boundaries that must stay separate: research, administration, clinical decision support, patient-facing information, imaging/document drafting, scheduling, coding/billing, triage support, and prospective clinical deployment. HIPAA/FDA/CE status is checked per product and jurisdiction before any claim; synthetic benchmark accuracy does not establish clinical safety or regulatory authorization. Privacy controls (PHI, minimum necessary, de-identification, data residency, access controls, audit) apply before any evaluation on real data.

<div class="takeaways"><strong>Takeaways — medical</strong>

- Ambient scribing is the shipped category; clinician review/signature is the authorization boundary, and omission is its dominant, judge-invisible error class.
- Benchmark accuracy (MedScribe, PhysicianBench, TeleMedBench) measures task performance, not clinical safety or regulatory authorization.
- Never invent patient outcomes, trials, approvals, or diagnostic performance; check applicable law before compliance claims.
</div>
