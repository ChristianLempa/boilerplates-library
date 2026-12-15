---
boilerplates: 2
slug: prometheus-compose
name: Prometheus
description: Open-source systems monitoring and alerting toolkit. Collects and stores metrics as time series data, with a powerful query language (PromQL) and integration with visualization tools like Grafana.
tags: [traefik, authentik]
icon: selfhst:prometheus
color: orange
draft: false
---
# Prometheus

Open-source systems monitoring and alerting toolkit. Collects and stores metrics as time series data, with a powerful query language (PromQL) and integration with visualization tools like Grafana.

Outputs: [`deployment/`](deployment/).

## Start monitoring

Keep [`config/prometheus.yaml`](deployment/config/prometheus.yaml) beside the Compose file in its `config/` directory. The initial job scrapes Prometheus itself. Add [scrape targets](https://prometheus.io/docs/prometheus/latest/configuration/configuration/#scrape_config) using addresses reachable from the container, not the host's loopback interface.

Run `docker compose -f deployment/compose.yaml up -d` and open **Status → Targets** in the web interface (port 9090 by default). If using Traefik, attach the proxy to the configured external Docker network first and use the routed hostname instead.

Restrict access to trusted clients. The remote write receiver accepts samples at `/api/v1/write` when enabled; the Compose file does not configure authentication.
