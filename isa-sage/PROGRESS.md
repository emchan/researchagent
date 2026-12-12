# isa-sage — progress log

Directive: build the ISA deep-dive atlas (master component table, per-instruction cheat sheets
by family/version with version-through-time diffs, cross-ISA equivalents, QEMU system-target
inventory, bidirectional cross-links, self-contained report per REPORTING.md).
Working model: Qwen4 35B A3B. Append-only log.

## 2026-12-11T00:00:00Z — directive received, scope fixed
- Read directive in /content/PROGRESS.md; read all three root READMEs (README.md,
  REPORTING.md, tensorverify/README.md) and sibling structure (aihw/, hwaccel/, llm/,
  agentic-ecosystem/, disruptive/, applications/). Root README already carries the isa-sage row.
- Confirmed target repo dir /content/isa-sage exists and was empty (no sources yet).
- Model name for report filename: Qwen4 35B A3B -> qwen4-35B-A3B (matches aihw
  findings-qwen4-35B-A3B.html convention). Date 2026-12-11.

## 2026-12-11T00:00:00Z — environment survey (all read-only so far)
- /content/tensorverify: README + findings-qwen4-35B-A3B.html + index.html + notes/ +
  references/ + intermediate/. tensorverify notes already contain ISA-adjacent material:
  mi300x-cdna3-isa.html, cdna5-isa.html (+cdna5-isa.pdf), intel-amx.html, intel-visa.html,
  arm-sme.html, trainium-arch.html, riscv-formal.html -> cross-link targets.
- tensorverify/README.md already cross-links ../isa-sage/README.md in two places (ISA
  References + Shared scaffolding). aihw/README.md "Related repositories" links tensorverify
  but NOT isa-sage yet -> will add (additive). hwaccel/README.md "Shared scaffolding" links
  applications/disruptive/llm/aihw/tensorverify/agentic-ecosystem but not isa-sage yet ->
  will add (additive).
- helpers/check_html.py exists (researchagent-check-html). REPORTING.md read: 26 rules;
  generator must emit section-numbered figures, responsive sizing, explicit N/A, back-links,
  Liquid-safe sources, self-contained HTML, no external requests.

## 2026-12-11T00:00:00Z — web verification round 1 (primary sources)
- NVIDIA PTX ISA 9.5 (docs.nvidia.com/cuda/parallel-thread-execution): fetched full page.
  Catalog counts verified: 20 data movement, 30 conversion, 20 miscellaneous, 20 control flow,
  19 comparison, 39 arithmetic instructions (with full per-instruction tables incl. MMA
  mma/tcgen05_mma family, 84 vector types, 36 special registers). Version list 1.0..9.5
  verified verbatim. MMA ops: mma.*, wmma.load/mma/m/store, wgmma.*, tcgen05.* verified.
- Intel vISA (github.com/intel/intel-graphics-compiler documentation/visa/6_instructions.md):
  fetched full catalog. 16 categories verified (1 DPAS, 1 DPASW, 3 DP4A, 6 FCVT, 5 LSC,
  3 SVM, 4 BARRIER, 2 FENCE, 3 surface, 3 gather/scatter, 2 media); per-category instruction
  tables captured (DPAS variants by type, FCVT family, LSC family, BARRIER/FENCE, surface).
- instructionsets.com/amdgpu/: fetched home + instruction-category.html. 34 AMDGPU instruction
  sets; 23 categories; 180 instruction forms (MFMA/WMMA/DOT/SCAL/VEC/DS/GFX/FLAT/SRAM/SMEM/
  MUBUF/SDOP/SOPC/SOPP/SBUFFER/VOP1/VOP3/VOP3A/VOP3P/VOPC/VOPX/VINTRP/VNEW/V_MFMA/...).
  instruction-category.html truncated in preview (fetch again for full tables).
- RISC-V matrix task groups verified via riscv-matrix (riscv-matrix GitHub org + repo):
  IME (riscv-matrix/tg/ime), VME (riscv-matrix/tg/vme), AME (riscv-matrix/tg/ame);
  Zve32* ratified Nov 2024; V 1.0 ratified Nov 2021; Zvk ratified Nov 2022; matrix TGs in
  development (not ratified as of the sources seen).
- QEMU targets verified via gitlab.com/qemu-project/qemu tree target/: alpha, arm, avr,
  hexagon, hppa, i386, loongarch, m68k, microblaze, mips, or1k, ppc, riscv, rx, s390x, sh4,
  sparc, tricore, xtensa (19 dirs; alpha/hppa/microblaze/sh4/tricore are user-mode-only per
  QEMU docs nav). qemu.org docs confirm Hexagon TCG v65..v85 + HVX (128B) + HLX, User-DMA and
  HMX not implemented; RISC-V system targets riscv32/riscv64 + boards; ARM SVE/SME TCG props
  (sme=on, max VL 2048 bits, FEAT_SME/SME2/SME2p1/SME2p2, SME_B16B16/SME_FA64/SME_F16F16/
  SME_F64F64/SME_F8F16/SME_F8F32; "SME is not supported by KVM at this time").

## 2026-12-11T00:00:00Z — web verification round 2
- Intel APX (cdrdv2-public.intel.com/819797/355828 spec): REX2 prefix, 32 GPRs (r0-r31),
  EVEX-encoded three-operand legacy forms (NDD), PUSH2/POP2 new instructions, XSAVE-enabled
  state, FSFP; CPUID APX_F gate. QEMU TCG gained APX support (freenode news article; mark
  secondary source).
