#Trustworthy AI hardware: packaging as the trust boundary, and why the foundry must be trusted

Horizon note, 2026-12-23. Two coupled questions: (a) why designing secure hardware
(crypto modules, TPMs, secure enclaves) for trustworthy AI pushes packaging innovations that
keep every security-relevant module inside one package so debug/tap lines cannot be reached;
(b) why a secure foundry and a governed supply chain are nevertheless required. Short answer to
"does this belong in disruptive?": **the supply-chain/foundry half is horizon-scan material**
(market structure, geopolitics, program office programs) and lives here; the packaging/tamper
mechanics are the *enabling innovation* of that trend and ride along as its technical core.
Hardware-mechanism detail belongs cross-linked, not duplicated: [hwaccel network-isolation /
dpu notes](../hwaccel/docs/network-isolation.html), [dpu-ipu-nic-containers](../hwaccel/docs/dpu-ipu-nic-containers.html), [aihw](../aihw/index.html).

## 1. Why the trust boundary wants to move inside the package

- **Discrete crypto modules live on tap-able buses.** A dTPM on SPI/I2C/LPC is tamper-resistant
  *inside* the package but the board-level bus is an active-attack surface: bus interception and
  glitching defeat sealing assumptions (BSI study of TPM 2.0 full-disk encryption: dTPM bus
  attacks work; active attacks even reach fTPMs). TCG's CPU-to-TPM bus-protection guidance exists
  precisely because the wire between CPU and TPM is unprotected.
