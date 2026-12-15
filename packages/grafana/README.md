---
boilerplates: 2
slug: grafana-compose
name: Grafana
description: Open-source observability platform for visualizing and analyzing metrics, logs, and traces from various data sources through flexible, customizable dashboards.
tags: [traefik, authentik]
icon: selfhst:grafana
color: orange
draft: false
---
# Grafana

Open-source observability platform for visualizing and analyzing metrics, logs, and traces from various data sources through flexible, customizable dashboards.

Outputs: [`deployment/`](deployment/).

## Start Grafana

1. Install Docker with Compose. The default setup uses Grafana's built-in SQLite storage and publishes port 3000. If using Traefik, create the external network first and point the chosen hostname at the proxy instead.
2. For PostgreSQL, supply `GRAFANA_DB_PASSWORD` to Compose. Use the bundled PostgreSQL service or create the database and user on the external server first. The generated connection disables database TLS; review that setting before using an external host.
3. For Authentik, create an OAuth2/OpenID provider and register your public Grafana URL followed by `/login/generic_oauth` as the redirect URI. Supply `GRAFANA_OAUTH_CLIENT_SECRET` to Compose. Check that the [Grafana root URL](https://grafana.com/docs/grafana/latest/setup-grafana/configure-grafana/#root_url) matches the browser address, especially if terminating TLS outside Traefik.
4. From `deployment/`, run `docker compose config --quiet` and then `docker compose up -d`. Open `http://localhost:3000` for the default deployment or your configured public URL. Set a new administrator password on first sign-in and add a data source.
