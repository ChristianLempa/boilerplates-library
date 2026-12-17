---
boilerplates:
  slug: netbox
  name: NetBox
  description: NetBox deployment and Terraform configuration for recording a virtual machine in NetBox.
  tags: [traefik, database, email]
  icon: selfhst:netbox
  color: cyan
  draft: false
---
# NetBox

NetBox deployment and Terraform configuration for recording a virtual machine in NetBox.

Outputs: [`docker/`](docker/), [`helm-release/`](helm-release/), [`terraform/`](terraform/).

Choose Compose or Helm. The Terraform file records a VM in an existing NetBox instance; it does not provision a hypervisor guest. Configure the NetBox provider separately.

## Compose

Supply `DATABASE_PASSWORD`, `REDIS_PASSWORD` and `NETBOX_SECRET_KEY` in the Compose environment. If SMTP is enabled, supply `EMAIL_PASSWORD` there too. An external PostgreSQL database must already exist and be reachable by both the web service and the worker. If using Traefik, create or select its external Docker network first.

In the rendered `docker/` directory, check the configuration with `docker compose config --quiet`, then start it with `docker compose up -d`.

For Compose, set `email.encryption` to `starttls` to upgrade the SMTP connection, `tls` for implicit TLS (formerly `ssl`), or `none` for unencrypted SMTP. Match the port to your server. If migrating an older `tls` setting that did not enable encryption, review it before reuse. For Helm, enable `email.helm_enabled` separately. Set `email.helm_encryption` to `starttls` for the former `helm_email.use_tls` switch, or `none` for no encryption. Use `tls` instead for the former `helm_email.use_ssl` switch. Choose only one encryption mode.

## Helm

Use the chart repository and version in [`helm-release/values.yaml`](helm-release/values.yaml). Create the runtime, PostgreSQL and Redis Secrets in the release namespace using the keys expected by that chart. For SMTP, include `email-password` in the runtime Secret. If reusing storage, check that the named PVC exists in the same namespace. Pass the rendered file to Helm with `-f helm-release/values.yaml`.

The Helm CORS allowlist no longer allows every origin. If your deployment relied on that behavior, list each browser client's origin before re-rendering. Separate entries with commas and include the scheme and any non-default port, for example `https://portal.home.arpa, https://dashboard.home.arpa:8443`. An empty list allows no cross-origin requests.

## Terraform

The cluster and any selected site or host device must already exist in NetBox. Add [`terraform/vm.tf`](terraform/vm.tf) to your configured Terraform module, provide API credentials through the provider's environment and review `terraform plan` before applying.
