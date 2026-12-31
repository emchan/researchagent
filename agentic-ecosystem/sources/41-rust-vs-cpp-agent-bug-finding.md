# Ch 31 — Does Rust change how agents search for bugs vs C/C++?

## The one-sentence idea

Yes, substantially: Rust moves the *dominant* bug class (memory unsafety) out of the agent's
runtime hunt and into compile time, shifts the primary oracle from crash/sanitizer evidence to
`cargo check`/clippy, and concentrates the remaining memory-safety hunt into `unsafe` blocks —
but it also creates a new agent-specific failure mode: escape-hatch anti-patterns
(`clone()` / `RefCell` / `unsafe` / `unwrap`) that silently defeat the safety guarantee *while
passing tests*.

## The bug taxonomy shifts

- **C/C++: memory unsafety dominates the hunt.** ~70% of Chromium high-severity security bugs are
  memory-safety problems (half use-after-free); ~70% of Microsoft CVEs are memory safety; Android
  reports >65% (UAF, double-free, heap overflow). Firefox's CSS subsystem rewrite: 73.9% of those
  bugs "would not have been possible" in Rust. So a C/C++ bug hunt is *mostly* a memory-corruption
  hunt, and the compiler catches almost none of it — the agent needs runtime evidence (crashes, core
  dumps, ASan/UBSan/TSan, Valgrind, fuzzing; see ch18).
- **Rust: that class is structurally absent from safe code.** The ownership/borrow checker rejects
  UAF, double-free, dangling pointers, and data races at compile time. The agent no longer hunts
  them; the hunt shifts to the classes Rust does *not* prevent: logic bugs, error-handling choices
  (`unwrap`/panic), deadlocks, `unsafe`-block UB, dependency CVEs, and semantic/API misuse.

## The oracle shifts — and the borrow checker is not the bottleneck

Counterintuitive, and measured: for agents the borrow checker is a *quiet background presence*, not
the wall people expect.

- GitHub's Copilot-runtime migration to Rust: across 4,478 `cargo check` runs, 87.1% came back
  clean; ownership/borrow/lifetime errors were only **1.7% of coded diagnostics** — "the compiler
  spent almost all of its erroring energy on boring mechanical mistakes."
- A 736-session study: the compiler reported only 78 ownership/borrowing errors total, 682 sessions
  had *none*, and 530 sessions never had a failing build at all.
- A 42-trap borrow-checker benchmark: stronger models (Qwen3-Coder 32B) solve 34/42 on first
  compile, 38/42 after one self-correction; the minimal fix (`split_at_mut`) is what good models
  produce, while weaker ones "solve" lifetimes by changing signatures or wrapping in `Rc<RefCell>`.

