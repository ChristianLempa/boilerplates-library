---
boilerplates: 2
slug: loki-compose
name: Loki
description: Horizontally scalable, multi-tenant log aggregation system by Grafana, inspired by Prometheus. Indexes metadata rather than log content for efficient storage.
tags: [traefik, authentik]
icon: selfhst:loki
color: amber
draft: false
---
# Loki

Horizontally scalable, multi-tenant log aggregation system by Grafana, inspired by Prometheus. Indexes metadata rather than log content for efficient storage.

Outputs: [`deployment/`](deployment/).

This example runs a single Loki instance with local filesystem storage. Keep [config/config.yaml](deployment/config/config.yaml) beside [compose.yaml](deployment/compose.yaml) in the generated directory structure. From `deployment/`, run `docker compose config` to check the configuration, then `docker compose up -d`. With the default port, check readiness at `http://localhost:3100/ready`.

Loki does not authenticate clients here. Restrict access to trusted networks. With Traefik enabled, the host port is not published: create the external Docker network first, point the hostname at Traefik and configure authentication at the proxy. The TLS route requires an existing certificate resolver and does not disable HTTP.

Log retention is off by default. Set `logging.retention_days` to a positive number to enable automatic expiry. The previous template did not enable expiry even if a period was set, so review any saved retention value before updating an existing deployment.
