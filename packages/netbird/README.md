---
boilerplates: 2
slug: netbird-compose
name: NetBird
description: Self-hosted NetBird deployment and Terraform resources for networks, groups, policy, and reverse proxy.
tags: [vpn, wireguard, traefik, netbird, terraform, reverse-proxy]
icon: selfhst:netbird
color: cyan
draft: true
---
# NetBird

Self-hosted NetBird deployment and Terraform resources for networks, groups, policy, and reverse proxy.

Outputs: [`deployment/`](deployment/), [`terraform/`](terraform/).

## Self-hosted deployment

Point the public DNS hostname at your Docker host and allow the configured STUN port over UDP. The bundled Traefik uses TCP 80 and, with TLS, TCP 443. For an existing Traefik, use its external Docker network, entrypoints and certificate resolver. Without Traefik, the dashboard and server bind to loopback on ports 8080 and 8081; provide your own proxy before exposing them.

[`deployment/config/config.yaml`](deployment/config/config.yaml) is a non-sensitive base, not the file Compose mounts. Merge its settings with your externally managed credentials in a separate, access-restricted file on the Docker host. Keep that completed file outside the package.

Before starting Compose, set `NETBIRD_CONFIG_FILE` in its environment to the **absolute host path of the completed file**, not its contents or the path to the rendered base. Compose mounts it read-only at `/etc/netbird/config.yaml`. Neither Boilerplates nor Compose merges the files for you.

From the rendered `deployment/` directory, run `docker compose config --quiet` to check the configuration, then `docker compose up -d`. Follow the [NetBird self-hosting guide](https://docs.netbird.io/selfhosted/selfhosted-quickstart) for first-time setup.

## Terraform

Use the Terraform resources independently of the self-hosted deployment. Configure the NetBird provider separately. Lookups refer to objects that already exist; wire Terraform references yourself when creating related resources in one plan.

`resource_name` sets the Terraform label; leave it blank to keep each resource’s default address. Move saved `network_resource_name` to `network_resource.name` and `parent_network_name` to `network.parent_name`. Use `network.name` for the network being created, not the existing parent. For older customizations, move the original object name from `resource_name` to `network_resource.name` and the Terraform label from `terraform_resource_name` to `resource_name`.

For saved reverse proxy customizations, change `target.type` (formerly `target_type`) from `host`, `domain`, or `subnet` to `network_resource`. The target type is inferred from the NetBird resource address. Keep `peer` and the existing names and backend settings unchanged. The public proxy domain remains separate from the backend.

For password or PIN authentication, supply `auth_password` or `auth_pin` through Terraform's sensitive variable handling, not as Boilerplates inputs. Protect the Terraform state and review `terraform plan` before applying any changes.
