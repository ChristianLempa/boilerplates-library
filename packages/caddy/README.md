---
boilerplates: 2
slug: caddy-compose
name: Caddy
description: Modern web server and reverse proxy with automatic HTTPS, modular Caddyfile config, and simple presets for static sites or upstream proxying.
tags: [reverse-proxy, web-server, tls]
icon: selfhst:caddy
color: emerald
draft: false
---
# Caddy

Modern web server and reverse proxy with automatic HTTPS, modular Caddyfile config, and simple presets for static sites or upstream proxying.

Outputs: [`deployment/`](deployment/).

**ACME Email** is optional. Leaving it blank omits the global ACME contact email without disabling automatic HTTPS. If the old **TLS Settings** switch was off, clear any saved **ACME Email** before regenerating to keep it omitted.

1. Enable the static site, the reverse proxy, or both with distinct site addresses. With neither enabled, add your own `.caddy` files in `deployment/config/`.
2. For a static site, put the content in `deployment/data/` for the default bind mount or provide an NFSv4 export reachable from the Docker host. For a proxy, use an upstream reachable from the container, not the host's `localhost`. Create the Docker network first if you mark it external.
3. For public [automatic HTTPS](https://caddyserver.com/docs/automatic-https), point DNS to the server and forward TCP ports 80 and 443 to the published ports. Keep the data volume across restarts so Caddy can reuse certificates.
4. Keep `Caddyfile` and `config/` beside `compose.yaml`. From `deployment/`, run `docker compose config -q` and then `docker compose up -d`.
