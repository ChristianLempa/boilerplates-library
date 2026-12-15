---
boilerplates: 2
slug: gitea-compose
name: Gitea
description: Lightweight, self-hosted Git service with a web interface for repository hosting, code review, issue tracking, and team collaboration. Written in Go.
tags: [traefik]
icon: selfhst:gitea
color: emerald
draft: false
---
# Gitea

Lightweight, self-hosted Git service with a web interface for repository hosting, code review, issue tracking, and team collaboration. Written in Go.

Outputs: [`deployment/`](deployment/).

## Before you start

Use a Linux host with Docker Compose v2, `/etc/timezone` and `/etc/localtime`.
Choose an unused SSH port (2221 by default) for Git operations. Set the public
URL to the address users will open, including the port for direct HTTP access.
With Traefik, create the external network first and make sure HTTPS works for
the configured hostname. SSH still uses the host port, not the web router.

SQLite needs no separate service. For PostgreSQL or MySQL, supply
`DATABASE_PASSWORD` through the Compose environment. Set `DATABASE_USER` there
only to override the configured username. For an external database, provision
the database and user first and check connectivity from the container.
The bundled MySQL service also uses `DATABASE_PASSWORD` for its root account.

## Start Gitea

From `deployment/`, run `docker compose up -d`. Open the web interface (host
port 3000 by default), review the installer settings and create an administrator
account. Back up the application volume and the database together.

See the [Gitea Docker installation guide](https://docs.gitea.com/installation/install-with-docker).
