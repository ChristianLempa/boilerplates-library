---
boilerplates: 2
slug: pihole-compose
name: Pi-hole
description: Network-wide DNS-based ad and tracker blocker that acts as a DNS sinkhole. Filters content at the DNS level for all devices on your network.
tags: [traefik, network, volume]
icon: selfhst:pi-hole
color: rose
draft: false
---
# Pi-hole

Network-wide DNS-based ad and tracker blocker that acts as a DNS sinkhole. Filters content at the DNS level for all devices on your network.

Outputs: [`deployment/`](deployment/).

Choose one deployment variant and keep its companion files beside it.

## Before starting Pi-hole

Reserve TCP and UDP port 53 for DNS on the address your clients will use. Check for an existing resolver on the host. For macvlan, choose an unused address outside the DHCP pool and supply the LAN subnet, gateway and parent interface. If you enable Traefik, connect it to the external network first; the proxy handles the web interface, not DNS.

- **Compose:** Supply `WEBPASSWORD` through the deployment environment, then run `docker compose -f deployment/compose.yaml up -d`.
- **Swarm:** Choose a node with access to the configured storage and create the external Docker secret named after the service with `_webpassword` appended. From a manager, run `docker stack deploy -c deployment/swarm.compose.yaml pihole`.

Open `/admin/` on the web interface and test a DNS lookup against Pi-hole before changing your router's DHCP settings. See [Pi-hole on Docker](https://docs.pi-hole.net/docker/) for networking and persistence details.
