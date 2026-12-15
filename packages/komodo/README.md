---
boilerplates: 2
slug: komodo-compose
name: Komodo
description: Build and deployment automation tool for managing Docker deployments, stacks, and builds across multiple servers. Features real-time container monitoring, batch operations, and a web-based management interface.
tags: [traefik, deployment, automation]
icon: selfhst:komodo
color: emerald
draft: true
---
# Komodo

Build and deployment automation tool for managing Docker deployments, stacks, and builds across multiple servers. Features real-time container monitoring, batch operations, and a web-based management interface.

Outputs: [`deployment/`](deployment/).

Choose one deployment variant and keep its companion files beside it.

Run the commands below from `deployment/` after rendering. Supply credentials in the deployment environment, not in the template.

- **[Compose](deployment/compose.yaml):** Choose bundled MongoDB, bundled FerretDB with PostgreSQL, or an external MongoDB-compatible server. Set `KOMODO_DATABASE_PASSWORD` and, if overriding the database user, `KOMODO_DATABASE_USERNAME`. FerretDB interpolates these into a PostgreSQL URI, so use URI-safe values. Set `KOMODO_JWT_SECRET` if you enable the Compose JWT setting. Run `docker compose config --quiet` before `docker compose up -d`.
- **[Swarm](deployment/swarm.compose.yaml):** The stack does not include a database. Configure a reachable external database and supply `ENVIRONMENT_DATABASE_PASSWORD` and `ENVIRONMENT_JWT_SECRET` when the environment block is enabled. From a manager, run `docker stack config -c swarm.compose.yaml >/dev/null` before `docker stack deploy -c swarm.compose.yaml komodo`. Ensure persistent storage is available on the node running the task.

With bridge networking and Traefik off, the default host port is 9120. For Traefik, create the external proxy network first and point the chosen hostname at the proxy. Use an overlay network for Swarm. For bind mounts or NFS, prepare writable `data` and `repos` directories under the selected base path.
