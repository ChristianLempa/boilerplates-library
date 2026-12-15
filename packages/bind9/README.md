---
boilerplates: 2
slug: bind9-compose
name: BIND 9
description: The most widely used authoritative and recursive DNS server. This template includes example zones, TSIG authentication for secure zone transfers, and DNSSEC support.
tags: [network, volume]
icon: selfhst:bind-9
color: blue
draft: false
---
# BIND 9

Run an authoritative and recursive DNS server with an example primary zone, optional TSIG and DNSSEC.

Outputs: [`deployment/`](deployment/), [`terraform/`](terraform/).

Install Docker Compose and reserve TCP and UDP port 53 on the host for bridge or host networking. For macvlan, reserve an address on the target subnet instead. Choose and prepare one of the storage layouts below before starting `docker compose -f deployment/compose.yaml up -d`.

## Use the rendered files directly

Set `storage.mode=package` and keep [`compose.yaml`](deployment/compose.yaml), `config/` and `zones/` together under `deployment/`. Compose mounts `named.conf` and `named.conf.zones` read-only, leaving the image's built-in zone files visible. It mounts `zones/` at `/var/lib/bind` read-write and uses a named volume for `/var/cache/bind`.

Before starting, review the trusted networks in `config/named.conf` and replace the example loopback address for `ns1` in `zones/db.primary.zone`. Give the container's `bind` user write access to the zone directory and its data so BIND can create journals and signed zones. Treat this directory as live data: back it up and render future changes elsewhere.

## Use separate storage

`volume` (the default) uses named volumes. `bind` uses `config/`, `zones/` and `cache/` under `storage.base_path`; `nfs` uses the same directories under `storage.nfs_path` on the NFS server. Compose does not copy the rendered files into these locations.

For a new installation, seed the config storage with the image's `/etc/bind` files, then copy in the two rendered configuration files. Keep `db.local`, `db.127`, `db.0` and `db.255` for the built-in zones. Copy the reviewed `db.primary.zone` into the zone storage and make the zone and cache storage writable by `bind`. For an existing installation, back up first and merge changes rather than overwriting configuration, zones or journals.

## TSIG and DNS updates

With `dns.tsig_enabled=true`, set `BIND_TSIG_KEY_FILE` in the Compose environment to the absolute path of an existing host file outside the package. It must contain a BIND key declaration named `tsig-transfer-key` readable by `bind`. Compose mounts it read-only at `/etc/bind/tsig.key`. The rendered primary zone grants this key **both transfers and dynamic updates**.

[`terraform/a_record.tf`](terraform/a_record.tf) is an optional RFC 2136 update example. Configure the `hashicorp/dns` provider separately with the update endpoint and matching TSIG credentials. If using an existing zone, check that it permits updates by that key.

For a whole-package render, supply the record name relative to the zone (for example `www`), the absolute zone name with its trailing dot (`home.arpa.`), and a single IPv4 address without a subnet mask. The BIND primary domain, unlike the Terraform zone, should **not** end in a dot. Applying the Terraform resource is separate from starting BIND.
