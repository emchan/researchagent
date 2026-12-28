# Chapter 9 — MCIO & MXIO: cabled PCIe and the server I/O shift

## What today's architectures constrain

Ch. 4 covers interconnect as *fabric* (scale-up, scale-out, optical). MCIO/MXIO is a different
axis: the migration of **server I/O from motherboard PCIe slots to copper cable**. The driver is
signal integrity — PCIe 6.0 runs at 64 GT/s PAM4, which PCB traces struggle to keep clean over
length, while copper cable carries the same signaling farther with less loss. The ASUS
RS720A-E14B-R32U is an early commercial example: 192 PCIe 6.0 lanes routed over MCIO/MXIO with
**zero onboard PCIe slots** (`verified` — Tom's Hardware 2026-12-27; ServeTheHome teardown
2026-12-21).

Observable today (`verified`):

- **PCIe 6.0 forces cabling.** At 64 GT/s PAM4 the board-trace loss budget makes edge connectors
  and slots the bottleneck; MCIO/MXIO cable carries the signaling over 1 m with intact signal
  integrity. ASUS's K16-SP8-DD32 board routes all 192 lanes over cable instead of slots.
- **The standards exist and are multi-sourced.** MCIO = SNIA/SFF **SFF-TA-1016** (0.6 mm pitch,
  85 Ω, signal-only; 38/74/148 contacts for x4/x8/x16). MXIO = **SFF-TA-1033** + OCP **DC-MHS**
  base spec — it adds power contacts (21 A/252 W up to 55 A/660 W), so one connector takes a cable
  *or* a riser card.
- **One board, many configurations.** The R32U's four rear MXIO x16 ports take two front-storage
  cables *or* two expansion risers, so the same motherboard serves a storage-dense build (R32U) or
  an expansion-dense build (R16U) without a board respin.

## Preconditions that must be true

| Path | Preconditions (what must be true) | Status |
|---|---|---|
| Cabled PCIe becomes the default server I/O | PCIe 6.0/7.0 (64/128 GT/s) signaling matures over cable; SFF-TA-1033 / DC-MHS M-XIO adoption spreads past early adopters; chassis vendors ship cable-first designs | announced→speculative |
| Cabling displaces slots at scale | Cable assemblies + receptacles multi-sourced at volume; serviceability/repair workflows adapt to cable-first chassis; cost parity with slot-based boards | announced |
| DC-MHS modular servers mainstream | OCP DC-MHS M-XIO base spec adopted across ODMs; host-processor-module (HPM) interchangeability becomes routine | announced |

## Co-optimization opportunities

- **Cabled PCIe ↔ serviceability / reconfigurability (Ch. 4):** an MXIO port accepts cable *or*
  riser, so one chassis reconfigures storage-heavy ↔ expansion-heavy in the field; cabling decouples
  the motherboard from the I/O configuration.
- **Cabled PCIe ↔ OCP NIC 3.0 / DC-MHS (Ch. 6):** the R32U's remaining 64 lanes feed two PCIe x16
  + two OCP NIC 3.0 x16 slots (enough for four 800GbE adapters) — cabled I/O fits the modular
  DC-MHS chassis model rather than fighting it.
- **Cabled PCIe ↔ storage topology (Ch. 3):** 32 E3.S SSDs each get a dedicated PCIe 6.0 x4 link
  (~30 GB/s apiece, ~960 GB/s aggregate) with **no PCIe switch** — direct-attached cabled storage
  moves the switch/retimer spend out of the storage path.

## References

- Tom's Hardware — "Asus server motherboard ditches onboard PCIe slots entirely for copper cables"
  (2026-12-27) — https://www.tomshardware.com/pc-components/motherboards/asus-server-motherboard-ditches-onboard-pcie-slots-entirely-for-copper-cables-amd-epyc-venice-server-uses-mcio-and-mxio-to-route-192-pcie-6-0-lanes-instead
- ServeTheHome — "Our First Look at AMD EPYC 9006 'Venice' in SP8 with the ASUS RS720A-E14B-R32U"
  (teardown, 2026-12-21) — https://www.servethehome.com/our-first-look-at-amd-eypc-9006-venice-in-sp8-with-the-asus-rs720a-e14b-r32u/
- SNIA SFF-TA-1016 (MCIO) and SFF-TA-1033 (MXIO) — SFF Technology Affiliate
- OCP DC-MHS M-XIO Base Specification v1.0 — https://www.opencompute.org/documents/m-xio-r1-v1p0-rc4-pdf
- TE Connectivity / Molex / Amphenol MCIO + MXIO connector documentation (0.6 mm pitch, 85 Ω,
  PCIe Gen5→Gen6, 1 m+ reach)