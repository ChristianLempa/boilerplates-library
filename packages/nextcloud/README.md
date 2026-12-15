---
boilerplates: 2
slug: nextcloud-compose
name: Nextcloud
description: Self-hosted file sync and share platform, similar to Dropbox, with built-in collaboration tools, calendar, contacts, and extensible app ecosystem.
tags: [traefik]
icon: selfhst:nextcloud
color: blue
draft: false
---
# Nextcloud

Self-hosted file sync and share platform, similar to Dropbox, with built-in collaboration tools, calendar, contacts, and extensible app ecosystem.

Outputs: [`deployment/`](deployment/).

Choose `deployment/compose.yaml` for Docker Compose or `deployment/swarm.compose.yaml` for Docker Swarm. For the initial installation, both use `admin_user` (default `admin`) unless you supply a nonempty `NEXTCLOUD_ADMIN_USER` in the deployment environment.

Supply `NEXTCLOUD_ADMIN_PASSWORD` in the deployment environment for either variant. For the database, set `DATABASE_PASSWORD` for Compose or the matching `POSTGRES_PASSWORD` or `MYSQL_PASSWORD` for Swarm.

The `postgres` option runs PostgreSQL; `mysql` runs MariaDB. Choose the database before the first start. Switching engines later requires a data migration.

If you enable Traefik, attach the proxy to the configured external network and point the hostname at it. Set the entrypoint names explicitly for Swarm. Without Traefik, the app publishes its HTTP port directly.

From the rendered `deployment/` directory, run **one** of these:

- **Compose:** `docker compose up -d`.
- **Swarm:** On a manager, export the required environment variables and run `docker stack deploy -c swarm.compose.yaml nextcloud`. The volumes use node-local storage. Keep the app and cron tasks on the same node or provide shared storage, and plan placement for the database and Redis before using multiple nodes.

After installation, select **Cron** for background jobs in Nextcloud's administration settings so the bundled cron service handles them.