- AVX10: AVX10.1 = 512-bit, P-core only (Granite Rapids), no new instructions over AVX-512
  (reorganization/convergence); AVX10.2 = converged P+E cores, 512-bit mandatory per
  Tom's Hardware/faceofit (sources conflict on 256-bit flavor history; 256-bit limit formally
  withdrawn); new instructions over 10.1 (data movement, transforms, type instructions,
  embedded rounding) per hardwaretimes. Mark conflict explicitly in report.
- Arm feature/version mapping (lelegard/arm-cpusysregs features.md + Wikipedia AArch64 +
  llama.cpp issue #29884): FEAT_SVE=Armv8.2, FEAT_SVE2=Armv9.0(=8.5), FEAT_SVE2p1=Armv9.2,
  FEAT_SVE2p2=Armv9.5, FEAT_SVE2p3=Armv9.6; FEAT_SME/SME2/SME2p1=Armv9.2(=8.7),
  FEAT_SME2p2=Armv9.5. llama.cpp variant names corroborate: armv8.2=dotprod+fp16,
  armv8.6=+i8mm, armv9.0=+sve2, armv9.2=+sme.
- s390x: vector facility (z13) = 32x 128-bit vector registers (VR0-15 overlay FPR0-15) per
  IBM redbook vector_optimization.pdf + Wikipedia Z/Architecture; VEF1 (z14) quadruple
  precision + vector packed decimal; VEF2 (z15); QEMU s390x/tcg implemented vector
  enhancements facility (2021 patch series, CPU model bumped toward z14/gen15b).
- AMD RDNA WMMA verified: RDNA3 (gfx1100/1151) WMMA wave32 16x16x16 (F16/BF16/IU8, complex
  lane-replicated layout); RDNA4 (gfx1200/1201) WMMA wave32 16x16x16 simplified layout
  (K split across lane groups, no replication), FP16/BF16/I8; ROCm optimization guide pages
  fetched. CDNA4 (gfx950) MFMA incl. f8f6f4 + scale variants verified via
  docs.amd.com/opengpu/tutorials/isa-xml-reg-guide + ROCm 7.14 blog (CDNA5/MI450: WMMA
  wave32, TDM, unified 1024 VGPR, 320KiB LDS; target name not independently verified).
- QEMU AMX: 2022 qemu-devel patch series "AMX support in Qemu" (XTILECFG/XTILEDATA XSAVE
  components, XFD faulting, CPUID enumeration, SapphireRapids CPU model) = KVM guest AMX
  enumeration; TCG execution of TDPBSSD/TDPBF16PS not verified -> mark.

## 2026-12-12T00:00:00Z — directive resumed (SIGKILL recovery), report generator + audits
- Previous directive run was SIGKILLed during source survey; the 13 Markdown source chapters
  (isa-sage/sources/01..13) and this log were already written and verified. Resumed from them
  per directive; no research redone.
- Reciprocal cross-links: added isa-sage bullets to aihw/README.md "Related repositories" and
  hwaccel/README.md "Shared scaffolding" (tensorverify back-link already present). Verified all
  four README cross-links resolve; root index regenerated (only generation date changed).
- Source fixes: 4 broken in-page anchors in 01-scope-inventory.md (x86-64/aarch64/s390x/ASIC
  cheat-sheet links -> correct GitHub-slug ids); 1 ellipsis link in 04-aarch64.md ->
  ../aihw/findings-qwen4-35B-A3B.html.
- Wrote isa-sage/helpers/make_isa_html.py (re-runnable generator mirroring hwaccel's
  make_findings_html.py scaffolding): self-contained HTML, chapter tabs + live section search +
  `#` permallinks, section-numbered table/code captions, contained table scroll wrappers,
  overflow-wrap:anywhere prose / normal code, evidence-tag badges, em-dash explicit N/A cells,
  model+date attribution, floating AI-generated disclaimer, back-link to repository index.
  Fixed a heading-id double-dedup bug (added `-2` suffixes) by matching hwaccel's id-preservation
  semantics. Filled 64 empty Notes cells in 5 source chapters with `—` (explicit N/A, never blank).
- Generated isa-sage/isa-sage-qwen4-35B-A3B-2026-12-12.html (138 KB, 13 chapter panels, 71
  headings, 42 tables, 1 code block) and copied to isa-sage/index.html.
- Audits: researchagent-check-html PASSES at 375px and 1600px (0 duplicate ids, 0 unresolved
  anchors, no horizontal overflow). Parser/link audit: 75 in-page anchors all resolve, 0 duplicate
  ids, 0 empty `<td>`, 0 Liquid tokens, all relative file links resolve. Visual check via
  screenshots at both widths.
- Rescan of sibling HTML pages: index.html, hwaccel/{index,static}.html, tensorverify/index.html,
  aihw/{index,findings-qwen4-35B-A3B}.html all PASS at 375/1600px. Pre-existing failures
  (NOT caused by this run; files tracked+unmodified, outside isa-sage scope):
  tensorverify/notes/trainium-arch.html and txverify.html overflow at 375px — left for the
  tensorverify directive run.
- Status: COMPLETE
