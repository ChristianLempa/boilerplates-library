---
boilerplates: 2
slug: alloy-compose
name: Grafana Alloy
description: "OpenTelemetry collector by Grafana that collects, processes, and exports metrics and logs to various backends like Prometheus and Loki."
tags: [traefik]
icon: selfhst:grafana-alloy
color: orange
draft: false
---
# Grafana Alloy

OpenTelemetry collector by Grafana that collects, processes, and exports metrics and logs to various backends like Prometheus and Loki.

Outputs: [`deployment/`](deployment/).

## Collect logs and metrics

Keep `deployment/config/` next to `deployment/compose.yaml`. Alloy loads the directory as one configuration. Both collection pipelines start disabled; enable the sources you want before starting Compose.

1. Choose endpoints reachable from the container. The default names `loki` and `prometheus` require working DNS or a shared Docker network. For Prometheus, enable its remote-write receiver.
2. Review the Linux host mounts in the rendered Compose file. System logs use the journal and files under `/var/log`. Docker discovery and cAdvisor expect access to `/var/run/docker.sock` inside the container. Arrange that access separately if needed; access to the Docker API can grant control over the host.
3. From `deployment/`, run `docker compose up -d`, then `docker compose logs -f`. Check that the selected backend receives fresh samples or log lines.

The HTTP listener binds to loopback inside the container. To use the published port or Traefik, change the listen address in `compose.yaml` to `0.0.0.0:12345` and restrict access to trusted clients.

See the [Alloy configuration guide](https://grafana.com/docs/alloy/latest/configure/) for component and endpoint settings.
