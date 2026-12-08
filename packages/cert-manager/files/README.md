# cert-manager

Helm values, ACME issuers, certificates, and the optional Netcup DNS webhook.

Outputs: [`deployment/`](deployment/), [`kubernetes/`](kubernetes/).

Install the chart using `deployment/values.yaml` before applying custom resources. Choose the namespaced `issuer.yaml` or cluster-wide `clusterissuer.yaml`. The Netcup webhook values and ExternalSecret are optional DNS solver components.