- **Debug infrastructure is a backdoor by design.** JTAG/TAP can read/write memory, set breakpoints,
  patch instructions, inject into the pipeline, extract firmware (IEEE "Mitigating JTAG as an attack
  surface"); deployments fuse off JTAG pins or OTP-fuse the TAP after final test, or gate it with
  challenge-response auth / secure debug channels (Arm SDC-600; JIPA journal: locked IJTAG scan
  networks, protection levels PL0–PL2). Every exposed TAP pin is a decision point for an attacker.
- **Decapping and microprobing defeat board-level trust.** Chip-level attacks (FIB edits,
  microprobing, photon emission, decapsulation) are catalogued in PCB-attack surveys; countermeasures
  are physical: hard opaque encapsulation, active metal shields inside the package that zeroise on
  cut/removal (ST FIPS 140-3 policy), environmental monitors (voltage/temperature outside nominal →
  reset/zeroise), embedded tamper-mesh bond-wire cages around signal wires (US8890298), probe
  resistance via in-die active/passive shields (IEEE EPS packaging handbook).
- **Packaging innovation is therefore the security architecture.** Same-package integration (SiP /
  multi-chip module / chiplet-in-one-package) removes the tap-able board bus: die-to-die links stay
  inside the mold compound or under the substrate, where tapping requires destroying the package —
  which triggers the tamper mesh and zeroisation. Split-manufacturing-style tricks extend this:
  interconnect subsets routed through the package make depackaging destroy functionality
  (IEEE EPS ch19). The trustworthy-AI stake is attestation: a TPM/enclave root of trust is only as
  trustworthy as the physical boundary around it; a tapped bus or unfused TAP downgrades every
  attestation, model-encryption key, and agent credential downstream.
- **Chiplets re-open the boundary they close.** Die-to-die links (UCIe-class) on an interposer or
  substrate outside full encapsulation are again probe-able; hence encrypted/shielded die-to-die
  links and same-substrate tamper meshes become the packaging R&D frontier — packaging innovation
  as a trust requirement, not just a density requirement.

## 2. Why a secure foundry and governed supply chain are needed anyway

- **Trojans are insertable pre-packaging and permanent.** NIST CSWP 46 (2025): the only IC-lifecycle
  stages where hardware Trojans can be inserted are design/integration/manufacturing; they are
  stealthy (rare triggers), permanent, and unpatchable post-silicon; the test stage is itself
  security-critical (a compromised test stage ships infested parts). Foundry-level insertion evades
  post-fabrication detection (SiliconCritic, S&P 2024: existing layout defenses incomplete; thousands
  of insertion opportunities remain at an untrusted foundry; ICAS agrees device-layer-only defenses
  are incomplete).
- **Black-box fabrication forces trust or concealment.** Outsourced fabrication makes comprehensive
  inspection infeasible (ICAS/SP literature); responses: trusted foundry programs (DoD Trusted
  Foundry / DMEA TAPO: accredited foundries, assured chain of custody, prevention of intentional or
  unintentional modification, reverse-engineering protection; DoW 5200.44 TSN; US-restricted foundry
  set), split manufacturing (withhold design detail from the commercial foundry; FEOL at untrusted
  advanced foundry + BEOL at a trusted, older-node foundry), design-time layout defenses, and
  post-silicon Trojan detection. "Trustworthy hardware from untrusted components" (CACM) frames the
  golden design as the root of trust when foundry and CAD tools are untrusted.
- **Supply chain is a collusion surface, not just a counterfeit surface.** NIST CSWP 46 analyses
  collusion across stages (design IP, fab, test, assembly, distribution); METI OT guidelines require
  Trojan search at inspection as well as design-stage assumption; export control and trusted-foundry
  accreditation are the geopolitical expression of the same need. For AI specifically: on-device model
  encryption, attestation keys, and agent credentials all root in silicon identity — an infested or
  remarked module breaks the chain upstream of every software control.
- **Hence the pairing:** packaging innovation secures the *field* boundary (no tap-able debug lines,
  tamper-evident encapsulation), trusted foundry/supply chain secures the *creation* boundary (no
  inserted Trojans, assured custody). Neither substitutes for the other: a tamper-meshed package from
  an untrusted foundry can still contain a layout Trojan; a trusted foundry part can still be tapped
  in the field if its debug infrastructure is left bonded.

## 3. Horizon reading

- Packaging is becoming a security product category (tamper mesh, active shields, opaque encapsulation,
  secure die-to-die) alongside density and thermal roles; chiplet ecosystems will need packaged-trust
  specifications (encrypted UCIe-class links, substrate-level tamper meshes) before "trustworthy AI at
  the edge" is a shipped claim rather than a lab one.
- Trusted foundry capacity is a geopolitical resource (DoD programs, national programs); expect
  supply-chain assurance (chain-of-custody, custody-preserving test, split manufacturing) to appear in
  procurement criteria the way SBOM appeared in software.
- Open question tracked here: whether die-to-die trust (encrypted links, shielded interposers) reaches
  production parity with monolithic tamper resistance, or whether "one package, one trust boundary"
  remains the shipping answer for crypto modules and TPMs in AI systems.

## References

| # | Source | URL | Type |
|---|---|---|---|
| 1 | NIST CSWP 46: Analyzing Collusion Threats in the Semiconductor Supply Chain (2025-06) | https://nvlpubs.nist.gov/nistpubs/CSWP/NIST.CSWP.46.pdf | Gov whitepaper |
| 2 | MDPI Sensors 2020: Hardware Trojans in Chips — detection/prevention survey (offshore foundry, SMfT) | https://www.mdpi.com/1424-8220/20/18/5165 | Journal (OA) |
| 3 | BSI: Active and Passive Attacks against TPM 2.0-based Full Disk Encryption (dTPM SPI bus + fTPM attacks) | https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/Publications/Studies/Attacks_TPM2/Study_Attacks_TPM2.pdf | Gov study |
| 4 | TCG: CPU-to-TPM Bus Protection Guidance — Passive Attack Mitigations (2025) | https://medias.cdn.trustedcomputinggroup.org/production/TCG_CPU_TPM_Bus_Protection_Guidance_Passive_Attack_Mitigation_v1p0_PUB_605f5f9799.pdf | Std guidance |
| 5 | TCG: CPU-to-TPM Bus Protection Guidance — Active Attack Mitigations | https://medias.cdn.trustedcomputinggroup.org/production/TCG_CPU_TPM_Bus_Protection_Guidance_Active_Attack_Mitigations_V1_R30_PUB_2_1eed2be7dd.pdf | Std guidance |
| 6 | TCG: TPM Active Interposer Mitigation Guidance for Data Centers (2026-11) | https://medias.cdn.trustedcomputinggroup.org/production/TCG_TPM_Active_Interposer_Mitigation_Guidance_for_Data_Centers_pub_9af4e2ebc1.pdf | Std guidance |
| 7 | OSTI: Survey on the Design, Detection, and Prevention of Pre-Silicon Hardware Trojans (2025) | https://www.osti.gov/servlets/purl/2554136 | Survey |
| 9 | IEEE EPS Packaging Handbook ch19: Cyber Security (2025) — in-die active/passive shields; split-manufacturing-style package interconnect subsets | https://eps.ieee.org/wp-content/uploads/2025/11/HIR_2024_ch19_Cyber_Security_final.pdf | Book chapter |
| 15 | NSA CSI: TPM Use Cases (2024) — dTPM LPC/SPI bus probing; BitLocker+PIN mitigation | https://media.defense.gov/2024/Nov/06/2003579882/-1/-1/0/CSI-TPM-USE-CASES.PDF | Gov CSI |
| 16 | NIST CSRC: Hardware Security publications index (CSWP 45/46, IR 8615, SP 1800-34) | https://csrc.nist.gov/Projects/hardware-security/publications | Gov index |
| 17 | arXiv 2410.09993: PCB-attack SoK (FIB, microprobing, photon emission) | https://arxiv.org/abs/2410.09993 | arXiv |
| 18 | US8890298: embedded tamper-mesh bond-wire cage (patent) | https://patents.google.com/patent/US8890298B2/en | Patent |

### Paywalled

*Full text requires a subscription or payment; kept here for provenance (moved 2027-01-01).*

| # | Source | URL | Type |
|---|---|---|---|
| 8 | IEEE Xplore: Mitigating JTAG as an Attack Surface (2019) | https://ieeexplore.ieee.org/document/8961076 | Conference |
| 10 | SiliconCritic (IEEE S&P 2024): simulation-based foundry-level Trojan threat assessment | https://store.computer.org/csdl/proceedings-article/sp/2024-313000a160/1Ub24jI4NB6 | Conference |
| 11 | IET Computers & Digital Techniques: Ten years of hardware Trojans — attacker's perspective (2020) | https://digital-library.theiet.org/doi/10.1049/iet-cdt.2020.0041 | Journal |
| 12 | ACM TODAES: How Secure Is Split Manufacturing in Preventing Hardware Trojans? (2020) | https://dl.acm.org/doi/10.1145/3378163 | Journal |
| 13 | IEEE: A Survey on Split Manufacturing — attacks, defenses (FEOL untrusted / BEOL trusted) | https://ieeexplore.ieee.org/document/9216128 | Journal |
| 14 | faulTPM: Exposing AMD fTPMs' Deepest Secrets (Euro S&P 2023) — first fTPM-backed FDE attack | https://www.computer.org/csdl/proceedings-article/eurosp/2023/651200b128/1OFti1mwOVG | Conference |


Also consulted (no stable public URL captured at writing time): DoD Trusted Foundry / DMEA TAPO
trusted-supplier program pages; DoW Instruction 5200.44 (TSN); IEEE Spectrum "Stopping hardware
Trojans in their tracks"; CACM "Trustworthy hardware from untrusted components"; ST FIPS 140-3
security policy (opaque encapsulation, active-shield zeroisation); Arm SDC-600 secure debug
channel; JIPA journal (JTAG authentication/obfuscation PL0–PL2); semiengineering secure-TAM
article; METI OT guidelines.

Cross-links: [hwaccel network-isolation](../hwaccel/docs/network-isolation.html) /
[dpu-ipu-nic-containers](../hwaccel/docs/dpu-ipu-nic-containers.html); [aihw](../aihw/index.html);
llm numerics note.
