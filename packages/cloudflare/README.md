---
boilerplates: 2
slug: cloudflared-compose
name: Cloudflare
description: Cloudflare Tunnel connector deployment and Terraform resources for DNS, tunnels, and Access.
tags: []
icon: selfhst:cloudflare-zero-trust
color: orange
draft: false
---
# Cloudflare

Cloudflare Tunnel connector deployment and Terraform resources for DNS, tunnels, and Access.

Outputs: [`deployment/`](deployment/), [`terraform/`](terraform/).

The Compose file runs the tunnel connector. Select the Terraform resources you need; the Access application, policy, and data lookup files in `terraform/` belong together. Configure the Cloudflare provider and supply credentials outside the package.

## Run the connector

1. Create a [remotely managed tunnel](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/) and supply its `TUNNEL_TOKEN` through the Docker Compose environment.
2. Connect the origin to the connector's Docker network. By default, Compose expects an existing network named `proxy`. The origin URL must resolve from inside the connector, not just from the host.
3. From `deployment/`, run `docker compose up -d` and check `docker compose logs` for a successful connection.

## Use the Terraform resources

Copy the selected files into a module using the [Cloudflare provider](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs). Use the existing tunnel ID for the ingress configuration. Match the public hostname to the DNS record and Access domain when they serve the same application. For Access policies, replace `IP_RANGE` with the allowed CIDRs or supply an existing service token's **ID**, never its secret. Review `terraform plan` before applying changes.
