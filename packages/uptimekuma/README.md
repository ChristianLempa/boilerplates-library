---
boilerplates: 2
slug: uptimekuma-compose
name: Uptime Kuma
description: Self-hosted uptime monitoring tool with support for HTTP(s), TCP, ping, DNS, and more. Provides a clean dashboard and customizable notifications.
tags: []
icon: selfhst:uptime-kuma
color: emerald
draft: false
---
# Uptime Kuma

Self-hosted uptime monitoring tool with support for HTTP(s), TCP, ping, DNS, and more. Provides a clean dashboard and customizable notifications.

Outputs: [`deployment/`](deployment/).

## First start

1. Install Docker with Compose and choose an unused HTTP port. The published port listens on all host interfaces, so restrict access before starting the service.
2. From the rendered package root, run `docker compose -f deployment/compose.yaml up -d`.
3. Open `http://localhost:<< network.http_port >>` on the Docker host. Create the administrator account in the web UI and add your first monitor.

The named volume mounted at `/app/data` stores monitors, history and settings. Keep the same Compose project and volume name when upgrading, and back up the volume before changing versions.
