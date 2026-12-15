---
boilerplates: 2
slug: influxdb-compose
name: InfluxDB
description: Open-source time series database designed for high-performance storage and retrieval of time-stamped data. Commonly used for monitoring, analytics, and IoT applications.
tags: [traefik]
icon: selfhst:influxdb
color: violet
draft: false
---
# InfluxDB

Open-source time series database designed for high-performance storage and retrieval of time-stamped data. Commonly used for monitoring, analytics, and IoT applications.

Outputs: [`deployment/`](deployment/).

## Start InfluxDB 2

1. Install Docker with Compose v2. Choose the initial organization and bucket before the first start. Initialization runs against empty storage; changing these settings later does not reconfigure an existing database.
2. Supply `INFLUXDB_INIT_PASSWORD` and `INFLUXDB_INIT_ADMIN_TOKEN` through the deployment environment. Keep the admin token out of dashboards and collectors; create scoped tokens for those clients.
3. From `deployment/`, run `docker compose config --quiet` and then `docker compose up -d`. Open the UI on the published port (default `http://localhost:8086`). If you enable Traefik, attach the proxy to the external network first and use the configured hostname instead.

Back up both the data and configuration volumes before changing the service name or replacing storage. See the [InfluxDB 2 Docker setup guide](https://docs.influxdata.com/influxdb/v2/install/use-docker-compose/) for initialization details.
