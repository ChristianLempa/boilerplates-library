# MetalLB Layer2 Bootstrap

Practical MetalLB bootstrap manifests for the common homelab path: an IPAddressPool plus L2Advertisement for bare-metal LoadBalancer services.

Outputs: [`kubernetes/`](kubernetes/).

Install MetalLB and its CRDs first. Reserve a non-overlapping address range before applying the L2 configuration.
