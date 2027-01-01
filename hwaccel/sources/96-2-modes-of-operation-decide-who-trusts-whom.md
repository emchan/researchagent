# 2. Modes of operation decide who trusts whom [#](#2-modes-of-operation-decide-who-trusts-whom)
Per the BlueField BSP modes-of-operation table:

<div class="tablewrap">
| Mode | Host trust | What it means for container isolation |
|---|---|---|
| NIC mode | host-trusted | BlueField Arm cores inactive; device is a ConnectX-class adapter; isolation is host-kernel software only |
| DPU mode | host-trusted | Arm cores active (ECPF); all host↔network traffic passes through representors on the Arm subsystem ("slow path"); the DPU control plane manages NIC resources |
| Zero Trust (restricted) | host restricted | Arm cores active *and* enforce restrictions on the external host (host isolation): the DPU is the trust root; the host CPU cannot bypass the data path |
</div>
Container-level isolation in the strong sense (host untrusted) is the **Zero Trust / restricted** mode: the DPU, not the host CPU, holds the isolation policy.
