---
boilerplates:
  slug: argocd
  name: Argo CD
  description: Helm release values for Argo CD with ingress, TLS, controller or repo-server sizing, Dex, Redis, and metrics toggles for homelab GitOps clusters.
  tags: [gitops, kubernetes, traefik]
  icon: selfhst:argo-cd-light
  color: orange
  draft: false
---
# Argo CD

Helm release values for Argo CD with ingress, TLS, controller or repo-server sizing, Dex, Redis, and metrics toggles for homelab GitOps clusters.

Outputs: [`helm-release/`](helm-release/).

## Install with Helm

Use a Kubernetes cluster with Helm and `kubectl` pointed at the intended context. Use the repository and chart version in [`helm-release/values.yaml`](helm-release/values.yaml) to install the [Argo CD chart](https://argoproj.github.io/argo-helm/) with `-f helm-release/values.yaml` in a dedicated namespace such as `argocd`.

Point DNS at your ingress controller and match the public URL to the ingress hostname and path. The default configuration expects Traefik to terminate TLS. Provision the named TLS Secret in the release namespace or enable cert-manager and select an existing ClusterIssuer. If you disable ingress, review `server.insecure` before exposing the service another way.

Install the Prometheus Operator ServiceMonitor CRD before enabling ServiceMonitors. After installation, follow the [Argo CD getting started guide](https://argo-cd.readthedocs.io/en/stable/getting_started/) for initial access and password rotation.
