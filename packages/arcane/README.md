---
boilerplates: 2
slug: arcane-compose
name: Arcane
description: "Arcane server and remote agent deployments for managing Docker environments."
tags: [docker, management, traefik, agent]
icon: selfhst:arcane
color: violet
draft: false
---
# Arcane

Arcane server and remote agent deployments for managing Docker environments.

Outputs: [`deployment/`](deployment/).

Use `deployment/compose.yaml` for the server and `deployment/agent.compose.yaml` for a remote Docker host.

## Start the manager

1. Use a trusted Docker host with Compose. Both services can control their local Docker daemon through its socket. Set the application URL to the address users will open. If using Traefik, create or select its external network first.
2. Supply `ARCANE_ENCRYPTION_KEY` and `ARCANE_JWT_SECRET` through the manager's deployment environment. Keep them stable across restarts and back up the encryption key separately from the data. For OIDC, register Arcane with your provider and supply `ARCANE_OIDC_CLIENT_SECRET` there as well.
3. From `deployment/`, run `docker compose up -d`. Open the manager at the configured URL (default `http://localhost:3552`) and register the remote environment.

## Connect a remote host

Set the manager API URL to an address the remote host can reach. In direct mode, allow the manager to connect to the agent's TCP port (default 3553). In edge mode the agent connects outbound instead.

Supply `ARCANE_AGENT_TOKEN` in the remote host's deployment environment. From `deployment/` on that host, run `docker compose -f agent.compose.yaml up -d` and check the connection in the manager. Do not copy the manager's keys to the agent.

See the [Arcane documentation](https://getarcane.app/docs/) for initial setup and environment registration.
