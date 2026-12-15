---
boilerplates: 2
slug: adguardhome-compose
name: AdGuard Home
description: "Network-wide DNS-based ad and tracker blocker. AdGuard Home operates as a DNS server that blocks tracking domains, with support for DNS-over-HTTPS, DNS-over-TLS, DNS-over-QUIC, parental controls, and safe browsing filters."
tags: [traefik, network, volume]
icon: selfhst:adguard-home
color: emerald
draft: false
---
# AdGuard Home

Network-wide DNS-based ad and tracker blocker. AdGuard Home operates as a DNS server that blocks tracking domains, with support for DNS-over-HTTPS, DNS-over-TLS, DNS-over-QUIC, parental controls, and safe browsing filters.

Outputs: [`deployment/`](deployment/).

## First start

1. On a Docker host with Compose, check that TCP and UDP port 53 are free. If you use macvlan, reserve an address outside your DHCP pool and replace the example address, subnet and gateway. For NFS, prepare writable `work` and `conf` directories on the export.
2. From `deployment/`, run `docker compose up -d`. With the default port mappings, open `http://<docker-host>:3000` and complete the wizard. Keep the web interface on container port 80 and DNS on port 53.
3. Check that the server resolves a name before changing the DNS server advertised by DHCP. Disable the setup port and reapply the Compose file once the wizard is complete.

If you use Traefik, attach it to the same external network. The router targets the configured web interface, not the setup wizard. Keep DNS and the admin interface accessible only to trusted clients.

See the [AdGuard Home Docker guide](https://github.com/AdguardTeam/AdGuardHome/wiki/Docker) for host DNS conflicts and network modes.
