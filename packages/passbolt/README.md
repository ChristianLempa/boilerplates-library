---
boilerplates: 2
slug: passbolt-compose
name: Passbolt
description: Open-source password manager designed for teams and businesses. Provides secure storage, sharing, and collaborative management of passwords and sensitive information.
tags: [traefik, database]
icon: selfhst:passbolt
color: amber
draft: false
---
# Passbolt

Open-source password manager designed for teams and businesses. Provides secure storage, sharing, and collaborative management of passwords and sensitive information.

Outputs: [`deployment/`](deployment/).

1. Set the public base URL to the exact address users will open. The default `http://localhost:8080` is for local use. For remote access, put an HTTPS reverse proxy in front of the HTTP listener and use its HTTPS URL.
2. Choose a reachable SMTP server and a sender address it permits. Supply `DATABASE_PASSWORD` and `EMAIL_PASSWORD` through the Compose environment. If the relay requires a username, configure it before rendering; `EMAIL_USERNAME` can then override it.
3. From the rendered `deployment/` directory, run `docker compose up -d`. Once MariaDB and Passbolt are ready, follow the [Passbolt Docker installation guide](https://www.passbolt.com/docs/hosting/install/ce/docker/) to register the first administrator.

Back up the MariaDB data, GPG keys and JWT keys together. Keep the volume names stable across upgrades so the installation can find its data and keys.
