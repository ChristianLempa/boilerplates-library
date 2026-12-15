---
boilerplates: 2
slug: kestra-compose
name: Kestra
description: Runs Kestra in Docker Compose with a companion configuration file, PostgreSQL datasource settings, and persistent storage.
tags: []
icon: selfhst:kestra
color: violet
draft: true
---
# Kestra

Runs Kestra in Docker Compose with a companion configuration file, PostgreSQL datasource settings, and persistent storage.

Outputs: [`deployment/`](deployment/).

1. Create a PostgreSQL database and user that Kestra can reach from its Docker network. Use a JDBC URL without credentials and supply `DATASOURCES_POSTGRES_PASSWORD` in the Compose environment.
2. Keep [`config/config.yaml`](deployment/config/config.yaml) beside [`compose.yaml`](deployment/compose.yaml) in the generated directory structure. Make the working directory writable by the container user. The default `proxy` network must already exist.
3. From `deployment/`, run `docker compose config --quiet` and then `docker compose up -d`. No host port is published. Route requests to port 8080 on the shared network and set the public URL to match.

Basic authentication is disabled. Put authentication in front of Kestra before granting access. The Docker socket gives workflows control of the host Docker daemon; disable the mount if your tasks do not need it.
