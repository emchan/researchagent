# 3. Interconnect: HSL, HySwitch, xGMI, PCIe [#](#3-interconnect-hsl-hyswitch-xgmi-pcie)
- **HSL (Hygon System Link)**: system-bus interconnect protocol for CPU↔xPU coherent
coupling; HSL 1.0 spec opened 2025-12 (HAIC) with protocol stack, IP reference design and ISA materials published; 3-year open roadmap; targets tight coupling of third-party xPU, IO, OS, OEM vendors to Hygon CPUs. Opening the spec is an ecosystem/licensing move, not automatically UALink/UEC/CXL conformance — coherence/DMA semantics per implementation still need case-by-case verification.

- **HySwitch**: scale-up switch family; 1.5 supported in DTK 26.10 drivers; HySwitch 2.0
claimed ~1.8x NVSwitch bandwidth (Caixin); 2nd-gen scale-up interconnect chip in DCU-4G superpods. 100k+ accelerator domestic clusters targeted for 2027.

- **xGMI**: earlier-generation DCU peer interconnect description (first prospectus);
PCIe attaches DCUs to the host root complex — three distinct link layers, do not conflate.
