---
boilerplates:
  slug: cert-manager
  name: Cert Manager
  description: Helm values, ACME issuers, certificates, and the optional Netcup DNS webhook.
  tags: [cert-manager, netcup, dns01, webhook, tls, certificate, acme, letsencrypt, secret]
  icon: selfhst:cert-manager-light
  color: blue
  draft: false
---
# Cert Manager

Helm values, ACME issuers, certificates, and the optional Netcup DNS webhook.

Outputs: [`helm-release/`](helm-release/), [`kubernetes/`](kubernetes/).

You need Helm, `kubectl` and permission to install CRDs in the target cluster. Use the chart, repository and version in each Helm file's header. Replace the example email and DNS names before requesting a certificate. The default [ACME server](https://cert-manager.io/docs/configuration/acme/) is Let's Encrypt production; use its staging directory while testing.

- **Cloudflare DNS-01**: Provision a Kubernetes Secret with a token scoped to the requested zones. Match the Secret name and key in the selected issuer. Use the issuer's namespace for `Issuer`, or the cluster resource namespace (normally `cert-manager`) for `ClusterIssuer`. See the [Cloudflare solver guide](https://cert-manager.io/docs/configuration/acme/dns01/cloudflare/).
- **HTTP-01**: Select an installed ingress class and ensure public DNS and TCP port 80 reach that controller. Wildcard certificates require DNS-01.

## Installation

1. Install cert-manager in the `cert-manager` namespace using `helm-release/values.yaml`. If chart-managed CRDs are disabled, install the cert-manager CRDs separately first.
2. For `netcup-dns01` only, complete the Netcup setup below. Skip both Netcup files for other solvers.
3. Apply either `kubernetes/issuer.yaml` in the certificate's namespace or `kubernetes/clusterissuer.yaml` cluster-wide. Once the issuer is ready, apply `kubernetes/certificate.yaml` with the matching issuer name and kind.

## Netcup DNS-01 setup

Both issuer variants look for the Netcup Secret in `cert-manager`, even when the certificate is in another namespace.

1. Install External Secrets Operator with the `external-secrets.io/v1` CRDs. Configure a ready `ClusterSecretStore` named by `netcup.secret_store_name` that can read `netcup.remote_secret_key` with the properties `customer-number`, `api-key` and `api-password`.
2. Apply `kubernetes/webhook-netcup-secret.yaml`. Wait for the ExternalSecret to become ready and create the Secret named by `netcup.secret_name` in `cert-manager`. If you already manage a Secret there with that name and those keys, skip the operator and ExternalSecret steps.
3. Install the Netcup webhook chart in `cert-manager` using `helm-release/netcup.values.yaml`. Match the cert-manager service account and the issuer's webhook group name. Wait for the webhook to be ready before applying the issuer.

## Resolver settings

To migrate saved resolver values, join `dns_nameserver_1` and `dns_nameserver_2` with a comma in `dns.recursive_nameservers`, keeping the port on each address. Keep the **Use Only Recursive Nameservers** switch as previously set. These values do not change the DNS solver selected in either issuer.
