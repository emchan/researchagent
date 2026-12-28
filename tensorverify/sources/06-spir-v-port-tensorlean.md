# SPIR-V port (TensorLean)

**Plain-language companion:** [The SPIR-V Port, Explained Like You're in First Year](SPIR-V-port-summary.html) — what it is, why it exists, how it's checked, and what's still missing, with a PTX-vs-SPIR-V proof appendix.

The SPIR-V port — an in-progress port of TensorLean's PTX verification stack to
SPIR-V/Vulkan (branch `spirv-port-attempt`, base `d83b242`;
nothing pushed upstream) — now lives in its own repository,
`tensorlean-spirv`, and is no longer part of this project. That repo
holds the port plan and gap list (`SPIRV_PORT.md`), the port modules
(`Syntax`, `Semantics`, `Workgroup`,
`Symbolic`, `Theory`, `Bridge`,
`Vulkan`, `SymArray`), the upstream diff, the producer
toolchain, and the RADV/ACO validation runbooks.
