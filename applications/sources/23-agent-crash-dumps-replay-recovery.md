# Crash dumps, record-and-replay, and state recovery for AI coding agents

## The one-sentence idea

"Save and restore the failed program state" means two different things for a coding agent —
the dump of the *crashed program under test* (which agents increasingly analyze through tools)
and the *agent's own execution state* (which a 2025–26 wave of record-and-replay /
checkpoint-restore tooling now saves and restores to reproduce and branch failures) — while
*training* uses neither, only text transcripts.

## Training uses text, not memory images

Coding agents are trained (SFT / RL) on trajectories: prompt → completion → tool call →
observation. The "failed program state" the model sees during training is *textual* — stderr,
stack traces, failing-test output, compiler errors — never a raw core dump or heap image. So the
answer for the training side is **no**: there is no crash-dump save/restore in the training loop
itself. The closest training-adjacent work is *crash-consistency testing of agent workloads*
(PromptCrash, arXiv 2612.18011), which explores the crash state space of agentic file-system +
runtime layers to check the agent's files survive a crash — but that is evaluating the harness,
not feeding dumps to the model.

## Use-time layer 1: the crashed *program's* dump

This is the literal "save and restore a crash dump to look at a failed program state," and it is
 becoming a real agent capability via tools rather than by the agent reading memory directly:

- **AutoCrashFL** (SAP HANA, >35 MLoC; Kang 2026): an LLM agent that localizes crash root causes
  from *only the crash dump + source repo* — 30% of crashes localized at top-1 vs 17% baseline.
- **netcore-lldb** (MCP server): points Claude Code at a Linux container/remote holding a .NET
  dump and drives `lldb` + SOS, answering "why did this crash?" with file-and-line citations.
- **AI-assisted dump workflows** (Meziantou 2026; bytesavant 2026): a fixed collector runs
  `dotnet-dump analyze -c ...` commands and writes numbered evidence items, so the agent reads a
  *report* instead of an interactive shell; `DOTNET_DbgMiniDumpType` (Mini/Heap/Triage/Full)
  decides how much memory is captured — a Full dump is needed for some questions.
- **VS Code Copilot "debug a runtime failure with an agent"**: capture runtime evidence (stack
  trace, log file, browser console, failing test) and the agent forms ranked hypotheses + suggests
  breakpoints/logpoints. Evidence is text, but the loop is "restore the failing state, inspect, fix."

The common shape: the *dump* is the ground truth, a deterministic tool walks it, and the agent
reasons over the tool's text output. The agent never holds the memory image.

## Use-time layer 2: the *agent's own* state (record-and-replay / checkpoint)

The newer and faster-moving frontier is saving/restoring the **agent's execution state** so the
agent's own failures become reproducible, rewound, and branchable. The motivating problem is that
an LLM agent's failure is hard to reproduce: inference is not bitwise reproducible, tools read
changing state, and a multi-step trajectory a re-run rarely repeats. The fix is to record the
**nondeterministic boundaries** and replay deterministically:

| System | What it saves / restores | Mechanism |
| --- | --- | --- |
| **agentrr** (ip174 / prhks) | every LLM call, tool call, clock read, RNG draw | record boundaries once, replay the deterministic glue offline, halt on divergence — "rr / time-travel for agents" |
| **Chronicle** (ACL 2026 Realm) | nondeterministic boundaries as immutable envelopes | *cut-point replay*: serve a subset from record, run the complement live with new code → turns an incident into a CI regression test (23 µs/crossing, bit-stable) |
| **AgentRewind** (arXiv 2608.14380) | aligned checkpoints of agent context + controlled environment | rewind to an earlier checkpoint, resume with agent-generated "rewind memory" |
| **LangGraph checkpointers** | graph state at each super-step (threaded) | time-travel, fork a checkpoint to explore alternative trajectories, fault-tolerant restart |
| **Chidori** | the call log (pins `Date`, seeds RNG, logs every side effect) | replay with zero LLM round trips, exact + cheap |
| **Crab** (experimental runtime) | the *actual sandbox*: filesystem snapshot F_n + process dump P_n | runc + CRIU + ZFS consistent savepoints at turn boundaries; two-plane recovery (durable control plane + sandbox data plane) |
| **Daytona** | full sandbox snapshots as search states | Go-Explore-style: restore an intermediate machine state to branch a new trajectory (24/24 recovered; on a task whose progress lived outside git, 4/5 solved vs 0/5 for git-diff restore) |

Two research results quantify why this matters:

- **Session-state recovery** (arXiv 2612.00477): restoring a conversation snapshot *that includes
  tool results* recovers **losslessly at every crash depth** (same outcome, token count, and LLM
  call sequence); without it, recovery only passes 78% of TauBench / 95% of AppWorld and costs
  22–25% more tokens, growing the later the crash occurs.
