---
boilerplates: 2
slug: mariadb-compose
name: MariaDB
description: Community-developed, open-source relational database management system and drop-in replacement for MySQL.
tags: []
icon: selfhst:mariadb
color: amber
draft: false
---
# MariaDB

Community-developed, open-source relational database management system and drop-in replacement for MySQL.

Outputs: [`deployment/`](deployment/).

## Start MariaDB

1. Install Docker with Compose and choose a free host port. The [Compose file](deployment/compose.yaml) publishes the database on all host interfaces; restrict access to trusted clients.
2. Supply `MARIADB_ROOT_PASSWORD` and `MARIADB_PASSWORD` through the Compose environment. The second password belongs to the application user. `MARIADB_USER` can override the rendered username.
3. From the rendered package root, run `docker compose -f deployment/compose.yaml up -d`. Connect to the published port with the application account.

The [MariaDB image](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables) initializes users and the database only on an empty data volume. Changing environment variables does not rotate passwords in an existing database.