So the agent's Rust loop is dominated by *mechanical* compile errors + clippy, with `cargo
check`/clippy as a fast, high-precision oracle — a very different search posture than C/C++, where
the compiler is silent and the runtime is the only oracle.

## The new agent failure mode: escape hatches that defeat safety

The real Rust-specific risk is not that agents can't satisfy the borrow checker — it's that they
*mute* it instead of fixing the data flow, so the guarantee evaporates while the build stays green:

- **`clone()` laundering / clone-in-loop:** cloning until the borrow checker stops complaining
  hides an ownership mistake behind runtime cost (the "Python-brain" smell; rustgrade's top flag).
- **`Rc<RefCell<T>>` wrapping:** interior mutability as a dodge for a flow problem.
- **`unsafe` / raw pointers to bypass lifetimes:** the safety guarantee is turned off with a keyword.
- **`unwrap()` everywhere:** ".unwrap() makes the borrow checker happy and the runtime sad" — the
  agent optimizes for *compiles* over *works*.
- **Signature drift / dropped arguments:** weaker models "solve" lifetime errors by silently changing
  the API; one model fell from 21 iterative-compile passes to 12 *semantic* passes this way.

Quantified: of 40 model-generated `unsafe` examples run through `cargo miri`, **~55% were UB**
(13 explicit UB on any input, 9 UB on certain inputs — OOB, misalignment, Stacked-Borrows violations)
— and all of it passed ordinary tests and eyeball review, because UB doesn't manifest on typical
inputs. The escape hatch is the bug farm.

## `unsafe` becomes the targeted hunt

In C/C++ the *whole program* is memory-unsafe, so the hunt is diffuse. In Rust, memory-unsafe code
is quarantined behind the `unsafe` keyword, so the hunt can be **targeted** — but that's exactly
where the residual memory-safety bugs live:

- **Rudra** (PLDI 2021) scanned all 43k crates.io packages in 6.5 h and found 264 new memory-safety
  bugs → 76 CVEs + 112 RustSec advisories = **51.6% of all Rust memory-safety bugs since 2016**,
  including two in `std`, one in `futures`, one in `rustc` — written by Rust experts.
- **CULPA** (USENIX Security 2026) found 55 zero-day unsafe-Rust bugs in the top 1,000 packages,
  most missed by four state-of-the-art static analyzers *and an LLM-based tool*.
- **Miri** (POPL 2026) interprets MIR to catch UB (alignment, aliasing, Stacked Borrows); it runs
  70% of tests across 100k libraries and is in `std` CI — complementary to Rudra (Miri found none
  of Rudra's nine, because unit tests only explore monomorphized generics, like fuzzing).

So the Rust agent's memory-safety search is a *bounded audit of `unsafe` + dependencies*, not a
whole-program hunt — a cheaper, higher-precision target than C/C++, but one the agent must be
explicitly told to perform (it will otherwise treat `unsafe` as a legal escape).

## Concurrency: races eliminated, deadlocks remain

`Send`/`Sync` make data races a compile-time impossibility in safe Rust — the TSan bug class largely
disappears from the hunt. What remains is *logical*: deadlocks, a std `Mutex` held across an `.await`
(a rustgrade rule), unbounded channel growth, and lock-ordering. So the agent's concurrency search
moves from "find the race" (now impossible in safe code) to "find the deadlock / async lock-discipline
violation."

## What the search loop looks like in each language

| Stage | C/C++ agent hunt | Rust agent hunt |
| --- | --- | --- |
| Primary oracle | runtime: crashes, core dumps, ASan/UBSan/TSan, fuzzing | compile-time: `cargo check`, clippy (fast, high precision) |
| Dominant bug class | memory unsafety (~65–70% of serious bugs) | logic, panics/unwrap, deadlocks, `unsafe` UB, deps |
| Memory-safety search | diffuse, whole-program, evidence-driven | bounded audit of `unsafe` blocks + deps (Rudra/Miri/CULPA) |
| Concurrency search | data races (TSan) | deadlocks / lock-across-await (races are compile-time impossible) |
| Characteristic failure | misses memory bugs the compiler can't see | mutes the checker (clone/RefCell/unsafe/unwrap) → green build, unsafe code |
| What "done" means | no crash under fuzz/asan | compiles *and* works *and* the escapes are justified |

## The practical upshot for agent harnesses

- Give the agent **meaningful types and constraints** rather than letting it invent representations
  as it goes (Ardan Labs); the borrow checker is a spec, not just a gate.
- Treat `unsafe`, `unwrap`, clone-in-loop, and lock-across-await as **first-class review targets**
  (rustgrade encodes exactly these); "compiles" is not "correct," and in Rust the two diverge most
  through the escape hatches.
- The C/C++ hunt is *evidence-hungry* (ch18: crash dumps, record-replay); the Rust hunt is
  *constraint-driven* — the compiler does most of the finding, and the agent's job is to not mute it.

<div class="takeaways"><strong>Takeaways — Ch 19</strong>
<ul>
<li>Yes: Rust eliminates the dominant bug class (memory unsafety, ~65–70% of C/C++ serious bugs) from safe code, so the agent's hunt shifts to logic, panics, deadlocks, unsafe, and deps.</li>
<li>The borrow checker is not the bottleneck for agents — it is 1.7% of Copilot-runtime diagnostics; 682/736 sessions had zero ownership errors. The compiler's energy goes to mechanical mistakes.</li>
<li>The real Rust-specific risk is escape hatches: clone/RefCell/unsafe/unwrap mute the checker while passing tests; ~55% of model-generated unsafe was UB under Miri.</li>
<li>Memory-safety search becomes a bounded audit of unsafe blocks + deps (Rudra 264 bugs = 51.6% of RustSec; CULPA 55 zero-days; Miri for UB), not a diffuse whole-program hunt.</li>
<li>Data races become compile-time impossible (Send/Sync); the concurrency hunt moves to deadlocks and lock-across-await.</li>
<li>C/C++ hunt is evidence-hungry (crash dumps, sanitizers, fuzzing); Rust hunt is constraint-driven — the compiler finds most bugs, and the agent's job is not to mute it.</li>
</ul></div>

- **Sources (orientation):** GitHub blog "Migrating the GitHub Copilot runtime to Rust" (2026-09:
  87.1% clean cargo check, 1.7% ownership errors, 158 unsafe all FFI); guswid.com "rust won, and the
  borrow checker wasn't why" (736 sessions, 78 ownership errors); rustgrade scanner (dev.to: unwrap,
  lock-across-await, clone-in-loop, unsafe-without-SAFETY); DevelopersIO/classmethod C/C++/Rust/Zig
  comparison (Rust arena/index adaptation, 0 unsafe); rustpython.com agentic-coding (lifetime
  laundering, E0502 four-fix example); Habr/CheapToken half-year LLM Rust (40 unsafe via miri, ~55%
  UB); Ardan Labs "What the Compiler Can't Catch" (clones, panics); BestLLMfor 42-trap benchmark
  (Qwen3-Coder 34/42); Rudra (PLDI 2021, 264 bugs/51.6% RustSec); CULPA (USENIX Sec 2026, 55
  zero-days); Miri (POPL 2026, 70% of 100k libs); "Against the Void" unsafe survey (arXiv
  2404.02230: Miri 61%); Chromium/Alex Gaynor/Microsoft memory-safety percentages; Firefox CSS
  rewrite (73.9%). Cross-links: academy ch18 (crash dumps/record-replay — the C/C++ evidence hunt),
  ch17 (agent harnesses), ch7 (compilers), hwaccel hw-dependent-bugs note.