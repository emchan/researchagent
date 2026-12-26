# 5. Thermal, power, and the environment [#](#5-thermal-power-and-the-environment)
- **Thermal interface + sensor faults** are a distinct interruption category (6/419 in Llama 3);
temperature fluctuations affect throughput (qbitai's reading of the same table: "气温波动都会影响 吞吐量"). H100-class 700W parts under liquid cooling make the thermal path a first-class failure domain, not an environment footnote.

- **Voltage droop / di/dt** is the physical mechanism behind marginal-circuit SDC (§3): a defective
MAC lane computes correctly at nominal voltage and wrong under droop or specific operand patterns — which is why SDC is data- and temperature-dependent and why idle-node health checks miss it.

- **Power supply / chassis / IO expansion board** faults are the long tail (14/419) — individually
rare, collectively non-zero, and the reason fleet managers track them per-component rather than per-vendor.

- **Cosmic rays / radiation** induce transient faults in SRAM/DRAM (SDCs-in-the-Wild's causal list);
ECC + page retirement/row remapping handle the memory class; the compute class (tensor-core lanes) has no such protection, closing the loop back to §3.
