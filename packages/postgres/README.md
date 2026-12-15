---
boilerplates: 2
slug: postgres-compose
name: PostgreSQL
description: Standalone PostgreSQL deployments and a Docker database backup script.
tags: [docker, backup, postgres, postgresql, database, bash]
icon: selfhst:postgresql
color: blue
draft: false
---
# PostgreSQL

Standalone PostgreSQL deployments and a Docker database backup script.

Outputs: [`deployment/`](deployment/), [`scripts/`](scripts/).

Choose Compose or Swarm. The default `bridge` setting uses a bridge network in Compose or an overlay network in Swarm. Set the published PostgreSQL port for your chosen deployment. If you select an external network, create it first.

In `host` mode, Compose shares the host network and Swarm uses Docker's built-in external `host` network. PostgreSQL listens directly on TCP port `5432` on the host or the node running the Swarm task. No port mapping applies. Make sure that port is free and restrict access with the host firewall.

## Start the database

Supply the password through the deployment environment, not the rendered files. Use `POSTGRES_PASSWORD` for `docker compose -f deployment/compose.yaml up -d` or `DATABASE_PASSWORD` for `docker stack deploy -c deployment/swarm.compose.yaml postgres`. With node-local storage, pin the Swarm task to the node holding the data.

The [PostgreSQL image](https://hub.docker.com/_/postgres) initializes users and databases only on an empty data directory. This PostgreSQL 18 deployment mounts `/var/lib/postgresql`. Do not point it at a data directory from another major version without a migration.

## Backups

Run the optional backup script with Bash against a running Docker container identified by name.

Set the backup user to a role that can read the selected database and supply `PGPASSWORD` through the host environment if needed. The backup settings are independent of the deployment settings. Check the target container, writable host directory and retention policy with `bash scripts/backup-postgres.sh --dry-run` before running without `--dry-run`. Use `--retention-days 0` to disable cleanup.
