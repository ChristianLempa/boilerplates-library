---
boilerplates:
  slug: dockhand
  name: Dockhand
  description: Modern Docker management UI with Compose stack support, Git-based stack deployments, and optional OIDC authentication.
  tags: [traefik, postgresql, sqlite]
  icon: selfhst:dockhand-light
  color: orange
  draft: false
---
# Dockhand

Modern Docker management UI with Compose stack support, Git-based stack deployments, and optional OIDC authentication.

Outputs: [`docker/`](docker/).

## Before you start

Use Docker with Compose v2 and a local socket at `/var/run/docker.sock`.
Dockhand can control the host through that socket. Restrict access to trusted
administrators and test single sign-on before disabling local login.

SQLite stores its database in the application data volume. For PostgreSQL,
create the database and user on a server reachable from the container. Supply
`DATABASE_PASSWORD` to Compose in URL-encoded form because it is inserted into
the connection URI. If encryption is enabled, supply `ENCRYPTION_KEY` through
the deployment environment and keep a secure backup for restores.

## Start Dockhand

From `docker/`, run `docker compose up -d`. Open the host on the published
HTTP port (3000 by default). For Traefik, make sure the external Docker network
exists and the hostname points to the proxy, then open that hostname instead.

See the [Dockhand documentation](https://dockhand.pro/manual/).
