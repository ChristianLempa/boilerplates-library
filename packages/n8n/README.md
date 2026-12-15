---
boilerplates: 2
slug: n8n-compose
name: N8n
description: Source-available workflow automation tool that connects apps and services to automate tasks through a visual drag-and-drop node editor.
tags: [traefik, database]
icon: selfhst:n8n
color: orange
draft: true
---
# N8n

Source-available workflow automation tool that connects apps and services to automate tasks through a visual drag-and-drop node editor.

Outputs: [`deployment/`](deployment/).

Choose one deployment variant and keep its companion files beside it.

## Docker Compose

Supply `N8N_ENCRYPTION_KEY` in the Compose environment and keep it available for restores. The [Compose deployment](deployment/compose.yaml) defaults to SQLite. For PostgreSQL, provision a reachable database first and supply `DATABASE_PASSWORD`; `DATABASE_USER` can override the rendered username.

Run `docker compose -f deployment/compose.yaml up -d` from the rendered package root. By default, open `http://localhost:5678`. With Traefik enabled, join an existing proxy network and point the configured hostname at Traefik instead. Compose and Swarm use independent router and database settings.

## Swarm prerequisites

Create the external Swarm secret named by `security.encryption_key_secret_name` (default `n8n-encryption-key`). Use the same encryption key for n8n and every worker. Enter only secret names in Boilerplates, never their contents.

Without queue mode, n8n uses SQLite unless you set `database.swarm_enabled=true`. **Queue mode always uses external PostgreSQL**, even when `database.swarm_enabled=false`. Provision a reachable PostgreSQL database and user, set `database.swarm_host`, `database.swarm_port`, `database.swarm_name` and `database.swarm_user`, and create the password secret named by `database.swarm_password_secret_name` (default `n8n-db-password`). The stack mounts both secrets under `/run/secrets/` when using PostgreSQL. Migrate existing SQLite or MySQL data before switching; changing the settings does not migrate it.

## Queue mode

- The packaged Redis service listens at `redis:6379` on the stack's overlay network. Keep the default `bridge` network option for this setup. Redis host and port overrides apply only with `queue.redis_external=true`, which omits the packaged service and its volume.
- Set `queue.embedded_worker=true` to include a worker service, or run workers separately with access to the same PostgreSQL database, Redis instance and encryption key. Without a worker, queued executions cannot run.
- Swarm starts tasks independently. The packaged Redis healthcheck does not delay n8n or worker startup. Make external dependencies available first, and check task logs and worker readiness (`/healthz/readiness`) before sending work. If a task exits during startup, Swarm's default restart policy retries it.

## Offline stack check

From the library root, use the portable Boilerplates CLI with a new output directory. This example includes the packaged Redis service and a worker:

```sh
boilerplates use ./packages/n8n --source portable --non-interactive --output ./n8n-check \
  --var queue.enabled=true --var queue.embedded_worker=true \
  --var database.swarm_host=postgres.example.org \
  --var security.encryption_key_secret_name=n8n-key --var database.swarm_password_secret_name=n8n-pg-password
docker stack config --compose-file ./n8n-check/deployment/swarm.compose.yaml
```

For external Redis, append `--var queue.redis_external=true --var queue.redis_host=cache.example.org --var queue.redis_port=6380` to the render command. To check a separate worker deployment, omit `--var queue.embedded_worker=true`. For a non-queue stack, omit both queue flags from the original example and optionally add `--var database.swarm_enabled=true`. Use a fresh output directory for each render. `docker stack config` checks the stack file without deploying it or checking connectivity and secret availability.
