---
boilerplates: 2
slug: dockge-compose
name: Dockge
description: Web-based Docker Compose stack manager with a clean UI for creating, editing, starting, and stopping compose stacks directly from the browser.
tags: [traefik]
icon: selfhst:dockge
color: blue
draft: false
---
# Dockge

Web-based Docker Compose stack manager with a clean UI for creating, editing, starting, and stopping compose stacks directly from the browser.

Outputs: [`deployment/`](deployment/).

## Before you start

Use a Docker host with Compose v2 and a local socket at `/var/run/docker.sock`.
Dockge can control Docker through this socket even though the mount is read-only.
Restrict access to trusted administrators.

Create the stacks directory on the host before starting Dockge. Its absolute path
must be the same inside and outside the container so relative bind mounts work.
Keep each stack in its own subdirectory with a `compose.yaml` file.

## Start Dockge

From `deployment/`, run `docker compose up -d`. Open the host on the published
HTTP port (5001 by default) and create the administrator account. For Traefik,
connect the proxy to the configured external network first and use the routed
hostname instead. Use **Scan Stacks Folder** to import existing stacks.

See the [Dockge setup guide](https://github.com/louislam/dockge#how-to-install).
