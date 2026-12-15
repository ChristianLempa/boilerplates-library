---
boilerplates: 2
slug: metallb-kubernetes
name: MetalLB
description: "Practical MetalLB bootstrap manifests for the common homelab path: an IPAddressPool plus L2Advertisement for bare-metal LoadBalancer services."
tags: []
icon: simple-icons:kubernetes
color: blue
draft: true
---
# MetalLB

Practical MetalLB bootstrap manifests for the common homelab path: an IPAddressPool plus L2Advertisement for bare-metal LoadBalancer services.

Outputs: [`kubernetes/`](kubernetes/).

Install MetalLB and its CRDs first. Reserve a non-overlapping address range before applying the L2 configuration.

Choose addresses on the nodes' local network outside your DHCP pool. If you restrict announcements, check that the selected nodes run MetalLB speakers and have the named interface.

From the rendered package root, apply the [pool and advertisement](kubernetes/metallb.yaml) in the namespace where MetalLB runs. For the default installation:

```sh
kubectl -n metallb-system apply -f kubernetes/metallb.yaml
kubectl -n metallb-system get ipaddresspools,l2advertisements
kubectl get services -A
```

Check the `EXTERNAL-IP` of a `LoadBalancer` service. If automatic assignment is disabled, [request the pool explicitly](https://metallb.io/usage/) on the service.
