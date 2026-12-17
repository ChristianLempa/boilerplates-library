---
boilerplates:
  slug: kube-vip
  name: Kube-vip
  description: Practical kube-vip DaemonSet bootstrap with RBAC for control-plane virtual IPs and optional Service LoadBalancer handling in bare-metal clusters.
  tags: []
  icon: mdi:ip-network-outline
  color: rose
  draft: true
---
# Kube-vip

Practical kube-vip DaemonSet bootstrap with RBAC for control-plane virtual IPs and optional Service LoadBalancer handling in bare-metal clusters.

Outputs: [`kubernetes/`](kubernetes/).

Use the DaemonSet and its bundled RBAC on an existing Kubernetes cluster. Review the interface, reserved VIP, and ARP mode before applying it.

Reserve an unused address outside the DHCP pool on the same layer 2 network as the participating nodes. Check that the selected interface exists on each node and that the API server certificate covers the VIP. For LoadBalancer Services, arrange address allocation separately.

The ClusterRoleBinding refers to a service account in `kube-system`. Use that namespace for both the account and DaemonSet. Review the cluster-wide permissions, host networking and container capabilities before applying the [manifest](kubernetes/kube-vip.yaml).

```sh
kubectl -n kube-system apply -f kubernetes/kube-vip.yaml
kubectl -n kube-system get pods -l app.kubernetes.io/name=kube-vip -o wide
```
