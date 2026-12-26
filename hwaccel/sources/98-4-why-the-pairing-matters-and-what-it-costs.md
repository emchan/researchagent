# 4. Why the pairing matters (and what it costs) [#](#4-why-the-pairing-matters-and-what-it-costs)
- The host CPU never owns the isolation boundary it is supposed to be contained by: in
zero-trust mode the DPU restricts the host, so a compromised host kernel/container runtime cannot re-route or sniff its own isolation policy.

- Offload moves overlay/encryption/NAT work off the host CPU (the ~70% figure above),
which is what makes Grace-class host CPUs spend their cycles on agent workloads instead of networking.

- Costs/caveats: the representor "slow path" transits the DPU Arm cores; BlueField-4's
Arm cores run at 1.7 GHz (below Grace-server clocks per STH), so DPU-side policy processing is a budgeted resource; zero-trust mode restricts host management/debug paths by design.
