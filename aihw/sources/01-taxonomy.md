# AI Hardware Taxonomy
      
      <div class="takeaways">
        ### Key Takeaways
        
          - AI hardware spans datacenter, on-prem, edge, and embedded segments, each with distinct power, thermal, and cost constraints.
          - Accelerator classes include GPU (SIMT + tensor cores), TPU (systolic arrays), Trainium (NeuronCores), CPU matrix engines (AMX/SME), and specialized dataflow architectures (Cerebras, Groq, SambaNova).
          - Memory hierarchy dominates performance: HBM > DDR > LPDDR > Flash; on-chip SRAM capacity varies 100x across architectures.
        
      </div>

      ## Accelerator Classes
      <div class="tablewrap scrollmax freeze-first">
      | Class | Examples | Compute Model | Memory | Interconnect | Deployment |
|---|---|---|---|---|---|
| GPU (SIMT + tensor) | NVIDIA H100/B200/Rubin, AMD MI300X/MI455X | SIMT warps + tensor cores (MMA) | HBM3/HBM4, L2 cache, shared memory | NVLink, NVSwitch, PCIe Gen5/6 | Datacenter, cloud, on-prem |
| TPU (systolic) | Google TPU v4/Ironwood | 2D systolic array (MXU), SparseCores | HBM, on-chip SRAM | ICI (Inter-Chip Interconnect) | Google Cloud, TPU pods |
| Trainium (NeuronCore) | AWS Trainium2/Trainium3 | NeuronCore-v3, matrix engines | HBM3e, SBUF | NeuronLink, Elastic Fabric Adapter | AWS cloud |
| CPU matrix engines | Intel Xeon (AMX), Arm (SME/SVE) | 2D tiles (AMX), outer-product (SME) | DDR5, cache hierarchy | UPI, Infinity Fabric | Datacenter, edge, on-prem |
| Dataflow / spatial | Cerebras WSE, Groq LPU, SambaNova SN40L | Weight-stationary, output-stationary, reconfigurable | On-chip SRAM (tens of GB), DDR | Wafer-scale fabric, chip-to-chip | Specialized inference, training |
| In-memory / PIM | Upmem, d-Matrix Corsair (research) | Analog/digital compute in memory arrays | SRAM, DRAM, ReRAM, PCM | Backdoor accesses, sense amps | Research, edge (emerging) |
</div>
      Table TX.1: AI hardware accelerator classes, compute models, and deployment contexts.

      ## Deployment Segments
      
        - **Datacenter / cloud:** Rack-scale or pod-scale accelerators, HBM-heavy, liquid cooling, facility power, multi-tenancy, cluster scheduling, utilization optimization. Examples: NVIDIA DGX/HGX, AMD Helios, Google TPU pods, AWS Trainium clusters.
        - **On-prem:** Self-hosted / enterprise / private-cloud / lab / research deployments, standalone servers, AI appliances, private accelerator racks. Constraints: existing infrastructure, air-cooled vs. liquid-cooled, facility power, floor space, rack density, physical security, data residency, compliance, air-gapped operation.
        - **Edge:** Low-power LPDDR, constrained thermal envelope, real-time inference, distributed deployment. Examples: mobile NPUs, embedded accelerators, camera AI.
        - **Embedded:** Microcontroller-class, ultra-low power, fixed-function or limited programmability. Examples: Arm Ethos-U, TinyML accelerators.
