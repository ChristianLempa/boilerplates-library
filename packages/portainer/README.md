---
boilerplates:
  slug: portainer
  name: Portainer
  description: Web-based management UI for Docker and Kubernetes environments. Simplifies container, image, network, and volume management through an intuitive interface.
  tags: [traefik, volumes]
  icon: simple-icons:portainer
  color: sky
  draft: false
---
# Portainer

Web-based management UI for Docker and Kubernetes environments. Simplifies container, image, network, and volume management through an intuitive interface.

Outputs: [`docker/`](docker/), [`helm-release/`](helm-release/).

Choose one deployment variant and keep its companion files beside it.

## Install Portainer

The Docker variants mount the Docker socket. Restrict access to trusted administrators and keep the data volume persistent. If you enable Traefik, create the external network and attach Traefik before deploying.

- **Compose:** Run `docker compose -f docker/compose.yaml up -d`.
- **Swarm:** Pin the service to a manager that can access its data. Run `docker stack deploy -c docker/swarm.compose.yaml portainer` from a manager.
- **Kubernetes:** Add the chart repository listed in [`helm-release/values.yaml`](helm-release/values.yaml). Install the pinned chart version with `-f helm-release/values.yaml`. If using an existing claim or an Ingress TLS secret, create it in the release namespace first. The default ClusterIP service is internal to the cluster.

Open the HTTPS interface (port 9443 by default for Docker without Traefik) and create the first administrator account. See the [Portainer installation guide](https://docs.portainer.io/start/install-ce) for platform-specific setup.
