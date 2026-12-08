# kube-vip DaemonSet

Practical kube-vip DaemonSet bootstrap with RBAC for control-plane virtual IPs and optional Service LoadBalancer handling in bare-metal clusters.

Outputs: [`kubernetes/`](kubernetes/).

Use the DaemonSet and its bundled RBAC on an existing Kubernetes cluster. Review the interface, reserved VIP, and ARP mode before applying it.