- **SynDebug** (EMNLP 2026 Findings), *Deterministic Trace Replay* for multi-agent systems: serial
  MASs replay by fixing seeds + zero-temperature sampling (SWE-agent 97.87% trajectory
  reproduction); parallel MASs need snapshot-and-restore of runtime context (M1/GAIA 72.84% vs
  4.94% for sequential-style replay) — reproduction fidelity depends on the control-flow
  architecture.

## The punchline: deterministic state is the difference between can and cannot debug

Undo's experiment (2025) gave two leading AI coding agents a non-trivial use-after-free that
crashes GDB. **With a deterministic recording (time-travel) of the execution, both agents
diagnosed it perfectly on the first attempt; without it — even allowed to add logging, recompile,
and re-run — they failed every time.** The agents traced the recording, followed the offending
object's address through the save/restore sequence, and pinpointed the use-after-free. This is the
crux: the failed *program state* (and the agent's own state) is what makes a hard failure
reproducible; text description alone is not.

## So, does the practice exist?

- **Training:** no — text transcripts only; crash dumps are not training data.
- **Debugging the program under test:** increasingly yes, via dump-walking tools (AutoCrashFL,
  netcore-lldb, dotnet-dump collectors) that the agent drives; the dump is saved, analyzed, and
  reasoned over.
- **Reproducing the *agent's* failures:** yes, and this is the active 2025–26 frontier —
  record-and-replay at nondeterministic boundaries (agentrr, Chronicle), checkpoint/restore of
  agent + sandbox state (AgentRewind, LangGraph, Chidori, Crab, Daytona), with measured
  lossless-recovery and branch-from-snapshot results. Mainstream coding agents still mostly
  capture *text* evidence (stack traces, logs, failing tests); full state save/restore is emerging
  tooling around them, not a default feature yet.

<div class="takeaways"><strong>Takeaways — Ch 18</strong>
<ul>
<li>Training saves text transcripts, not memory crash dumps; the model's view of a failure is stderr/tracebacks/failing tests.</li>
<li>"Crash dump" splits in two at use time: the crashed program's dump (analyzed via tools) and the agent's own execution state (record-and-replay / checkpoint).</li>
<li>Record-and-replay works because the LLM call is the only irreducible nondeterminism; record the boundaries and the deterministic glue replays forever, offline (agentrr, Chronicle).</li>
<li>Checkpoint/restore of agent + sandbox state makes failures reproducible and branchable: lossless recovery when tool results are in the snapshot (2612.00477); snapshot-restore beats sequential replay for parallel MASs (SynDebug); branch-from-snapshot beats git-diff restore when progress lives outside git (Daytona).</li>
<li>Dump-walking agents (AutoCrashFL, netcore-lldb, dotnet-dump collectors) read a tool's text report, never the memory image; dump type (Mini/Heap/Triage/Full) bounds what can be answered.</li>
<li>The Undo experiment is the proof: with a deterministic recording the agents fixed a GDB use-after-free first try; without it they failed every time.</li>
</ul></div>

- **Sources (orientation):**
- agentrr (<a href="https://github.com/ip174/agentrr">github.com/ip174/agentrr</a>, <a href="https://github.com/prhks/agentrr">github.com/prhks/agentrr</a>)
- Chronicle (ACL 2026 Realm, aclanthology.org/2026.realm.1.71)
- AgentRewind (arXiv 2608.14380)
- "Measuring Session State Recovery for Crashed LLM Agents" (arXiv 2612.00477)
- PromptCrash (arXiv 2612.18011)
- SynDebug / "Causal Attribution Meets Impact-aware Verification" (EMNLP 2026 Findings)
- AutoCrashFL (SAP HANA, coinse 2026)
- netcore-lldb (<a href="https://github.com/cadneowl/netcore-lldb">github.com/cadneowl/netcore-lldb</a>)
- Meziantou "Analyzing a .NET crash dump with an AI agent" (2026-11)
- bytesavant "From Crash Dump to Root Cause" (2026-07)
- VS Code docs "Debug a runtime failure with an agent and the debugger"
- Undo.io "We Let AI Debug a GDB Crash" (2025-11)
- Crab agent-sandbox turn checkpoint/restore (Ra13s technical-knowledgebase)
- Daytona "Searching Over Sandbox States" (2026-09)
- LangGraph checkpointers docs
- Chidori "Checkpoint & Replay"
- "Record and Replay Methods for SE Reproducibility" (ACM REP 2026, rr/Flashback/DoublePlay taxonomy).
- **Cross-links:** academy ch17 (agent harnesses), ch11 (gVisor/UML isolation), llm numerics note (non-associativity → why replay must record, not re-sample), hwaccel hw-dependent-bugs note (timing races need recording).