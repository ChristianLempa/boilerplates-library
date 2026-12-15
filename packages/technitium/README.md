---
boilerplates: 2
slug: "technitium-compose"
name: "Technitium DNS Server"
description: "Authoritative and recursive DNS server with a web console, DNS blocking, and optional forwarders for self-hosted networks."
tags: ["traefik", "network", "volume", "dns"]
icon: "selfhst:technitium"
color: "blue"
draft: false
---
# Technitium DNS Server

Authoritative and recursive DNS server with a web console, DNS blocking, and optional forwarders for self-hosted networks.

Outputs: [`deployment/`](deployment/).
+
+## Before starting
+
+Use Docker Compose v2. Check that the host can accept DNS traffic on both UDP and TCP port 53. Leave the network mode empty for Compose's default network, use `bridge` for a named network, or choose `macvlan` for a dedicated LAN address. For `host` networking, disable Traefik and check for conflicting listeners on the host.
+
+1. Provide `DNS_SERVER_ADMIN_PASSWORD` in the environment where you run Compose. Keep the password out of the generated files.
+2. If using NFS, prepare the `config` and `logs` directories on the export. For Traefik, create the external proxy network and point the console hostname at the proxy.
+3. From `deployment/`, run `docker compose up -d`. Open the web console on port 5380 by default, or use the configured proxy hostname. Check the recursion policy and test a lookup from a LAN client before changing client DNS settings.
+
+For DNS-over-HTTPS behind Traefik, enable TLS and Technitium's DNS-over-HTTP listener. The proxy terminates TLS and forwards `/dns-query` to port 80. Restrict access to trusted clients; do not expose an open resolver.
