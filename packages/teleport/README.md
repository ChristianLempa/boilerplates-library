---
boilerplates: 2
slug: "teleport-compose"
name: "Teleport"
description: "Runs Teleport in Docker Compose with local auth and proxy services plus a companion Teleport configuration file."
tags: []
icon: "selfhst:teleport"
color: "violet"
draft: false
---
# Teleport

Runs Teleport in Docker Compose with local auth and proxy services plus a companion Teleport configuration file.

Outputs: [`deployment/`](deployment/).

The proxy multiplexes web, SSH, and reverse tunnel traffic on the web port. The auth service keeps its separate published port.
+
+## Start the cluster
+
+1. Set the public hostname to the DNS name clients use for Teleport. The proxy advertises port 443, so arrange forwarding to the web listener (3080 by default). For Traefik with TLS, configure a DNS challenge resolver for the wildcard certificate.
+2. Keep `deployment/config/teleport.yaml` beside the Compose file in its `config/` directory. Prepare a writable data directory and create the external Docker network (`proxy` by default), or let Compose create a bridge network.
+3. From `deployment/`, run `docker compose up -d` and check `docker compose logs`. Restrict access to the auth port to trusted hosts. Follow the [Teleport documentation](https://goteleport.com/docs/) to create the first user with `tctl` and enroll a second factor.
